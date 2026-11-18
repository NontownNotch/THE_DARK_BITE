"""P09 native-only corrections on a fresh imported copy, through Blender MCP.

Freeze the evaluated reference pose into rest while preserving every vertex.
Keep all original joints/weights except the explicitly measured throat patch.
"""
import math

import bpy
from mathutils import Vector


def prepare(scene, arm, meshes):
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    original = {o.name: [v.co.copy() for v in o.evaluated_get(dg).data.vertices] for o in meshes}
    bpy.ops.object.select_all(action='DESELECT')
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='POSE')
    bpy.ops.pose.armature_apply(selected=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    for obj in meshes:
        for vertex, co in zip(obj.data.vertices, original[obj.name]):
            vertex.co = co
        obj.data.update()
    bpy.context.view_layer.update()
    # Tongue's three roots were head children: keep their rest matrices, but let
    # the jaw carry them. Every descendant and every weight remains unchanged.
    bpy.ops.object.mode_set(mode='EDIT')
    reparented = []
    for name in ['Tongue1_M_014', 'Tongue1_L_026', 'Tongue1_R_034']:
        bone = arm.data.edit_bones[name]
        matrix = bone.matrix.copy()
        bone.parent = arm.data.edit_bones['Jaw_M_042']
        bone.use_connect = False
        bone.matrix = matrix
        reparented.append(name)
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    freeze_error = max((v.co - original[o.name][i]).length for o in meshes
                       for i, v in enumerate(o.evaluated_get(dg).data.vertices))
    assert freeze_error < 0.0001, ('reference rest freeze moved mesh', freeze_error)
    hinge = arm.matrix_world @ arm.pose.bones['Jaw_M_042'].head
    patched = 0
    for obj in meshes:
        if not any('aiStandardSurface' in m.name for m in obj.data.materials if m):
            continue
        group = obj.vertex_groups.get('Jaw_M_042')
        for vertex in obj.data.vertices:
            jaw = next((g.weight for g in vertex.groups if g.group == group.index), 0)
            co = obj.matrix_world @ vertex.co
            if jaw <= 0 or co.y >= hinge.y:
                continue
            others = [g for g in vertex.groups if g.group != group.index and g.weight > 0]
            if not others:
                continue
            # Posterior throat belongs to the existing strongest head/neck
            # influence. No invented anatomical plane or extra influence.
            owner = max(others, key=lambda g: g.weight)
            obj.vertex_groups[owner.group].add([vertex.index], owner.weight + jaw, 'REPLACE')
            group.remove([vertex.index])
            patched += 1
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    points = {o.name: [o.matrix_world @ v.co for v in o.evaluated_get(dg).data.vertices] for o in meshes}
    sockets = {}
    for side in ['L', 'R']:
        for label, prefix in [('front', 'Wrist'), ('back', 'Toes1')]:
            bone = next(b for b in arm.data.bones if b.name.startswith(prefix + '_' + side + '_') and '_end' not in b.name)
            descendants = {bone.name} | {b.name for b in bone.children_recursive}
            candidates = []
            for obj in meshes:
                ids = {g.index for g in obj.vertex_groups if g.name in descendants}
                candidates += [points[obj.name][v.index] for v in obj.data.vertices
                               if sum(g.weight for g in v.groups if g.group in ids) >= 0.5]
            assert candidates, (label, side)
            low = sorted(candidates, key=lambda v: v.z)[:max(1, math.ceil(len(candidates) * 0.05))]
            sole = sum(low, Vector()) / len(low)
            sockets[label + '_contact.' + side] = list(sole)
    teeth = next(o for o in meshes if any('dientes' in m.name for m in o.data.materials if m))
    all_teeth = points[teeth.name]
    lo = Vector([min(v[i] for v in all_teeth) for i in range(3)])
    hi = Vector([max(v[i] for v in all_teeth) for i in range(3)])
    sockets['Mouth'] = sockets['Grab'] = list((lo + hi) / 2)
    sockets['JawTip'] = list(max(all_teeth, key=lambda v: v.y))
    return {'rest_frozen': True, 'reference_freeze_max_local_error': freeze_error,
            'tongue_roots_reparented': reparented, 'posterior_throat_reassigned_vertices': patched,
            'socket_positions_blender_m': sockets,
            'socket_method': 'feet: mean lowest 5% dominant distal-weighted vertices; mouth: teeth bounds centre; JawTip: frontmost tooth',
            'visual_status': 'UNVERIFIED_WAITING_USER',
            'production_model_note': '301 native bones, evaluated reference baked into rest; no compensation pose needed at runtime'}
