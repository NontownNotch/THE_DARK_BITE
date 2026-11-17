"""Export manually isolated/fitted oral parts. Never guesses a mouth partition.
Input parts are fitted against the staged 45deg-open baseline. Undo that pose
into bind space before assigning head/jaw weights, then restore closed rest.
"""
import argparse
import hashlib
import json
import shutil
import sys
from pathlib import Path

import bpy
from mathutils import Matrix

ROOT = Path(__file__).resolve().parents[3]
KIT = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def finalize(workspace, stem):
    workspace, stem = (ROOT/workspace).resolve(), (ROOT/stem).resolve()
    assert workspace.is_relative_to(ROOT) and workspace.suffix == '.blend'
    assert stem.is_relative_to(ROOT/'assets/models/animals/rigged'), 'Export only a new isolated rigged asset'
    assert stem.suffix == '', 'output-stem must have no extension'
    authoring = KIT/'workspaces'/(stem.name+'.blend')
    outputs = [stem.with_suffix(s) for s in ['.glb', '.rig.tres', '.report.json', '.glb.import']]+[authoring]
    assert all(not p.exists() for p in outputs), 'Existing deliverable; choose another output name'
    bpy.ops.wm.open_mainfile(filepath=str(workspace))
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE' and o.get('tdb_asset'))
    manifest = json.loads((KIT/'kit_manifest.json').read_text(encoding='utf-8'))
    asset = rig['tdb_asset']
    entry = manifest['baselines'][asset]
    assert sha(ROOT/entry['blend']) == entry['blend_sha256'] == rig['tdb_baseline_sha256']
    parts = [o for o in bpy.context.scene.objects if o.type == 'MESH' and o.name.startswith(('TRIPO_HEAD_', 'TRIPO_JAW_'))]
    assert any(o.name.startswith('TRIPO_HEAD_') for o in parts), 'Isolate and name upper oral meshes TRIPO_HEAD_*'
    assert any(o.name.startswith('TRIPO_JAW_') for o in parts), 'Isolate and name lower oral meshes TRIPO_JAW_*'
    assert len([b for b in rig.data.bones if b.use_deform]) == 39
    control = rig.pose.bones['CTRL_jaw']
    assert control.rotation_mode == 'QUATERNION' and abs(control.rotation_quaternion.angle-0.7853981633974483) < 0.0001, 'Keep baseline jaw at staged45deg until export'
    bpy.context.view_layer.update()
    converted = []
    for obj in parts:
        assert not obj.get('tdb_baseline_skin') and not obj.get('tdb_baseline_oral'), 'Never rename source body/oral meshes as Tripo parts'
        assert not obj.modifiers and not obj.data.shape_keys, 'Apply candidate-only modifiers/shape keys before export; do not pre-bind'
        bone_name = 'head' if obj.name.startswith('TRIPO_HEAD_') else 'jaw'
        rest = rig.data.bones[bone_name].matrix_local
        pose = rig.pose.bones[bone_name].matrix
        pose_to_rest = (pose @ rest.inverted()).inverted()
        transform = pose_to_rest @ rig.matrix_world.inverted() @ obj.matrix_world
        obj.data = obj.data.copy()
        obj.data.transform(transform)
        obj.parent = rig
        obj.matrix_parent_inverse = Matrix.Identity(4)
        obj.matrix_basis = Matrix.Identity(4)
        obj.vertex_groups.clear()
        group = obj.vertex_groups.new(name=bone_name)
        group.add(list(range(len(obj.data.vertices))), 1.0, 'REPLACE')
        modifier = obj.modifiers.new('Tripo_ExistingRig', 'ARMATURE')
        modifier.object = rig
        obj['rigid_bone'] = bone_name
        converted.append({'object': obj.name, 'bone': bone_name, 'vertices': len(obj.data.vertices)})
    for bone in rig.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    skin = [o for o in bpy.context.scene.objects if o.type == 'MESH' and o.get('tdb_baseline_skin')]
    assert skin, 'Baseline exterior missing'
    selected = skin+parts
    for obj in bpy.context.scene.objects:
        if obj.type == 'MESH' and obj not in selected:
            obj.hide_set(True)
            obj.hide_render = True
    for obj in selected:
        obj.hide_set(False)
        obj.hide_render = False
    authoring.parent.mkdir(parents=True, exist_ok=True)
    (authoring.parent/'.gdignore').touch()
    bpy.ops.wm.save_as_mainfile(filepath=str(authoring))
    # The saved .blend retains separate authoring controls; export evaluated rest.
    for bone in rig.pose.bones:
        matrix = bone.matrix.copy()
        for constraint in list(bone.constraints):
            bone.constraints.remove(constraint)
        bone.matrix = matrix
    bpy.ops.object.select_all(action='DESELECT')
    for obj in selected+[rig]:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    stem.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(stem.with_suffix('.glb')), export_format='GLB',
                             use_selection=True, export_animations=False, export_def_bones=True)
    shutil.copyfile(ROOT/entry['rig_map'], stem.with_suffix('.rig.tres'))
    relative = stem.with_suffix('.glb').relative_to(ROOT).as_posix()
    preset = '[remap]\n\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n\n[deps]\nsource_file="res://'+relative+'"\n\n[params]\nmeshes/generate_lods=false\nmeshes/create_shadow_meshes=false\n'
    stem.with_suffix('.glb.import').write_text(preset, encoding='utf-8')
    config = json.loads((ROOT/'tools/animal_assets/landmarks.json').read_text())
    for item in config['assets']:
        if item['asset_id'] == entry['asset_id']:
            item['output_stem'] = stem.relative_to(ROOT).as_posix()
    preview_path = authoring.with_suffix('.preview.json')
    preview_path.write_text(json.dumps(config, indent=2), encoding='utf-8')
    report = {'asset': asset, 'status': 'EXPORTED_NOT_ACCEPTED', 'original_v4_sha256': entry['blend_sha256'],
              'workspace_sha256': sha(workspace), 'source_receipt': rig.get('tdb_candidate_receipt'),
              'parts': converted, 'conversion': '45deg posed oral parts -> bone bind space -> closed rest; existing39deform rig',
              'visual': 'UNVERIFIED actual Tripo fit/closed teeth/25-45 jaw/upper skin/paw regression',
              'preview_config': preview_path.relative_to(ROOT).as_posix(),
              'outputs': {p.relative_to(ROOT).as_posix(): sha(p) for p in outputs if p.exists()}}
    stem.with_suffix('.report.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    assert sha(ROOT/entry['blend']) == entry['blend_sha256']
    print('TRIPO_EXPORTED_PENDING_VISUAL', stem)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--workspace', required=True)
    parser.add_argument('--output-stem', required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    finalize(args.workspace, args.output_stem)
