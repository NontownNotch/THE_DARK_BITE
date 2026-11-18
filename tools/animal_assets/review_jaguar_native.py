"""P09.1 native rig review, run through Blender MCP only.

Keep inverse-bind compensation, meshes, materials and original file intact.
The exported timeline is DIAGNOSTIC, never a production AnimationSet.
"""
import hashlib
import json
import math
import re
import struct
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/models/animals/jaguar/p09'
SOURCE = ROOT / 'assets/models/animals/jaguar/jaguar.glb'
PREPARED = ROOT / 'assets/models/animals/prepared/jaguar_mapfit_v3.tscn'
STEM = 'jaguar_native_review_v2'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source_metadata():
    raw = SOURCE.read_bytes()
    gltf = json.loads(raw[20:20 + struct.unpack_from('<I', raw, 12)[0]])
    return {'asset': gltf['asset'], 'animation_names': [a['name'] for a in gltf.get('animations', [])]}


def run(prepare_hook=None):
    OUT.mkdir(parents=True, exist_ok=True)
    target = OUT / (STEM + '.glb')
    if target.exists():
        raise RuntimeError('Refuse overwrite of review asset: ' + str(target))
    scene = bpy.data.scenes.new('P09_Jaguar_Work_v2')
    bpy.context.window.scene = scene
    bpy.ops.import_scene.gltf(filepath=str(SOURCE))
    arm = next(o for o in scene.objects if o.type == 'ARMATURE')
    meshes = [o for o in scene.objects if o.type == 'MESH']
    scene.frame_set(0)
    bpy.context.view_layer.update()
    # Godot transform is column-major; Blender is +Z up and -Y forward.
    values = [float(x) for x in re.search(r'Transform3D\(([^)]+)', PREPARED.read_text()).group(1).split(',')]
    m = Matrix.Identity(4)
    for i in range(3):
        for j in range(3):
            m[j][i] = values[i * 3 + j]
        m[i][3] = values[9 + i]
    c = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    normal = bpy.data.objects.new('P09_MapFit', None)
    roots = [o for o in scene.objects if o.parent is None]
    scene.collection.objects.link(normal)
    normal.matrix_world = c @ m @ c.inverted()
    for obj in roots:
        old = obj.matrix_world.copy()
        obj.parent = normal
        obj.matrix_world = normal.matrix_world @ old
    bpy.context.view_layer.update()
    baseline = {b.name: b.matrix_basis.copy() for b in arm.pose.bones}
    arm.animation_data_clear()  # Only imported P09 copy, never source file.
    for b in arm.pose.bones:
        b.matrix_basis = baseline[b.name]
        b.rotation_mode = 'QUATERNION'
    bpy.context.view_layer.update()
    corrections = prepare_hook(scene, arm, meshes) if prepare_hook else {}
    baseline = {b.name: b.matrix_basis.copy() for b in arm.pose.bones}
    names = {b.name: b for b in arm.data.bones}
    def native(prefix):
        matches = [n for n in names if re.fullmatch(re.escape(prefix) + r'_\d+', n)]
        assert len(matches) == 1, (prefix, matches)
        return matches[0]
    mapping = {k: native(v) for k, v in {
        'root': '_rootJoint', 'pelvis': 'Root_M', 'chest': 'Chest_M',
        'head': 'Head_M', 'jaw': 'Jaw_M', 'neck_01': 'Neck_M',
        'neck_02': 'Neck1_M', 'neck_03': 'Neck2_M',
        'spine_01': 'Spine1_M', 'spine_02': 'Spine2_M', 'spine_03': 'Spine3_M',
    }.items() if v != '_rootJoint'}
    mapping['root'] = '_rootJoint'
    for side in ['L', 'R']:
        for semantic, prefix in [('scapula', 'Scapula'), ('upperarm', 'Shoulder'),
                                 ('forearm', 'Elbow'), ('hand', 'Wrist'),
                                 ('thigh', 'Hip'), ('shin', 'Knee'),
                                 ('foot', 'Ankle'), ('toe_base', 'Toes1')]:
            mapping[semantic + '.' + side] = native(prefix + '_' + side)
    tail_names = [native('Tail0_M')] + [native('Tail%d_M' % n) for n in range(7, 17)]
    mapping.update({'tail_%02d' % (i + 1): n for i, n in enumerate(tail_names)})
    def points():
        dg = bpy.context.evaluated_depsgraph_get()
        return {o.name: [o.matrix_world @ v.co for v in o.evaluated_get(dg).data.vertices] for o in meshes}
    def bounds(vertices):
        return [[min(v[i] for v in vertices), max(v[i] for v in vertices)] for i in range(3)]
    reference = points()
    stats = []
    for obj in meshes:
        influences = [len([g for g in v.groups if g.weight > 0]) for v in obj.data.vertices]
        sums = [sum(g.weight for g in v.groups) for v in obj.data.vertices]
        stats.append({'mesh': obj.name, 'vertices': len(influences),
                      'unweighted': sum(n == 0 for n in influences),
                      'max_influences': max(influences), 'over_four': sum(n > 4 for n in influences),
                      'normalization_max_error': max(abs(s - 1) for s in sums),
                      'materials': [x.name if x else None for x in obj.data.materials]})
    def rotate(semantic, axis, angle):
        b = arm.pose.bones[mapping[semantic]]
        local_axis = arm.matrix_world.to_3x3().inverted() @ Vector(axis)
        old = b.matrix.copy()
        b.matrix = Matrix.Translation(old.translation) @ Matrix.Rotation(angle, 4, local_axis.normalized()) @ old.to_3x3().to_4x4()
        bpy.context.view_layer.update()
    poses = ['reference', 'jaw_open', 'jaw_max', 'neck_L', 'neck_R', 'front_L', 'front_R', 'hind_L', 'hind_R', 'tail_L', 'tail_R']
    action = bpy.data.actions.new('P09_DIAGNOSTIC_NOT_GAMEPLAY')
    arm.animation_data_create().action = action
    scene.render.fps = 24
    scene.frame_start, scene.frame_end = 1, len(poses) * 24
    records = []
    for index, pose in enumerate(poses):
        for b in arm.pose.bones:
            b.matrix_basis = baseline[b.name]
        bpy.context.view_layer.update()
        side = 'L' if pose.endswith('L') else 'R'
        sign = 1 if side == 'L' else -1
        if pose.startswith('jaw'):
            rotate('jaw', (1, 0, 0), math.radians(-25 if pose == 'jaw_open' else -45))
        elif pose.startswith('neck'):
            for n in ['neck_01', 'neck_02', 'neck_03']:
                rotate(n, (0, 0, 1), math.radians(10 * sign))
        elif pose.startswith('front'):
            rotate('scapula.' + side, (1, 0, 0), math.radians(8))
            rotate('upperarm.' + side, (1, 0, 0), math.radians(28))
            rotate('forearm.' + side, (1, 0, 0), math.radians(-18))
        elif pose.startswith('hind'):
            rotate('thigh.' + side, (1, 0, 0), math.radians(-25))
            rotate('shin.' + side, (1, 0, 0), math.radians(18))
        elif pose.startswith('tail'):
            for i in range(len(tail_names)):
                rotate('tail_%02d' % (i + 1), (0, 0, 1), math.radians(5 * sign))
        for b in arm.pose.bones:
            for frame in [index * 24 + 1, (index + 1) * 24]:
                for prop in ['location', 'rotation_quaternion', 'scale']:
                    b.keyframe_insert(prop, frame=frame, group=b.name)
        sampled = points()
        all_v = [v for vs in sampled.values() for v in vs]
        records.append({'pose': pose, 'time_s': index, 'blender_xyz_bounds_m': bounds(all_v),
                        'max_vertex_displacement_m': max((v - reference[n][i]).length for n, vs in sampled.items() for i, v in enumerate(vs)),
                        'finite': all(math.isfinite(x) for v in all_v for x in v)})
    # Keep all 301 joints; do not silently prune influence data to meet a budget.
    bpy.ops.object.select_all(action='DESELECT')
    for obj in list(scene.objects):
        obj.select_set(True)
    bpy.context.view_layer.objects.active = arm
    scene.frame_set(1)
    bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True, use_active_scene=True,
                              export_animations=True, export_animation_mode='ACTIVE_ACTIONS',
                              export_frame_range=True, export_force_sampling=True,
                              export_skins=True, export_all_influences=True, export_def_bones=False,
                              export_yup=True, export_materials='EXPORT')
    report = {'task': 'P09.1', 'source': SOURCE.relative_to(ROOT).as_posix(), 'source_sha256': sha(SOURCE),
              'original_metadata': source_metadata(),
              'prepared_transform_source': PREPARED.relative_to(ROOT).as_posix(), 'prepared_sha256': sha(PREPARED),
              'output': target.relative_to(ROOT).as_posix(), 'output_sha256': sha(target),
              'tool_sha256': sha(Path(__file__)), 'blender': bpy.app.version_string,
              'bone_count': len(names), 'semantic_bones': mapping,
              'native_chain_note': '3 Spine + Chest, 3 Neck, 11 articulated Tail; preserve valid native rig, no fabricated 5-spine rebinding',
              'weights': stats, 'diagnostic_samples': records,
              'bone_positions_blender_m': {k: list(arm.matrix_world @ arm.pose.bones[n].head) for k, n in mapping.items()},
              'status': 'TECHNICAL_REVIEW_ONLY_WAITING_VISUAL',
              'unverified': ['anatomical bend quality', 'jaw isolation on upper skin', 'production clips', 'AI/Motor/pounce integration', 'hardware'],
              'diagnostic_not_animation_library': True}
    report.update(corrections)
    (OUT / (STEM + '.report.json')).write_text(json.dumps(report, indent=2), encoding='utf-8')
    # Save only the review scene and its dependencies; leave user's scenes alone.
    bpy.data.libraries.write(str(ROOT / 'tools/animal_assets/rig_sources' / (STEM + '.blend')), {scene}, fake_user=True)
    return {'output': report['output'], 'bones': len(names), 'weights': stats, 'poses': records}
