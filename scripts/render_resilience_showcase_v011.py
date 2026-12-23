"""Offline render of actual v0.11 GLB geometry, no source-art substitution."""
import bpy
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def material(name,rgb):
 m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);m.use_nodes=True;m.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=(*rgb,1);return m
def block(name,pos,dim,mat):
 bpy.ops.mesh.primitive_cube_add(size=1,location=pos);o=bpy.context.object;o.name=name;o.dimensions=dim;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(mat)
 return o
back=material('Presentation slate',(.08,.12,.13));base=material('Concrete foundations',(.34,.40,.39));textmat=material('Legends',(.85,.91,.90))
block('Ground',(0,0,-.47),(25,25,.6),back)
# Display three original, unmodified game assets; actual buildable visual models.
entries=[('agro_cooperative_v3','Agricultural cooperative'),('emergency_depot_v3','Preserved-food depot'),('circular_goods_v3','Circular goods works')]
for i,(asset,title) in enumerate(entries):
 x=(i-1)*3.15
 block('Foundation '+asset,(x,0,-.075),(2.7,2.7,.14),base)
 before=set(bpy.data.objects)
 bpy.ops.import_scene.gltf(filepath=str(root/'assets'/'3d'/(asset+'.glb')))
 for o in set(bpy.data.objects)-before:
  if not o.parent:o.location+=Vector((x,0,0.02))
 # Flat labels on the foundation extension, read naturally in the isometric view.
 bpy.ops.object.text_add(location=(x,-1.62,-.005))
 t=bpy.context.object;t.data.body=title;t.data.align_x='CENTER';t.data.size=.17;t.data.extrude=.0003;t.data.materials.append(textmat)
def area(name,loc,power,size,color,target=(0,0,0)):
 bpy.ops.object.light_add(type='AREA',location=loc);l=bpy.context.object;l.name=name;l.data.energy=power;l.data.shape='DISK';l.data.size=size;l.data.color=color;l.rotation_euler=(Vector(target)-l.location).to_track_quat('-Z','Y').to_euler()
area('Warm key',(-6,-8,11),1450,7,(1,.89,.78));area('Blue fill',(6,-4,8),1000,6,(.73,.86,1));area('Rim',(0,7,10),1250,7,(1,.93,.84))
bpy.ops.object.camera_add(location=(1,-12,10));cam=bpy.context.object;cam.rotation_euler=(Vector((0,-.1,.2))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=10.8
sc=bpy.context.scene;sc.camera=cam;sc.render.engine='CYCLES';sc.cycles.samples=64;sc.cycles.use_denoising=False
sc.render.threads_mode='FIXED';sc.render.threads=3;sc.render.resolution_x=1800;sc.render.resolution_y=850;sc.render.resolution_percentage=100
sc.world.use_nodes=True;bg=sc.world.node_tree.nodes['Background'];bg.inputs['Color'].default_value=(.27,.34,.37,1);bg.inputs['Strength'].default_value=.4
sc.view_settings.view_transform='AgX';sc.render.image_settings.file_format='PNG';sc.render.filepath=str(root/'assets'/'Resilience_Facilities_Preview.png')
bpy.ops.render.render(write_still=True)
