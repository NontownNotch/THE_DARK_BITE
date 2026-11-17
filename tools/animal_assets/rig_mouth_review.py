"""CPU closeups of closed/25/45 degree mouths, no changes saved to authoring."""
import argparse
import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Quaternion, Vector

ROOT = Path(__file__).resolve().parents[2]


def render(item, output):
    stem = Path(item['output_stem']).name
    bpy.ops.wm.open_mainfile(filepath=str(ROOT / 'tools/animal_assets/rig_sources' / (stem+'.blend')))
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 4
    scene.cycles.use_denoising = False
    scene.render.use_persistent_data = True
    scene.render.resolution_x, scene.render.resolution_y = 900, 600
    scene.render.resolution_percentage = 100
    scene.world = bpy.data.worlds.new('MouthWorld')
    scene.world.use_nodes = True
    background = next(n for n in scene.world.node_tree.nodes if n.type == 'BACKGROUND')
    background.inputs[0].default_value = (0.3, 0.3, 0.3, 1)
    background.inputs[1].default_value = 1.3
    sun = bpy.data.objects.new('MouthSun', bpy.data.lights.new('MouthSun', 'SUN'))
    scene.collection.objects.link(sun)
    sun.rotation_euler = (0.6, -0.4, -0.4)
    sun.data.energy = 3
    camera = bpy.data.objects.new('DetailCamera', bpy.data.cameras.new('DetailCamera'))
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera.data.type = 'ORTHO'
    jaw = item['jaw_plane']
    length = abs(jaw['tip_z_m']-jaw['hinge_z_m'])
    camera.data.ortho_scale = length*2.1
    target = Vector((item['mouth_geometry']['head_center_x_m'],
                     -(jaw['tip_z_m']+jaw['hinge_z_m'])/2,
                     (jaw['tip_y_m']+jaw['hinge_y_m'])/2-length*0.07))
    rig = next(o for o in scene.objects if o.type == 'ARMATURE')
    control = rig.pose.bones['CTRL_jaw']
    control.rotation_mode = 'QUATERNION'
    local = rig.data.bones[control.name].matrix_local.to_3x3().inverted() @ Vector((1, 0, 0))
    files = []
    for degrees in [0, 25, 45]:
        control.rotation_quaternion = Quaternion(local.normalized(), math.radians(-degrees))
        bpy.context.view_layer.update()
        for view, direction in [('front', (0, 1, 0)), ('side', (1, 0, 0)), ('oblique', (1, 1, 0.45))]:
            camera.location = target + Vector(direction).normalized()*3
            camera.rotation_euler = (target-camera.location).to_track_quat('-Z', 'Y').to_euler()
            path = output / f'{stem}_mouth{degrees}_{view}.png'
            scene.render.filepath = str(path)
            bpy.ops.render.render(write_still=True)
            files.append(str(path.relative_to(ROOT)))
    return files


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', required=True)
    parser.add_argument('--config', default='tools/animal_assets/landmarks.json')
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    output = ROOT / args.output
    output.mkdir(parents=True, exist_ok=True)
    config = json.loads((ROOT / args.config).read_text(encoding='utf-8-sig'))
    result = {a['asset_id']: render(a, output) for a in config['assets']}
    (output/'details.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('P03_MOUTH_CLOSEUPS_RENDERED_NOT_USER_APPROVAL')
