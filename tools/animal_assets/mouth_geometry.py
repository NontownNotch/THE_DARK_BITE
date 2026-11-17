"""Original oral geometry + BMesh lip incision. Only edits in-memory derived meshes.
Blender BMesh API: https://docs.blender.org/api/current/bmesh.ops.html
"""
import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector

B = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], dtype=float)


def material(name, color):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = color
    mat.use_nodes = True
    node = mat.node_tree.nodes.get('Principled BSDF')
    node.inputs['Base Color'].default_value = color
    node.inputs['Roughness'].default_value = 0.72
    return mat


def hull(points):
    points = sorted(set(tuple(p) for p in points))
    def cross(a, b, c):
        return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    halves = []
    for seq in [points, points[::-1]]:
        part = []
        for p in seq:
            while len(part) >= 2 and cross(part[-2], part[-1], p) <= 0:
                part.pop()
            part.append(p)
        halves.append(part[:-1])
    return np.array(halves[0]+halves[1])


def create_mesh(name, vertices, faces, mat, bone):
    data = bpy.data.meshes.new(name)
    data.from_pydata([tuple(B.T @ np.array(v)) for v in vertices], [], faces)
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(obj)
    obj.data.materials.append(mat)
    obj['rigid_bone'] = bone
    for p in data.polygons:
        p.use_smooth = True
    return obj


def prepare(meshes, item):
    g, jaw = item['mouth_geometry'], item['jaw_plane']
    slope = (jaw['tip_y_m']-jaw['hinge_y_m'])/(jaw['tip_z_m']-jaw['hinge_z_m'])
    plane_point = np.array([g['head_center_x_m'], jaw['hinge_y_m'], jaw['hinge_z_m']])
    normal = np.array([0, 1, -slope]); normal /= np.linalg.norm(normal)
    cuts, report = [], []
    for obj in meshes:
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        region = set()
        for v in bm.verts:
            p = B @ np.array(v.co)
            if (p[2] <= jaw['hinge_z_m'] and p[1] > g['head_min_y_m'] and
                    abs(p[0]-g['head_center_x_m']) < g['head_half_width_m']):
                region.add(v)
        faces = [f for f in bm.faces if all(v in region for v in f.verts)]
        geom = set(faces) | region | {e for f in faces for e in f.edges}
        if not faces:
            bm.free()
            continue
        result = bmesh.ops.bisect_plane(bm, geom=list(geom), dist=g['cut_epsilon_m'],
                    plane_co=Vector(B.T @ plane_point), plane_no=Vector(B.T @ normal),
                    clear_inner=False, clear_outer=False)
        edges = [e for e in result['geom_cut'] if isinstance(e, bmesh.types.BMEdge)]
        for e in edges:
            cuts.extend((B @ np.array(v.co))[[0, 2]].tolist() for v in e.verts)
        bmesh.ops.split_edges(bm, edges=edges)
        tag = bm.verts.layers.int.new('P03_Mandible')
        for v in bm.verts:
            p = B @ np.array(v.co)
            if p[2] <= jaw['hinge_z_m'] and p[1] > g['head_min_y_m'] and abs(p[0]-g['head_center_x_m']) < g['head_half_width_m']:
                # Split edge copies share coordinates; adjacent face centres choose
                # the correct side so no triangle bridges rigid head and jaw.
                signed = [float((B @ np.array(f.calc_center_median())-plane_point) @ normal) for f in v.link_faces]
                distance = float((p-plane_point) @ normal)
                v[tag] = int(distance < 0) if abs(distance) > g['cut_epsilon_m'] else int(bool(signed) and sum(signed)/len(signed) < 0)
        bm.to_mesh(obj.data)
        bm.free()
        report.append({'mesh': obj.name, 'split_lip_edges': len(edges)})
    assert len(cuts) >= 8, 'No real lip intersection; refuse fake cavity'
    contour = hull(cuts)
    # BMesh seam is the source of the oral outline, not an AABB ellipse.
    center = contour.mean(axis=0)
    length = abs(jaw['tip_z_m']-jaw['hinge_z_m'])
    gums = material('Authored_Gums', g['gum_rgba'])
    oral = material('Authored_OralCavity', g['oral_rgba'])
    tongue = material('Authored_BoundTongue', g['tongue_rgba'])
    teeth = material('Authored_IvoryTeeth', g['teeth_rgba'])
    created = []
    def y_plane(z):
        return jaw['hinge_y_m']+slope*(z-jaw['hinge_z_m'])
    for bone, sign in [('head', 1), ('jaw', -1)]:
        inner = center+(contour-center)*g['gum_inner_ratio']
        verts = [[x, y_plane(z), z] for x, z in contour]
        verts += [[x, y_plane(z)+sign*length*g['cavity_depth_ratio'], z] for x, z in inner]
        n = len(contour)
        faces = [(i, (i+1)%n, (i+1)%n+n, i+n) for i in range(n)]
        created.append(create_mesh('Gingiva_'+bone, verts, faces, gums, bone))
        middle = inner.mean(axis=0)
        palate = verts[n:]+[[middle[0], y_plane(middle[1])+sign*length*g['cavity_depth_ratio'], middle[1]]]
        created.append(create_mesh('Palate_'+bone, palate, [(i, (i+1)%n, n) for i in range(n)], oral, bone))
        # Teeth are original generated meshes, not downloaded animal assets.
        for side in [-1, 1]:
            for k in range(g['teeth_per_side']):
                t = (k+1)/(g['teeth_per_side']+1)
                z = jaw['hinge_z_m']-length*(0.1+0.8*t)
                crossings = []
                for a, b in zip(contour, np.roll(contour, -1, axis=0)):
                    if (a[1] <= z < b[1]) or (b[1] <= z < a[1]):
                        crossings.append(float(a[0]+(z-a[1])/(b[1]-a[1])*(b[0]-a[0])))
                if len(crossings) < 2:
                    continue
                x = min(crossings) if side < 0 else max(crossings)
                x = center[0]+(x-center[0])*g['teeth_inset_ratio']
                radius, height = length*g['tooth_radius_ratio'], length*g['tooth_height_ratio']
                base = y_plane(z)+sign*radius
                ring = [[x+radius*math.cos(a), base, z+radius*math.sin(a)] for a in np.linspace(0, 2*math.pi, 8, endpoint=False)]
                ring.append([x, base-sign*height, z])
                created.append(create_mesh(f'Tooth_{bone}_{side}_{k}', ring, [(i,(i+1)%8,8) for i in range(8)], teeth, bone))
    # Low bound tongue follows mandible, not an independent grasping appendage.
    z = center[1]
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=10,
                location=Vector(B.T @ [center[0], y_plane(z)-length*g['cavity_depth_ratio'], z]))
    obj = bpy.context.object
    obj.name = 'Authored_BoundTongue'
    obj.scale = (float(np.ptp(contour[:,0]))*0.25, length*0.26, length*0.018)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.transform(obj.matrix_world)
    obj.matrix_world.identity()
    obj.data.materials.append(tongue)
    obj['rigid_bone'] = 'jaw'
    created.append(obj)
    return created, {'lip_meshes': report, 'contour_vertices': len(contour),
                     'authored_oral_meshes': len(created), 'source': 'Original procedural geometry; no external assets',
                     'cavity': 'Upper/lower palate, gums, bound tongue and teeth; derived from actual cut contour'}
