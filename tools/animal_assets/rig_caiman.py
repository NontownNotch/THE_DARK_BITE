"""P03 provisional anatomical rigs. Never replaces inputs or edited deliverables.
Run with installed Blender; landmarks.json is the only offline geometry source.
Closed scan mouth segmentation still requires artist approval, not a bone-count pass.
"""
import argparse
import hashlib
import json
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rig_weights import bind
from mouth_geometry import prepare as prepare_mouth

ROOT = Path(__file__).resolve().parents[2]
B = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], dtype=float)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def definitions(p):
    result = [('root', None, p['root'], p['pelvis'])]
    chain = ['pelvis', 'spine_01', 'spine_02', 'spine_03', 'spine_04',
             'chest', 'neck_01', 'neck_02', 'head']
    for i, name in enumerate(chain):
        result.append((name, chain[i-1] if i else 'root', p[name],
                       p[chain[i+1]] if i+1 < len(chain) else p['nose']))
    result.append(('jaw', 'head', p['jaw'], p['jaw_tip']))
    for i in range(12):
        result.append((f'tail_{i+1:02}', 'pelvis' if not i else f'tail_{i:02}',
                       p['tail'][i], p['tail'][i+1]))
    for side in ['L', 'R']:
        for key, names, parent in [('front', ['scapula', 'upperarm', 'forearm', 'hand'], 'chest'),
                                   ('back', ['thigh', 'shin', 'foot', 'toe_base'], 'pelvis')]:
            points = p[f'{key}.{side}']
            for i, name in enumerate(names):
                result.append((f'{name}.{side}', f'{names[i-1]}.{side}' if i else parent,
                               points[i], points[i+1]))
    assert len(result) == 39
    return result


def build(item, config_hash):
    source = ROOT / item['source']
    assert sha(source) == item['source_sha256'], 'Prepared source hash changed'
    provenance = json.loads((ROOT / item['provenance']).read_text(encoding='utf-8'))
    assert sha(ROOT / provenance['source']) == provenance['input_hash'], 'Original hash changed'
    stem = ROOT / item['output_stem']
    authoring = ROOT / 'tools/animal_assets/rig_sources' / (stem.name + '.blend')
    stamp = stem.with_suffix('.report.json')
    fingerprint = ''.join(sha(Path(__file__).parent / f) for f in ('rig_caiman.py', 'rig_weights.py', 'mouth_geometry.py')) + config_hash
    if stamp.exists():
        old = json.loads(stamp.read_text(encoding='utf-8'))
        assert old['fingerprint'] == fingerprint, 'Use a new output version for changed tool/config'
        assert all(sha(ROOT / p) == h for p, h in old['outputs'].items()), 'Edited output; refusing overwrite'
        return old
    assert not authoring.exists(), 'Existing authoring file; refusing overwrite'
    for suffix in ['.glb', '.rig.tres']:
        assert not stem.with_suffix(suffix).exists(), 'Existing output; refusing overwrite'
    stem.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))
    bpy.context.view_layer.update()
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    for obj in meshes:
        world = obj.matrix_world.copy()
        obj.parent = None
        obj.data.transform(world)
        obj.matrix_world = Matrix.Identity(4)
    oral_meshes, mouth_report = prepare_mouth(meshes, item)
    meshes += oral_meshes
    data = bpy.data.armatures.new('CaimanDeform')
    rig = bpy.data.objects.new('CaimanRig', data)
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    defs = definitions(item['points'])
    for name, parent, head, tail in defs:
        bone = data.edit_bones.new(name)
        bone.head, bone.tail = Vector(B.T @ head), Vector(B.T @ tail)
        if parent:
            bone.parent = data.edit_bones[parent]
    # Independent nondeforming authoring controls; no production IK added.
    for name in ['jaw', 'neck_01', 'upperarm.L', 'upperarm.R', 'tail_01']:
        bone = data.edit_bones.new('CTRL_' + name)
        bone.head, bone.tail = data.edit_bones[name].head, data.edit_bones[name].tail
        bone.use_deform = False
    bpy.ops.object.mode_set(mode='OBJECT')
    reports = [bind(mesh, rig, defs, item) for mesh in meshes]
    assert sum(r['group_vertex_counts']['tail_06'] for r in reports) > 0
    assert sum(r['group_vertex_counts']['chest'] for r in reports) > 0
    for mesh in meshes:
        mesh.parent = rig
    for name in ['jaw', 'neck_01', 'upperarm.L', 'upperarm.R', 'tail_01']:
        constraint = rig.pose.bones[name].constraints.new('COPY_ROTATION')
        constraint.target, constraint.subtarget = rig, 'CTRL_' + name
        constraint.target_space = constraint.owner_space = 'LOCAL'
    authoring.parent.mkdir(parents=True, exist_ok=True)
    (authoring.parent / '.gdignore').touch()
    bpy.ops.wm.save_as_mainfile(filepath=str(authoring))
    # Bake evaluated rest constraints into export copy; .blend retains controls.
    bpy.context.view_layer.update()
    for bone in rig.pose.bones:
        evaluated = bone.matrix.copy()
        for constraint in list(bone.constraints):
            bone.constraints.remove(constraint)
        bone.matrix = evaluated
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [rig] + meshes:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=str(stem.with_suffix('.glb')), export_format='GLB',
                             use_selection=True, export_animations=False, export_def_bones=True)
    result = {'asset_id': item['asset_id'], 'fingerprint': fingerprint,
              'source_sha256': sha(source), 'original_sha256': provenance['input_hash'],
              'deform_bones': 39, 'authoring_controls': 5, 'meshes': reports, 'mouth': mouth_report,
              'status': 'WAITING_VISUAL_ORAL_GEOMETRY_AND_REGION_WEIGHTS',
              'outputs': {str(p.relative_to(ROOT)).replace('\\', '/'): sha(p)
                          for p in [authoring, stem.with_suffix('.glb')]}}
    stamp.write_text(json.dumps(result, indent=2), encoding='utf-8')
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--config', default='tools/animal_assets/landmarks.json')
    parser.add_argument('--asset')
    parser.add_argument('--report', required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    path = ROOT / args.config
    config = json.loads(path.read_text(encoding='utf-8'))
    assets = [a for a in config['assets'] if not args.asset or a['asset_id'] == args.asset]
    assert assets, 'Unknown asset'
    result = [build(item, sha(path)) for item in assets]
    (ROOT / args.report).write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('P03_PROVISIONAL_RIGS_BUILT')
