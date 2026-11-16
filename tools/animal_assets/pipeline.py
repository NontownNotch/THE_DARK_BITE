"""Blender background asset audit and non-destructive native-rig staging export.

blender --background --factory-startup --python tools/animal_assets/pipeline.py --
  --report logs/agent_workflow/p02/audit.json [--export-dir logs/.../staging]
No .blend or original asset is saved. Export refuses any existing destination.
Calibration is deliberately not applied until landmarks/visual approval exist.
"""
import argparse
import hashlib
import json
import random
import struct
import sys
from pathlib import Path

import bpy
import numpy as np

ROOT = Path(__file__).resolve().parents[2]


def glb_info(path):
    data = path.read_bytes()
    magic, version, length = struct.unpack_from('<4sII', data)
    assert magic == b'glTF' and version == 2 and length == len(data)
    count, kind = struct.unpack_from('<II', data, 12)
    assert kind == 0x4E4F534A
    doc = json.loads(data[20:20 + count])
    accessors = doc.get('accessors', [])
    clips = []
    for anim in doc.get('animations', []):
        times = [accessors[s['input']] for s in anim['samplers']]
        clips.append({'name': anim.get('name'),
                      'duration_seconds': max(a['max'][0] for a in times)
                      - min(a['min'][0] for a in times),
                      'channels': anim['channels'], 'loop': 'UNKNOWN',
                      'root_motion': 'UNVERIFIED', 'reference_speed_m_s': None,
                      'stride_distance_m': None, 'foot_contacts': None,
                      'events': None, 'allowed_states': None,
                      'cancel_intervals': None, 'bone_mask': None,
                      'visual_status': 'UNVERIFIED'})
    primitives = [p for m in doc.get('meshes', []) for p in m['primitives']]
    return {'sha256': hashlib.sha256(data).hexdigest(), 'bytes': len(data),
            'metadata': doc['asset'], 'nodes': len(doc.get('nodes', [])),
            'skins': doc.get('skins', []),
            'joint_names': [[doc['nodes'][i].get('name') for i in s['joints']]
                            for s in doc.get('skins', [])],
            'triangles': sum((accessors[p['indices']]['count'] if 'indices' in p
                              else accessors[p['attributes']['POSITION']]['count']) // 3
                             for p in primitives if p.get('mode', 4) == 4),
            'materials': doc.get('materials', []), 'textures': doc.get('textures', []),
            'images': doc.get('images', []), 'clips': clips}


def evaluated_bounds():
    graph = bpy.context.evaluated_depsgraph_get()
    bounds = []
    weights = {'unweighted_vertices': 0, 'over_four_influences': 0,
               'max_normalization_error': 0.0}
    for obj in bpy.context.scene.objects:
        if obj.type != 'MESH' or not obj.visible_get():
            continue
        evaluated = obj.evaluated_get(graph)
        mesh = evaluated.to_mesh()
        # Blender Z-up -> Godot Y-up, no production transforms applied.
        coords = np.empty(len(mesh.vertices) * 3, dtype=np.float64)
        mesh.vertices.foreach_get('co', coords)
        matrix = np.array(evaluated.matrix_world)
        coords = coords.reshape((-1, 3)) @ matrix[:3, :3].T + matrix[:3, 3]
        coords = coords[:, [0, 2, 1]] * np.array([1, 1, -1])
        bounds.append((coords.min(axis=0), coords.max(axis=0)))
        evaluated.to_mesh_clear()
        if any(m.type == 'ARMATURE' for m in obj.modifiers):
            for vertex in obj.data.vertices:
                values = [g.weight for g in vertex.groups if g.weight > 0]
                weights['unweighted_vertices'] += not values
                weights['over_four_influences'] += len(values) > 4
                weights['max_normalization_error'] = max(
                    weights['max_normalization_error'], abs(sum(values) - 1))
    lo = np.min([b[0] for b in bounds], axis=0).tolist()
    hi = np.max([b[1] for b in bounds], axis=0).tolist()
    return {'min': lo, 'max': hi, 'size': [hi[i] - lo[i] for i in range(3)],
            'scope': 'CPU evaluated imported default pose, unscaled Godot XYZ'}, weights


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--report', required=True)
    parser.add_argument('--config', default='tools/animal_assets/pipeline.json')
    parser.add_argument('--export-dir')
    parser.add_argument('--asset', help='Process only this asset_id')
    parser.add_argument('--clip', help='Staging export only this native NLA track')
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
    config = json.loads((ROOT / args.config).read_text(encoding='utf-8-sig'))
    if args.asset:
        config['assets'] = [i for i in config['assets'] if i['asset_id'] == args.asset]
        assert config['assets'], 'Asset absent'
    assert not args.clip or args.asset, '--clip requires --asset'
    random.seed(config['seed'])
    # Preflight all writes before touching Blender data; never overwrite hand edits.
    export_dir = (ROOT / args.export_dir).resolve() if args.export_dir else None
    if export_dir:
        assert export_dir.is_relative_to((ROOT / 'logs').resolve()), 'Staging only'
        for item in config['assets']:
            assert not (export_dir / (item['asset_id'] + '.glb')).exists()
        export_dir.mkdir(parents=True, exist_ok=True)
    report = {'blender': bpy.app.version_string, 'seed': config['seed'], 'assets': {}}
    for item in config['assets']:
        source = ROOT / item['source']
        info = glb_info(source)
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(source))
        info['evaluated_aabb'], info['weights'] = evaluated_bounds()
        info['source'] = item['source']
        info['calibration_status'] = item['calibration_status']
        info['forward'] = 'UNVERIFIED; preview yaw inherited from production'
        if export_dir:
            if args.clip:
                tracks = [t for o in bpy.context.scene.objects if o.animation_data
                          for t in o.animation_data.nla_tracks]
                assert any(t.name == args.clip for t in tracks), 'Clip absent'
                # glTF NLA_TRACKS exports muted tracks too. Remove only from this
                # disposable imported scene; source GLB and actions stay untouched.
                for obj in bpy.context.scene.objects:
                    if obj.animation_data:
                        for track in list(obj.animation_data.nla_tracks):
                            if track.name != args.clip:
                                obj.animation_data.nla_tracks.remove(track)
            destination = export_dir / (item['asset_id'] + '.glb')
            bpy.ops.export_scene.gltf(filepath=str(destination), export_format='GLB',
                                      export_animations=True,
                                      export_animation_mode='NLA_TRACKS')
            if args.clip:
                # Blender may still export orphan Actions. Filter the staging JSON
                # directory, retaining binary buffers and all non-animation data.
                data = destination.read_bytes()
                size = struct.unpack_from('<I', data, 12)[0]
                doc = json.loads(data[20:20 + size])
                doc['animations'] = [a for a in doc.get('animations', [])
                                     if a.get('name') == args.clip]
                assert len(doc['animations']) == 1
                chunk = json.dumps(doc, separators=(',', ':')).encode('utf-8')
                chunk += b' ' * (-len(chunk) % 4)
                tail = data[20 + size:]
                destination.write_bytes(struct.pack('<4sII', b'glTF', 2,
                    20 + len(chunk) + len(tail)) + struct.pack('<II', len(chunk),
                    0x4E4F534A) + chunk + tail)
            info['staging_export'] = glb_info(destination)
        assert hashlib.sha256(source.read_bytes()).hexdigest() == info['sha256']
        report['assets'][item['asset_id']] = info
    output = ROOT / args.report
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
    print('P02_ASSET_AUDIT_OK')


if __name__ == '__main__':
    main()
