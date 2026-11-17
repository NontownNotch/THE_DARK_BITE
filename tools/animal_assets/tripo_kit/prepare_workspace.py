"""Make a separate 45-degree fitting workspace, never edit protected v4 sources."""
import argparse
import hashlib
import json
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Quaternion, Vector

ROOT = Path(__file__).resolve().parents[3]
KIT = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inside(path):
    result = path.resolve()
    assert result.is_relative_to(ROOT), 'Output/input must be inside this project'
    return result


def prepare(asset, candidate, output):
    metadata = json.loads((KIT/'kit_manifest.json').read_text(encoding='utf-8'))
    entry = metadata['baselines'][asset]
    source = ROOT/entry['blend']
    assert sha(source) == entry['blend_sha256'], 'Baseline was edited; review before staging'
    output = inside(ROOT/output)
    assert output.suffix == '.blend' and not output.exists(), 'Use a new .blend filename'
    assert output != source, 'Never overwrite baseline'
    bpy.ops.wm.open_mainfile(filepath=str(source))
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
    rig['tdb_asset'] = asset
    rig['tdb_baseline_sha256'] = entry['blend_sha256']
    for o in bpy.context.scene.objects:
        if o.type == 'MESH':
            if o.get('rigid_bone'):
                o['tdb_baseline_oral'] = True
                o.hide_set(True)
                o.hide_render = True
            else:
                o['tdb_baseline_skin'] = True
    control = rig.pose.bones['CTRL_jaw']
    control.rotation_mode = 'QUATERNION'
    axis = rig.data.bones[control.name].matrix_local.to_3x3().inverted() @ Vector((1, 0, 0))
    control.rotation_quaternion = Quaternion(axis.normalized(), -0.7853981633974483)
    bpy.context.view_layer.update()
    candidate_info = None
    if candidate:
        candidate = inside(ROOT/candidate)
        assert candidate.is_file() and candidate.suffix.lower() == '.glb', 'Use genuine downloaded GLB'
        candidate_hash = sha(candidate)
        previous = set(bpy.context.scene.objects)
        bpy.ops.import_scene.gltf(filepath=str(candidate))
        imported = list(set(bpy.context.scene.objects)-previous)
        collection = bpy.data.collections.new('TRIPO_CANDIDATE_UNFITTED')
        bpy.context.scene.collection.children.link(collection)
        align = bpy.data.objects.new('TRIPO_ALIGN', None)
        collection.objects.link(align)
        align.empty_display_type = 'PLAIN_AXES'
        for obj in imported:
            world = obj.matrix_world.copy()
            if obj.parent not in imported:
                obj.parent = align
                obj.matrix_world = world
            for owner in list(obj.users_collection):
                owner.objects.unlink(obj)
            collection.objects.link(obj)
            obj['tdb_candidate_source_sha256'] = candidate_hash
        candidate_info = {'path': str(candidate.relative_to(ROOT)), 'sha256': candidate_hash}
    # Mark existing anatomical anchors; these do not auto-align unknown AI meshes.
    config = json.loads((ROOT/'tools/animal_assets/landmarks.json').read_text())
    item = next(a for a in config['assets'] if a['asset_id'] == entry['asset_id'])
    for name, key in [('Target_JawHinge', 'jaw'), ('Target_HeadTop', 'head')]:
        p = item['points'][key]
        marker = bpy.data.objects.new(name, None)
        bpy.context.scene.collection.objects.link(marker)
        marker.location = (p[0], -p[2], p[1])
        marker.empty_display_type = 'SPHERE'
        marker.empty_display_size = abs(item['jaw_plane']['tip_z_m']-item['jaw_plane']['hinge_z_m'])*0.04
    rig['tdb_candidate_receipt'] = json.dumps(candidate_info)
    rig['tdb_staging_pose'] = '45deg open; manually fit candidate oral parts to this pose'
    output.parent.mkdir(parents=True, exist_ok=True)
    (output.parent/'.gdignore').touch()
    bpy.ops.wm.save_as_mainfile(filepath=str(output))
    assert sha(source) == entry['blend_sha256'], 'Baseline source changed'
    print('TRIPO_STAGING_ONLY_NOT_FITTED', output)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--asset', choices=['mother', 'juvenile'], required=True)
    parser.add_argument('--candidate')
    parser.add_argument('--output', required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    prepare(args.asset, args.candidate, args.output)
