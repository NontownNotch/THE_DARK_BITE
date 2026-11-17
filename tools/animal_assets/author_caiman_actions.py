"""P04.1 offline authoring through Blender MCP. One clip per new output; no overwrite.
AnimationSet.gait_metadata is the only authoring parameter source (JSON subset).
Call bake(role, clip, version) from MCP; original scenes/assets remain untouched.
"""
import hashlib
import json
import math
from pathlib import Path

import bpy
from mathutils import Matrix, Vector
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from caiman_action_poses import apply as apply_secondary_pose
from caiman_attack_poses import apply as apply_attack_pose

ROOT = Path(__file__).resolve().parents[2]
TAU = math.tau


def metadata(role):
    text = (ROOT / f'resources/animal/{role}_p04_v1.tres').read_text('utf-8')
    return json.loads(text.split('gait_metadata = ', 1)[1])


def rotate(rig, name, axis, angle):
    bone = rig.pose.bones[name]
    # Rotation expressed in armature/world axes, not an assumed local bone axis.
    old = bone.matrix.copy()
    bone.matrix = Matrix.Translation(old.translation) @ Matrix.Rotation(angle, 4, axis) @ old.to_3x3().to_4x4()


def limb(rig, names, target, rests):
    """Two-segment analytic IK, original bend plane; final paw stays level."""
    upper, lower, paw = [rig.pose.bones[n] for n in names]
    a = upper.head.copy()
    l1, l2 = upper.length, lower.length
    delta = target - a
    distance = delta.length
    axis = delta.normalized()
    d = min(max(distance, abs(l1-l2)+1e-6), l1+l2-1e-6)
    along = (l1*l1-l2*l2+d*d)/(2*d)
    bend = rests[names[1]].translation - a
    bend -= axis * bend.dot(axis)
    bend.normalize()
    elbow = a + axis*along + bend*math.sqrt(max(0, l1*l1-along*along))
    end = a + axis*d
    for bone, point in [(upper, elbow), (lower, end)]:
        old = bone.matrix.copy()
        q = (bone.tail-bone.head).rotation_difference(point-bone.head)
        bone.matrix = Matrix.Translation(old.translation) @ q.to_matrix().to_4x4() @ old.to_3x3().to_4x4()
        bpy.context.view_layer.update()
    m = rests[names[2]].copy()
    m.translation = end
    paw.matrix = m
    bpy.context.view_layer.update()
    return (paw.head-target).length


def pose(rig, clip, t, settings, rests):
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    p = t/settings['duration_s']
    wave = math.sin(TAU*p)
    pelvis = rig.pose.bones['pelvis']
    pelvis.location.z = settings['body_bob_m'] * (1-math.cos(TAU*p))
    bpy.context.view_layer.update()
    def rotate_coherent(*args):
        rotate(*args)
        bpy.context.view_layer.update()
    apply_secondary_pose(rig, settings, p, rotate_coherent if settings.get('coherent_hierarchy', False) else rotate)
    bpy.context.view_layer.update()
    mode = settings['mode']
    if mode == 'charged_bite':
        return apply_attack_pose(rig, t, settings, rests, rotate, limb)
    if mode in ('swim', 'float'):
        for i in range(1, 13):
            rotate(rig, f'tail_{i:02}', 'Z', settings['tail_rad']*math.sin(TAU*p-i*.32))
        for side in ('L', 'R'):
            rotate(rig, 'upperarm.'+side, 'Z', settings['tuck_rad']*(1 if side=='L' else -1))
            rotate(rig, 'thigh.'+side, 'Z', settings['tuck_rad']*(1 if side=='L' else -1))
    else:
        for i in range(1, 13):
            rotate(rig, f'tail_{i:02}', 'Z', settings['tail_rad']*wave)
    if mode == 'bite':
        # Already-open readiness pose: closure begins at t=0, not a hidden windup.
        closed = min(t/settings['close_s'], 1.0)
        reopen = max(0, (t-settings['recover_open_s'])/(settings['duration_s']-settings['recover_open_s'])) if settings.get('reopen_after_bite', True) else 0
        rotate(rig, 'jaw', 'X', -settings['jaw_open_rad']*(1-closed+reopen))
    if mode == 'alert':
        rotate(rig, 'neck_01', 'X', settings['head_lift_rad']*(.8+.2*math.cos(TAU*p)))
        rotate(rig, 'neck_02', 'Z', settings['look_rad']*wave)
    errors = []
    if mode == 'walk':
        # In-place support moves backward linearly; swing uses smooth forward return.
        for key, offset in settings['foot_phase'].items():
            phase = (p+offset) % 1
            duty = settings['stance_fraction']
            target = rests[key].translation.copy()
            if phase < duty:
                travel = .5-phase/duty
                lift = 0
            else:
                u = (phase-duty)/(1-duty)
                slope = -(1-duty)/duty
                travel = -.5+3*u*u-2*u**3+slope*(2*u**3-3*u*u+u)
                lift = settings['lift_m']*math.sin(math.pi*u)**2
            ramp = settings.get('ramp', 'none')
            envelope = p*p*(3-2*p) if ramp == 'start' else (1-p*p*(3-2*p) if ramp == 'stop' else (math.sin(math.pi*p)**2 if ramp == 'pulse' else 1))
            side_scale = settings.get('left_stride_ratio', 1) if key.endswith('L') else settings.get('right_stride_ratio', 1)
            target.y += settings['stride_m']*travel*envelope*side_scale*settings.get('direction_sign', 1)
            target.z += lift*envelope
            side = key[-1]
            names = ['upperarm.'+side, 'forearm.'+side, key] if key.startswith('hand') else ['thigh.'+side, 'shin.'+side, key]
            errors.append(limb(rig, names, target, rests))
    bpy.context.view_layer.update()
    return max(errors, default=0)


