"""Extract real inward-facing Tripo oral geometry; original candidate stays intact."""
import json
from collections import deque
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def extract(obj, settings, report_path):
    mesh = obj.data
    assert all(len(p.vertices) == 3 for p in mesh.polygons), 'Candidate must be triangulated'
    co = np.empty(len(mesh.vertices)*3)
    mesh.vertices.foreach_get('co', co)
    co = co.reshape(-1, 3)
    matrix = np.array(obj.matrix_world)
    co = co @ matrix[:3,:3].T+matrix[:3,3]
    tri = np.empty(len(mesh.polygons)*3, dtype=np.int32)
    mesh.polygons.foreach_get('vertices', tri)
    tri = tri.reshape(-1, 3)
    tree = BVHTree.FromPolygons([Vector(p) for p in co], tri.tolist(), all_triangles=True)
    size = float(np.ptp(co[:,0]))
    epsilon = size*settings['ray_epsilon_ratio']
    samples = []
    for x in np.linspace(co[:,0].min()+size*.02, co[:,0].max()-size*.02, settings['profile_samples']):
        p = Vector((float(x), 0, float(co[:,2].min()-size)))
        hits = []
        for _ in range(settings['max_ray_hits']):
            hit, _, _, _ = tree.ray_cast(p, Vector((0,0,1)), size*4)
            if hit is None:
                break
            if not hits or hit.z-hits[-1] > epsilon:
                hits.append(float(hit.z))
            p = hit+Vector((0,0,epsilon))
        gaps = [(hits[i+1]-hits[i], hits[i], hits[i+1]) for i in range(1,len(hits)-2)]
        gap = max(gaps) if gaps else None
        samples.append((float(x), gap))
    runs, current = [], []
    for x, gap in samples:
        if gap and gap[0] > size*settings['minimum_gap_ratio']:
            current.append([x, gap[1], gap[2]])
        elif current:
            runs.append(current); current = []
    if current:
        runs.append(current)
    assert runs, 'No verified central mouth cavity; stop instead of extracting a painted hole'
    profile = np.array(max(runs, key=len))
    assert len(profile) >= settings['minimum_profile_stations']
    centers = co[tri].mean(axis=1)
    floor = np.interp(centers[:,0], profile[:,0], profile[:,1])
    roof = np.interp(centers[:,0], profile[:,0], profile[:,2])
    margin = size*settings['surface_margin_ratio']
    longitudinal = (centers[:,0] >= profile[0,0]) & (centers[:,0] <= profile[-1,0])
    roi = (longitudinal &
           (centers[:,2] >= floor-margin) & (centers[:,2] <= roof+size*settings['upper_surface_margin_ratio']))
    visible = np.zeros(len(tri), dtype=bool)
    tolerance = size*settings['visibility_tolerance_ratio']
    for i in np.flatnonzero(roi):
        c = Vector(centers[i])
        z = float(floor[i]+(roof[i]-floor[i])*np.clip((c.z-floor[i])/(roof[i]-floor[i]), .25,.75))
        origin = Vector((c.x,0,z))
        direction = c-origin
        distance = direction.length
        if distance <= epsilon:
            continue
        hit, _, index, d = tree.ray_cast(origin, direction.normalized(), distance+tolerance)
        visible[i] = hit is not None and (index == i or abs(d-distance) <= tolerance)
    uv = np.empty(len(mesh.loops)*2, dtype=np.float32)
    mesh.uv_layers.active.data.foreach_get('uv', uv)
    uv = uv.reshape(-1,3,2)
    mat = mesh.materials[0]
    bsdf = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    image_node = bsdf.inputs['Base Color'].links[0].from_node
    image = image_node.image
    pixels = np.empty(len(image.pixels), dtype=np.float32)
    image.pixels.foreach_get(pixels)
    pixels = pixels.reshape(image.size[1], image.size[0], image.channels)
    uv_center = uv.mean(axis=1) % 1
    rgb = pixels[(uv_center[:,1]*(image.size[1]-1)).astype(int),
                 (uv_center[:,0]*(image.size[0]-1)).astype(int), :3]
    tooth = ((rgb[:,0] > settings['tooth_min_red']) &
             (rgb[:,1] > rgb[:,0]*settings['tooth_green_ratio']) &
             (rgb[:,2] > rgb[:,0]*settings['tooth_blue_ratio']))
    # Occluded gutters/pleats are still real inward-facing tissue. A frontward
    # cavity viewpoint also admits the rear valve, whose normal is mostly X.
    origins = centers.copy()
    origins[:,0] += size*settings['normal_view_forward_ratio']
    origins[:,1] = 0
    origins[:,2] = floor+(roof-floor)*.5
    normals = np.cross(co[tri[:,1]]-co[tri[:,0]], co[tri[:,2]]-co[tri[:,0]])
    inward = np.sum(normals*(origins-centers),axis=1) > 0
    tissue = ((rgb[:,0] > settings['tissue_min_red']) &
              (rgb[:,1] < rgb[:,0]*settings['tissue_green_max_ratio']) &
              (rgb[:,2] > rgb[:,0]*settings['tissue_blue_min_ratio']))
    keep = visible | (roi & inward) | (roi & tissue)
    tooth_roi = longitudinal & (centers[:,2] >= floor-size*settings['tooth_lower_margin_ratio']) & (centers[:,2] <= roof+size*settings['tooth_upper_margin_ratio'])
    for _ in range(settings['tooth_growth_steps']):
        vertices = np.zeros(len(co), dtype=bool)
        vertices[tri[keep].ravel()] = True
        keep |= tooth_roi & tooth & np.any(vertices[tri], axis=1)
    # Remove isolated eye/skin flecks without deleting small rooted teeth.
    vertex_faces = [[] for _ in co]
    for face in np.flatnonzero(keep):
        for vertex in tri[face]:
            vertex_faces[vertex].append(int(face))
    visited = np.zeros(len(tri), dtype=bool)
    for face in np.flatnonzero(keep):
        if visited[face]:
            continue
        component, queue = [], deque([int(face)])
        visited[face] = True
        while queue:
            f = queue.popleft(); component.append(f)
            for vertex in tri[f]:
                for neighbor in vertex_faces[vertex]:
                    if not visited[neighbor]:
                        visited[neighbor] = True; queue.append(neighbor)
        if len(component) < settings['minimum_component_faces']:
            keep[component] = False
    selected = np.flatnonzero(keep)
    assert len(selected) >= settings['minimum_faces'], 'Extraction too small; needs inspection'
    indices, inverse = np.unique(tri[selected], return_inverse=True)
    data = bpy.data.meshes.new('Tripo_OralSurface_Data')
    data.from_pydata(co[indices].tolist(), [], inverse.reshape(-1,3).tolist())
    data.update()
    layer = data.uv_layers.new(name='UVMap')
    layer.data.foreach_set('uv', uv[selected].ravel())
    oral_material = mat.copy()
    oral_material.name = 'Tripo_Original_Oral_PBR'
    oral_material.use_backface_culling = False
    data.materials.append(oral_material)
    for polygon in data.polygons:
        polygon.use_smooth = True
    oral = bpy.data.objects.new('Tripo_OralSurface', data)
    bpy.context.scene.collection.objects.link(oral)
    points = co[indices]
    stations = np.linspace(profile[0,0], profile[-1,0], settings['width_samples'])
    widths = []
    for x in stations:
        band = abs(points[:,0]-x) < (stations[1]-stations[0])*1.5
        widths.append(float(np.quantile(abs(points[band,1]),.98)) if band.any() else 0)
    widths = np.maximum(widths, size*settings['minimum_width_ratio'])
    report = {'candidate_object':obj.name, 'input_faces':len(tri), 'visible_faces':int(visible.sum()),
              'selected_faces':len(selected), 'selected_vertices':len(indices),
              'source_units':'Tripo normalized authoring units; not asserted real metres',
              'profile':profile.tolist(), 'width_stations':stations.tolist(), 'widths':widths.tolist(),
              'textures':[i.name for i in bpy.data.images if i.users],
              'selection':'Central four-surface ray profile + inward visibility + adjacent ivory crown faces',
              'visual':'Requires MCP/CPU inspection; geometry selection is not acceptance'}
    Path(report_path).write_text(json.dumps(report,indent=2),encoding='utf-8')
    return oral, report
