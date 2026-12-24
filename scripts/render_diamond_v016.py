"""Render exported Godot terrain and original 3D geometry in Blender for an offline preview."""
import bpy, os
from pathlib import Path
from mathutils import Vector
base=Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
path=os.environ.get("RACE_PREVIEW_OUTPUT","/tmp/diamond16.glb")
# Blender 4.3 predates the glTF visibility extension. Drop hidden
# nodes from this offline copy and keep the exported source intact.
import json,struct
raw=Path(path).read_bytes()
size=struct.unpack_from('<I',raw,12)[0]
doc=json.loads(raw[20:20+size])
hidden=set()
for i,node in enumerate(doc['nodes']):
    visible=node.get('extensions',{}).pop('KHR_node_visibility',{}).get('visible',True)
    if not visible:hidden.add(i)
for node in doc['nodes']:
    if 'children' in node:node['children']=[i for i in node['children'] if i not in hidden]
for k in ('extensionsRequired','extensionsUsed'):
    if k in doc:doc[k]=[item for item in doc[k] if item!='KHR_node_visibility']
chunk=json.dumps(doc).encode()
chunk+=b' '*(-len(chunk)%4)
tail=raw[20+size:]
path='/tmp/diamond16_compat.glb'
Path(path).write_bytes(struct.pack('<4sIIII',b'glTF',2,20+len(chunk)+len(tail),len(chunk),0x4e4f534a)+chunk+tail)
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
bpy.ops.object.camera_add(location=(6.2,-10.8,11.5));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.32))-cam.location).to_track_quat("-Z","Y").to_euler();cam.data.type="PERSP";cam.data.lens=40
scene.camera=cam
scene.render.engine="CYCLES";scene.cycles.samples=18;scene.cycles.use_denoising=False
scene.render.resolution_x=1120;scene.render.resolution_y=700;scene.render.resolution_percentage=100
scene.world.use_nodes=True
nodes=scene.world.node_tree.nodes;links=scene.world.node_tree.links
background=nodes.get("Background")
sky=nodes.new("ShaderNodeTexSky");sky.sky_type="NISHITA";sky.sun_elevation=.75;sky.sun_rotation=2.1;sky.altitude=.3;sky.air_density=1.1;sky.dust_density=1.1
links.new(sky.outputs["Color"],background.inputs["Color"]);background.inputs["Strength"].default_value=.04
scene.render.threads_mode="FIXED";scene.render.threads=2
scene.view_settings.view_transform="AgX"
scene.view_settings.exposure=-.45
scene.render.image_settings.file_format="PNG"
scene.render.filepath=os.getenv("V016_RENDER","/tmp/diamond16.png")
bpy.ops.render.render(write_still=True)
