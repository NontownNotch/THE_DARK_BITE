"""P06 in-place charged poses. Root travel is exclusively the Godot Motor."""
import math
import bpy
from mathutils import Vector


def ease(value):
    value = min(max(value, 0.0), 1.0)
    return value * value * (3 - 2 * value)


def apply(rig, time_s, settings, rests, rotate, limb):
    charge = ease(time_s / settings['charge_s'])
    close = ease((time_s - settings['charge_s']) / (settings['close_s'] - settings['charge_s']))
    recovery = ease((time_s - settings['close_s']) / (settings['duration_s'] - settings['close_s']))
    coil = charge * (1 - close)
    strike = close * (1 - recovery)
    pelvis = rig.pose.bones['pelvis']
    matrix = pelvis.matrix.copy()
    matrix.translation.y -= settings['charge_retract_m'] * coil
    matrix.translation.z -= settings['charge_crouch_m'] * coil
    pelvis.matrix = matrix
    bpy.context.view_layer.update()
    rotate(rig, 'chest', 'X', settings['strike_chest_pitch_rad'] * strike)
    bpy.context.view_layer.update()
    rotate(rig, 'neck_01', 'X', settings['ready_neck_pitch_rad'] + settings['charge_neck_pitch_rad'] * coil + settings['strike_neck_pitch_rad'] * strike)
    bpy.context.view_layer.update()
    rotate(rig, 'jaw', 'X', -settings['jaw_open_rad'] * charge * (1 - close))
    bpy.context.view_layer.update()
    for index in range(1, 13):
        rotate(rig, f'tail_{index:02}', 'Z', settings['tail_rad'] * math.sin(math.pi * time_s / settings['duration_s']))
    bpy.context.view_layer.update()
    if settings['surface_attack']:
        for side in ('L', 'R'):
            sign = 1 if side == 'L' else -1
            rotate(rig, 'upperarm.' + side, 'Z', settings['tuck_rad'] * sign)
            rotate(rig, 'thigh.' + side, 'Z', settings['tuck_rad'] * sign)
        bpy.context.view_layer.update()
        return 0.0
    # Support plane parallel to the current P06 attachment-level body alignment.
    fore = (rests['upperarm.L'].translation + rests['upperarm.R'].translation) / 2
    rear = (rests['thigh.L'].translation + rests['thigh.R'].translation) / 2
    across = (rests['upperarm.R'].translation + rests['thigh.R'].translation - rests['upperarm.L'].translation - rests['thigh.L'].translation) / 2
    normal = across.cross(fore - rear).normalized()
    paw_names = ['hand.L', 'hand.R', 'foot.L', 'foot.R']
    centre = sum((rests[name].translation for name in paw_names), Vector()) / len(paw_names)
    distance = normal.dot(centre)
    errors = []
    for name in paw_names:
        target = rests[name].translation.copy()
        target.z = (distance - normal.x * target.x - normal.y * target.y) / normal.z
        side = name[-1]
        names = ['upperarm.' + side, 'forearm.' + side, name] if name.startswith('hand') else ['thigh.' + side, 'shin.' + side, name]
        errors.append(limb(rig, names, target, rests))
    return max(errors)
