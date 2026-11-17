"""Audit actual exported weights, then bounded CPU extreme-pose contact views."""
import argparse
import json
import math
import struct
import sys
import time
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]


def audit(path, item):
    data = path.read_bytes()
    size = struct.unpack_from('<I', data, 12)[0]
    doc = json.loads(data[20:20+size])
    binary = memoryview(data)[28+size:]

    def array(index):
        a = doc['accessors'][index]
        view = doc['bufferViews'][a['bufferView']]
        dtype = np.dtype({5121: 'u1', 5123: '<u2', 5125: '<u4', 5126: '<f4'}[a['componentType']])
        width = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[a['type']]
        return np.ndarray((a['count'], width), dtype=dtype, buffer=binary,
                          offset=view.get('byteOffset', 0)+a.get('byteOffset', 0),
                          strides=(view.get('byteStride', width*dtype.itemsize), dtype.itemsize))
    skin = doc['skins'][0]
    names = [doc['nodes'][i]['name'] for i in skin['joints']]
    assert len(names) == 39 and not any(n.startswith('CTRL') for n in names), names
    stats = {'vertices': 0, 'unweighted': 0, 'over_four': 0, 'cross_limb': 0,
             'max_normalization_error': 0.0, 'bones': len(names), 'distal_regions': {}}
    for mesh in doc['meshes']:
        for primitive in mesh['primitives']:
            a = primitive['attributes']
            weights, joints, points = array(a['WEIGHTS_0']), array(a['JOINTS_0']), array(a['POSITION'])
            assert 'WEIGHTS_1' not in a
            stats['vertices'] += len(weights)
            stats['unweighted'] += int(np.sum(weights.sum(axis=1) == 0))
            stats['max_normalization_error'] = max(stats['max_normalization_error'],
                                                   float(abs(weights.sum(axis=1)-1).max()))
            for i, name in enumerate(names):
                midline = item['points']['chest'][0]
                wrong = points[:, 0] >= midline if name.endswith('.L') else points[:, 0] <= midline
                if name.endswith(('.L', '.R')):
                    stats['cross_limb'] += int(np.sum((joints == i) & (weights > 0) & wrong[:, None]))
            for name, bounds in item.get('distal_regions_m', {}).items():
                mask = np.all((points >= bounds[0]) & (points <= bounds[1]), axis=1)
                if not mask.any():
                    continue
                hand = np.sum(np.where(joints[mask] == names.index(name), weights[mask], 0), axis=1)
                bad = int(np.sum(hand < 0.99999))
                region = stats['distal_regions'].setdefault(name, {'vertices': 0, 'wrong_bone': 0})
                region['vertices'] += int(mask.sum())
                region['wrong_bone'] += bad
    assert stats['unweighted'] == stats['cross_limb'] == 0
    assert stats['max_normalization_error'] < 0.00001
    assert set(stats['distal_regions']) == set(item.get('distal_regions_m', {}))
    assert all(v['wrong_bone'] == 0 and v['vertices'] > 0 for v in stats['distal_regions'].values())
    return stats


