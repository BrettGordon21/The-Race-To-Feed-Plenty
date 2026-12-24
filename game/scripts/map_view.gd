class_name RegionalMap
extends Node3D
const Annex=preload("res://scripts/annex.gd")
var annex_root:Node3D
var annex_stamp=""
signal block_selected(number:int)
signal parcel_clicked(p:Vector2i)
signal parcel_hovered(p:Vector2i)
var sim:Civilization
const DistrictModels=preload("res://scripts/district_models.gd")
const Interchange=preload("res://scripts/interchange.gd")
const Highway=preload("res://scripts/highway_geometry.gd")
var region=0
var camera:Camera3D
var map_root:Node3D
var site_root:Node3D
var site_batch_root:Node3D
var batched_originals:Array=[]
var batched_instance_count:int=0
var batched_group_count:int=0
var foliage_root:Node3D
var transport_root:Node3D
var overlay_root:Node3D
var selector:MeshInstance3D
var zoom=44.0
var fingerprint=""
var rendered_region=-1
var rendered_quality=-1
var site_nodes:Dictionary={}
var site_signatures:Dictionary={}
var foliage_signature=""
var transport_visual_signature=""
var scheduled_freight=false
var last_rebuilt_parcels=0
var target=Vector3.ZERO
var yaw=.78
var pitch=.80
var selected=Vector2i(-1,-1)
var overlay="Terrain"
var building_mode=false
var height_grid:Dictionary={}
var noise=FastNoiseLite.new()
var detail_noise=FastNoiseLite.new()
var environment:Environment
var sun:DirectionalLight3D
var water_material:ShaderMaterial
var terrain_material:ShaderMaterial
var terrain_cache:Dictionary={}
var depth_cache:Dictionary={}
var terrain_cache_hits=0
var sky_material:ShaderMaterial
var cached_terrain_order:Array=[]
var signal_lamps:Array=[]
var last_signal_phase=-1
var visual_signals:Dictionary={}
var signal_clock=0.0
var signal_evaluation=0.0
var rain_root:MultiMeshInstance3D
var rain_clock=0.0
var rain_seed:Array=[]
var night_light_pool:Array=[]
var visible_lamps:Array=[]
var lamp_refresh=0.0
var visual_clock=.28
var vehicles:Array=[]
var road_graph:Dictionary={}
var vehicle_serial:int=0
var street_motion_time:float=0.0
var foliage_wind:Array=[]
var vegetation_material:ShaderMaterial
var plume_root:MultiMeshInstance3D
var plume_sources:Array=[]
var plume_clock:float=0.0
var last_plume_refresh:float=0.0
const MAX_PLUME_PARTICLES:int=144
var weather_amount:float=0.0
var weather_target:float=0.0
var last_weather_region:int=-1
const MAX_ROAD_AGENTS:int=100
const MAX_PEDESTRIANS:int=95
const MAX_TRANSIT_AGENTS:int=32
var road_count:int=0
var pedestrian_count:int=0
var transit_count:int=0
var rotors:Array=[]
var dragging=false
const Models=preload("res://scripts/asset_registry.gd")
var controls=preload("res://scripts/camera_controller.gd").new()
var last=Vector2.ZERO
var quality=1
var animate=true
var daylight=true
var last_sky_amount=-1.0
var street_perspective=false
const TILE=2.0

func setup(model:Civilization):
	sim=model
	var world=WorldEnvironment.new()
	environment=Environment.new()
	environment.background_mode=Environment.BG_SKY
	var sky=Sky.new()
	var sky_shader=Shader.new()
	sky_shader.code="""shader_type sky;
uniform float daylight=1.0;
uniform float cloudiness=.28;
uniform float cloud_motion=1.0;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.0),f.x),f.y);}
void sky(){vec3 dir=normalize(EYEDIR);float y=max(0.0,dir.y);vec3 top=mix(vec3(.025,.06,.135),vec3(.20,.43,.70),daylight);vec3 horizon=mix(vec3(.15,.22,.32),vec3(.75,.85,.93),daylight);vec3 col=mix(horizon,top,pow(y,.55));
 vec2 uv=dir.xz/max(.10,dir.y+.13)*2.6+vec2(TIME*.008*cloud_motion,TIME*.004*cloud_motion);float f=n(uv)*.56+n(uv*2.05)*.27+n(uv*4.1)*.12+n(uv*8.2)*.05;float clouds=smoothstep(.70-cloudiness*.27,.88-cloudiness*.27,f)*smoothstep(.015,.20,y);vec3 cloud=mix(vec3(.12,.17,.24),vec3(.92,.94,.96),daylight)*(.72+.28*f);col=mix(col,cloud,clouds*.91);float sun=max(0.0,dot(dir,LIGHT0_DIRECTION));col+=vec3(1.0,.76,.43)*pow(sun,140.0)*daylight*.9*(1.0-clouds);if(dir.y<0.0)col=mix(horizon,vec3(.20,.24,.25),min(1.0,-dir.y*3.0));COLOR=col;}
"""
	sky_material=ShaderMaterial.new();sky_material.shader=sky_shader
	sky.sky_material=sky_material
	environment.sky=sky
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("dce4ec")
	environment.ambient_light_energy=.64
	world.environment=environment
	add_child(world)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-48,-42,0)
	sun.light_energy=1.18
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=100
	sun.light_angular_distance=1.4
	add_child(sun)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.current=true
	camera.near=.1
	camera.far=250
	add_child(camera)
	position_camera()
	map_root=Node3D.new()
	add_child(map_root)
	annex_root=Node3D.new()
	add_child(annex_root)
	site_root=Node3D.new()
	add_child(site_root)
	site_batch_root=Node3D.new()
	add_child(site_batch_root)
	foliage_root=Node3D.new()
	add_child(foliage_root)
	transport_root=Node3D.new()
	add_child(transport_root)
	overlay_root=Node3D.new()
	add_child(overlay_root)
	selector=AssetFoundry.box(self,Vector3(1.96,.025,1.96),Vector3.ZERO,Color("d8ab48"))
	var sm=StandardMaterial3D.new()
	sm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color=Color(.93,.72,.20,.35)
	sm.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	selector.material_override=sm
	selector.visible=false
	show_region(0)

func position_camera():
	camera.size=zoom
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE if street_perspective else Camera3D.PROJECTION_ORTHOGONAL
	camera.fov=58
	var distance=zoom*1.10 if street_perspective else 68.0
	camera.position=target+Vector3(sin(yaw)*distance*cos(pitch),distance*sin(pitch),cos(yaw)*distance*cos(pitch))
	camera.look_at_from_position(camera.position,target,Vector3.UP)

func zoom_at(pixel:Vector2,factor:float):
	controls.stop()
	var plane=Plane(Vector3.UP,target.y)
	var before=plane.intersects_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel))
	var power=controls.options.zoom*(-1 if controls.options.invert_zoom else 1)
	change_zoom(pow(clampf(factor,.25,4),power))
	var after=plane.intersects_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel))
	if before!=null and after!=null and before.distance_to(target)<100:
		target+=before-after
		clamp_target()

func clamp_target():
	target.x=clampf(target.x,-26,62 if sim.regions[region].has("district") else 26)
	target.z=clampf(target.z,-26,26)
	position_camera()

func change_zoom(factor:float):
	controls.transition.clear()
	zoom=clampf(zoom*factor,2.4,64)
	position_camera()

func fit():
	target=Vector3.ZERO
	street_perspective=false
	zoom=44
	pitch=.80
	position_camera()

func camera_level(mode:int):
	street_perspective=mode==2
	match mode:
		0: zoom=44;pitch=.80
		1: zoom=16;pitch=.67
		2: zoom=4.4;pitch=.25
	if selected.x>=0 and mode>0: target=map_position(selected)
	position_camera()

func pan_by(delta:Vector2):
	var right=camera.global_transform.basis.x
	var forward=camera.global_transform.basis.y
	right.y=0;forward.y=0
	var scale_per_pixel=zoom/maxf(1,get_viewport().size.y)
	target-=right.normalized()*delta.x*scale_per_pixel
	target+=forward.normalized()*delta.y*scale_per_pixel/maxf(.35,sin(pitch))
	clamp_target()

func map_position(p:Vector2i)->Vector3:
	return Vector3((p.x-9.5)*TILE,height_grid.get(sim.key(p),0.0),(p.y-9.5)*TILE)

func clear_children(node:Node):
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()

func sample_center(x:int,z:int)->float:
	return float(height_grid.get(sim.key(Vector2i(clampi(x,0,19),clampi(z,0,19))),.10))

func height_at(x:float,z:float)->float:
	var ix=x/TILE+9.5
	var iz=z/TILE+9.5
	var ax=floori(ix);var az=floori(iz)
	var h=lerpf(lerpf(sample_center(ax,az),sample_center(ax+1,az),smoothstep(0,1,ix-ax)),lerpf(sample_center(ax,az+1),sample_center(ax+1,az+1),smoothstep(0,1,ix-ax)),smoothstep(0,1,iz-az))
	return h+detail_noise.get_noise_2d(x*2.4,z*2.4)*.047

func create_heights():
	height_grid.clear()
	noise.seed=23199+region*159
	noise.frequency=.068
	noise.fractal_octaves=4
	detail_noise.seed=noise.seed+412
	detail_noise.frequency=.23
	for z in range(20):
		for x in range(20):
			var p=Vector2i(x,z)
			var terrain=sim.terrain(region,p)
			var n=noise.get_noise_2d(x*3,z*3)
			var h=.27+n*.29
			if sim.geography[region].terrain=="forest": h+=.17
			if terrain=="water": h=-.65-absf(n)*.28
			elif terrain=="ridge": h=1.45+absf(n)*3.9
			elif sim.shore(region,p): h=.13+n*.04
			height_grid[sim.key(p)]=h

func terrain_color(x:float,z:float,h:float)->Color:
	var geo=sim.geography[region]
	var n=noise.get_noise_2d(x*2.1+37,z*2.1)
	var d=detail_noise.get_noise_2d(x*4,z*4)
	var lo=Color("49633b")
	var hi=Color("8f9b60")
	match geo.terrain:
		"forest": lo=Color("304f39");hi=Color("698850")
		"plains": lo=Color("688542");hi=Color("a8aa64")
		"desert": lo=Color("967a49");hi=Color("c1a06a")
		"mountain": lo=Color("5c7050");hi=Color("999581")
	var c=lo.lerp(hi,clampf(.5+n*.8+d*.16,0,1))
	if h<.13: c=c.lerp(Color("cfb680"),clampf((.13-h)*5.3,0,1))
	if h>1.1: c=c.lerp(Color("797b73"),clampf((h-1.1)*.52,0,1))
	return c.srgb_to_linear()

