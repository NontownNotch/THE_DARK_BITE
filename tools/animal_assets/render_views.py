"""Blender CPU three-view QA; reads pipeline config, never saves source assets."""
import argparse
import json
import math
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector, Matrix
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pipeline import evaluated_bounds, ROOT


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--config', required=True)
    parser.add_argument('--output', required=True)
    args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
    config = json.loads((ROOT / args.config).read_text(encoding='utf-8-sig'))
    output = ROOT / args.output
    output.mkdir(parents=True, exist_ok=True)
    for item in config['assets']:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        for member in item.get('members', [item]):
            previous = set(bpy.context.scene.objects)
            bpy.ops.import_scene.gltf(filepath=str(ROOT / member['source']))
            for obj in set(bpy.context.scene.objects) - previous:
                if obj.parent is None:
                    obj.location.x += float(member.get('offset_x_m', 0))
                    obj.location.y -= float(member.get('offset_z_m', 0))
        if item.get('godot_transform'):
            convert = np.eye(4)
            convert[:3, :3] = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
            transform = np.linalg.inv(convert) @ np.array(item['godot_transform']) @ convert
            roots = [o for o in bpy.context.scene.objects if o.parent is None]
            adapter = bpy.data.objects.new('QA_SourceCalibration', None)
            bpy.context.scene.collection.objects.link(adapter)
            adapter.matrix_basis = Matrix(transform.tolist())
            for obj in roots:
                obj.parent = adapter
                obj.matrix_parent_inverse = Matrix.Identity(4)
        scene = bpy.context.scene
        scene.render.engine = 'CYCLES'
        scene.cycles.device = 'CPU'
        scene.cycles.samples = 4
        scene.cycles.use_denoising = False
        scene.render.resolution_x = 640
        scene.render.resolution_y = 480
        scene.render.resolution_percentage = 100
        scene.render.image_settings.file_format = 'PNG'
        scene.world = bpy.data.worlds.new('QAWorld')
        scene.world.use_nodes = True
        scene.world.node_tree.nodes['Background'].inputs[0].default_value = (0.35, 0.35, 0.35, 1)
        scene.world.node_tree.nodes['Background'].inputs[1].default_value = 0.8
        light = bpy.data.objects.new('QASun', bpy.data.lights.new('QASun', 'SUN'))
        scene.collection.objects.link(light)
        light.rotation_euler = (math.radians(30), math.radians(-25), math.radians(-25))
        light.data.energy = 2
        bounds, _ = evaluated_bounds()
        label = None
        if item.get('rulers'):
            for location, dimensions in [((-1.0, -1.7, 0.01), (1.0, 0.02, 0.02)),
                                         ((-1.0, 0, 0.01), (0.02, 1.0, 0.02))]:
                bpy.ops.mesh.primitive_cube_add(size=1, location=location)
                bpy.context.object.dimensions = dimensions
                material = bpy.data.materials.new('OneMetreRuler')
                material.diffuse_color = (1, 1, 1, 1)
                bpy.context.object.data.materials.append(material)
            font = bpy.data.curves.new('RulerCaption', 'FONT')
            font.body = 'White rods = 1 m | MAP FIT PROPOSAL'
            font.size = 0.1
            label = bpy.data.objects.new('RulerCaption', font)
            scene.collection.objects.link(label)
        center = [(bounds['min'][i] + bounds['max'][i]) / 2 for i in range(3)]
        target = Vector((center[0], -center[2], center[1]))
        span = max(bounds['size']) * 1.4
        camera = bpy.data.objects.new('QACamera', bpy.data.cameras.new('QACamera'))
        scene.collection.objects.link(camera)
        scene.camera = camera
        camera.data.type = 'ORTHO'
        camera.data.ortho_scale = span
        camera.data.clip_end = max(10000, span * 4)
        for view, direction in [('front', (0, 1, 0)), ('side', (1, 0, 0)), ('top', (0, 0, 1))]:
            camera.location = target + Vector(direction) * span * 2
            camera.rotation_euler = (target - camera.location).to_track_quat('-Z', 'Y').to_euler()
            if label:
                label.rotation_euler = camera.rotation_euler
                matrix = camera.rotation_euler.to_matrix()
                label.location = target - matrix.col[0] * span * 0.45 - matrix.col[1] * span * 0.35
            scene.render.filepath = str(output / (item['asset_id'] + '_' + view + '.png'))
            bpy.ops.render.render(write_still=True)
    print('P02_THREE_VIEWS_OK')


if __name__ == '__main__':
    main()