def deformation_check(item):
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    def evaluated(obj):
        graph = bpy.context.evaluated_depsgraph_get()
        evaluated_obj = obj.evaluated_get(graph)
        data = evaluated_obj.to_mesh()
        co = np.empty(len(data.vertices)*3)
        data.vertices.foreach_get('co', co)
        evaluated_obj.to_mesh_clear()
        return co.reshape(-1, 3)
    rest = {o.name: evaluated(o) for o in meshes}
    results = {}
    from mathutils import Quaternion
    for name, bounds in item.get('distal_regions_m', {}).items():
        control = rig.pose.bones['CTRL_upperarm.'+name[-1]]
        axis = rig.data.bones[control.name].matrix_local.to_3x3().inverted() @ Vector((0, 1, 0))
        control.rotation_mode = 'QUATERNION'
        control.rotation_quaternion = Quaternion(axis.normalized(), math.radians(30))
        bpy.context.view_layer.update()
        bone = rig.pose.bones[name]
        matrix = np.array(bone.matrix @ rig.data.bones[name].matrix_local.inverted())
        count, max_error, minimum_motion, maximum_motion = 0, 0.0, 1e6, 0.0
        for obj in meshes:
            before = rest[obj.name]
            godot = before @ np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]])
            mask = np.all((godot >= bounds[0]) & (godot <= bounds[1]), axis=1)
            if not mask.any():
                continue
            after = evaluated(obj)[mask]
            expected = before[mask] @ matrix[:3,:3].T + matrix[:3,3]
            count += int(mask.sum())
            max_error = max(max_error, float(np.max(np.linalg.norm(after-expected, axis=1))))
            minimum_motion = min(minimum_motion, float(np.min(np.linalg.norm(after-before[mask], axis=1))))
            maximum_motion = max(maximum_motion, float(np.max(np.linalg.norm(after-before[mask], axis=1))))
        # Points on the rotation axis legitimately stay put. Every point must
        # follow the hand matrix, while the distal region as a whole must move.
        assert count > 0 and max_error < 0.00001 and maximum_motion > 0.001, (name, count, max_error, maximum_motion)
        results[name] = {'vertices': count, 'max_hand_matrix_error_m': max_error,
                         'minimum_lift_motion_m': minimum_motion, 'maximum_lift_motion_m': maximum_motion}
        control.rotation_quaternion.identity()
        bpy.context.view_layer.update()
    control = rig.pose.bones['CTRL_jaw']
    axis = rig.data.bones['CTRL_jaw'].matrix_local.to_3x3().inverted() @ Vector((1, 0, 0))
    control.rotation_mode = 'QUATERNION'
    control.rotation_quaternion = Quaternion(axis.normalized(), math.radians(-25))
    bpy.context.view_layer.update()
    upper_error = 0.0
    for obj in meshes:
        if obj.get('rigid_bone') == 'head':
            upper_error = max(upper_error, float(np.max(np.linalg.norm(evaluated(obj)-rest[obj.name], axis=1))))
        elif not obj.get('rigid_bone'):
            p = rest[obj.name] @ np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]])
            j, g = item['jaw_plane'], item['mouth_geometry']
            slope = (j['tip_y_m']-j['hinge_y_m'])/(j['tip_z_m']-j['hinge_z_m'])
            plane = j['hinge_y_m']+slope*(p[:,2]-j['hinge_z_m'])
            mask = ((p[:,2] < j['hinge_z_m']) & (p[:,1] > plane+g['cut_epsilon_m']) &
                    (abs(p[:,0]-g['head_center_x_m']) < g['head_half_width_m']))
            if mask.any():
                upper_error = max(upper_error, float(np.max(np.linalg.norm(evaluated(obj)[mask]-rest[obj.name][mask], axis=1))))
    floor = next(o for o in meshes if o.name == 'Palate_jaw')
    motion = float(np.max(np.linalg.norm(evaluated(floor)-rest[floor.name], axis=1)))
    assert upper_error < 0.00001 and motion > abs(item['jaw_plane']['tip_z_m']-item['jaw_plane']['hinge_z_m'])*0.1
    control.rotation_quaternion.identity()
    bpy.context.view_layer.update()
    results['jaw'] = {'fixed_upper_oral_error_m': upper_error, 'lower_palate_motion_m': motion}
    return results