def bake(role, clip, version='v1', config_override=None):
    config = metadata(role) if config_override is None else config_override
    settings = config['clips'][clip]
    output = ROOT / f'assets/models/animals/animations/p04/{role}_{clip}_{version}.glb'
    blend = ROOT / f'tools/animal_assets/rig_sources/p04_{role}_{clip}_{version}.blend'
    report = output.with_suffix('.json')
    assert not any(p.exists() for p in (output, blend, report)), 'Use a new version; do not overwrite'
    original = bpy.context.window.scene
    source = ROOT / config['source_blend']
    imported = next((s for s in bpy.data.scenes if s.get('p04_source_path') == str(source)), None)
    if imported is None:
        with bpy.data.libraries.load(str(source), link=False) as (src, dst):
            dst.scenes = src.scenes
        imported = dst.scenes[0]
        imported['p04_source_path'] = str(source)
    template = next(o for o in imported.objects if o.type == 'ARMATURE')
    scene = bpy.data.scenes.new(f'P04_{role}_{clip}_{version}')
    bpy.context.window.scene = scene
    try:
        rig = template.copy()
        rig.data = template.data.copy()
        scene.collection.objects.link(rig)
        rig.name = f'P04_{role}_Rig'
        bpy.context.view_layer.objects.active = rig
        rig.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        for bone in list(rig.data.edit_bones):
            if bone.name.startswith('CTRL_'):
                rig.data.edit_bones.remove(bone)
        bpy.ops.object.mode_set(mode='OBJECT')
        rig.animation_data_clear()
        for b in rig.pose.bones:
            for c in list(b.constraints):
                b.constraints.remove(c)
            b.rotation_mode = 'QUATERNION'
            b.matrix_basis = Matrix.Identity(4)
        # Skin forces Godot to import a Skeleton3D; preview never displays this mesh.
        mesh = bpy.data.meshes.new('AnimationCarrier')
        mesh.from_pydata([(0,0,0),(.001,0,0),(0,.001,0)], [], [(0,1,2)])
        carrier = bpy.data.objects.new('AnimationCarrier', mesh)
        scene.collection.objects.link(carrier)
        carrier.vertex_groups.new(name='root').add([0,1,2], 1, 'REPLACE')
        mod = carrier.modifiers.new('Skin', 'ARMATURE')
        mod.object = rig
        carrier.parent = rig
        bpy.context.view_layer.update()
        rests = {b.name:b.matrix.copy() for b in rig.pose.bones}
        scene.render.fps = config['fps']
        count = round(settings['duration_s']*config['fps'])
        # Fractional frame endpoint retains exact Combat duration .78s.
        frames = [i*settings['duration_s']*config['fps']/count for i in range(count+1)]
        max_error = 0
        previous_quaternions = {}
        for f in frames:
            max_error = max(max_error, pose(rig, clip, f/config['fps'], settings, rests))
            for b in rig.pose.bones:
                if b.bone.use_deform:
                    quaternion = b.rotation_quaternion.copy()
                    if b.name in previous_quaternions and quaternion.dot(previous_quaternions[b.name]) < 0:
                        quaternion.negate()
                        b.rotation_quaternion = quaternion
                    previous_quaternions[b.name] = quaternion.copy()
                    b.keyframe_insert('location', frame=f, group=b.name)
                    b.keyframe_insert('rotation_quaternion', frame=f, group=b.name)
                    b.keyframe_insert('scale', frame=f, group=b.name)
        action = rig.animation_data.action
        action.name = clip
        for layer in action.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for curve in bag.fcurves:
                        for point in curve.keyframe_points:
                            point.interpolation = 'LINEAR'
        scene.frame_start = 0
        scene.frame_end = math.ceil(frames[-1])
        output.parent.mkdir(parents=True, exist_ok=True)
        bpy.data.libraries.write(str(blend), {scene}, fake_user=True)
        bpy.ops.object.select_all(action='DESELECT')
        rig.select_set(True)
        carrier.select_set(True)
        bpy.context.view_layer.objects.active = rig
        bpy.ops.export_scene.gltf(filepath=str(output), export_format='GLB', use_selection=True,
            use_active_scene=True, export_animations=True, export_animation_mode='ACTIVE_ACTIONS',
            export_def_bones=True, export_force_sampling=False, export_frame_range=False)
        references = []
        for phase in (0, .25, .5, .75, 1):
            frame = phase * settings['duration_s'] * config['fps']
            scene.frame_set(int(frame), subframe=frame-int(frame))
            bpy.context.view_layer.update()
            references.append({b.name:[b.head.x, b.head.z, -b.head.y] for b in rig.pose.bones})
        relative = output.relative_to(ROOT).as_posix()
        output.with_suffix('.glb.import').write_text(
            '[remap]\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n'
            '\n[deps]\nsource_file="res://'+relative+'"\n\n[params]\n'
            'animation/remove_immutable_tracks=false\n'
            '_subresources={"nodes": {"PATH:AnimationPlayer": {"optimizer/enabled": false, "compression/enabled": false}}}\n', encoding='utf-8')
        data = {'role':role, 'clip':clip, 'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
            'settings':settings, 'max_foot_target_error_m':max_error, 'blender':bpy.app.version_string,
            'reference_heads_godot_m':references,
            'quality':'PROCEDURAL_DRAFT_WAITING_VISUAL', 'source':'Original offline authoring; no paid assets',
            'output_sha256':hashlib.sha256(output.read_bytes()).hexdigest()}
        report.write_text(json.dumps(data, indent=2), encoding='utf-8')
        return data
    finally:
        bpy.context.window.scene = original

