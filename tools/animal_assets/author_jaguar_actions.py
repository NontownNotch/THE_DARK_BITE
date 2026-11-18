"""P09 actions on the corrected native rig. Invoke via Blender MCP.

Read the single AnimalAnimationSet metadata source; refuse output overwrite.
No downloads, dependencies or production scene edits.
"""
import hashlib
import json
import math
from pathlib import Path
import runpy
import re

import bpy
from mathutils import Matrix

ROOT = Path(__file__).resolve().parents[2]


def bake(alias):
    text = (ROOT / 'resources/animal/jaguar_p09_v1.tres').read_text('utf-8')
    config = json.loads(text.split('gait_metadata = ', 1)[1])
    spec = config['native_clips'][alias]
    if spec['mode'] in ['swim', 'swim_bite']:
        spec['head_pitch_rad'] = config['swim_head_pitch_rad']
    if alias.startswith('pounce'):
        profile = (ROOT / 'resources/animal/p09_pounce_profile.tres').read_text('utf-8')
        phases = [float(x) for x in re.search(r'phases_seconds = PackedFloat32Array\(([^)]+)', profile).group(1).split(',')]
        spec.update(takeoff_s=phases[0], air_s=phases[1], land_s=phases[2])
        index = {'pounce_takeoff': 0, 'pounce_air': 1, 'pounce_land': 2}.get(alias)
        spec['duration_s'] = sum(phases) if index is None else phases[index]
    out = ROOT / spec['source_path']
    if out.exists():
        raise RuntimeError('Refuse overwrite: ' + str(out))
    original_scene = bpy.context.scene
    scene = bpy.data.scenes.new('P09_' + alias)
    bpy.context.window.scene = scene
    try:
        bpy.ops.import_scene.gltf(filepath=str(ROOT / config['model']))
        arm = next(o for o in scene.objects if o.type == 'ARMATURE')
        scene.frame_set(0)
        arm.animation_data_clear()
        for bone in arm.pose.bones:
            bone.matrix_basis = Matrix.Identity(4)
            bone.rotation_mode = 'QUATERNION'
        bpy.context.view_layer.update()
        report = json.loads((ROOT / config['rig_report']).read_text('utf-8'))
        mapping = report['semantic_bones']
        rests = {b.name: b.matrix.copy() for b in arm.pose.bones}
        mesh = bpy.data.meshes.new('P09_AnimationCarrier')
        mesh.from_pydata([(0, 0, 0), (.001, 0, 0), (0, .001, 0)], [], [(0, 1, 2)])
        carrier = bpy.data.objects.new('P09_AnimationCarrier', mesh)
        scene.collection.objects.link(carrier)
        carrier.vertex_groups.new(name=mapping['root']).add([0, 1, 2], 1, 'REPLACE')
        modifier = carrier.modifiers.new('Skin', 'ARMATURE')
        modifier.object = arm
        carrier.parent = arm
        arm.animation_data_create()
        arm.animation_data.action = bpy.data.actions.new('p09_' + alias)
        apply = runpy.run_path(str(ROOT / 'tools/animal_assets/jaguar_action_poses.py'))['apply']
        fps = config['fps']
        scene.render.fps = fps
        count = max(2, round(spec['duration_s'] * fps))
        peak_error = 0
        samples = []
        for i in range(count + 1):
            phase = i / count
            peak_error = max(peak_error, apply(arm, spec, phase, mapping, rests))
            frame = phase * spec['duration_s'] * fps
            for bone in arm.pose.bones:
                for prop in ['location', 'rotation_quaternion', 'scale']:
                    bone.keyframe_insert(prop, frame=frame, group=bone.name)
            if i in [0, count // 2, count]:
                samples.append({k: list(arm.matrix_world @ arm.pose.bones[n].head) for k, n in mapping.items()})
        action = arm.animation_data.action
        for layer in action.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for curve in bag.fcurves:
                        for key in curve.keyframe_points:
                            key.interpolation = 'LINEAR'
        scene.frame_start = 0
        scene.frame_end = math.ceil(spec['duration_s'] * fps)
        out.parent.mkdir(parents=True, exist_ok=True)
        bpy.ops.object.select_all(action='DESELECT')
        arm.select_set(True)
        carrier.select_set(True)
        bpy.context.view_layer.objects.active = arm
        bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', use_selection=True,
            use_active_scene=True, export_animations=True, export_animation_mode='ACTIVE_ACTIONS',
            export_def_bones=False, export_force_sampling=False, export_frame_range=False)
        evidence = {'clip': alias, 'source': config['model'], 'settings': spec,
            'source_sha256': hashlib.sha256((ROOT / config['model']).read_bytes()).hexdigest(),
            'output_sha256': hashlib.sha256(out.read_bytes()).hexdigest(),
            'max_foot_target_error_armature_units': peak_error, 'reference_heads_blender_m': samples,
            'status': 'PROCEDURAL_DRAFT_UNVERIFIED_VISUAL', 'blender': bpy.app.version_string}
        out.with_suffix('.report.json').write_text(json.dumps(evidence, indent=2), encoding='utf-8')
        return {'clip': alias, 'max_foot_error': peak_error, 'output': spec['source_path']}
    finally:
        bpy.context.window.scene = original_scene
