"""Native jaguar poses; all tunable amplitudes/phases live in AnimationSet.

Axes: Blender world +Y forward, +Z up. Preserve original hock bend plane.
No actor root motion: attack translation remains a Motor responsibility.
"""
import math
from mathutils import Matrix, Vector
import bpy


def ease(x):
    return x * x * (3 - 2 * x)


def apply(arm, spec, phase, mapping, rests):
    for bone in arm.pose.bones:
        bone.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()
    wave = math.sin(math.tau * phase)
    pulse = math.sin(math.pi * phase) ** 2
    mode = spec['mode']
    charging_bite = mode in ['charge_bite', 'swim_bite']
    env = 1 if spec['loop'] else pulse
    if mode in ['start', 'stop']:
        env = ease(phase) if mode == 'start' else 1 - ease(phase)
    load = strike = 0.0
    if charging_bite:
        load_end, close = spec['load_phase'], spec['close_phase']
        if phase <= load_end:
            load = ease(phase / load_end)
        elif phase <= close:
            strike = ease((phase - load_end) / (close - load_end))
            load = 1 - strike
        else:
            strike = 1 - ease((phase - close) / (1 - close))
    inv = arm.matrix_world.inverted()
    def rotate(key, axis, angle):
        bone = arm.pose.bones[mapping[key]]
        old = bone.matrix.copy()
        local_axis = arm.matrix_world.to_3x3().inverted() @ Vector(axis)
        bone.matrix = Matrix.Translation(old.translation) @ Matrix.Rotation(angle, 4, local_axis.normalized()) @ old.to_3x3().to_4x4()
        bpy.context.view_layer.update()
    pelvis = arm.pose.bones[mapping['pelvis']]
    matrix = pelvis.matrix.copy()
    dz = spec['height_m'] * env + spec['bob_m'] * math.sin(math.tau * phase * 2)
    if mode == 'death':
        dz = spec['height_m'] * ease(phase)
    dy = 0.0
    if mode == 'charge_bite':
        dy = spec['strike_reach_m'] * strike - spec['charge_shift_m'] * load
        dz = spec['height_m'] * load
    elif mode == 'swim_bite':
        dz = 0.0
    matrix.translation += inv.to_3x3() @ Vector((0, dy, dz))
    pelvis.matrix = matrix
    bpy.context.view_layer.update()
    if mode == 'swim_bite':
        chest = arm.pose.bones[mapping['chest']]
        matrix = chest.matrix.copy()
        reach = spec['strike_reach_m'] * strike - spec['charge_shift_m'] * load
        height = spec['height_m'] * strike
        matrix.translation += inv.to_3x3() @ Vector((0, reach, height))
        chest.matrix = matrix
        bpy.context.view_layer.update()
    for i in range(1, 4):
        flex = load - strike if mode == 'charge_bite' else wave
        if mode in ['start', 'stop']:
            flex *= env
        rotate('spine_%02d' % i, (1, 0, 0), spec['spine_rad'] * flex / 3)
        if mode == 'turn':
            rotate('spine_%02d' % i, (0, 0, 1), spec['look_rad'] / 3)
    for i in range(1, 12):
        rotate('tail_%02d' % i, (0, 0, 1), spec['tail_rad'] * math.sin(math.tau * phase - i * .18) / 11)
    for i in range(1, 4):
        rotate('neck_%02d' % i, (0, 0, 1), spec['look_rad'] * env / 3)
    if mode in ['swim', 'swim_bite']:
        rotate('neck_01', (1, 0, 0), spec['head_pitch_rad'])
    if charging_bite:
        rotate('neck_02', (1, 0, 0), spec['attack_pitch_rad'] * (strike - load))
    jaw = spec['jaw_rad'] * (1 if spec['loop'] else pulse)
    if mode == 'bite':
        # Short open/close, with immediate motion and no hidden long charge.
        close = spec['close_phase']
        jaw = spec['jaw_rad'] * (1 - ease(min(phase / close, 1)))
    elif charging_bite:
        # Open late in the load, then close sharply as the body extends.
        jaw = spec['jaw_rad'] * load * load
    if mode == 'release':
        jaw = spec['jaw_rad'] * (1 - ease(phase))
    rotate('jaw', (1, 0, 0), -jaw)
    if mode == 'death':
        rotate('pelvis', (0, 1, 0), spec['roll_rad'] * ease(phase))
        for side in ['L', 'R']:
            rotate('upperarm.' + side, (1, 0, 0), spec['fold_rad'] * ease(phase))
            rotate('thigh.' + side, (1, 0, 0), -spec['fold_rad'] * ease(phase))
        return 0.0
    if mode in ['hurt', 'struggle']:
        rotate('chest', (0, 1, 0), spec['roll_rad'] * (wave if mode == 'struggle' else pulse))
    if mode.startswith('pounce'):
        p = phase
        if mode == 'pounce':
            t = phase * spec['duration_s']
            a, b = spec['takeoff_s'], spec['air_s']
            p = t / a if t <= a else (t - a) / b if t <= a + b else (t - a - b) / spec['land_s']
            mode = 'pounce_takeoff' if t <= a else 'pounce_air' if t <= a + b else 'pounce_land'
        tuck = ease(p) if mode == 'pounce_takeoff' else (1 if mode == 'pounce_air' else 1 - ease(p))
        for side in ['L', 'R']:
            rotate('upperarm.' + side, (1, 0, 0), spec['fold_rad'] * tuck)
            rotate('forearm.' + side, (1, 0, 0), -spec['fold_rad'] * tuck)
            rotate('thigh.' + side, (1, 0, 0), -spec['fold_rad'] * tuck)
        return 0.0
    error = 0.0
    for key, offset in spec['foot_phase'].items():
        side = key.rsplit('.', 1)[1]
        front = key.startswith('hand')
        chain = [('upperarm.' if front else 'thigh.') + side,
                 ('forearm.' if front else 'shin.') + side, key]
        upper, lower, paw = [arm.pose.bones[mapping[k]] for k in chain]
        original = [rests[mapping[k]].translation for k in chain]
        q = (phase + offset) % 1
        duty = spec['support_fraction']
        stance = q < duty
        travel = spec['stride_m'] * env
        y = travel * (.5 - q / duty) if stance else travel * (-.5 + ease((q - duty) / (1 - duty)))
        z = 0 if stance else spec['lift_m'] * math.sin(math.pi * (q - duty) / (1 - duty)) * env
        if mode == 'swim':
            stroke = math.tau * q
            inside = 1 if side == 'L' else -1
            reach = travel * (1 - inside * spec['look_rad']) * (1 if front else .65)
            y = reach * math.cos(stroke) / 2
            # Retract rearward below the recovery arc; a swimming paw has no stance.
            z = spec['tuck_m'] - spec['lift_m'] * math.sin(stroke)
        elif mode == 'bank':
            z += spec['tuck_m'] * env
        if front:
            scapula = arm.pose.bones[mapping['scapula.' + side]]
            m = scapula.matrix.copy()
            m.translation += inv.to_3x3() @ Vector((0, spec['scapula_slide_m'] * math.sin(math.tau * q), 0))
            scapula.matrix = m
            bpy.context.view_layer.update()
        target_delta = Vector((0, y, z))
        if mode == 'turn':
            swing = ease((q - duty) / (1 - duty)) if not stance else 1 - q / duty
            bearing = spec['turn_radians_per_cycle'] * (swing - .5)
            foot = arm.matrix_world @ original[2]
            foot.z = 0
            target_delta += Matrix.Rotation(bearing, 3, 'Z') @ foot - foot
        elif mode == 'charge_bite':
            target_delta.y = spec['forepaw_reach_m'] * strike if front else 0.0
            target_delta.z = spec['lift_m'] * 4 * strike * (1 - strike) if front and phase < close else 0.0
        elif mode == 'swim_bite':
            target_delta.z = spec['tuck_m']
            if front:
                target_delta.y = spec['forepaw_reach_m'] * strike - spec['charge_shift_m'] * load
                target_delta.z -= spec['lift_m'] * 4 * strike * (1 - strike)
        target = original[2] + inv.to_3x3() @ target_delta
        a = upper.head.copy()
        l1, l2 = (original[1] - original[0]).length, (original[2] - original[1]).length
        direction = target - a
        axis = direction.normalized()
        d = min(max(direction.length, abs(l1 - l2) + 1e-7), l1 + l2 - 1e-7)
        along = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
        bend = original[1] - a
        bend -= axis * bend.dot(axis)
        bend.normalize()
        elbow = a + axis * along + bend * math.sqrt(max(0, l1 * l1 - along * along))
        for bone, next_bone, point in [(upper, lower, elbow), (lower, paw, a + axis * d)]:
            old = bone.matrix.copy()
            old_direction = next_bone.head - bone.head
            rotation = old_direction.rotation_difference(point - bone.head)
            bone.matrix = Matrix.Translation(old.translation) @ rotation.to_matrix().to_4x4() @ old.to_3x3().to_4x4()
            bpy.context.view_layer.update()
        end = rests[mapping[key]].copy()
        if mode == 'swim':
            pitch_axis = inv.to_3x3() @ Vector((1, 0, 0))
            pitch = -spec['fold_rad'] * math.cos(stroke)
            end = Matrix.Rotation(pitch, 4, pitch_axis.normalized()) @ end
        end.translation = a + axis * d
        paw.matrix = end
        bpy.context.view_layer.update()
        error = max(error, (paw.head - target).length)
    return error