func create_land():
	# High resolution smooth indexed terrain: each sample is evaluated only once.
	# The old grid evaluated each triangle corner independently.
	var cache_key=str(region)+":"+str(quality==0)+":"+str(sim.regions[region].get("land_rights",{}).keys())
	var mesh:ArrayMesh
	if terrain_cache.has(cache_key):
		mesh=terrain_cache[cache_key];terrain_cache_hits+=1
		cached_terrain_order.erase(cache_key);cached_terrain_order.append(cache_key)
	else:
		var steps=160 if quality>0 else 96
		var stride=steps+1;var step=40.0/steps
		var vertices=PackedVector3Array();var normals=PackedVector3Array();var colors=PackedColorArray();var indices=PackedInt32Array()
		vertices.resize(stride*stride);normals.resize(stride*stride);colors.resize(stride*stride);indices.resize(steps*steps*6)
		for z in range(stride):
			for x in range(stride):
				var px=-20+x*step;var pz=-20+z*step
				var h=height_at(px,pz);var i=z*stride+x
				vertices[i]=Vector3(px,h,pz);colors[i]=terrain_color(px,pz,h)
		for z in range(stride):
			for x in range(stride):
				var i=z*stride+x
				var left=vertices[z*stride+maxi(0,x-1)].y;var right=vertices[z*stride+mini(steps,x+1)].y
				var up=vertices[maxi(0,z-1)*stride+x].y;var down=vertices[mini(steps,z+1)*stride+x].y
				normals[i]=Vector3((left-right)/(2*step),1,(up-down)/(2*step)).normalized()
				var slope=1-normals[i].y
				colors[i]=colors[i].lerp(Color("929183").srgb_to_linear(),clampf(slope*2.5,0,.65))
		var cursor=0
		for z in range(steps):
			for x in range(steps):
				var i=z*stride+x
				for n in [i,i+1,i+stride,i+1,i+stride+1,i+stride]:
					indices[cursor]=n;cursor+=1
		var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_INDEX]=indices
		mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		terrain_cache[cache_key]=mesh;cached_terrain_order.append(cache_key)
		if cached_terrain_order.size()>8:terrain_cache.erase(cached_terrain_order.pop_front())
	var terrain=MeshInstance3D.new();terrain.mesh=mesh
	var shader=Shader.new()
	shader.code="""shader_type spatial;
render_mode cull_disabled;
uniform float illumination=1.0;
uniform float season=0.0;
uniform float wetness=0.0;
uniform float snow=0.0;
uniform float drought=0.0;
uniform float flood=0.0;
uniform float cloud_phase=0.0;
uniform float cloud_strength=0.0;
varying vec3 wp;
varying vec3 wn;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){float micro=hash(floor(wp.xz*115.0));float broad=hash(floor(wp.xz*11.0));float flecks=hash(floor(wp.xz*39.0));float patch=sin(wp.x*1.17+sin(wp.z*.93))*sin(wp.z*1.42+sin(wp.x*.77));float light=.91+.09*abs(dot(normalize(wn),normalize(vec3(-.35,.8,.42))));vec3 vegetation=mix(COLOR.rgb,COLOR.rgb*vec3(1.12,.88,.64),season*.23);vegetation=mix(vegetation,vec3(.43,.28,.105),drought*.75);
vegetation=mix(vegetation,vec3(.73,.83,.91),snow*smoothstep(.35,.90,wn.y)*(.72+.28*patch));
float inundation=flood*(1.0-smoothstep(.02,.42,wp.y+patch*.05));
vegetation=mix(vegetation,vec3(.06,.19,.23),inundation);
float clouds=sin(wp.x*.39+cloud_phase)+cos(wp.z*.41+sin(wp.x*.28)+cloud_phase*.7);
light*=1.0-cloud_strength*smoothstep(.24,1.7,clouds);
vec3 linear_color=clamp(vegetation*(.80+.13*micro+.10*broad+.07*flecks+.07*patch)*light*illumination,vec3(0.0),vec3(1.0));ALBEDO=OUTPUT_IS_SRGB?pow(linear_color,vec3(.454545)):linear_color;ALBEDO*=1.0-.20*wetness;ROUGHNESS=mix(.97,.57,wetness);NORMAL_MAP=vec3(.5+(micro-.5)*.07,.5+(flecks-.5)*.07,1.0);}"""
	var m=ShaderMaterial.new()
	m.shader=shader
	terrain_material=m
	terrain.material_override=m
	map_root.add_child(terrain)
	var water=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(40,40)
	water.mesh=plane
	water.position.y=-.12
	var ws=Shader.new()
	ws.code="""shader_type spatial;
render_mode cull_disabled;
uniform float waves=1.0;
uniform float wind=0.0;
uniform sampler2D bathymetry:filter_linear,repeat_disable;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 uv=(wp.xz+vec2(20.0))/40.0;
 float depth=clamp((.136-texture(bathymetry,uv).r)*12.0,0.0,1.0);
 float t=TIME*waves*(1.0+wind*.7);
 float a=sin(wp.x*6.4+wp.z*2.7+t*.85);
 float b=sin(wp.z*8.1-wp.x*3.1+t*.65);
 float c=sin(wp.x*13.0+wp.z*10.0-t*1.9);
 float swell=sin(wp.x*1.8+wp.z*2.3-t*.45);
 float ripple=pow(max(0.0,a*b),8.0)*(.7+.3*c);
 float foam=(1.0-smoothstep(.025,.24,depth))*smoothstep(.27,.75,a*.32+b*.23+swell*.22+.35);
 float fresnel=pow(1.0-clamp(abs(dot(normalize(NORMAL),normalize(VIEW))),0.0,1.0),3.0);
 ALBEDO=mix(vec3(.20,.53,.52),vec3(.035,.18,.29),depth)+vec3(.42,.45,.40)*foam+vec3(.11,.14,.15)*ripple+vec3(.12,.18,.21)*fresnel;
 ROUGHNESS=.12+.16*depth+.13*wind; METALLIC=.08;
 NORMAL_MAP=vec3(.5+.11*a+.035*c+.045*swell,.5+.11*b-.035*c+.035*swell,1.0);
}
"""
	water_material=ShaderMaterial.new()
	water_material.shader=ws
	water_material.set_shader_parameter("waves",1.0 if animate else 0.0)
	if not depth_cache.has(region):
		var depths=Image.create(128,128,false,Image.FORMAT_R8)
		for z in range(128):
			for x in range(128):
				var h=height_at(-20+40*float(x)/127,-20+40*float(z)/127)
				depths.set_pixel(x,z,Color(clampf((h+.8)/5,0,1),0,0))
		depth_cache[region]=ImageTexture.create_from_image(depths)
	water_material.set_shader_parameter("bathymetry",depth_cache[region])
	water_material.set_shader_parameter("waves",1.0 if animate else 0.0)
	water.material_override=water_material
	map_root.add_child(water)
	AssetFoundry.box(map_root,Vector3(40,.65,40),Vector3(0,-1.04,0),Color("46544a"))

func show_region(index:int):
	region=index
	rendered_region=-1
	selected=Vector2i(-1,-1)
	selector.visible=false
	clear_children(map_root)
	fingerprint=""
	create_heights()
	create_land()
	refresh_sites()

func make_instances(parent:Node3D,mesh:Mesh,items:Array,color:Color)->MultiMeshInstance3D:
	if items.is_empty(): return null
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=mesh
	mm.instance_count=items.size()
	for i in range(items.size()):
		mm.set_instance_transform(i,items[i][0])
		mm.set_instance_color(i,items[i][1])
	var node=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.set_meta("source_instances",items)
	node.set_meta("source_mesh",mesh)
	var m=StandardMaterial3D.new()
	m.albedo_color=color
	m.vertex_color_use_as_albedo=true
	m.roughness=.96
	node.material_override=m
	parent.add_child(node)
	return node

# Create irregular canopy geometry once and instance it at regional scale.
func canopy_mesh()->ArrayMesh:
	var source=SphereMesh.new()
	source.radius=.5;source.height=1;source.radial_segments=18;source.rings=10
	var arrays=source.get_mesh_arrays()
	var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var organic=FastNoiseLite.new();organic.seed=337;organic.frequency=5.2
	for i in range(vertices.size()):
		var p=vertices[i]
		var variation=organic.get_noise_3d(p.x*3,p.y*3,p.z*3)
		vertices[i]=p*(1.0+variation*.35)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	var result=ArrayMesh.new();result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result

func palm_mesh()->ArrayMesh:
	var surf=SurfaceTool.new();surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(7):
		var a=float(i)*TAU/7.0
		var direction=Vector3(cos(a),0,sin(a));var side=Vector3(-sin(a),0,cos(a))
		var start=Vector3(0,.10,0);var mid=direction*.50+Vector3(0,.18,0);var tip=direction*.92+Vector3(0,-.17,0)
		for pts in [[start,mid+side*.12,mid],[start,mid,mid-side*.12],[mid+side*.12,tip,mid],[mid,tip,mid-side*.12]]:
			for v in pts:surf.add_vertex(v)
	surf.generate_normals();return surf.commit()

func populate_foliage():
	clear_children(foliage_root)
	foliage_wind.clear()
	var r=sim.regions[region]
	var geo=sim.geography[region]
	var rng=RandomNumberGenerator.new()
	rng.seed=19331+region*113
	var trunks=[]
	var crowns=[]
	var conifers=[]
	var understory=[]
	var rocks=[]
	var palms=[]
	var density=3 if quality==0 else 8 if quality==2 else 5
	for z in range(20):
		for x in range(20):
			var p=Vector2i(x,z)
			if r.tiles.has(sim.key(p)) or sim.terrain(region,p)=="water": continue
			var center=map_position(p)
			var canopy=noise.get_noise_2d(x*7+100,z*7)
			var count=0 if geo.terrain=="desert" else density+5 if geo.terrain=="forest" else density+2 if canopy>.04 else 2
			for j in range(count):
				var px=center.x+rng.randf_range(-.85,.85);var pz=center.z+rng.randf_range(-.85,.85)
				var h=height_at(px,pz)
				if h<.10 or h>3.6: continue
				var sz=rng.randf_range(.55,1.18)
				var c=Color("385a38").lerp(Color("7e934d"),rng.randf())
				if geo.terrain=="coastal" and h<.30 and rng.randf()<.48:
					trunks.append([Transform3D(Basis.from_scale(Vector3(.028*sz,.65*sz,.028*sz)),Vector3(px,h+.325*sz,pz)),Color("897357")])
					palms.append([Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(.42,.40,.42)*sz),Vector3(px,h+.67*sz,pz)),Color("547b46").lerp(Color("8da65f"),rng.randf())])
					continue
				trunks.append([Transform3D(Basis.from_scale(Vector3(.036*sz,.34*sz,.036*sz)),Vector3(px,h+.17*sz,pz)),Color("755c3f")])
				var cv=Vector3(px,h+.42*sz,pz)
				if geo.terrain in ["forest","mountain"] or rng.randf()<.20:
					conifers.append([Transform3D(Basis.from_scale(Vector3(.30*sz,.62*sz,.30*sz)),cv+Vector3(0,.10*sz,0)),c.darkened(.13)])
					conifers.append([Transform3D(Basis.from_scale(Vector3(.22*sz,.45*sz,.22*sz)),cv+Vector3(0,.29*sz,0)),c])
				else:
					crowns.append([Transform3D(Basis.from_scale(Vector3(.37*sz,.40*sz,.34*sz)),cv),c])
					crowns.append([Transform3D(Basis.from_scale(Vector3(.27*sz,.30*sz,.23*sz)),cv+Vector3(.11,.07,.02)*sz),c.lightened(.08)])
					crowns.append([Transform3D(Basis.from_scale(Vector3(.23*sz,.25*sz,.28*sz)),cv+Vector3(-.10,.045,.09)*sz),c.darkened(.11)])
			if geo.terrain!="desert" and canopy>-.18 and quality>0:
				for j in range(3):
					var px=center.x+rng.randf_range(-.9,.9);var pz=center.z+rng.randf_range(-.9,.9)
					var h=height_at(px,pz)
					if h>.15:
						var sz=rng.randf_range(.08,.18)
						understory.append([Transform3D(Basis.from_scale(Vector3(sz*1.7,sz*.8,sz*1.4)),Vector3(px,h+sz*.20,pz)),Color("708650").lerp(Color("4a6748"),rng.randf())])
			if geo.terrain in ["desert","mountain"] and rng.randf()<.32:
				var sz=rng.randf_range(.12,.34)
				rocks.append([Transform3D(Basis.from_scale(Vector3(sz,sz*.55,sz*.8)),center+Vector3(0,.025,0)),Color("9a927c")])
	var trunk=CylinderMesh.new();trunk.top_radius=.5;trunk.bottom_radius=.5;trunk.height=1;trunk.radial_segments=5
	var crown=canopy_mesh()
	var cone=CylinderMesh.new();cone.top_radius=0;cone.bottom_radius=.5;cone.height=1;cone.radial_segments=10
	make_instances(foliage_root,trunk,trunks,Color.WHITE)
	var broadleaf=make_instances(foliage_root,crown,crowns,Color.WHITE)
	var pine=make_instances(foliage_root,cone,conifers,Color.WHITE)
	make_instances(foliage_root,crown,rocks,Color.WHITE)
	var lower=make_instances(foliage_root,crown,understory,Color.WHITE)
	var palm=make_instances(foliage_root,palm_mesh(),palms,Color.WHITE)
	if quality>0:
		if not is_instance_valid(vegetation_material):
			var shader=Shader.new()
			shader.code="""shader_type spatial;
render_mode cull_disabled;
uniform float breeze=.15;
uniform float clock=0.0;
uniform float autumn=0.0;
varying vec3 world_pos;
void vertex(){
 vec3 origin=MODEL_MATRIX[3].xyz;
 float tip=smoothstep(-.35,.65,VERTEX.y);
 float gust=sin(clock*1.9+origin.x*.71+origin.z*.53)+.34*sin(clock*3.8+origin.x*1.7);
 VERTEX.x+=tip*gust*.095*breeze;
 VERTEX.z+=tip*sin(clock*1.4+origin.z*.9)*.055*breeze;
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
 float granular=sin(world_pos.x*31.0+world_pos.z*15.0)*sin(world_pos.z*29.0+world_pos.y*51.0);
 ALBEDO=mix(COLOR.rgb,COLOR.rgb*vec3(1.17,.83,.60),autumn*.27)*(1.0+granular*.055);
 ROUGHNESS=.91;
}
"""
			vegetation_material=ShaderMaterial.new();vegetation_material.shader=shader
		for o in [broadleaf,pine,lower,palm]:
			if is_instance_valid(o):
				o.material_override=vegetation_material;foliage_wind.append(o)

