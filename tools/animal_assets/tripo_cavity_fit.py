"""Fit extracted oral tissue to existing cut-rim geometry, preserving the39-bone rig.
Mixed head/jaw skin is inverse-solved from the inspected45deg pose; it is not
assigned by a single world axis. No original files/scenes are overwritten.
"""
import hashlib
import json
import shutil
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

from tripo_cavity_extract import extract

ROOT = Path(__file__).resolve().parents[2]


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def cross_section(contour, y):
    crossings = []
    for a,b in zip(contour,np.roll(contour,-1,axis=0)):
        if (a[1] <= y < b[1]) or (b[1] <= y < a[1]):
            crossings.append(a[0]+(y-a[1])/(b[1]-a[1])*(b[0]-a[0]))
    assert len(crossings)>=2, ('Invalid target lip section',float(y))
    return min(crossings), max(crossings)


def fit(role):
    config = json.loads((ROOT/'tools/animal_assets/tripo_fit.json').read_text())
    settings = config['roles'][role]
    meta = json.loads((ROOT/'tools/animal_assets/tripo_kit/kit_manifest.json').read_text())['baselines'][role]
    assert sha(ROOT/settings['candidate']) == settings['candidate_sha256']
    assert sha(ROOT/meta['blend']) == meta['blend_sha256']
    scene = bpy.data.scenes.new('TDB_Fitted_'+role)
    if bpy.context.window:
        bpy.context.window.scene = scene
    bpy.ops.import_scene.gltf(filepath=str(ROOT/settings['candidate']))
    raw = next(o for o in scene.objects if o.type=='MESH')
    raw.name='Tripo_Source_'+role
    oral, extraction = extract(raw, config['extraction'], ROOT/f'logs/agent_workflow/p03_tripo_fit/{role}_extraction.json')
    raw.hide_set(True); raw.hide_render=True
    with bpy.data.libraries.load(str(ROOT/meta['blend']),link=False) as (source,target):
        target.objects=source.objects
    baseline=[o for o in target.objects if o]
    for obj in baseline:
        scene.collection.objects.link(obj)
    rig=next(o for o in baseline if o.type=='ARMATURE')
    rig.name='CaimanRig_'+role
    rim=next(o for o in baseline if o.type=='MESH' and o.name.startswith('Gingiva_head'))
    count=len(rim.data.vertices)//2
    contour=np.array([rim.matrix_world@v.co for v in rim.data.vertices[:count]])
    # Original rim and skeleton are read-only geometry evidence, not AABB joints.
    control=rig.pose.bones['CTRL_jaw'];control.rotation_mode='QUATERNION'
    axis=rig.data.bones[control.name].matrix_local.to_3x3().inverted()@Vector((1,0,0))
    control.rotation_quaternion=Quaternion(axis.normalized(),-np.pi/4)
    bpy.context.view_layer.update()
    head=np.array(rig.pose.bones['head'].matrix@rig.data.bones['head'].matrix_local.inverted())
    jaw=np.array(rig.pose.bones['jaw'].matrix@rig.data.bones['jaw'].matrix_local.inverted())
    points=np.array([v.co[:] for v in oral.data.vertices])
    profile=np.array(extraction['profile'])
    t=np.clip((points[:,0]-profile[0,0])/(profile[-1,0]-profile[0,0]),0,1)
    t=settings['tip_inset_ratio']+(1-2*settings['tip_inset_ratio'])*t
    target_y=contour[:,1].min()+t*np.ptp(contour[:,1])
    bounds=np.array([cross_section(contour,float(y)) for y in target_y])
    center_x=bounds.mean(axis=1); half_width=np.diff(bounds,axis=1).ravel()/2
    source_width=np.interp(points[:,0],extraction['width_stations'],extraction['widths'])
    u=np.clip(-points[:,1]/source_width,-settings['max_width_fraction'],settings['max_width_fraction'])
    source_floor=np.interp(points[:,0],profile[:,0],profile[:,1])
    source_roof=np.interp(points[:,0],profile[:,0],profile[:,2])
    fraction=np.clip((points[:,2]-source_floor)/(source_roof-source_floor),-.2,1.2)
    landmarks=json.loads((ROOT/'tools/animal_assets/landmarks.json').read_text())
    item=next(a for a in landmarks['assets'] if a['asset_id']==settings['asset_id'])
    j=item['jaw_plane'];slope=(j['tip_y_m']-j['hinge_y_m'])/(j['tip_z_m']-j['hinge_z_m'])
    plane_z=j['hinge_y_m']+slope*(-target_y-j['hinge_z_m'])
    center=np.stack([center_x,target_y,plane_z],axis=1)
    up=np.array([0,slope,1]);up/=np.linalg.norm(up)
    shape=np.maximum(0,1-u*u)*np.sin(np.pi*t)
    upper=center.copy();lower=center.copy()
    upper[:,0]+=u*half_width
    lower[:,0]+=u*half_width*settings['lower_width_ratio']
    upper+=up*(settings['gap_m']/2+shape*settings['palate_arch_m'])[:,None]
    lower-=up*(settings['gap_m']/2+shape*settings['floor_bowl_m'])[:,None]
    upper_open=upper@head[:3,:3].T+head[:3,3]
    lower_open=lower@jaw[:3,:3].T+jaw[:3,3]
    position_fraction=np.where(fraction<0,fraction*settings['outside_fraction_scale'],
                      np.where(fraction>1,1+(fraction-1)*settings['outside_fraction_scale'],fraction))
    posed=position_fraction[:,None]*upper_open+(1-position_fraction[:,None])*lower_open
    weight=np.clip((fraction-settings['blend_lower_fraction'])/(settings['blend_upper_fraction']-settings['blend_lower_fraction']),0,1)
    weight=weight*weight*(3-2*weight)
    # Exact inverse of LBS at authoring pose: W(w)*bind+t(w)=posed.
    matrices=weight[:,None,None]*head[:3,:3]+(1-weight[:,None,None])*jaw[:3,:3]
    translation=weight[:,None]*head[:3,3]+(1-weight[:,None])*jaw[:3,3]
    bound=np.linalg.solve(matrices,(posed-translation)[:,:,None]).squeeze(-1)
    # Slightly recess upper gingiva inside the scanned lip rather than overlay
    # opaque gum texture on its exterior. WorldX is the invariant jaw hinge axis.
    width_factor=1-(1-settings['upper_width_ratio'])*weight
    head_center=item['points']['head'][0]
    bound[:,0]=head_center+(bound[:,0]-head_center)*width_factor
    posed[:,0]=head_center+(posed[:,0]-head_center)*width_factor
    oral.data.vertices.foreach_set('co',bound.ravel())
    oral.data.update();oral.parent=rig;oral.matrix_parent_inverse=Matrix.Identity(4)
    oral.matrix_basis=Matrix.Identity(4);oral.name='Tripo_OralSurface_'+role
    upper_group=oral.vertex_groups.new(name='head');lower_group=oral.vertex_groups.new(name='jaw')
    for i,w in enumerate(weight):
        if w>0:upper_group.add([i],float(w),'REPLACE')
        if w<1:lower_group.add([i],float(1-w),'REPLACE')
    modifier=oral.modifiers.new('Existing_HeadJaw_Skin','ARMATURE');modifier.object=rig
    oral['tdb_tripo_oral']=True
    body=[]
    for obj in baseline:
        if obj.type=='MESH':
            old_oral=bool(obj.get('rigid_bone'))
            obj.hide_set(old_oral);obj.hide_render=old_oral
            if not old_oral:body.append(obj)
    if settings.get('derived_skin_pbr'):
        for obj in body:
            for i,mat in enumerate(obj.data.materials):
                if not mat or not mat.use_nodes:continue
                node=next((n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None)
                if not node:continue
                derived=mat.copy();derived.name='Derived_Scan_Skin_Matte';obj.data.materials[i]=derived
                node=next(n for n in derived.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
                if not node.inputs['Roughness'].is_linked:node.inputs['Roughness'].default_value=settings['derived_skin_pbr']['roughness']
                if node.inputs.get('Specular IOR Level'):node.inputs['Specular IOR Level'].default_value=settings['derived_skin_pbr']['specular_ior']
                if node.inputs.get('Specular Tint'):node.inputs['Specular Tint'].default_value=settings['derived_skin_pbr']['specular_tint_rgba']
    scene['tdb_role']=role
    error=float(np.max(np.linalg.norm(np.einsum('nij,nj->ni',matrices,bound)+translation-posed,axis=1)))
    report={'role':role,'candidate':settings['candidate'],'candidate_sha256':settings['candidate_sha256'],
            'baseline_sha256':meta['blend_sha256'],'extraction':extraction,
            'fit_space':'Actual v4 lip cross-sections,45deg head/jaw LBS inverse; geometry warped explicitly, bone scale unchanged',
            'authoring_reconstruction_max_error_m':error,'mixed_vertices':int(np.sum((weight>0)&(weight<1))),
            'status':'FITTED_NOT_VISUALLY_ACCEPTED','output_stem':settings['output_stem']}
    return {'scene':scene,'rig':rig,'oral':oral,'body':body,'report':report,'settings':settings,'meta':meta}


def export(context):
    role=context['report']['role'];rig=context['rig'];scene=context['scene']
    if bpy.context.window:bpy.context.window.scene=scene
    stem=ROOT/context['settings']['output_stem']
    authoring=ROOT/'tools/animal_assets/rig_sources'/(stem.name+'.blend')
    assert all(not p.exists() for p in [stem.with_suffix('.glb'),stem.with_suffix('.rig.tres'),stem.with_suffix('.report.json'),authoring]), 'Use a new version; never overwrite'
    for bone in rig.pose.bones:bone.matrix_basis=Matrix.Identity(4)
    bpy.context.view_layer.update()
    bpy.data.libraries.write(str(authoring),{scene},fake_user=True)
    # Export only original exterior+fitted oral skin+39 deform bones.
    constraints=[]
    for bone in rig.pose.bones:
        matrix=bone.matrix.copy()
        for constraint in list(bone.constraints):
            assert constraint.type=='COPY_ROTATION'
            constraints.append((bone.name,constraint.type,constraint.name,constraint.target,constraint.subtarget,constraint.owner_space,constraint.target_space,constraint.mix_mode,constraint.influence))
            bone.constraints.remove(constraint)
        bone.matrix=matrix
    bpy.ops.object.select_all(action='DESELECT')
    for obj in context['body']+[context['oral'],rig]:obj.select_set(True)
    bpy.context.view_layer.objects.active=rig
    stage=ROOT/'logs/agent_workflow/p03_tripo_fit/export_stage';stage.mkdir(exist_ok=True)
    (stage/'.gdignore').touch()
    temp=stage/(stem.name+'.glb')
    assert not temp.exists(), 'Existing staging export'
    bpy.ops.export_scene.gltf(filepath=str(temp),export_format='GLB',use_selection=True,use_active_scene=True,export_animations=False,export_def_bones=True)
    relative=stem.with_suffix('.glb').relative_to(ROOT).as_posix()
    preset='[remap]\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n\n[deps]\nsource_file="res://'+relative+'"\n\n[params]\nmeshes/generate_lods=false\nmeshes/create_shadow_meshes=false\n'
    assert not stem.with_suffix('.glb.import').exists()
    stem.with_suffix('.glb.import').write_text(preset,encoding='utf-8')
    temp.rename(stem.with_suffix('.glb'))
    for bone_name,ctype,name,target,subtarget,owner_space,target_space,mix,influence in constraints:
        constraint=rig.pose.bones[bone_name].constraints.new(ctype)
        constraint.name=name;constraint.target=target;constraint.subtarget=subtarget
        constraint.owner_space=owner_space;constraint.target_space=target_space;constraint.mix_mode=mix;constraint.influence=influence
    shutil.copyfile(ROOT/context['meta']['rig_map'],stem.with_suffix('.rig.tres'))
    report=context['report'];report['output_stem']=context['settings']['output_stem'];report['skin_material_override']=context['settings'].get('derived_skin_pbr')
    report['tool_hashes']={name:sha(Path(__file__).parent/name) for name in ['tripo_cavity_fit.py','tripo_cavity_extract.py','tripo_fit.json']}
    report['outputs']={p.relative_to(ROOT).as_posix():sha(p) for p in [authoring,stem.with_suffix('.glb'),stem.with_suffix('.rig.tres')]}
    report['authoring_scene']=scene.name
    stem.with_suffix('.report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    assert sha(ROOT/context['settings']['candidate'])==context['settings']['candidate_sha256']
    assert sha(ROOT/context['meta']['blend'])==context['meta']['blend_sha256']
    return report
