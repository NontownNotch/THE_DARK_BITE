"""Create unit-root, map-fit derived GLBs without touching source rig/materials.
Reruns reuse exact matching outputs; edited or mismatched outputs are refused.
"""
import argparse
import hashlib
import json
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pipeline import ROOT, evaluated_bounds, glb_info
from scan_cleanup import remove_scan_board

B = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], dtype=float)


def points_world():
    parts = []
    graph = bpy.context.evaluated_depsgraph_get()
    for obj in bpy.context.scene.objects:
        if obj.type != 'MESH' or not obj.visible_get():
            continue
        evaluated = obj.evaluated_get(graph)
        mesh = evaluated.to_mesh()
        co = np.empty(len(mesh.vertices) * 3)
        mesh.vertices.foreach_get('co', co)
        matrix = np.array(evaluated.matrix_world)
        parts.append((co.reshape((-1, 3)) @ matrix[:3, :3].T + matrix[:3, 3]) @ B.T)
        evaluated.to_mesh_clear()
    return np.concatenate(parts)


def prepare(item):
    source = ROOT / item['source']
    source_hash = hashlib.sha256(source.read_bytes()).hexdigest()
    destination = ROOT / item['output']
    sidecar = destination.with_suffix('.provenance.json')
    tools_hash = hashlib.sha256(b''.join((Path(__file__).parent / f).read_bytes()
        for f in ('prepare_assets.py', 'scan_cleanup.py', 'pipeline.py'))).hexdigest()
    fingerprint = hashlib.sha256((json.dumps(item, sort_keys=True) + tools_hash).encode()).hexdigest()
    if destination.exists():
        assert sidecar.exists(), 'Existing output has no provenance'
        old = json.loads(sidecar.read_text(encoding='utf-8'))
        assert old['input_hash'] == source_hash and old['config_hash'] == fingerprint, 'Source/config changed; use a new derived filename'
        assert old['output_hash'] == hashlib.sha256(destination.read_bytes()).hexdigest(), 'Output was edited; never overwrite'
        return old
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))
    cleanup = remove_scan_board(item['cleanup']) if item.get('cleanup') else None
    points = points_world()
    up = np.array(item['source_up'], dtype=float)
    up /= np.linalg.norm(up)
    projected = points - np.outer(points @ up, up)
    sample = projected[::max(1, len(projected) // 100000)]
    eigenvalues, eigenvectors = np.linalg.eigh(np.cov(sample.T))
    forward = eigenvectors[:, np.argmax(eigenvalues)]
    if forward @ np.array(item['head_direction_hint']) < 0:
        forward = -forward
    right = np.cross(forward, up)
    right /= np.linalg.norm(right)
    forward = np.cross(up, right)
    rotation = np.stack((right, up, -forward))
    aligned = points @ rotation.T
    lo, hi = aligned.min(axis=0), aligned.max(axis=0)
    scale = float(np.min(np.array(item['fit_box_m']) / (hi - lo)))
    offset = -np.array([(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]) * scale
    godot = np.eye(4)
    godot[:3, :3] = rotation * scale
    godot[:3, 3] = offset
    convert = np.eye(4)
    convert[:3, :3] = B
    blender = np.linalg.inv(convert) @ godot @ convert
    roots = [o for o in bpy.context.scene.objects if o.parent is None]
    unit_root = bpy.data.objects.new('AssetRoot', None)
    bpy.context.scene.collection.objects.link(unit_root)
    adapter = bpy.data.objects.new('SourceCalibration', None)
    bpy.context.scene.collection.objects.link(adapter)
    adapter.parent = unit_root
    adapter.matrix_basis = Matrix(blender.tolist())
    for obj in roots:
        obj.parent = adapter
        obj.matrix_parent_inverse = Matrix.Identity(4)
    bpy.context.view_layer.update()
    bounds, _ = evaluated_bounds()
    destination.parent.mkdir(parents=True, exist_ok=True)
    native = bool(glb_info(source)['skins'])
    if native:
        # Preserve exact original skin/rest/animation bytes. Some native rigs do
        # not survive a Blender rest-pose roundtrip; normalize in a unit-root scene.
        assert destination.suffix == '.tscn'
        values = [godot[r, c] for c in range(3) for r in range(3)] + godot[:3, 3].tolist()
        transform = ', '.join(format(v, '.12g') for v in values)
        text = '[gd_scene load_steps=2 format=3]\n\n'
        text += '[ext_resource type="PackedScene" path="res://' + item['source'] + '" id="1"]\n\n'
        text += '[node name="AssetVisual" type="Node3D"]\n\n'
        text += '[node name="NativeSource" parent="." instance=ExtResource("1")]\n'
        text += 'transform = Transform3D(' + transform + ')\n'
        destination.write_text(text, encoding='utf-8')
        info = glb_info(source)
    else:
        bpy.ops.export_scene.gltf(filepath=str(destination), export_format='GLB', export_animations=False)
        info = glb_info(destination)
    result = {'asset_id': item['asset_id'], 'source': item['source'], 'output': item['output'],
              'input_hash': source_hash, 'config_hash': fingerprint,
              'output_hash': hashlib.sha256(destination.read_bytes()).hexdigest(),
              'tool': bpy.app.version_string, 'tools_hash': tools_hash, 'scale': scale, 'godot_transform': godot.tolist(),
              'source_forward': forward.tolist(), 'bounds_m': bounds, 'cleanup': cleanup,
              'fit_box_m': item['fit_box_m'], 'design_status': 'PROPOSED_MAP_FIT_NOT_COLLISION_CONFIG',
              'clips': info['clips'], 'joint_counts': [len(s['joints']) for s in info['skins']],
              'triangles': info['triangles'], 'images': info['images'], 'materials': info['materials'],
              'landmark_status': 'PCA plus visually chosen up/head hint; not anatomical joint/shoulder landmarks',
              'native_rig_preserved': native, 'render_source': item['source'] if native else item['output'],
              'render_godot_transform': godot.tolist() if native else None,
              'visual_status': 'WAITING_USER_VISUAL'}
    sidecar.write_text(json.dumps(result, indent=2), encoding='utf-8')
    assert hashlib.sha256(source.read_bytes()).hexdigest() == source_hash
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--config', default='tools/animal_assets/calibration.json')
    parser.add_argument('--report', required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
    config = json.loads((ROOT / args.config).read_text(encoding='utf-8-sig'))
    result = {'assets': [prepare(item) for item in config['assets']]}
    (ROOT / args.report).write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('P02_PREPARED_ASSETS_OK')


if __name__ == '__main__':
    main()