# A road parcel is now formed from its connected arms, not a full asphalt
# square at every tile. Junctions have curbs, lane markings and signal heads.
func road_parcel(r:Dictionary,p:Vector2i)->Node3D:
	if sim.Roads.profile(r.tiles[sim.key(p)])>0:return Highway.junction(r,p,sim)
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if sim.Roads.profile(r.tiles.get(sim.key(p+d),{}))>0:return Highway.junction(r,p,sim)
	var node=Node3D.new()
	# Separate paved corners from the graded road corridor; a full flat
	# slab would intersect the sloping asphalt at junctions.
	for x in [-.61,.61]:
		for z in [-.61,.61]:
			AssetFoundry.surface_box(node,Vector3(.72,.054,.72),Vector3(x,.027,z),"paving")
	var directions=[]
	var road_approaches=[]
	for offset in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
		var other=r.tiles.get(sim.key(p+offset),{})
		if not other.is_empty() and (other.remaining<=0 or other.get("upgrade_pending",false)):
			directions.append(offset)
			if other.id=="road":road_approaches.append(offset)
	if directions.is_empty():directions=[Vector2i(0,1),Vector2i(0,-1)]
	for dir in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
		if dir in directions:continue
		var u=Vector3(dir.x,0,dir.y)
		var closed=AssetFoundry.surface_box(node,Vector3(.50,.054,.72),u*.61+Vector3(0,.027,0),"paving")
		closed.basis=Basis.looking_at(u,Vector3.UP)
	AssetFoundry.surface_box(node,Vector3(.50,.045,.50),Vector3(0,.066,0),"asphalt")
	for dir in directions:
		var u=Vector3(dir.x,0,dir.y)
		var side=Vector3(-dir.y,0,dir.x)
		# Connected arms are one shared sloped mesh generated by build_transport.
		# Only local driveways have a flat arm on this parcel.
		if not dir in road_approaches:
			var arm=AssetFoundry.surface_box(node,Vector3(.48,.045,.79),u*.61+Vector3(0,.066,0),"asphalt")
			arm.basis=Basis.looking_at(u,Vector3.UP)
			for k in range(2):
				var line=AssetFoundry.box(node,Vector3(.019,.008,.13),u*(.40+k*.32)+Vector3(0,.094,0),Color("e0d09b"))
				line.basis=Basis.looking_at(u,Vector3.UP)
			for sign in [-1,1]:
				var curb=AssetFoundry.box(node,Vector3(.045,.035,.76),u*.61+side*.261*sign+Vector3(0,.087,0),Color("bfc0b0"))
				curb.basis=Basis.looking_at(u,Vector3.UP)
		if directions.size()>=3:
			for k in range(4):
				var mark=AssetFoundry.box(node,Vector3(.067,.007,.12),u*.187+side*(k-1.5)*.105+Vector3(0,.094,0),Color("e6e3d4"))
				mark.basis=Basis.looking_at(u,Vector3.UP)
			if quality>0 and road_approaches.size()>=3 and dir in road_approaches:
				var pole=u*.36+side*.35
				AssetFoundry.cyl(node,.013,.38,pole+Vector3(0,.24,0),Color("616b65"))
				var head=AssetFoundry.box(node,Vector3(.048,.13,.039),pole+Vector3(0,.43,0),Color("384242"))
				head.basis=Basis.looking_at(u,Vector3.UP)
				for j in range(3):
					var lamp=AssetFoundry.ball(node,.012,pole-u*.025+Vector3(0,.39+j*.04,0),[Color("49885e"),Color("a39652"),Color("af5c4e")][j])
					lamp.name="SignalLamp";lamp.set_meta("axis",0 if dir.x!=0 else 1);lamp.set_meta("lamp",j);lamp.set_meta("junction",sim.key(p))
	# Mature transit-oriented towns can have only one isolated road parcel.
	# Its real local circulation is represented by a loop, not a new model road.
	if road_approaches.is_empty():
		for step in range(24):
			var t0=float(step)*TAU/24;var t1=float(step+1)*TAU/24
			var a=Vector3(cos(t0)*.55,.066,sin(t0)*.55);var b=Vector3(cos(t1)*.55,.066,sin(t1)*.55)
			var ring=AssetFoundry.surface_box(node,Vector3(.25,.046,a.distance_to(b)+.024),(a+b)*.5,"asphalt")
			ring.basis=Basis.looking_at(b-a,Vector3.UP)
	# Painted pedestrian crossings, curbside lights and drainage grates.
	if quality>0:
		for dir in directions:
			var u=Vector3(dir.x,0,dir.y);var side=Vector3(-dir.y,0,dir.x)
			AssetFoundry.box(node,Vector3(.09,.009,.13),u*.79+side*.28+Vector3(0,.093,0),Color("535f61"))
			for n in range(3):
				AssetFoundry.box(node,Vector3(.05,.006,.007),u*.76+side*(.26+n*.018)+Vector3(0,.101,0),Color("939d9b"))
		for sign in [-1,1]:
			var light_pos=Vector3(sign*.42,.31,sign*.80)
			AssetFoundry.cyl(node,.014,.50,light_pos,Color("687477"))
			AssetFoundry.box(node,Vector3(.16,.035,.065),light_pos+Vector3(0,.24,-sign*.05),Color("9a9e91"))
			var lamp=AssetFoundry.box(node,Vector3(.10,.015,.038),light_pos+Vector3(0,.222,-sign*.05),Color("e6d7ac"))
			lamp.name="StreetLamp";lamp.material_override=AssetFoundry.lamp_material()
	# Landscaped corners separate pedestrians from the travel lanes.
	for x in [-.64,.64]:
		for z in [-.64,.64]:
			AssetFoundry.box(node,Vector3(.42,.03,.42),Vector3(x,.059,z),Color("7b9874"))
			if quality>0:AssetFoundry.tree(node,x,z,.54,Color("578258"))
	return node

func construction_stage(t:Dictionary)->int:
	return clampi(int(6*(1.0-float(t.remaining)/maxf(1,t.duration))),0,5)

func refresh_sites():
	var r=sim.regions[region]
	Annex.refresh(self,r)
	var layout=Interchange.active(sim,r)
	var reset_context=rendered_region!=region or rendered_quality!=quality
	var parts=PackedStringArray([str(region),str(quality)])
	var shipments=sim.outlook.throughput(region)
	var traffic_parts=PackedStringArray([str(region),str(quality),str(shipments>0)])
	var occupancy=PackedStringArray([str(region),str(quality)])
	var new_signatures={}
	for k in r.tiles:
		var t=r.tiles[k]
		var ready=t.remaining<=0 or t.get("upgrade_pending",false)
		var site_sig="%s:%d:%s:%s:%s:%s"%[t.id,t.level,str(t.remaining>0),str(t.get("upgrade_pending",false)),str(int(t.get("renewal_days",0))>0),str(t.condition<.55)]
		if t.remaining>0:site_sig+=":"+str(construction_stage(t))
		if t.id=="road" and ready:
			# Road geometry changes when a neighbor commissions or is demolished.
			for nk in sim.neighbor_keys.get(k,[]):
				var other=r.tiles.get(nk,{})
				site_sig+=":"+str(other.id)+str(sim.Roads.profile(other)) if not other.is_empty() and (other.remaining<=0 or other.get("upgrade_pending",false)) else ":-"
		site_sig+=":"+str(t.get("orientation",0))+":"+str(sim.Roads.profile(t))
		if t.id in ["res_low","res_mid","res_high","bank_branch","school","hospital"]:
			site_sig+=":"+str(sim.outlook.tier)
		if layout.members.has(k):site_sig+=":diamond"+layout.members[k]
		new_signatures[k]=site_sig
		parts.append(k+":"+site_sig)
		occupancy.append(k)
		traffic_parts.append(layout.members.get(k,"")+":"+k+":"+str(t.id)+":"+str(ready)+":"+str(sim.Roads.profile(t)))
	var modes=r.get("journey",{}).get("modes",{})
	traffic_parts.append(str(float(modes.get("air",0))>0)+str(float(modes.get("ship",0))>0)+str(modes.is_empty()))
	var foliage_sig="|".join(occupancy);var traffic_sig="|".join(traffic_parts)
	var sig="|".join(parts)+"|"+traffic_sig
	last_rebuilt_parcels=0
	if not reset_context and sig==fingerprint:
		update_overlay(overlay)
		return
	fingerprint=sig
	restore_site_batches()
	if reset_context:
		clear_children(site_root)
		site_nodes.clear();site_signatures.clear()
		foliage_signature="";transport_visual_signature=""
		rendered_region=region;rendered_quality=quality
	for k in site_nodes.keys():
		if not r.tiles.has(k) or site_signatures.get(k,"")!=new_signatures.get(k,""):
			var old_node=site_nodes[k]
			site_root.remove_child(old_node);old_node.queue_free()
			site_nodes.erase(k);site_signatures.erase(k)
	for k in r.tiles:
		if site_nodes.has(k):continue
		var t=r.tiles[k]
		var p=sim.coords(k)
		var d=sim.catalog[t.id]
		var construction:bool=t.remaining>0 and not t.get("upgrade_pending",false)
		var visual=AssetFoundry.visual_asset(d)
		var serial=int(p.x*13+p.y*7+t.level)
		var node:Node3D
		if t.id=="road" and not construction:
			node=Node3D.new() if layout.members.has(k) else road_parcel(r,p)
			if float(t.condition)<.55:AssetFoundry.box(node,Vector3(.21,.12,.21),Vector3(.78,.12,.78),Color("c45443"))
		elif quality==2 and DistrictModels.COUNTS.has(t.id) and not construction and t.condition>=.55:
			node=DistrictModels.instance(t.id,serial+region*17)
			node.scale.y=1+.075*(t.level-1)
		elif quality==0:node=AssetFoundry.low_detail_site(visual,serial,int(t.level),construction,float(t.condition))
		else:node=AssetFoundry.site(visual,serial,int(t.level),construction,float(t.condition))
		if construction:
			var stage=construction_stage(t)
			node.scale.y=.18+.16*stage
			for floor_index in range(stage):
				AssetFoundry.box(node,Vector3(1.22,.05,1.22),Vector3(0,.13+floor_index*.18,0),Color("bdc4c4"))
			if stage>=3:
				AssetFoundry.box(node,Vector3(1.21,.47,.07),Vector3(0,.38,.59),Color("bc8665"))
		elif quality>0 and t.id!="road":
			preload("res://scripts/frontage.gd").apply(node,d.category,serial+region*47)
		node.position=map_position(p)+Vector3(0,.035,0)
		# Retaining platform meets the lowest nearby terrain so slabs never appear suspended.
		var lowest=node.position.y
		for dx in [-.87,.87]:
			for dz in [-.87,.87]:
				lowest=minf(lowest,height_at(node.position.x+dx,node.position.z+dz))
		if d.asset not in ["forest","wind","farm","orchard"]:
			var depth=clampf(ceilf((node.position.y-lowest+.04)*20)/20,.10,1.5)
			var width=1.94 if t.id=="road" else 1.81
			var base_color=Color("727975") if t.id=="road" else Color("959184")
			AssetFoundry.box(node,Vector3(width,depth,width),Vector3(0,-depth*.5,0),base_color)
		node.rotation.y=int(t.get("orientation",0))*PI/2
		node.name="Site_%d_%d"%[p.x,p.y]
		if quality>0 and not construction and sim.outlook.tier>0 and t.id in ["res_low","res_mid","res_high","bank_branch","school","hospital"]:
			var color=Color(sim.outlook.COLORS[(serial+region)%sim.outlook.tier])
			AssetFoundry.cyl(node,.012,.51,Vector3(-.80,.30,.78),Color("516364"))
			AssetFoundry.box(node,Vector3(.18,.105,.018),Vector3(-.71,.48,.78),color).name="DistrictBanner"
		if t.get("upgrade_pending",false) or int(t.get("renewal_days",0))>0:
			AssetFoundry.box(node,Vector3(.065,.85,.065),Vector3(.78,.425,.72),Color("dfaf50"))
			AssetFoundry.box(node,Vector3(.60,.07,.07),Vector3(.52,.87,.72),Color("dfaf50"))
		site_root.add_child(node)
		site_nodes[k]=node
		site_signatures[k]=new_signatures[k]
		last_rebuilt_parcels+=1
	var prior_signals={} if reset_context else visual_signals.duplicate(true)
	rotors.clear();signal_lamps.clear();last_signal_phase=-1;visual_signals.clear()
	for node in site_nodes.values():
		for rotor in node.find_children("Rotor*","Node3D",true,false):rotors.append(rotor)
		for lamp in node.find_children("SignalLamp*","MeshInstance3D",true,false):
			signal_lamps.append(lamp)
			var junction=str(lamp.get_meta("junction"))
			if not visual_signals.has(junction):visual_signals[junction]=prior_signals.get(junction,{"axis":0,"since":signal_clock,"next":-1})
	if foliage_sig!=foliage_signature:
		foliage_signature=foliage_sig
		populate_foliage()
	if traffic_sig!=transport_visual_signature:
		transport_visual_signature=traffic_sig
		build_transport(not reset_context and scheduled_freight==(shipments>0))
		scheduled_freight=shipments>0
	for v in vehicles:
		if v.get("kind","")=="station_rail" and site_nodes.has(v.parcel):
			var parked=site_nodes[v.parcel].get_node_or_null("ParkedRail")
			if parked!=null:parked.visible=false
	visible_lamps=site_root.find_children("StreetLamp*","MeshInstance3D",true,false)+transport_root.find_children("StreetLamp*","MeshInstance3D",true,false)
	lamp_refresh=0.0
	refresh_plume_sources()
	if quality in [0,1]:batch_static_sites()
	update_overlay(overlay)

