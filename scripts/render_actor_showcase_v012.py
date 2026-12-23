"""Offline portrait of the actual v0.12 engine actor meshes exported to GLB."""
import bpy, math
from pathlib import Path
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene
def material(name,rgb):
 m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);return m
def cube(name,loc,scale,mat):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.name=name;o.scale=scale;o.data.materials.append(mat);return o
def actor(name,loc,yaw=0):
 before=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=str(root/'assets/actors'/f'{name}.glb'))
 parts=set(bpy.data.objects)-before
 holder=bpy.data.objects.new(name+'Display',None);scene.collection.objects.link(holder)
 for part in parts:
  if part.parent not in parts:part.parent=holder
 holder.location=loc;holder.rotation_euler.z=yaw
 return holder
# Preserve ingame relative dimensions; a tiny pedestrian and a long articulated
# rail vehicle belong in the same original model scale.
asphalt=material("Blue charcoal asphalt",(.075,.088,.095));paving=material("Warm limestone sidewalk",(.40,.39,.32))
stripe=material("Cream road marking",(.78,.72,.54));base=material("Background",(.18,.23,.25))
cube("Backdrop",(0,0,-.11),(200,200,.10),base)
cube("Street",(0,-.03,-.027),(2.75,.84,.05),asphalt)
cube("Pavement",(0,-.67,.013),(2.75,.39,.06),paving)
cube("Transit plaza",(0,.64,.013),(2.75,.42,.06),paving)
for i in range(9):
 cube("Lane stripe",(-1.2+i*.30,-.02,.005),(.14,.018,.006),stripe)
for i in range(10):
 cube("Paving joint",(-1.31+i*.29,-.67,.045),(.005,.39,.001),asphalt)
actor("compact_car",(-.92,-.27,0),math.pi/2)
actor("transit_bus",(-.20,.23,0),-math.pi/2)
actor("cargo_truck",(.65,-.27,0),math.pi/2)
for i in range(4):actor(f"pedestrian_{i+1:02}",(-.7+i*.43,-.65,.045),math.pi/2+(i%2)*math.pi)
rail=material("Rail steel",(.30,.34,.37));sleepers=material("Rail sleepers",(.17,.14,.11))
for i in range(23):cube("Rail sleeper",(-1.32+i*.12,.70,.050),(.045,.32,.012),sleepers)
for side in (-1,1):cube("Rail", (0,.70+side*.095,.061),(2.75,.014,.014),rail)
actor("passenger_rail",(-.51,.70,.065),math.pi/2)
actor("freight_rail",(.72,.70,.065),math.pi/2)
# Aircraft and ship are separate scale-accurate original exports, omitted from
# street portrait because they do not belong on an urban road.
def area(name,loc,power,size,color):
 bpy.ops.object.light_add(type="AREA",location=loc);o=bpy.context.object;o.name=name;o.data.energy=power;o.data.shape="DISK";o.data.size=size;o.data.color=color;o.rotation_euler=(-o.location).to_track_quat("-Z","Y").to_euler()
area("Soft sunlight",(-3,-4,5),400,5,(1,.89,.72))
area("Blue fill",(3,1,3),130,4,(.64,.82,1))
bpy.ops.object.camera_add(location=(2.7,-4.1,3.0));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.09))-cam.location).to_track_quat("-Z","Y").to_euler();cam.data.type="ORTHO";cam.data.ortho_scale=3.45;scene.camera=cam
scene.render.engine="CYCLES";scene.cycles.samples=96;scene.cycles.use_denoising=False
scene.render.resolution_x=1800;scene.render.resolution_y=1200;scene.render.resolution_percentage=100
scene.world.use_nodes=True;scene.world.node_tree.nodes["Background"].inputs["Color"].default_value=(.50,.59,.72,1);scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value=.28
scene.render.threads_mode="FIXED";scene.render.threads=3
scene.view_settings.view_transform="AgX";scene.render.image_settings.file_format="PNG"
scene.render.filepath=str(root/'assets/Living_Street_Actors_Preview.png')
bpy.ops.render.render(write_still=True)
