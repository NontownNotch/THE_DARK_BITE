"""Blender-only ZIP/OBJ intake. Preserve source archives; refuse output overwrite.

blender --background --factory-startup --python tools/animal_assets/import_obj_archive.py
  -- --archive assets/.../download.zip --work logs/.../unpacked
     --output assets/.../derived/model.glb --report logs/.../conversion.json
This imports mesh/materials only, without scale calibration, rigging or animation.
"""
import argparse
import hashlib
import io
import json
import sys
import zipfile
from pathlib import Path

import bpy

ROOT = Path(__file__).resolve().parents[2]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def unpack(archive, target):
    target = target.resolve()
    target.mkdir(parents=True, exist_ok=True)
    entries = []
    assert sum(e.file_size for e in archive.infolist()) < 1024 ** 3
    for entry in archive.infolist():
        destination = (target / entry.filename).resolve()
        assert destination.is_relative_to(target), 'Unsafe ZIP path'
        if entry.is_dir():
            destination.mkdir(parents=True, exist_ok=True)
            continue
        destination.parent.mkdir(parents=True, exist_ok=True)
        data = archive.read(entry)
        if destination.exists():
            assert destination.read_bytes() == data, 'Unpacked file was edited'
        else:
            destination.write_bytes(data)
        entries.append({'path': str(destination.relative_to(ROOT)), 'sha256': sha(destination),
                        'bytes': len(data)})
    return entries


def main():
    parser = argparse.ArgumentParser()
    for name in ('archive', 'work', 'output', 'report'):
        parser.add_argument('--' + name, required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
    source = (ROOT / args.archive).resolve()
    work = (ROOT / args.work).resolve()
    output = (ROOT / args.output).resolve()
    report = (ROOT / args.report).resolve()
    assert work.is_relative_to(ROOT / 'logs'), 'Temporary extraction only under logs'
    assert output.is_relative_to(ROOT / 'assets'), 'Derived asset must stay under assets'
    assert report.is_relative_to(ROOT / 'logs')
    assert not output.exists(), 'Never overwrite a derived/manual file'
    initial_hash = sha(source)
    with zipfile.ZipFile(source) as outer:
        files = unpack(outer, work / 'outer')
        nested = [e for e in outer.infolist() if e.filename.lower().endswith('.zip')]
        assert len(nested) == 1, 'Expected one nested source ZIP'
        with zipfile.ZipFile(io.BytesIO(outer.read(nested[0]))) as inner:
            files += unpack(inner, work / 'source')
    models = list((work / 'source').glob('*.obj'))
    assert len(models) == 1, 'Expected one OBJ'
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.wm.obj_import(filepath=str(models[0]))
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    assert meshes and not any(o.type == 'ARMATURE' for o in bpy.context.scene.objects)
    images = [i for i in bpy.data.images if i.source == 'FILE']
    # Image buffers are lazy: has_data is false until a pixel is requested.
    for image in images:
        assert len(image.pixels) > 0
        _ = image.pixels[0]
    assert images and all(i.has_data for i in images), 'Texture missing on import'
    output.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(output), export_format='GLB', export_animations=False)
    assert sha(source) == initial_hash
    result = {'archive': args.archive, 'archive_sha256': initial_hash,
              'unpacked': files, 'obj': str(models[0].relative_to(ROOT)),
              'output': args.output, 'output_sha256': sha(output),
              'blender': bpy.app.version_string, 'armatures': 0, 'actions': len(bpy.data.actions),
              'mesh_objects': len(meshes), 'materials': [m.name for m in bpy.data.materials],
              'images': [{'name': i.name, 'size': list(i.size), 'loaded': i.has_data} for i in images],
              'calibration': 'UNVERIFIED; default OBJ import axes; no physical normalization',
              'scope': 'Static OBJ+MTL texture conversion; not rig/animation production'}
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('P02_OBJ_ARCHIVE_OK')


if __name__ == '__main__':
    main()