# In Low and Balanced, equivalent opaque static one-surface meshes are compressed into
# shared MultiMesh submissions. Original nodes remain for parcel state/picking;
# animated/signal/transparent shapes never enter a batch.
func restore_site_batches():
	for n in batched_originals:
		if is_instance_valid(n):n.visible=true
	batched_originals.clear();batched_instance_count=0;batched_group_count=0
	if is_instance_valid(site_batch_root):clear_children(site_batch_root)

func batch_candidates(n:Node,groups:Dictionary):
	if str(n.name).begins_with("ParkedRail") or str(n.name).begins_with("Rotor") or str(n.name).begins_with("SignalLamp") or str(n.name).begins_with("StreetLamp"):return
	if n is MeshInstance3D and n.is_visible_in_tree() and n.mesh!=null and n.mesh.get_surface_count()==1:
		var m=n.get_active_material(0)
		if m is StandardMaterial3D and m.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED:
			var k=str(n.mesh.get_rid())+":"+str(m.get_rid())+":"+str(n.cast_shadow)
			if not groups.has(k):groups[k]={"mesh":n.mesh,"material":m,"nodes":[]}
			groups[k].nodes.append(n)
	for c in n.get_children():batch_candidates(c,groups)

func batch_static_sites():
	var groups={}
	batch_candidates(site_root,groups)
	var inverse=site_batch_root.global_transform.affine_inverse()
	for key in groups:
		var group=groups[key]
		if group.nodes.size()<(4 if quality==0 else 9):continue
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=group.mesh
		mm.instance_count=group.nodes.size()
		var batch=MultiMeshInstance3D.new();batch.multimesh=mm;batch.material_override=group.material
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if quality==0 else group.nodes[0].cast_shadow
		site_batch_root.add_child(batch)
		var transforms:Array[Transform3D]=[]
		for i in range(group.nodes.size()):
			var mesh=group.nodes[i]
			var transform:Transform3D=inverse*mesh.global_transform
			mm.set_instance_transform(i,transform)
			transforms.append(transform)
			mesh.visible=false;batched_originals.append(mesh)
		batch.set_meta("submitted_transforms",transforms)
		batched_instance_count+=group.nodes.size();batched_group_count+=1

func route_strip(a:Vector3,b:Vector3,width:float,thickness:float,color:Color,texture:String="")->MeshInstance3D:
	var node=AssetFoundry.box(transport_root,Vector3(width,thickness,a.distance_to(b)),(a+b)*.5,color)
	node.basis=Basis.looking_at(b-a,Vector3.UP)
	if texture!="":node.material_override=AssetFoundry.surface_material(texture)
	return node

# The underside of elevated street and rail connectors meets terrain rather than
# floating across the gap between two retaining platforms.
func route_foundation(a:Vector3,b:Vector3,width:float):
	var floor_y=minf(a.y,b.y)
	var side=(b-a).cross(Vector3.UP).normalized()*width*.5
	for i in range(5):
		var point=a.lerp(b,float(i)/4.0)
		for offset in [-side,Vector3.ZERO,side]:
			floor_y=minf(floor_y,height_at(point.x+offset.x,point.z+offset.z))
	var depth=clampf(maxf(a.y,b.y)-floor_y+.035,.05,1.65)
	route_strip(a-Vector3(0,depth*.5+.019,0),b-Vector3(0,depth*.5+.019,0),width,depth,Color("777e77"))

func road_service_near(r:Dictionary,point:Vector2i,ids:Array)->bool:
	for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var t=r.tiles.get(sim.key(point+dir),{})
		if not t.is_empty() and t.id in ids and (t.remaining<=0 or t.get("upgrade_pending",false)):return true
	return false

func register_road(a:Vector3,b:Vector3,from_key:String,to_key:String,bus:bool,kind:int=0):
	var direction=Vector3(b.x-a.x,0,b.z-a.z).normalized()
	var inner=.075 if kind in [4,5,6,7,13] else 0.0
	var outside=sim.Roads.WIDTH[kind]*.5-(.055 if inner>0 else .03)
	var offset=outside-(outside-inner)/sim.Roads.LANES[kind]
	var lane=Vector3(-direction.z,0,direction.x).normalized()*(.12 if kind==0 else offset)
	var entry=a+direction*.24+lane
	var exit=b-direction*.24+lane
	if not road_graph.has(from_key):road_graph[from_key]=[]
	road_graph[from_key].append({"a":entry,"b":exit,"from":from_key,"to":to_key,"junction":to_key,"axis":0 if absf(b.x-a.x)>absf(b.z-a.z) else 1,"bus":bus,"kind":kind,"lane":0,"pitch":Vector3(-direction.z,0,direction.x)*2*(outside-inner)/sim.Roads.LANES[kind]})

# The graph remains one link per direction. Lane zero is the outside lane.
func lane_edge(edge:Dictionary,requested:int)->Dictionary:
	if requested<=0 or edge.get("kind",0)==0:return edge
	var lane=mini(requested,int(sim.Roads.LANES[edge.kind]/2)-1)
	if lane==0:return edge
	var shifted=edge.duplicate()
	shifted.lane=lane
	shifted.a-=lane*edge.pitch
	shifted.b-=lane*edge.pitch
	return shifted

func road_vehicle(a:Vector3,b:Vector3,bus:bool,serial:int,from_key:String="",to_key:String="",truck:bool=false,lane:int=0):
	if road_count>=MAX_ROAD_AGENTS:return
	road_count+=1
	var node=Node3D.new()
	transport_root.add_child(node)
	var palette=[Color("c2c6c6"),Color("718d9e"),Color("934d43"),Color("b6a57b"),Color("e0dfd1")]
	var length=.48 if bus else .56 if truck else .29
	var body=palette[serial%palette.size()]
	node.name=("TransitBus" if bus else "CargoTruck" if truck else "PassengerCar")+str(serial)
	if quality==2:
		node.add_child(DistrictModels.instance("transit_bus" if bus else "cargo_truck" if truck else "compact_car",serial))
	else:
		procedural_vehicle(node,bus,truck,body,length)
	node.basis=Basis.looking_at(b-a,Vector3.UP)
	var phase=float(serial%7)/7
	node.position=a.lerp(b,phase)
	var destination=Vector2i(roundi(b.x/TILE+9.5),roundi(b.z/TILE+9.5))
	var origin=Vector2i(roundi(a.x/TILE+9.5),roundi(a.z/TILE+9.5))
	var axis=0 if absf(b.x-a.x)>absf(b.z-a.z) else 1
	vehicle_serial+=1
	vehicles.append({"lane":lane,"node":node,"a":a,"b":b,"phase":phase,"speed":.15 if bus else .13 if truck else .22,"road":true,"junction":to_key if to_key!="" else sim.key(destination),"from":from_key if from_key!="" else sim.key(origin),"axis":axis,"serial":vehicle_serial,"turns":0,"turn":{},"bus":bus,"truck":truck,"velocity":0.0,"length":length})

func pedestrian(a:Vector3,b:Vector3,serial:int):
	if pedestrian_count>=MAX_PEDESTRIANS:return
	pedestrian_count+=1
	var node=Node3D.new()
	transport_root.add_child(node)
	node.name="Pedestrian"+str(serial)
	var shades=[Color("557e88"),Color("b66a51"),Color("d9c59c"),Color("456653"),Color("826e98"),Color("c2b88d")]
	var shirt=shades[serial%shades.size()]
	var skin=Color("e2bc9a").lerp(Color("785540"),float(serial%7)/6.0)
	var height=.88+float(serial%5)*.055
	if serial%7==0:height*=.76
	var body=Node3D.new();node.add_child(body);body.scale=Vector3.ONE*height
	var head=AssetFoundry.ball(body,.013,Vector3(0,.157,0),skin)
	head.scale=Vector3(.88,1.23,.94)
	var hair=AssetFoundry.ball(body,.013,Vector3(0,.166,.003),Color("49382d").lerp(Color("9a896b"),float(serial%4)/3.0))
	hair.scale=Vector3(.95,.68,1.07)
	# Rounded, tapered torso and a collar; face points along -Z.
	var torso=AssetFoundry.ball(body,.5,Vector3(0,.110,0),shirt)
	torso.scale=Vector3(.046,.064,.030)
	AssetFoundry.cyl(body,.008,.014,Vector3(0,.139,0),skin)
	AssetFoundry.ball(body,.0035,Vector3(0,.156,-.012),skin)
	for side in [-1,1]:
		AssetFoundry.ball(body,.0017,Vector3(side*.0045,.160,-.011),Color("433d37"))
		AssetFoundry.ball(body,.003,Vector3(side*.011,.157,0),skin)
	if serial%4==0:
		var cap=AssetFoundry.ball(body,.012,Vector3(0,.170,0),shirt.darkened(.18))
		cap.scale=Vector3(1.1,.40,1.05)
		AssetFoundry.box(body,Vector3(.019,.002,.013),Vector3(0,.168,-.01),shirt.darkened(.18))
	var legs=[];var arms=[]
	for side in [-1,1]:
		var hip=Node3D.new();body.add_child(hip);hip.position=Vector3(side*.013,.080,0)
		AssetFoundry.cyl(hip,.009,.038,Vector3(0,-.019,0),Color("34424b"),.010)
		var knee=Node3D.new();hip.add_child(knee);knee.position=Vector3(0,-.038,0)
		AssetFoundry.cyl(knee,.0065,.033,Vector3(0,-.016,0),Color("34424b"),.008)
		AssetFoundry.box(knee,Vector3(.019,.012,.031),Vector3(0,-.034,-.006),Color("464440"))
		legs.append([hip,knee])
		var shoulder=Node3D.new();body.add_child(shoulder);shoulder.position=Vector3(side*.030,.131,0)
		AssetFoundry.cyl(shoulder,.0065,.032,Vector3(0,-.016,0),shirt.darkened(.08),.008)
		AssetFoundry.cyl(shoulder,.0045,.025,Vector3(0,-.043,0),skin,.006)
		AssetFoundry.ball(shoulder,.005,Vector3(0,-.057,0),skin)
		arms.append(shoulder)
	if serial%5==0:
		AssetFoundry.box(body,Vector3(.036,.047,.018),Vector3(0,.103,.025),Color("6c5e50"))
	node.basis=Basis.looking_at(b-a,Vector3.UP)
	var phase=float(serial%11)/11.0
	node.position=a.lerp(b,phase)
	vehicles.append({"node":node,"a":a,"b":b,"phase":phase,"speed":.048+float(serial%5)*.005,"legs":legs,"arms":arms,"body":body,"direction":1.0,"gait":float(serial%8),"kind":"walk","serial":serial,"pause":0.0,"role":["commuter","student","visitor","resident"][serial%4]})

