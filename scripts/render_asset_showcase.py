"""Run with Blender: blender -b -t 8 -P scripts/render_asset_showcase.py"""
import bpy, math
from mathutils import Vector
from pathlib import Path
base=Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
def material(name,c):
    m=bpy.data.materials.new(name);m.diffuse_color=(*c,1);return m
floor=material("Slate green",(.055,.105,.115))
plinth=material("Limestone",(.25,.31,.29))
def cube(name,location,scale,mat):
    bpy.ops.mesh.primitive_cube_add(size=1,location=location)
    o=bpy.context.object;o.name=name;o.dimensions=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(mat)
    return o
cube("Backdrop",(0,0,-.35),(30,30,.5),floor)
names=["res_low","res_mid","res_tower","res_lux","wheat","produce","forest","iron","steel","nuclear","wind","solar","waterworks","recycle","port","metro"]
for i,n in enumerate(names):
    x=(i%4-1.5)*3.05;y=(1.5-i//4)*3.05
    cube("Tile "+n,(x,y,-.045),(2.55,2.55,.12),plinth)
    before=set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(base/"assets/3d"/(n+".glb")))
    objects=set(bpy.data.objects)-before
    for o in objects:
        if not o.parent:o.location+=Vector((x,y,.06))
def area(name,loc,power,size,color):
    bpy.ops.object.light_add(type="AREA",location=loc)
    l=bpy.context.object;l.name=name;l.data.energy=power;l.data.shape="DISK";l.data.size=size;l.data.color=color
    l.rotation_euler=(Vector((0,0,0))-l.location).to_track_quat("-Z","Y").to_euler()
area("Key",(-8,-10,17),2400,10,(1,.90,.76))
area("Fill",(10,-2,10),1800,9,(.70,.86,1))
area("Rim",(0,11,13),2100,8,(1,.94,.84))
bpy.ops.object.camera_add(location=(14,-17,21))
cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,.1))-cam.location).to_track_quat("-Z","Y").to_euler();cam.data.type="ORTHO";cam.data.ortho_scale=19.5
sc=bpy.context.scene;sc.camera=cam
sc.render.engine="CYCLES";sc.cycles.samples=48;sc.cycles.use_denoising=False
sc.render.resolution_x=1400;sc.render.resolution_y=1050;sc.render.resolution_percentage=100
sc.world.color=(.22,.28,.31)
sc.view_settings.view_transform="AgX"
sc.render.image_settings.file_format="PNG"
sc.render.filepath=str(base/"assets"/"Asset_Showcase.png")
bpy.ops.render.render(write_still=True)
