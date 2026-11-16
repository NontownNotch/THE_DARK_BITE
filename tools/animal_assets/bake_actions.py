"""Resample one existing native clip on an isolated import; no new gameplay action.
New rigs and missing motion authoring remain P03/P04/P09/P10, not this tool.
"""
import argparse
import json
import math
import sys
from pathlib import Path

import bpy
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pipeline import ROOT, glb_info


def sample(objects, frame):
    bpy.context.scene.frame_set(frame)
    bpy.context.view_layer.update()
    matrices = []
    for obj in objects:
        matrices.append(np.array(obj.matrix_world).reshape(-1))
        if obj.type == 'ARMATURE':
            matrices.extend(np.array(b.matrix).reshape(-1) for b in obj.pose.bones)
    return np.concatenate(matrices)


def main():
    parser = argparse.ArgumentParser()
    for key in ('source', 'clip', 'output', 'report'):
        parser.add_argument('--' + key, required=True)
    parser.add_argument('--fps', type=int, default=30)
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
    source, output, report = ROOT / args.source, ROOT / args.output, ROOT / args.report
    assert output.resolve().is_relative_to((ROOT / 'logs').resolve()), 'Staging only'
    assert not output.exists(), 'Never overwrite another bake or manual edits'
    before_info = glb_info(source)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = args.fps
    bpy.ops.import_scene.gltf(filepath=str(source))
    objects, starts, ends = [], [], []
    for obj in scene.objects:
        if not obj.animation_data:
            continue
        strips = [s for t in obj.animation_data.nla_tracks if t.name == args.clip for s in t.strips]
        if not strips:
            continue
        assert len(strips) == 1, 'Multiple strips need explicit authoring'
        strip = strips[0]
        action = strip.action.copy()
        obj.animation_data.action = action
        obj.animation_data.action_slot = action.slots[0]
        obj.animation_data.use_nla = False
        objects.append(obj)
        starts.append(strip.frame_start)
        ends.append(strip.frame_end)
    assert objects and any(o.type == 'ARMATURE' for o in objects), 'Native animated rig required'
    start, end = math.floor(min(starts)), math.ceil(max(ends))
    frames = [start, (start + end) // 2, end]
    original = [sample(objects, f) for f in frames]
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.nla.bake(frame_start=start, frame_end=end, step=1, only_selected=False,
                    visual_keying=True, clear_constraints=False, clear_parents=False,
                    use_current_action=True, bake_types={'POSE', 'OBJECT'})
    error = max(float(np.max(np.abs(sample(objects, f) - old))) for f, old in zip(frames, original))
    assert error < 1e-4, 'Resampling changed native pose'
    for obj in objects:
        for track in list(obj.animation_data.nla_tracks):
            obj.animation_data.nla_tracks.remove(track)
    scene.frame_start, scene.frame_end = start, end
    output.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(output), export_format='GLB', export_animations=True,
                              export_animation_mode='ACTIVE_ACTIONS')
    after_info = glb_info(output)
    assert len(after_info['clips']) == 1, 'Single-clip contract failed'
    assert glb_info(source)['sha256'] == before_info['sha256']
    result = {'source': args.source, 'input_hash': before_info['sha256'], 'clip': args.clip,
              'fps': args.fps, 'frame_range': [start, end], 'sampled_pose_max_error': error,
              'output': args.output, 'output_hash': after_info['sha256'], 'clips': after_info['clips'],
              'status': 'NATIVE_CLIP_RESAMPLE_PASS; semantics/visual not approved',
              'scope': 'Existing native motion only, not missing-action generation'}
    report.write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('P02_SINGLE_ACTION_BAKE_OK')


if __name__ == '__main__':
    main()