func rail_vehicle(a:Vector3,b:Vector3,freight:bool,serial:int):
	if transit_count>=MAX_TRANSIT_AGENTS:return
	transit_count+=1
	var node=Node3D.new()
	transport_root.add_child(node)
	for i in range(2):
		var z=i*.51-.255
		var body=Color("aa8658") if freight else Color("d3dad7")
		AssetFoundry.box(node,Vector3(.23,.16,.46),Vector3(0,.13,z),body)
		AssetFoundry.box(node,Vector3(.235,.035,.44),Vector3(0,.223,z),Color("6a838d"))
		for side in [-1,1]:
			for k in range(4):
				AssetFoundry.box(node,Vector3(.010,.069,.077),Vector3(side*.118,.168,z-.15+k*.097),Color("526f7d") if not freight else Color("b09b78"))
			for end in [-1,1]:
				AssetFoundry.box(node,Vector3(.025,.034,.072),Vector3(side*.098,.048,z+end*.14),Color("303a40"))
				for axle in [-1,1]:
					var wheel=AssetFoundry.cyl(node,.023,.017,Vector3(side*.095,.027,z+end*.14+axle*.023),Color("465154"));wheel.rotation.z=PI/2
			if not freight:AssetFoundry.box(node,Vector3(.012,.125,.034),Vector3(side*.119,.126,z+.192),Color("667d83"))
			else:
				for beam in range(6):AssetFoundry.box(node,Vector3(.011,.136,.012),Vector3(side*.119,.135,z-.19+beam*.075),Color("8e7757"))
		AssetFoundry.box(node,Vector3(.18,.059,.013),Vector3(0,.17,z-.236),Color("395469"))
		AssetFoundry.box(node,Vector3(.136,.010,.13),Vector3(0,.248,z+.02),Color("8d9e9f"))
		for side in [-1,1]:AssetFoundry.box(node,Vector3(.028,.015,.01),Vector3(side*.07,.09,z-.237),Color("d9d8c0")).material_override=AssetFoundry.lamp_material(false)
		if i==0:AssetFoundry.box(node,Vector3(.055,.03,.08),Vector3(0,.052,0),Color("384245"))
	node.basis=Basis.looking_at(b-a,Vector3.UP)
	node.position=a.lerp(b,.25)
	vehicles.append({"node":node,"a":a,"b":b,"phase":.25,"speed":.17,"direction":1.0,"kind":"rail"})

func aircraft_departure(a:Vector3,b:Vector3):
	var node=Node3D.new();transport_root.add_child(node)
	var body=AssetFoundry.ball(node,.5,Vector3(0,.11,0),Color("e1e0d4"));body.scale=Vector3(.14,.13,.93)
	var cockpit=AssetFoundry.ball(node,.5,Vector3(0,.135,-.39),Color("4c687e"));cockpit.scale=Vector3(.11,.075,.12)
	for side in [-1,1]:
		AssetFoundry.box(node,Vector3(.46,.022,.14),Vector3(side*.27,.10,.025),Color("d9dcd3"),-side*.26)
		var engine=AssetFoundry.cyl(node,.038,.14,Vector3(side*.19,.07,.03),Color("bcc6c1"))
		engine.rotation.x=PI/2
		AssetFoundry.box(node,Vector3(.19,.022,.085),Vector3(side*.13,.13,.34),Color("dde0d4"),-side*.27)
	AssetFoundry.box(node,Vector3(.025,.15,.13),Vector3(0,.19,.34),Color("497a90"))
	node.basis=Basis.looking_at(b-a,Vector3.UP);node.position=a.lerp(b,.30)
	vehicles.append({"node":node,"a":a,"b":b,"phase":.30,"speed":.037,"kind":"air"})

func ferry_departure(a:Vector3,b:Vector3):
	var node=Node3D.new();transport_root.add_child(node)
	var hull=AssetFoundry.ball(node,.5,Vector3(0,.075,0),Color("283f50"));hull.scale=Vector3(.30,.15,.94)
	AssetFoundry.box(node,Vector3(.26,.11,.68),Vector3(0,.16,0),Color("e2ded1"))
	AssetFoundry.box(node,Vector3(.27,.06,.54),Vector3(0,.235,0),Color("5d8497"))
	AssetFoundry.box(node,Vector3(.29,.022,.63),Vector3(0,.278,0),Color("e1dcc9"))
	AssetFoundry.box(node,Vector3(.065,.13,.07),Vector3(0,.35,.18),Color("ab5c40"))
	for side in [-1,1]:
		AssetFoundry.box(node,Vector3(.018,.013,.69),Vector3(side*.146,.18,0),Color("a2b3b1"))
	node.basis=Basis.looking_at(b-a,Vector3.UP);node.position=a.lerp(b,.35)
	vehicles.append({"node":node,"a":a,"b":b,"phase":.35,"speed":.047,"direction":1.0,"kind":"ship"})

