"""Render exported Godot terrain and original 3D geometry in Blender for an offline preview."""
import bpy, os
from pathlib import Path
from mathutils import Vector
base=Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
path=os.environ.get("RACE_PREVIEW_OUTPUT","/tmp/race_020_region.glb")
bpy.ops.import_scene.gltf(filepath=path)
scene=bpy.context.scene
# Frame the developed portion of the map, with the actual terrain/asset geometry.
for o in list(scene.objects):
 if o.type in {"CAMERA","LIGHT"}:bpy.data.objects.remove(o,do_unlink=True)
def area(name,loc,power,size,color):
 bpy.ops.object.light_add(type="AREA",location=loc);o=bpy.context.object;o.name=name;o.data.energy=power;o.data.shape="DISK";o.data.size=size;o.data.color=color;o.rotation_euler=(Vector((0,0,0))-o.location).to_track_quat("-Z","Y").to_euler()
area("Warm key",(-14,-17,34),3800,16,(1,.93,.77))
area("Cool fill",(15,3,22),2100,14,(.72,.86,1))
bpy.ops.object.light_add(type="SUN",location=(0,0,20));s=bpy.context.object;s.rotation_euler=(.58,-.45,-.3);s.data.energy=1.7;s.data.angle=.20
bpy.ops.object.camera_add(location=(4.8,3.15,1.48));cam=bpy.context.object;cam.rotation_euler=(Vector((-4.8,3.25,1.0))-cam.location).to_track_quat("-Z","Y").to_euler();cam.data.type="PERSP";cam.data.lens=25
scene.camera=cam
scene.render.engine="CYCLES";scene.cycles.samples=72;scene.cycles.use_denoising=False
scene.render.resolution_x=1600;scene.render.resolution_y=1000;scene.render.resolution_percentage=100
scene.world.use_nodes=True
nodes=scene.world.node_tree.nodes;links=scene.world.node_tree.links
background=nodes.get("Background")
sky=nodes.new("ShaderNodeTexSky");sky.sky_type="NISHITA";sky.sun_elevation=.75;sky.sun_rotation=2.1;sky.altitude=.3;sky.air_density=1.1;sky.dust_density=1.1
links.new(sky.outputs["Color"],background.inputs["Color"]);background.inputs["Strength"].default_value=.04
scene.render.threads_mode="FIXED";scene.render.threads=3
scene.view_settings.view_transform="AgX"
scene.view_settings.exposure=-.45
scene.render.image_settings.file_format="PNG"
scene.render.filepath=str(base/"assets"/"Street_District_Preview.png")
bpy.ops.render.render(write_still=True)