def render(item, output, deadline):
    stem = Path(item['output_stem']).name
    bpy.ops.wm.open_mainfile(filepath=str(ROOT / 'tools/animal_assets/rig_sources' / (stem+'.blend')))
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
    try:
        checks = deformation_check(item)
    except AssertionError as failure:
        checks = {'FAIL': str(failure)}
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 1
    scene.cycles.use_denoising = False
    scene.render.use_persistent_data = True
    scene.render.resolution_x, scene.render.resolution_y = 480, 320
    scene.render.resolution_percentage = 100
    scene.world = bpy.data.worlds.new('ReviewWorld')
    scene.world.use_nodes = True
    scene.world.node_tree.nodes['Background'].inputs[0].default_value = (0.4, 0.4, 0.4, 1)
    scene.world.node_tree.nodes['Background'].inputs[1].default_value = 1
    light = bpy.data.objects.new('ReviewSun', bpy.data.lights.new('ReviewSun', 'SUN'))
    scene.collection.objects.link(light)
    light.rotation_euler = (0.3, -0.6, -0.4)
    light.data.energy = 2
    bpy.ops.mesh.primitive_cube_add(size=1, location=(-0.5, -0.55, -0.02))
    bpy.context.object.dimensions = (1, 0.01, 0.01)
    camera = bpy.data.objects.new('ReviewCamera', bpy.data.cameras.new('ReviewCamera'))
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera.data.type = 'ORTHO'
    camera.data.ortho_scale = 4.8 if item['asset_id'].endswith('nhmw') else 1.5
    target = Vector((0, 0, item['points']['chest'][1]))
    records = []
    # Both assets get closed/jaw first; bounded renders leave other poses for F6.
    for pose in ['closed', 'jaw', 'leg.L', 'leg.R', 'neck.L', 'neck.R', 'tail.L', 'tail.R']:
        for b in rig.pose.bones:
            b.rotation_mode = 'QUATERNION'
            b.rotation_quaternion.identity()
        bone, axis, angle = 'jaw', Vector((1, 0, 0)), 0
        if pose == 'jaw':
            bone, angle = 'CTRL_jaw', -25
        elif pose.startswith('leg'):
            bone, axis, angle = 'CTRL_upperarm.'+pose[-1], Vector((0, 1, 0)), 30
        elif pose.startswith('neck'):
            bone, axis, angle = 'CTRL_neck_01', Vector((0, 0, 1)), 12 if pose.endswith('L') else -12
        elif pose.startswith('tail'):
            bone, axis, angle = 'CTRL_tail_01', Vector((0, 0, 1)), 5 if pose.endswith('L') else -5
        from mathutils import Quaternion
        local = rig.data.bones[bone].matrix_local.to_3x3().inverted() @ axis
        rig.pose.bones[bone].rotation_quaternion = Quaternion(local.normalized(), math.radians(angle))
        extra = ['neck_02'] if pose.startswith('neck') else [f'tail_{i:02}' for i in range(2, 13)] if pose.startswith('tail') else []
        for name in extra:
            local = rig.data.bones[name].matrix_local.to_3x3().inverted() @ axis
            rig.pose.bones[name].rotation_quaternion = Quaternion(local.normalized(), math.radians(angle))
        bpy.context.view_layer.update()
        for view, direction in [('front', (0, 1, 0)), ('side', (1, 0, 0)), ('top', (0, 0, 1))]:
            if time.monotonic() > deadline:
                return records, checks
            camera.location = target + Vector(direction)*5
            camera.rotation_euler = (target-camera.location).to_track_quat('-Z', 'Y').to_euler()
            path = output / f'{stem}_{pose}_{view}.png'
            scene.render.filepath = str(path)
            bpy.ops.render.render(write_still=True)
            records.append(str(path.relative_to(ROOT)))
    return records, checks


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', required=True)
    parser.add_argument('--max-seconds', type=float, default=100)
    parser.add_argument('--check-only', action='store_true')
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    output = ROOT / args.output
    output.mkdir(parents=True, exist_ok=True)
    config = json.loads((ROOT / 'tools/animal_assets/landmarks.json').read_text(encoding='utf-8'))
    result = {}
    for item in config['assets']:
        stats = audit((ROOT / item['output_stem']).with_suffix('.glb'), item)
        # Half the budget per asset, so a high-poly juvenile cannot erase mother evidence.
        if args.check_only:
            stem = Path(item['output_stem']).name
            bpy.ops.wm.open_mainfile(filepath=str(ROOT / 'tools/animal_assets/rig_sources' / (stem+'.blend')))
            images, posed = [], deformation_check(item)
        else:
            images, posed = render(item, output, time.monotonic()+args.max_seconds/len(config['assets']))
        result[item['asset_id']] = {'exported_weights': stats, 'views': images,
                                   'deformation_checks': posed, 'visual_status': 'WAITING_VISUAL', 'requested_views': 24}
    (output / 'review.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    assert not any('FAIL' in v['deformation_checks'] for v in result.values()), 'Posed regression failed; images and report retained'
    print('P03_EXPORTED_WEIGHTS_OK_BOUNDED_RENDERS_DONE')