func build_transport(preserve_roads:bool=false):
	# Separate the living cars from static roads when an unrelated parcel changes.
	# Keep agents on unchanged lanes (including active junction turns), not old
	# topology or cross-region state. Removed roads retire their visual agents.
	var old_roads=[]
	var prior_graph={}
	var serial_start=0
	if preserve_roads:
		for from_key in road_graph:
			for edge in road_graph[from_key]:prior_graph[from_key+">"+edge.to]=edge
		serial_start=vehicle_serial
		for v in vehicles:
			if v.get("road",false) and is_instance_valid(v.node):
				old_roads.append(v)
				transport_root.remove_child(v.node)
	clear_children(transport_root)
	vehicles.clear();road_graph.clear();road_count=0;pedestrian_count=0;transit_count=0;vehicle_serial=serial_start
	var r=sim.regions[region]
	var interchange=Interchange.active(sim,r)
	for centerpoint in interchange.centers:Interchange.render(self,centerpoint)
	for key in r.tiles:
		var t=r.tiles[key]
		if t.remaining>0 and not t.get("upgrade_pending",false):continue
		var p=sim.coords(key)
		for dir in [Vector2i(1,0),Vector2i(0,1)]:
			var q=p+dir
			var other=r.tiles.get(sim.key(q),{})
			if other.is_empty() or (other.remaining>0 and not other.get("upgrade_pending",false)):continue
			var start=map_position(p);var finish=map_position(q)
			var along=(finish-start).normalized()
			var across=Vector3(-along.z,0,along.x).normalized()
			var center=(start+finish)*.5
			var road_a=t.id=="road"
			var road_b=other.id=="road"
			var lift=Vector3(0,.095,0)
			if road_a and road_b:
				if interchange.members.has(key) and interchange.members.get(sim.key(q),"")==interchange.members[key]:continue
				# Match the local flat junction cap elevations at BOTH ends.
				# One continuous inclined deck connects the caps rather than
				# overlaying the flat asphalt arms and producing dark seams.
				var horizontal=Vector3(along.x,0,along.z).normalized()
				var road_start=start+horizontal*.238+Vector3(0,.101,0)
				var road_end=finish-horizontal*.238+Vector3(0,.101,0)
				var kind=sim.Roads.profile(t)
				var next_kind=sim.Roads.profile(other)
				if sim.Roads.WIDTH[next_kind]>sim.Roads.WIDTH[kind]:kind=next_kind
				if kind!=0:Highway.deck(self,road_start,road_end,kind,p)
				else:
					route_foundation(road_start,road_end,.49)
					var deck=route_strip(road_start,road_end,.48,.045,Color.WHITE,"asphalt")
					deck.name="GradedRoadDeck"
					deck.set_meta("grade_start",road_start);deck.set_meta("grade_end",road_end)
					for j in range(4):
						var f=(j+.5)/4.0
						var a=road_start.lerp(road_end,f-.055)+Vector3(0,.029,0)
						var b=road_start.lerp(road_end,f+.055)+Vector3(0,.029,0)
						route_strip(a,b,.022,.009,Color("e5d29a"))
					for side in [-1,1]:
						var curb_offset=across*.261*side+Vector3(0,.021,0)
						route_strip(road_start+curb_offset,road_end+curb_offset,.045,.035,Color("bfc0b0"))
						var offset=across*.34*side
						route_foundation(road_start+offset,road_end+offset,.15)
						route_strip(road_start+offset,road_end+offset,.15,.058,Color.WHITE,"paving")
						if quality>0:
							var lamp=center+offset+across*.065*side
							AssetFoundry.cyl(transport_root,.012,.31,lamp+Vector3(0,.25,0),Color("4d5757"))
							var light_head=AssetFoundry.box(transport_root,Vector3(.075,.022,.045),lamp+Vector3(0,.41,0),Color("e4d9b8"))
							light_head.name="StreetLamp";light_head.material_override=AssetFoundry.lamp_material()
							if (p.x+p.y+side)%3==0:
								pedestrian(road_start+offset+Vector3(0,.032,0),road_end+offset+Vector3(0,.032,0),vehicles.size()+1)
				if kind in [15,16]:continue
				var bus=kind==14 or road_service_near(r,p,["bus"]) or road_service_near(r,q,["bus"])
				var from_key=sim.key(p);var to_key=sim.key(q)
				var truck=not bus and (sim.outlook.throughput(region)>0 or road_service_near(r,p,["freight","port"]) or road_service_near(r,q,["freight","port"]))
				if kind in [17,18]:
					if kind==18:
						var swap=start;start=finish;finish=swap
						var prev=from_key;from_key=to_key;to_key=prev
					register_road(start+Vector3.UP*.112,finish+Vector3.UP*.112,from_key,to_key,bus,kind)
					var one=road_graph[from_key][-1]
					road_vehicle(one.a,one.b,bus,vehicles.size()+1,from_key,to_key,truck)
					continue
				register_road(start+Vector3(0,.112,0),finish+Vector3(0,.112,0),from_key,to_key,bus,kind)
				register_road(finish+Vector3(0,.112,0),start+Vector3(0,.112,0),to_key,from_key,bus,kind)
				var forward=road_graph[from_key][-1];var reverse=road_graph[to_key][-1]
				road_vehicle(forward.a,forward.b,bus,vehicles.size()+1,from_key,to_key,truck)
				if quality>0:road_vehicle(reverse.a,reverse.b,kind==14,vehicles.size()+4,to_key,from_key,false)
				if quality>0:
					for lane in range(1,int(sim.Roads.LANES[kind]/2)):
						for edge in [forward,reverse]:
							var inner=lane_edge(edge,lane)
							road_vehicle(inner.a,inner.b,false,vehicles.size()+lane,inner.from,inner.to,false,lane)
			elif road_a or road_b:
				# A driveway stops at the parcel edge instead of driving through the building.
				var road_center=start if road_a else finish
				var entry=Vector3(center.x,road_center.y,center.z).lerp(road_center,.055)
				for n in range(5):
					var pos=entry+across*(n-2)*.065+Vector3(0,.125,0)
					route_strip(pos-along*.045,pos+along*.045,.038,.009,Color("e0e0d0"))
			elif t.id in ["metro","freight","intermodal_terminal"] and other.id in ["metro","freight","intermodal_terminal"]:
				route_foundation(start+lift,finish+lift,.31)
				route_strip(start+lift,finish+lift,.30,.04,Color("61584d"))
				for j in range(8):
					var pos=start.lerp(finish,(j+.5)/8.0)+Vector3(0,.127,0)
					route_strip(pos-across*.14,pos+across*.14,.035,.024,Color("786b53"))
				for side in [-1,1]:
					route_strip(start+lift+across*.09,finish+lift+across*.09,.025,.052,Color("a4b1af"))
				if quality>0:rail_vehicle(start.lerp(finish,.25)+lift,finish.lerp(start,.25)+lift,t.id=="freight",vehicles.size())
			else:
				# Correctly align pedestrian paths along the shared parcel boundary.
				var a=center-across*.91;var b=center+across*.91
				a.y=height_at(a.x,a.z)+.09;b.y=height_at(b.x,b.z)+.09
				route_strip(a,b,.13,.03,Color.WHITE,"paving")
				if quality>0 and (p.x+p.y)%4==0:
					var pos=center+across*.6
					AssetFoundry.cyl(transport_root,.012,.26,pos+Vector3(0,.23,0),Color("4c5857"))
					AssetFoundry.box(transport_root,Vector3(.065,.024,.04),pos+Vector3(0,.37,0),Color("d8d1b9"))
					if (p.x+p.y)%8==0:pedestrian(a,b,vehicles.size()+1)

	if quality>0:
		var traffic_modes=r.get("journey",{}).get("modes",{})
		for k in r.tiles:
			var t=r.tiles[k]
			if t.id!="road" or (t.remaining>0 and not t.get("upgrade_pending",false)) or road_graph.has(k):continue
			if sim.outlook.throughput(region)<=0 and not traffic_modes.is_empty() and float(traffic_modes.get("car",0))+float(traffic_modes.get("bus",0))<=0:continue
			if road_count>=MAX_ROAD_AGENTS:break
			var center=map_position(sim.coords(k))+Vector3(0,.126,0)
			var a=center+Vector3(.55,0,0)
			road_vehicle(a,a+Vector3(0,0,1),false,vehicles.size()+1,k,k,sim.outlook.throughput(region)>0)
			var v=vehicles[-1]
			v.road=false;v.kind="local_loop";v.loop_center=center;v.loop_radius=.55;v.phase=0.0;v.speed=.085
			v.node.position=a

	# Representative in-station rail movement uses the existing platform and
	# modeled rail/metro journeys even if adjacent parcels aren't rail tiles.
	# It never invents an overland route through a building.
	for k in site_nodes:
		var t=r.tiles.get(k,{})
		if t.is_empty() or t.id not in ["metro","freight"]:continue
		var parked=site_nodes[k].get_node_or_null("ParkedRail")
		if parked==null:continue
		parked.visible=true
		if quality==0 or transit_count>=MAX_TRANSIT_AGENTS:continue
		var tm=r.get("journey",{}).get("modes",{})
		if not tm.is_empty() and float(tm.get("metro",0))+float(tm.get("rail",0))<=0:continue
		var center=map_position(sim.coords(k))+Vector3(-.5,.130,0)
		rail_vehicle(center+Vector3(0,0,-.24),center+Vector3(0,0,.24),t.id=="freight",vehicles.size())
		var v=vehicles[-1];v.kind="station_rail";v.speed=.12;v.dwell=0.0;v.parcel=k
		parked.visible=false

	if quality>0:
		var network=r.get("journey",{});var modes=network.get("modes",{})
		var flight_added=false;var ferry_added=false
		for k in r.tiles:
			var t=r.tiles[k]
			if t.remaining>0 and not t.get("upgrade_pending",false):continue
			var p=sim.coords(k)
			if not flight_added and t.id in ["airport","intermodal_terminal"] and (network.is_empty() or float(modes.get("air",0))>0):
				var a=map_position(p)+Vector3(0,1.0,0)
				aircraft_departure(a,a+Vector3(-36,8,0));flight_added=true
			if not ferry_added and t.id=="port" and (network.is_empty() or float(modes.get("ship",0))>0):
				for dir in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
					var q=p+dir;var next=q+dir
					if q.x<0 or q.x>=sim.SIZE or q.y<0 or q.y>=sim.SIZE or next.x<0 or next.x>=sim.SIZE or next.y<0 or next.y>=sim.SIZE:continue
					if sim.terrain(region,q)=="water" and sim.terrain(region,next)=="water":
						var a=map_position(q);var b=map_position(next)
						a.y=.12;b.y=.12
						ferry_departure(a,b);ferry_added=true;break
			if ferry_added and flight_added:break

	if preserve_roads and not old_roads.is_empty():
		var current_edges={}
		for from_key in road_graph:
			for edge in road_graph[from_key]:current_edges[from_key+">"+edge.to]=edge
		var survivors=[]
		for v in old_roads:
			var k=str(v.from)+">"+str(v.junction)
			var valid=current_edges.has(k)
			if valid:
				var now=lane_edge(current_edges[k],v.get("lane",0))
				valid=now.lane==v.get("lane",0) and now.a.distance_to(v.a)<.0001 and now.b.distance_to(v.b)<.0001
			if valid and not v.turn.is_empty():
				var target=v.turn.edge
				var target_key=str(target.from)+">"+str(target.to)
				valid=current_edges.has(target_key) and lane_edge(current_edges[target_key],target.get("lane",0)).a.distance_to(target.a)<.0001
			if valid:
				survivors.append(v)
			else:v.node.queue_free()
		if not survivors.is_empty():
			var keep=[]
			for v in vehicles:
				if not v.get("road",false):keep.append(v);continue
				var k=str(v.from)+">"+str(v.junction)
				if (not prior_graph.has(k) or prior_graph[k].a.distance_to(v.a)>.0001) and survivors.size()<MAX_ROAD_AGENTS:
					survivors.append(v)
				else:
					transport_root.remove_child(v.node)
					v.node.queue_free()
			for v in survivors:
				if v.node.get_parent()==null:transport_root.add_child(v.node)
				keep.append(v)
			road_count=survivors.size()+keep.filter(func(v):return v.get("kind","")=="local_loop").size()
			vehicles=keep

func update_overlay(mode:String):
	overlay=mode
	clear_children(overlay_root)
	if overlay=="Terrain" and not building_mode: return
	var r=sim.regions[region]
	var mesh=BoxMesh.new()
	mesh.size=Vector3(1.78,.016,1.78)
	var data=[]
	for z in range(20):
		for x in range(20):
			var p=Vector2i(x,z)
			if sim.terrain(region,p)!="land": continue
			var t=r.tiles.get(sim.key(p),{})
			var c=Color(.90,.73,.31,.14)
			if mode=="Land value": c=Color("9b704b").lerp(Color("6ac9a7"),clampf(r.land_index/2+(.20 if sim.shore(region,p) else 0)-p.distance_to(Vector2i(10,10))*.035,0,1))
			elif mode=="Condition": c=Color("bf5c4c").lerp(Color("78c8a1"),t.get("condition",1.0))
			elif mode=="Water": c=Color("bd7953").lerp(Color("4fb1cb"),r.stats.water)
			elif mode=="Power": c=Color("b3644c").lerp(Color("e3ce6c"),r.stats.power)
			elif mode=="Air quality": c=Color("79b783").lerp(Color("b16a54"),clampf(r.air+(.3 if not t.is_empty() and sim.catalog[t.id].category in ["Manufacturing","Extraction","Power"] else 0),0,1))
			elif mode=="Housing":
				var capacity=0.0 if t.is_empty() else float(sim.catalog[t.id].get("housing",0))*t.level
				c=Color("344956").lerp(Color("7ef7ba"),clampf(capacity/10000000,0,1))
			elif mode=="Traffic":
				c=Color("3f5961") if t.get("id","")!="road" else Color("78c8a1").lerp(Color("cf623c"),clampf(r.stats.traffic,0,1))
			elif mode=="Flood risk":c=Color("699273").lerp(Color("e06242"),1.0 if sim.shore(region,p) else clampf(.5-map_position(p).y,0,.6))
			elif mode=="Soil":c=Color("d07c51").lerp(Color("63c399"),clampf(r.soil*r.soil_organic,0,1))
			elif mode in ["Food","Employment","Healthcare","Education"]:
				var field="health" if mode=="Healthcare" else mode.to_lower()
				c=Color("b64f38").lerp(Color("65d7a7"),clampf(r.stats.get(field,0),0,1))
			c.a=.18 if mode=="Terrain" else .46
			data.append([Transform3D(Basis.IDENTITY,map_position(p)+Vector3(0,.19,0)),c])
	make_instances(overlay_root,mesh,data,Color.WHITE)
	if overlay_root.get_child_count()>0:
		var m=overlay_root.get_child(0).material_override
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED

func set_build_mode(value:bool):
	if building_mode==value:return
	building_mode=value
	update_overlay(overlay)

func pick(pixel:Vector2)->Vector2i:
	var from=camera.project_ray_origin(pixel)
	var dir=camera.project_ray_normal(pixel)
	var hit=Plane(Vector3.UP,0).intersects_ray(from,dir)
	if hit==null:return Vector2i(-1,-1)
	for i in range(5):
		var h=height_at(hit.x,hit.z)
		var next=Plane(Vector3.UP,h).intersects_ray(from,dir)
		if next==null:break
		hit=next
	var p=Vector2i(floori(hit.x/TILE+10),floori(hit.z/TILE+10))
	if p.x<0 or p.x>=20 or p.y<0 or p.y>=20:return Vector2i(-1,-1)
	return p

func select(p:Vector2i):
	selected=p
	selector.visible=p.x>=0
	if selector.visible:selector.position=map_position(p)+Vector3(0,.20,0)

func input_event(event:InputEvent):
	if event is InputEventMagnifyGesture:
		zoom_at(event.position,1.0/maxf(.1,event.factor))
	elif event is InputEventPanGesture:
		controls.stop()
		if event.alt_pressed or event.shift_pressed:
			if event.alt_pressed:pitch=clampf(pitch-event.delta.y*.053*controls.options.rotation,.18,1.48)
			else:yaw-=event.delta.x*.053*controls.options.rotation
			position_camera()
		else:pan_by(event.delta*controls.options.pan*(24 if controls.options.invert_swipe else -24))
	elif event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			var amount=event.factor if event.factor>0 else 1.0
			zoom_at(event.position,pow(.86,amount if event.button_index==MOUSE_BUTTON_WHEEL_UP else -amount))
		elif event.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
			controls.stop()
			dragging=event.pressed
			last=event.position
		elif event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			if sim.regions[region].has("district"):
				var number=Annex.block_at(camera,event.position)
				if number>=0:
					block_selected.emit(number)
					return
			var p=pick(event.position)
			if p.x>=0:
				select(p)
				parcel_clicked.emit(p)
				if event.double_click and not building_mode:controls.preset(self,1)
	elif event is InputEventMouseMotion:
		if dragging:
			if not event.button_mask & (MOUSE_BUTTON_MASK_RIGHT|MOUSE_BUTTON_MASK_MIDDLE):
				dragging=false
			elif event.shift_pressed:
				var motion=(event.position-last)*.006*controls.options.rotation
				yaw-=motion.x
				pitch=clampf(pitch+motion.y,.18,1.48)
				position_camera()
			else:pan_by((event.position-last)*controls.options.pan)
		last=event.position
		parcel_hovered.emit(pick(event.position))

