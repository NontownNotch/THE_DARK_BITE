"""Region-aware four-influence weights; rostral depth alone is never a head mask."""
import numpy as np

B = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], dtype=float)


def bind(mesh, rig, defs, item):
    co = np.empty(len(mesh.data.vertices)*3, dtype=np.float32)
    mesh.data.vertices.foreach_get('co', co)
    xyz = co.reshape(-1, 3) @ B.T
    tags = np.zeros(len(xyz), dtype=np.int32)
    if mesh.data.attributes.get('P03_Mandible'):
        mesh.data.attributes['P03_Mandible'].data.foreach_get('value', tags)
    explicit = mesh.get('rigid_bone')
    names = [d[0] for d in defs]
    groups = [mesh.vertex_groups.new(name=n) for n in names]
    used = np.zeros(len(names), dtype=int)
    max_error, distal_count = 0.0, 0
    geometry = item['mouth_geometry']
    for start in range(0, len(xyz), 50000):
        v = xyz[start:start+50000]
        distances = []
        for name, _, a, b in defs:
            a, b = np.array(a), np.array(b)
            segment = b-a
            t = np.clip((v-a) @ segment / (segment @ segment), 0, 1)
            dist = np.sum((v-a-t[:, None]*segment)**2, axis=1)
            if name == 'root':
                dist[:] = 1e12
            if name.endswith('.L'):
                dist[v[:, 0] >= item['points']['chest'][0]] = 1e12
            if name.endswith('.R'):
                dist[v[:, 0] <= item['points']['chest'][0]] = 1e12
            if '.' in name:
                dist[v[:, 2] > item['points']['tail'][1][2]] = 1e12
            distances.append(dist)
        d = np.array(distances).T
        indices = np.argsort(d, axis=1)[:, :4]
        w = 1 / np.maximum(np.take_along_axis(d, indices, axis=1), 1e-10)
        w /= w.sum(axis=1)[:, None]
        front = ((v[:, 2] < item['jaw_plane']['hinge_z_m']) &
                 (v[:, 1] > geometry['head_min_y_m']) &
                 (abs(v[:, 0]-geometry['head_center_x_m']) < geometry['head_half_width_m']))
        lower = front & (tags[start:start+len(v)] == 1)
        for mask, name in [(lower, 'jaw'), (front & ~lower, 'head')]:
            indices[mask] = names.index(name)
            w[mask] = [1, 0, 0, 0]
        # Distal paws are a calibrated anatomical region, including all digit tips.
        for name, bounds in item.get('distal_regions_m', {}).items():
            lo, hi = np.array(bounds[0]), np.array(bounds[1])
            mask = np.all((v >= lo) & (v <= hi), axis=1)
            indices[mask] = names.index(name)
            w[mask] = [1, 0, 0, 0]
            distal_count += int(mask.sum())
        if explicit:
            indices[:] = names.index(explicit)
            w[:] = [1, 0, 0, 0]
        max_error = max(max_error, float(np.max(abs(w.sum(axis=1)-1))))
        for row, (ids, weights) in enumerate(zip(indices, w)):
            for index, weight in zip(ids, weights):
                if weight > 0:
                    groups[index].add([start+row], float(weight), 'REPLACE')
                    used[index] += 1
    modifier = mesh.modifiers.new('P03_Deform', 'ARMATURE')
    modifier.object = rig
    return {'vertices': len(xyz), 'normalization_max_error': max_error,
            'group_vertex_counts': dict(zip(names, used.tolist())),
            'distal_region_vertices': distal_count, 'rigid_bone': explicit,
            'scope': 'Source invariant; exported skin and posed paw movement tested separately'}
