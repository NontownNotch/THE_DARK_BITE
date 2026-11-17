"""P04 secondary pose curves. All amplitudes and timings come from AnimationSet."""
import math


def curve(kind, phase, cycles=1, offset=0):
    if kind == 'sin':
        return math.sin(math.tau * cycles * phase + offset)
    if kind == 'pulse':
        return math.sin(math.pi * phase) ** 2
    ease = phase * phase * (3 - 2 * phase)
    if kind == 'ease':
        return ease
    if kind == 'release':
        return 1 - ease
    assert kind == 'constant', kind
    return 1


def apply(rig, settings, phase, rotate):
    # Root stays untouched. These are visual pelvis offsets, never Motor motion.
    pelvis = rig.pose.bones['pelvis']
    offset = settings.get('height_offset_m', 0) * curve(settings.get('height_curve', 'constant'), phase)
    if offset:
        matrix = pelvis.matrix.copy()
        matrix.translation.z += offset
        pelvis.matrix = matrix
    for name, item in settings.get('bone_curves', {}).items():
        value = curve(item['curve'], phase, item.get('cycles', 1), item.get('phase_rad', 0))
        angle = item.get('bias_rad', 0) + item['amplitude_rad'] * value
        rotate(rig, name, item['axis'], angle)