func rotate_map():
	controls.stop()
	yaw+=PI/4
	position_camera()

func set_quality(index:int):
	if index==quality:return
	var rebuild_terrain=(quality==0)!=(index==0)
	quality=index
	if rebuild_terrain:
		clear_children(map_root)
		create_land()
	sun.shadow_enabled=index>0
	fingerprint=""
	refresh_sites()

# Bounded multi-mesh rain, only during live storms and detailed modes.
func update_rain(storm:bool,delta:float):
	if not storm or quality==0 or not animate:
		if is_instance_valid(rain_root):rain_root.visible=false
		return
	if not is_instance_valid(rain_root):
		rain_root=MultiMeshInstance3D.new()
		var mesh=BoxMesh.new();mesh.size=Vector3(.009,.44,.009)
		var m=StandardMaterial3D.new();m.albedo_color=Color(.68,.80,.87,.48);m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		rain_root.material_override=m
		var batch=MultiMesh.new();batch.transform_format=MultiMesh.TRANSFORM_3D;batch.mesh=mesh;batch.instance_count=320;rain_root.multimesh=batch
		add_child(rain_root)
		var rng=RandomNumberGenerator.new();rng.seed=90210
		for i in range(320):rain_seed.append(Vector3(rng.randf_range(-20,20),rng.randf_range(0,12),rng.randf_range(-20,20)))
	rain_root.visible=true;rain_clock+=delta*7.5
	var tilt=Basis(Vector3.FORWARD,.16)
	for i in range(rain_seed.size()):
		var p=rain_seed[i];p.y=fposmod(p.y-rain_clock,12.0);p.x=fposmod(p.x+20+rain_clock*.14,40)-20
		rain_root.multimesh.set_instance_transform(i,Transform3D(tilt,p))

# Real bounded light pools improve nearby streets at dusk without one light per city lamp.
func update_night_lights(darkness:float,delta:float):
	lamp_refresh-=delta
	if quality==0 or darkness<.35 or zoom>19:
		for lamp in night_light_pool:lamp.visible=false
		return
	if lamp_refresh>0:return
	lamp_refresh=.4
	var choices=[]
	for lamp in visible_lamps:
		if is_instance_valid(lamp):
			var pos=lamp.global_position
			choices.append([pos,pos.distance_squared_to(target)])
	choices.sort_custom(func(a,b):return a[1]<b[1])
	while night_light_pool.size()<8:
		var light=OmniLight3D.new();light.omni_range=2.4;light.light_color=Color("f8dcb2")
		light.shadow_enabled=false;add_child(light);night_light_pool.append(light)
	for i in range(night_light_pool.size()):
		var light=night_light_pool[i]
		light.visible=i<choices.size()
		if light.visible:
			light.global_position=choices[i][0]+Vector3(0,.09,0)
			light.light_energy=darkness*.72

func _process(delta:float):
	if sun==null:return
	var rr:Dictionary=sim.regions[region]
	var storm:bool=rr.hazard in ["Hurricane","Tornado","Flood","Tsunami"]
	if last_weather_region!=region:
		last_weather_region=region;weather_amount=0.0
	weather_target=clampf(float(rr.get("hazard_intensity",0))+.30,.35,1.0) if storm else 0.0
	if animate:weather_amount=move_toward(weather_amount,weather_target,delta*.28)
	else:weather_amount=weather_target
	if animate:plume_clock+=minf(delta,.12)
	if is_instance_valid(vegetation_material):
		vegetation_material.set_shader_parameter("clock",plume_clock)
		vegetation_material.set_shader_parameter("breeze",.15+weather_amount*.85)
		vegetation_material.set_shader_parameter("autumn",clampf(.5+.5*float(rr.get("season",0)),0,1))
	update_plumes(delta)
	update_rain(storm,delta)
	if is_instance_valid(sky_material):
		sky_material.set_shader_parameter("cloudiness",.22+.12*float(rr.get("season",0))+.65*weather_amount)
		sky_material.set_shader_parameter("cloud_motion",1.0 if animate else 0.0)
	if is_instance_valid(water_material):water_material.set_shader_parameter("wind",.12+weather_amount*.88)
	if is_instance_valid(terrain_material):
		var winter=clampf(-float(rr.get("season",0)),0,1)
		var cold=sim.geography[region].terrain in ["mountain","forest"]
		terrain_material.set_shader_parameter("wetness",weather_amount*.70)
		terrain_material.set_shader_parameter("snow",winter if cold else 0.0)
		terrain_material.set_shader_parameter("drought",1.0 if rr.hazard in ["Drought","Heat wave"] else 0.0)
		terrain_material.set_shader_parameter("flood",weather_amount if rr.hazard in ["Flood","Tsunami","Hurricane"] else 0.0)
		terrain_material.set_shader_parameter("cloud_phase",plume_clock*.065)
		terrain_material.set_shader_parameter("cloud_strength",.085+.16*weather_amount if quality>0 else 0.0)
	# Displayed junctions sample visible approaching cars. They use minimum green
	# duration, amber and bounded opposing-axis wait; this is representative animation.
	if animate:
		signal_clock+=delta;signal_evaluation+=delta
		if signal_evaluation>=.20:
			signal_evaluation=0.0
			var queues={}
			for v in vehicles:
				if not v.get("road",false) or float(v.phase)<.50 or float(v.phase)>.88 or not visual_signals.has(v.junction):continue
				if not queues.has(v.junction):queues[v.junction]=[0,0]
				queues[v.junction][int(v.axis)]+=1
			for junction in visual_signals:
				var sc=visual_signals[junction];var t=signal_clock-float(sc.since)
				var demand=queues.get(junction,[0,0]);var other=1-int(sc.axis)
				if int(sc.next)>=0 and t>=.8:
					sc.axis=sc.next;sc.next=-1;sc.since=signal_clock
				elif int(sc.next)<0 and t>=2.4 and (demand[other]>demand[sc.axis] or (t>=6.0 and demand[other]>0)):
					sc.next=other;sc.since=signal_clock
			for lamp in signal_lamps:
				if not is_instance_valid(lamp):continue
				var sc=visual_signals.get(str(lamp.get_meta("junction")),{"axis":0,"next":-1})
				var idx=int(lamp.get_meta("lamp"));var green=int(lamp.get_meta("axis"))==int(sc.axis)
				var active=(idx==0 and green and int(sc.next)<0) or (idx==1 and green and int(sc.next)>=0) or (idx==2 and not green)
				lamp.material_override=AssetFoundry.mat(([Color("63d98a"),Color("e9c968"),Color("e76b59")][idx] if active else Color("454e49")))
	if daylight:
		visual_clock=fmod(visual_clock+delta/240.0,1.0)
		var solar=sin(visual_clock*TAU)
		var amount=.10+.90*smoothstep(-.08,.75,solar)
		sun.rotation_degrees.x=-15-47*maxf(0,solar)
		environment.ambient_light_energy=.24+.44*amount
		environment.ambient_light_color=Color("9fbbdf").lerp(Color("e3e5df"),amount)
		if absf(last_sky_amount-amount)>.015:
			last_sky_amount=amount
			AssetFoundry.set_night_lighting(1.0-amount)
			sky_material.set_shader_parameter("daylight",amount)
		update_night_lights(1.0-amount,delta)
		amount*=1.0-weather_amount*.32
		var haze=clampf(rr.air-.12,0,.65)
		environment.fog_enabled=(weather_amount>.015 or haze>.02) and quality>0
		environment.fog_light_color=Color("8fabb4").lerp(Color("b59d81"),haze)
		environment.fog_density=.018*weather_amount+.012*haze
		sun.light_energy=1.08*amount
		sun.light_color=Color("e4bda2").lerp(Color("e4edff"),amount)
		if is_instance_valid(terrain_material):
			terrain_material.set_shader_parameter("illumination",.55+.45*amount)
			terrain_material.set_shader_parameter("season",.5+.5*sin(sim.day*TAU/365.0))
	else:update_night_lights(0.0,delta)
	if animate:
		for rotor in rotors:rotor.rotate_z(delta*(1.3+sim.geography[region].renewable))
	if animate:
		street_motion_time+=delta
		animate_street(delta)

# Select only an actually connected outgoing lane. No teleport to unrelated road parcels.
func next_road(v:Dictionary)->Dictionary:
	var links:Array=road_graph.get(v.junction,[])
	if links.is_empty():return {}
	var options=[]
	for link in links:
		if link.get("kind",0)==14 and not v.get("bus",false):continue
		if link.to!=v.from:options.append(link)
	if options.is_empty():options=links.filter(func(edge):return edge.get("kind",0)!=14 or v.get("bus",false))
	if options.is_empty():return {}
	return lane_edge(options[(int(v.serial)+int(v.turns))%options.size()],v.get("lane",0))

func lane_gap(v:Dictionary,edge:Dictionary,phase:float,distances:Dictionary)->float:
	var key=str(edge.from)+">"+str(edge.junction if edge.has("junction") else edge.to)+":"+str(edge.get("lane",0))
	var gap=INF
	for row in distances.get(key,[]):
		if row[0]==v.serial:continue
		if float(row[1])>=phase:
			gap=minf(gap,(float(row[1])-phase)*edge.a.distance_to(edge.b)-float(row[2])*.5-float(v.length)*.5)
	return gap

