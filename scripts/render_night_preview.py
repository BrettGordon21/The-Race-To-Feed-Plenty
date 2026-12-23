"""An offline twilight view of original Godot-exported geometry and emissive windows."""
import bpy, os
from pathlib import Path
from mathutils import Vector
root=Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=os.environ['RACE_PREVIEW_OUTPUT'])
scene=bpy.context.scene
for o in list(scene.objects):
 if o.type in {'CAMERA','LIGHT'}:bpy.data.objects.remove(o,do_unlink=True)
camera_pos=Vector((4.8,3.15,1.48))
bpy.ops.object.camera_add(location=camera_pos);cam=bpy.context.object
cam.rotation_euler=(Vector((-4.8,3.25,1.0))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='PERSP';cam.data.lens=25;scene.camera=cam
lamps=[o.matrix_world.translation.copy() for o in scene.objects if o.type=='MESH' and o.name.startswith('StreetLamp')]
for p in sorted(lamps,key=lambda x:(x-camera_pos).length)[:32]:
 data=bpy.data.lights.new('Street light','POINT');data.energy=3.4;data.color=(1,.76,.44);data.shadow_soft_size=.13
 lamp=bpy.data.objects.new('Street illumination',data);scene.collection.objects.link(lamp);lamp.location=p+Vector((0,0,-.04))
bpy.ops.object.light_add(type='AREA',location=(1,-6,16));moon=bpy.context.object;moon.data.energy=380;moon.data.shape='DISK';moon.data.size=15
moon.data.color=(.44,.59,1);moon.rotation_euler=(Vector((0,0,0))-moon.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.light_add(type='SUN',location=(0,0,20));sun=bpy.context.object;sun.rotation_euler=(.65,-.50,-.3);sun.data.color=(.50,.67,1);sun.data.energy=.12
scene.world.use_nodes=True
bg=scene.world.node_tree.nodes.get('Background');bg.inputs['Color'].default_value=(.018,.040,.10,1);bg.inputs['Strength'].default_value=.42
scene.render.engine='CYCLES';scene.cycles.samples=64;scene.cycles.use_denoising=False
scene.render.threads_mode='FIXED';scene.render.threads=2
scene.render.resolution_x=1600;scene.render.resolution_y=1000;scene.render.resolution_percentage=100
scene.view_settings.view_transform='AgX';scene.view_settings.exposure=.25
scene.render.image_settings.file_format='PNG';scene.render.filepath=str(root/'assets'/'Night_District_Preview.png')
bpy.ops.render.render(write_still=True)
