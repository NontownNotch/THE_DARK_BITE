"""Conservative texture/plane scan-board separation on a disposable static copy.
Thresholds are source-coordinate QA proposals in calibration.json, not gameplay.
"""
import bpy
import numpy as np


def mesh_arrays(obj):
    mesh = obj.data
    mesh.calc_loop_triangles()
    co = np.empty(len(mesh.vertices) * 3)
    mesh.vertices.foreach_get('co', co)
    local = co.reshape((-1, 3))
    matrix = np.array(obj.matrix_world)
    world = local @ matrix[:3, :3].T + matrix[:3, 3]
    tri = np.empty(len(mesh.loop_triangles) * 3, dtype=np.int32)
    mesh.loop_triangles.foreach_get('vertices', tri)
    loops = np.empty(tri.size, dtype=np.int32)
    mesh.loop_triangles.foreach_get('loops', loops)
    uv = np.empty(len(mesh.loops) * 2)
    mesh.uv_layers.active.data.foreach_get('uv', uv)
    return local, world, tri.reshape((-1, 3)), loops.reshape((-1, 3)), uv.reshape((-1, 2))


def remove_scan_board(settings):
    image = next(i for i in bpy.data.images if i.source == 'FILE')
    width, height = image.size
    pixels = np.empty(width * height * 4, dtype=np.float32)
    image.pixels.foreach_get(pixels)
    pixels = pixels.reshape((height, width, 4))
    objects = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    samples = []
    for obj in objects:
        _, world, triangles, loops, uv = mesh_arrays(obj)
        centers = world[triangles].mean(axis=1)
        coords = uv[loops].mean(axis=1)
        rgb = pixels[(np.clip(coords[:, 1], 0, 1) * (height - 1)).astype(int),
                     (np.clip(coords[:, 0], 0, 1) * (width - 1)).astype(int), :3]
        white = (rgb.min(axis=1) > settings['white_min']) & (np.ptp(rgb, axis=1) < settings['white_chroma'])
        low = white & (centers[:, 2] < settings['fit_max_height'])
        samples.append(centers[low][::settings['fit_stride']])
    points = np.concatenate(samples)
    plane = np.linalg.lstsq(np.column_stack((points[:, :2], np.ones(len(points)))), points[:, 2], rcond=None)[0]
    removed = 0
    kept = 0
    for obj in objects:
        mesh = obj.data
        local, world, triangles, loops, uv = mesh_arrays(obj)
        centers = world[triangles].mean(axis=1)
        distance = centers[:, 2] - (centers[:, :2] @ plane[:2] + plane[2])
        coords = uv[loops].mean(axis=1)
        rgb = pixels[(np.clip(coords[:, 1], 0, 1) * (height - 1)).astype(int),
                     (np.clip(coords[:, 0], 0, 1) * (width - 1)).astype(int), :3]
        white = (rgb.min(axis=1) > settings['white_min']) & (np.ptp(rgb, axis=1) < settings['white_chroma'])
        reject = (distance < settings['below_plane']) | (white & (distance < settings['white_plane_band']))
        keep = ~reject
        removed += int(reject.sum())
        kept += int(keep.sum())
        if not keep.any():
            bpy.data.objects.remove(obj, do_unlink=True)
            continue
        indices, remap = np.unique(triangles[keep], return_inverse=True)
        replacement = bpy.data.meshes.new(mesh.name + '_BoardRemoved')
        replacement.from_pydata(local[indices].tolist(), [], remap.reshape((-1, 3)).tolist())
        replacement.materials.clear()
        for material in mesh.materials:
            replacement.materials.append(material)
        replacement.uv_layers.new(name='UVMap').data.foreach_set('uv', uv[loops[keep]].reshape(-1))
        replacement.polygons.foreach_set('use_smooth', np.ones(len(replacement.polygons), dtype=bool))
        replacement.update()
        obj.data = replacement
    return {'removed_triangles': removed, 'kept_triangles': kept, 'plane_blender_z': plane.tolist(),
            'status': 'PROPOSED_CLEANUP_REQUIRES_VISUAL_FOOT_EDGE_REVIEW',
            'method': 'Low white-texture floor plane fit; preserve UV/material, rebuild derived static mesh only'}