func animate_street(delta:float):
	# Fixed bounded display-only motion; no visual random number is drawn from simulation RNG.
	var dt=minf(delta,.12)
	var distances={}
	for v in vehicles:
		if not v.get("road",false) or not v.turn.is_empty():continue
		var key=str(v.from)+">"+str(v.junction)+":"+str(v.get("lane",0))
		if not distances.has(key):distances[key]=[]
		distances[key].append([v.serial,v.phase,v.length])
	# Only one representative turn per junction at once, separate from the daily aggregate model.
	var turning={}
	for v in vehicles:
		if v.get("road",false) and not v.turn.is_empty():turning[v.junction]=true
	for v in vehicles:
		var node:Node3D=v.node
		if v.get("road",false):
			if not v.turn.is_empty():
				var turn:Dictionary=v.turn
				turn.t=minf(1.0,float(turn.t)+dt*.27/maxf(.16,float(turn.distance)))
				var old=node.position
				var t=float(turn.t);var a:Vector3=turn.a;var b:Vector3=turn.b;var c:Vector3=turn.control
				node.position=a.lerp(c,t).lerp(c.lerp(b,t),t)
				var movement=node.position-old
				if movement.length_squared()>1e-8:node.basis=Basis.looking_at(movement,Vector3.UP)
				if t>=1.0:
					var edge:Dictionary=turn.edge
					v.lane=edge.get("lane",0);v.a=edge.a;v.b=edge.b;v.from=edge.from;v.junction=edge.to;v.axis=edge.axis;v.phase=0.0
					v.turn={};v.turns+=1
					node.basis=Basis.looking_at(v.b-v.a,Vector3.UP)
				continue
			# Visual stops never mutate freight balances or passenger counts.
			if v.get("stop_time",0.0)>0:
				v.stop_time=maxf(0,v.stop_time-dt)
				v.velocity=0.0
				continue
			var step=dt*float(v.get("speed",.22))
			step*=sim.Roads.SPEED[sim.Roads.profile(sim.regions[region].tiles.get(v.from,{}))]
			var seg_length=maxf(.001,v.a.distance_to(v.b))
			var gap=lane_gap(v,v,float(v.phase),distances)
			step=minf(step,maxf(0,gap-.045)/seg_length)
			if visual_signals.has(v.junction) and float(v.phase)<=.82 and float(v.phase)+step>.82:
				var sc=visual_signals[v.junction]
				if int(sc.axis)!=int(v.axis) or int(sc.next)>=0:step=maxf(0,.82-float(v.phase))
			if (v.get("bus",false) or v.get("truck",false)) and v.phase<.56 and v.phase+step>=.56:
				var stops=["bus","intermodal_terminal"] if v.get("bus",false) else ["port","freight","intermodal_terminal"]
				if not str(v.junction).ends_with(":upper") and road_service_near(sim.regions[region],sim.coords(v.junction),stops):
					step=.56-v.phase
					v.stop_time=1.6 if v.get("bus",false) else 2.2
			var next_phase=minf(1.0,float(v.phase)+step)
			v.phase=next_phase;v.velocity=step/maxf(.0001,dt)*seg_length
			node.position=v.a.lerp(v.b,v.phase)
			if next_phase>=1.0 and not turning.has(v.junction):
				var edge=next_road(v)
				if not edge.is_empty() and lane_gap(v,edge,0.0,distances)>.06:
					var control=(v.b+edge.a)*.5 if str(v.junction).ends_with(":upper") else map_position(sim.coords(v.junction))+Vector3(0,.112,0)
					if (v.b-v.a).normalized().dot((edge.b-edge.a).normalized())>.9:
						control=(v.b+edge.a)*.5
					# Preserve lane offsets at the connector endpoints, including at dead-end U-turns.
					v.turn={"a":v.b,"b":edge.a,"control":control,"edge":edge,"t":0.0,"distance":v.b.distance_to(control)+control.distance_to(edge.a)}
					turning[v.junction]=true
		else:
			# Visual stops never mutate freight balances or passenger counts.
			if v.get("stop_time",0.0)>0:
				v.stop_time=maxf(0,v.stop_time-dt)
				v.velocity=0.0
				continue
			var step=dt*float(v.get("speed",.22))
			if v.get("kind","")=="local_loop":
				v.phase=fmod(float(v.phase)+step,1.0)
				var angle=float(v.phase)*TAU
				node.position=v.loop_center+Vector3(cos(angle)*v.loop_radius,0,sin(angle)*v.loop_radius)
				node.basis=Basis.looking_at(Vector3(-sin(angle),0,cos(angle)),Vector3.UP)
			elif v.get("kind","")=="station_rail":
				v.dwell=maxf(0.0,float(v.dwell)-dt)
				if float(v.dwell)<=0.0:
					var next_phase=float(v.phase)+step*float(v.direction)
					if next_phase>=1.0 or next_phase<=0.0:
						v.direction=-float(v.direction);v.dwell=1.2
					v.phase=clampf(next_phase,0.0,1.0)
					node.position=v.a.lerp(v.b,v.phase)
			elif v.get("kind","")=="air":
				v.phase=fmod(float(v.phase)+step,1.0)
				node.position=v.a.lerp(v.b,v.phase)
			else:
				var direction=float(v.get("direction",1.0))
				if v.has("role"):
					var night=daylight and visual_clock>.53
					var rush=daylight and (absf(visual_clock-.07)<.055 or absf(visual_clock-.42)<.055)
					node.visible=not night or v.serial%4==0
					if daylight and v.role=="student":
						node.visible=sim.day%7<5 and visual_clock<.46
						if visual_clock>.14 and visual_clock<.32:node.visible=false
					if v.role=="visitor" and sim.regions[region].hazard!="":node.visible=false
					if v.pause>0:
						v.pause=maxf(0,v.pause-dt)
						continue
					var emergency=sim.regions[region].hazard in ["Fire","Flood","Tsunami","Hurricane"]
					if emergency:step*=1.7
					elif rush and v.role=="commuter":step*=1.35
					elif v.role=="visitor":step*=.75
				var next_phase=float(v.phase)+step*direction
				if next_phase>1.0:next_phase=2.0-next_phase;direction=-1.0
				elif next_phase<0.0:next_phase=-next_phase;direction=1.0
				if direction!=float(v.get("direction",1.0)):
					v.direction=direction;node.basis=Basis.looking_at((v.b-v.a)*direction,Vector3.UP)
					if v.has("role"):
						v.pause=.35 if v.role=="commuter" else 1.0+float(v.serial%4)*.55
				v.phase=clampf(next_phase,0,1);node.position=v.a.lerp(v.b,v.phase)
				if v.has("legs"):
					v.gait+=dt*(6.5+float(v.speed)*28)
					var gait=float(v.gait)
					v.body.position.y=.004*absf(sin(gait))
					for i in range(2):
						var angle=sin(gait+PI*i)
						v.legs[i][0].rotation.x=angle*.48
						v.legs[i][1].rotation.x=maxf(0,-angle)*.50
						v.arms[i].rotation.x=-angle*.40

# Visual condensation/steam from operating energy plants. This is not a new
# emissions or resource quantity; the existing modeled plant activity controls visibility.
func refresh_plume_sources():
	plume_sources.clear()
	if quality==0:return
	var r=sim.regions[region]
	for k in r.tiles:
		var t:Dictionary=r.tiles[k]
		if t.remaining>0 and not t.get("upgrade_pending",false):continue
		if t.id not in ["nuclear","closed_cycle","geothermal","deep_geothermal","gasplant","coalplant","waste_energy"]:continue
		var p=map_position(sim.coords(k))+Vector3(.0,.8,.0)
		plume_sources.append({"key":k,"at":p,"id":t.id})
		if plume_sources.size()>=12:break
	last_plume_refresh=0.0

func update_plumes(delta:float):
	if quality==0 or plume_sources.is_empty() or not animate:
		if is_instance_valid(plume_root):plume_root.visible=false
		return
	last_plume_refresh+=delta
	if last_plume_refresh<.08:return
	last_plume_refresh=0.0
	if not is_instance_valid(plume_root):
		var sprite=QuadMesh.new();sprite.size=Vector2(.3,.3)
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=sprite
		mm.instance_count=MAX_PLUME_PARTICLES
		plume_root=MultiMeshInstance3D.new();plume_root.multimesh=mm
		var img=Image.create(64,64,false,Image.FORMAT_RGBA8)
		for y in range(64):
			for x in range(64):
				var d=Vector2((float(x)+.5)/32.0-1.0,(float(y)+.5)/32.0-1.0).length()
				img.set_pixel(x,y,Color(1,1,1,1.0-smoothstep(.05,1.0,d)))
		var material=StandardMaterial3D.new()
		material.albedo_texture=ImageTexture.create_from_image(img)
		material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		material.billboard_keep_scale=true
		material.vertex_color_use_as_albedo=true
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		material.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
		plume_root.material_override=material
		plume_root.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plume_root)
	var mm=plume_root.multimesh
	var r=sim.regions[region];var count=0
	for source in plume_sources:
		var t:Dictionary=r.tiles.get(source.key,{})
		if t.is_empty() or (t.remaining>0 and not t.get("upgrade_pending",false)):continue
		var dispatch:Dictionary=r.get("power_dispatch",{})
		var mix:Dictionary=dispatch.get("mix_mw",{})
		var potential:Dictionary=dispatch.get("potential_mw",{})
		var active=clampf(float(mix.get(t.id,0))/maxf(1,float(potential.get(t.id,0)))*float(t.condition),0,1)
		if active<.15:continue
		for j in range(12):
			var age=fmod(plume_clock*.16+float(j)/12.0+float(count%7)*.017,1.0)
			var at:Vector3=source.at+Vector3(age*(.17+.9*weather_amount),age*1.16,sin(age*3.5+float(j))*.06*age)
			var size=.34+age*.88
			mm.set_instance_transform(count,Transform3D(Basis.from_scale(Vector3(size,size,size)),at))
			var c=Color(.80,.84,.85,.13*(1-age)*active)
			if source.id in ["coalplant","gasplant","waste_energy"]:c=Color(.43,.47,.48,.16*(1-age)*active)
			mm.set_instance_color(count,c);count+=1
			if count>=MAX_PLUME_PARTICLES:break
		if count>=MAX_PLUME_PARTICLES:break
	mm.visible_instance_count=count
	plume_root.visible=count>0

func procedural_vehicle(node:Node3D,bus:bool,truck:bool,body:Color,length:float):
	if bus or truck:
		AssetFoundry.box(node,Vector3(.13,.082,length),Vector3(0,.055,0),body)
		AssetFoundry.box(node,Vector3(.115,.06,.35 if bus else .15),Vector3(0,.114,.015),Color("476372"))
	else:
		# Recognizable low sedan profile: chamfered bumpers, hood, tapered
		# windshield/cabin, deck and narrow painted roof.
		AssetFoundry.vehicle_shell(node,"compact-lower",[Vector4(-.147,.059,.033,.071),Vector4(-.123,.071,.025,.085),Vector4(-.045,.073,.025,.094),Vector4(.065,.073,.025,.095),Vector4(.126,.070,.029,.087),Vector4(.147,.059,.035,.075)],body)
		AssetFoundry.vehicle_shell(node,"compact-cabin",[Vector4(-.084,.061,.083,.092),Vector4(-.045,.057,.087,.139),Vector4(.038,.057,.088,.143),Vector4(.092,.060,.087,.095)],Color("476372"))
		AssetFoundry.vehicle_shell(node,"compact-roof",[Vector4(-.046,.049,.137,.142),Vector4(-.032,.054,.139,.147),Vector4(.037,.054,.140,.146),Vector4(.052,.048,.136,.140)],body.lightened(.055))
		for side in [-1,1]:
			AssetFoundry.box(node,Vector3(.006,.035,.009),Vector3(side*.057,.115,.012),body)
			AssetFoundry.box(node,Vector3(.022,.012,.020),Vector3(side*.076,.100,-.053),body)
			AssetFoundry.box(node,Vector3(.004,.013,.029),Vector3(side*.072,.084,.031),Color("394a51"))
		AssetFoundry.box(node,Vector3(.111,.012,.008),Vector3(0,.048,-.146),Color("505b5c"))
		AssetFoundry.box(node,Vector3(.111,.012,.008),Vector3(0,.048,.146),Color("505b5c"))
	if truck:
		AssetFoundry.box(node,Vector3(.125,.13,.32),Vector3(0,.137,.08),Color("c4bea6"))
		for line in range(5):AssetFoundry.box(node,Vector3(.13,.115,.008),Vector3(0,.135,-.04+line*.06),Color("908c7d"))
		AssetFoundry.box(node,Vector3(.121,.045,.12),Vector3(0,.134,-.20),Color("476372"))
	elif bus:
		for k in range(4):
			AssetFoundry.box(node,Vector3(.121,.048,.054),Vector3(0,.115,-.12+k*.083),Color("748d99"))
		AssetFoundry.box(node,Vector3(.11,.013,.42),Vector3(0,.15,0),Color("c9d3cc"))
	if bus or truck:
		# Forward-facing glazing, mirrors, grille, door seams and marker lights.
		var front=-length*.50
		AssetFoundry.box(node,Vector3(.111,.056,.012),Vector3(0,.113,front+.024),Color("486575"))
		AssetFoundry.box(node,Vector3(.116,.022,.009),Vector3(0,.057,front-.002),Color("414d54"))
		for side in [-1,1]:
			AssetFoundry.box(node,Vector3(.026,.022,.016),Vector3(side*.079,.123,front+.044),Color("737e7e"))
			AssetFoundry.box(node,Vector3(.005,.051,.008),Vector3(side*.063,.099,front+.081),Color("46555a"))
			AssetFoundry.box(node,Vector3(.010,.013,.014),Vector3(side*.065,.062,front+.095),Color("d7a34f"))
		if bus:
			AssetFoundry.box(node,Vector3(.008,.082,.064),Vector3(.066,.091,front+.092),Color("3b505a"))
			AssetFoundry.box(node,Vector3(.008,.082,.004),Vector3(.071,.091,front+.091),Color("9aa5a0"))
	for side in [-1,1]:
		for end in [-1,1]:
			var tire=AssetFoundry.cyl(node,.027,.031,Vector3(side*.066,.039,end*length*.29),Color("282d31"))
			tire.rotation.z=PI/2
			var hub=AssetFoundry.cyl(node,.013,.008,Vector3(side*.084,.039,end*length*.29),Color("a3aca9"))
			hub.rotation.z=PI/2
		AssetFoundry.box(node,Vector3(.032,.022,.012),Vector3(side*.044,.069,-length*.50),Color("e6ddbd")).material_override=AssetFoundry.lamp_material(false)
		AssetFoundry.box(node,Vector3(.026,.018,.012),Vector3(side*.044,.069,length*.50),Color("ac433b"))
