class_name AssetFoundry
extends RefCounted
## Original procedural 3D models. All dimensions are miniature visual units.
static var materials: Dictionary = {}
static var meshes: Dictionary = {}
static var normal_maps:Dictionary={}
static var quad_meshes:Dictionary={}

static func mat(color:Color, metallic:float=0.0)->StandardMaterial3D:
	var k=str(color)+str(metallic)
	if not materials.has(k):
		var m=StandardMaterial3D.new()
		m.albedo_color=color
		m.roughness=.70 if metallic>0 else .83
		m.metallic=metallic
		materials[k]=m
	return materials[k]

# Tileable, deterministic surface materials; no downloaded textures required.
static func surface_material(style:String)->StandardMaterial3D:
	var cache_id="surface:v011:"+style
	if materials.has(cache_id):return materials[cache_id]
	var image=Image.create(256,256,false,Image.FORMAT_RGB8)
	var noise=FastNoiseLite.new();noise.seed=16748+style.hash();noise.frequency=.035
	var rng=RandomNumberGenerator.new();rng.seed=239+style.hash()
	var base=Color("41494a") if style=="asphalt" else Color("b5b3a5") if style=="paving" else Color("9c9e93")
	for y in range(256):
		for x in range(256):
			var grain=noise.get_noise_2d(x,y)*.11+rng.randf_range(-.065,.065)
			var color=base.lightened(maxf(0,grain)) if grain>=0 else base.darkened(-grain)
			if style=="paving":
				var offset=32 if int(y/32)%2 else 0
				if y%32==0 or (x+offset)%64==0:color=color.darkened(.18)
			elif style=="roof":
				if x%64==0 or y%64==0:color=color.darkened(.19)
			image.set_pixel(x,y,color)
	image.generate_mipmaps()
	var material=StandardMaterial3D.new()
	material.normal_enabled=true
	material.normal_texture=surface_normal(style)
	material.normal_scale=.65
	material.albedo_texture=ImageTexture.create_from_image(image)
	material.roughness=.96 if style=="asphalt" else .86
	material.uv1_scale=Vector3(2,2,2)
	materials[cache_id]=material
	return material

# Derive normal maps from original seam, roughness and recessed-window heightfields.
static func height_normal(key:String,heights:PackedFloat32Array,size:int,strength:float)->ImageTexture:
	if normal_maps.has(key):return normal_maps[key]
	var img=Image.create(size,size,false,Image.FORMAT_RGB8)
	for y in range(size):
		for x in range(size):
			var dx=heights[y*size+(x+1)%size]-heights[y*size+(x+size-1)%size]
			var dy=heights[((y+1)%size)*size+x]-heights[((y+size-1)%size)*size+x]
			var n=Vector3(-dx*strength,dy*strength,1).normalized()
			img.set_pixel(x,y,Color(n.x*.5+.5,n.y*.5+.5,n.z*.5+.5))
	img.generate_mipmaps(true)
	var texture=ImageTexture.create_from_image(img);normal_maps[key]=texture
	return texture
static func surface_normal(style:String)->ImageTexture:
	var k="material:"+style
	if normal_maps.has(k):return normal_maps[k]
	var h=PackedFloat32Array();h.resize(128*128)
	var noise=FastNoiseLite.new();noise.seed=style.hash();noise.frequency=.19
	for y in range(128):
		for x in range(128):
			var grain=noise.get_noise_2d(x,y)*.07
			var seam=(style=="paving" and (y%16==0 or (x+(16 if int(y/16)%2 else 0))%32==0)) or (style=="roof" and (x%32==0 or y%32==0))
			h[y*128+x]=grain-(.23 if seam else 0.0)
	return height_normal(k,h,128,2.0)
static func facade_normal(style:String,rows:int,bays:int)->ImageTexture:
	var k="facade-normal:"+style+":"+str(rows)+":"+str(bays)
	if normal_maps.has(k):return normal_maps[k]
	var size=128;var h=PackedFloat32Array();h.resize(size*size)
	for y in range(size):
		var yy=fmod(float(y)*rows/size,1.0)
		for x in range(size):
			var xx=fmod(float(x)*bays/size,1.0)
			var margin=.10 if style in ["tower","office"] else .22
			var window=xx>margin and xx<1-margin and yy>.12 and yy<(.82 if style in ["tower","office"] else .63)
			var frame=absf(xx-.5)<.022 or yy<.03
			h[y*size+x]=-.20 if window and not frame else .045 if frame else 0.0
	return height_normal(k,h,size,1.4)

static func surface_box(parent:Node3D,size:Vector3,pos:Vector3,style:String)->MeshInstance3D:
	var node=box(parent,size,pos,Color.WHITE)
	node.material_override=surface_material(style)
	return node

static func box(parent:Node3D, size:Vector3, pos:Vector3, c:Color, yaw:float=0.0)->MeshInstance3D:
	var k="box"+str(size)
	if not meshes.has(k):
		var resource=BoxMesh.new()
		resource.size=size
		meshes[k]=resource
	var mesh=meshes[k]
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mat(c)
	n.position=pos
	n.rotation.y=yaw
	parent.add_child(n)
	return n

static func cyl(parent:Node3D,r:float,h:float,pos:Vector3,c:Color,top:float=-1.0)->MeshInstance3D:
	var key="cylinder:"+str(r)+":"+str(h)+":"+str(top)
	if not meshes.has(key):
		var mesh=CylinderMesh.new()
		mesh.bottom_radius=r
		mesh.top_radius=r if top<0 else top
		mesh.height=h
		mesh.radial_segments=24
		mesh.rings=1
		meshes[key]=mesh
	var n=MeshInstance3D.new()
	n.mesh=meshes[key]
	n.position=pos
	n.material_override=mat(c)
	parent.add_child(n)
	return n

static func ball(parent:Node3D,r:float,pos:Vector3,c:Color)->MeshInstance3D:
	var key="sphere:"+str(r)
	if not meshes.has(key):
		var mesh=SphereMesh.new()
		mesh.radius=r
		mesh.height=2*r
		mesh.radial_segments=16
		mesh.rings=8
		meshes[key]=mesh
	var n=MeshInstance3D.new()
	n.mesh=meshes[key]
	n.position=pos
	n.material_override=mat(c)
	parent.add_child(n)
	return n

# Shared bevelled vehicle shells built from longitudinal cross sections.
# Each vector is (z, half-width, lower height, upper height).
static func vehicle_shell(parent:Node3D,key:String,sections:Array,c:Color)->MeshInstance3D:
	var cache_key="vehicle-shell:"+key
	if not meshes.has(cache_key):
		var rings=[]
		for q in sections:
			var w:float=q.y;var b:float=q.z;var t:float=q.w;var bevel=minf(.012,(t-b)*.29)
			rings.append([Vector3(-w*.80,b,q.x),Vector3(w*.80,b,q.x),Vector3(w,b+bevel,q.x),Vector3(w,t-bevel,q.x),Vector3(w*.80,t,q.x),Vector3(-w*.80,t,q.x),Vector3(-w,t-bevel,q.x),Vector3(-w,b+bevel,q.x)])
		var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in range(rings.size()-1):
			for j in range(8):
				var n=(j+1)%8
				var a:Vector3=rings[k][j];var b:Vector3=rings[k][n];var d:Vector3=rings[k+1][j];var c0:Vector3=rings[k+1][n]
				# Clockwise faces, outward computed normal.
				var normal=(b-a).cross(d-a).normalized()
				for point in [a,d,c0,a,c0,b]:st.set_normal(normal);st.add_vertex(point)
		for end in [0,rings.size()-1]:
			var ring:Array=rings[end]
			var normal=Vector3.FORWARD if end==0 else Vector3.BACK
			for j in range(1,7):
				var order=[ring[0],ring[j],ring[j+1]] if end==0 else [ring[0],ring[j+1],ring[j]]
				for point in order:st.set_normal(normal);st.add_vertex(point)
		meshes[cache_key]=st.commit()
	var n=MeshInstance3D.new();n.mesh=meshes[cache_key];n.material_override=mat(c,.12);parent.add_child(n)
	return n

static func tree(p:Node3D,x:float,z:float,sz:float,c:Color):
	cyl(p,.035*sz,.33*sz,Vector3(x,.165*sz,z),Color("755d43"))
	ball(p,.19*sz,Vector3(x,.40*sz,z),c)
	ball(p,.13*sz,Vector3(x+.09*sz,.49*sz,z+.025*sz),c.lightened(.09))
	ball(p,.12*sz,Vector3(x-.07*sz,.45*sz,z-.07*sz),c.darkened(.12))

# Window, concrete, masonry and metal atlas generated from original procedural patterns.
# One textured facade surface per wall replaces hundreds of tiny mesh windows.
static func facade_material(style:String,c:Color,rows:int,bays:int)->StandardMaterial3D:
	var key="facade-v011:"+style+":"+str(c.to_html(false))+":"+str(rows)+":"+str(bays)
	if materials.has(key):return materials[key]
	var img=Image.create(256,256,false,Image.FORMAT_RGB8)
	var emissive=Image.create(256,256,false,Image.FORMAT_RGB8);emissive.fill(Color.BLACK)
	var base=c.darkened(.06)
	img.fill(base)
	# Fine vertical weathering and cladding bands, part of the actual texture.
	for x in range(0,256,8):
		var shade=base.lerp(Color("6e7774"),.045+.055*absf(sin(float(x)*.27)))
		img.fill_rect(Rect2i(x,0,3,256),shade)
	var glass=Color("315367") if style!="house" else Color("34454a")
	for j in range(rows):
		var y0=int(float(j)*256/rows)
		var y1=int(float(j+1)*256/rows)
		var floor_h=maxi(1,y1-y0)
		img.fill_rect(Rect2i(0,y0,256,1),base.darkened(.17))
		for k in range(bays):
			var x0=int(float(k)*256/bays)
			var x1=int(float(k+1)*256/bays)
			var w=x1-x0
			var tint=glass.lerp(Color("91aab6"),float((j*17+k*11+rows)%13)/13.0*.52)
			if style=="tower" or style=="office":
				tint=tint.lerp(Color("c4d0c9"),.08)
			if (j*11+k*7)%19==0:tint=Color("b6a88a")
			var margin=maxi(2,int(w*(.10 if style in ["tower","office"] else .22)))
			var top=maxi(1,int(floor_h*.12))
			var ht=maxi(2,int(floor_h*(.70 if style in ["tower","office"] else .51)))
			ht=mini(ht,floor_h-top)
			img.fill_rect(Rect2i(x0+margin,y0+top,w-margin*2,ht),tint)
			if (j*17+k*7+rows)%5 in [0,1] and ht>2:
				emissive.fill_rect(Rect2i(x0+margin,y0+top,w-margin*2,ht),Color("d8bb82").lerp(Color("abc7dc"),float((j+k)%3)/3.0))
			for line in range(ht):
				var shade=tint.lerp(Color("a8c6d9"),.35*(1-float(line)/maxi(1,ht)))
				if line==0 or line==ht-1:shade=shade.darkened(.16)
				img.fill_rect(Rect2i(x0+margin,y0+top+line,w-margin*2,1),shade)
			img.fill_rect(Rect2i(x0+w/2,y0+top,1,ht),base.darkened(.36))
			if style in ["office","tower"] and ht>5:
				img.fill_rect(Rect2i(x0+margin,y0+top+2,w-margin*2,1),tint.lightened(.14))
			if (j*3+k*13+rows)%9==0 and ht>5:
				img.fill_rect(Rect2i(x0+margin,y0+top+1,w-margin*2,maxi(1,int(ht*.25))),Color("b8b4a0"))
			img.fill_rect(Rect2i(x0+margin,y0+top+ht-1,w-margin*2,1),Color("6a767a"))
			if style in ["apartments","house"]:
				img.fill_rect(Rect2i(x0+margin-1,min(255,y0+top+ht),w-margin*2+2,1),base.lightened(.25))
	# Very fine neutral variation gives weathered concrete / cladding grain.
	var rng=RandomNumberGenerator.new()
	rng.seed=rows*179+bays*73+style.hash()
	for i in range(1000):
		var x=rng.randi_range(0,255);var y=rng.randi_range(0,255)
		img.set_pixel(x,y,img.get_pixel(x,y).lerp(Color.BLACK if i%2==0 else Color.WHITE,.035))
	# Façade mullions, sill wear and intermittent venetian blinds.
	for j in range(rows):
		for k in range(bays):
			if (j*7+k*13+rows)%6!=0:continue
			var x0=int(float(k)*256/bays);var x1=int(float(k+1)*256/bays)
			var y0=int(float(j)*256/rows);var y1=int(float(j+1)*256/rows)
			var mx=maxi(2,int((x1-x0)*.22))
			if x1-x0>mx*2+1 and y1-y0>5:
				img.fill_rect(Rect2i(x0+mx,y0+2,x1-x0-mx*2,2),Color("9caaab"))
	img.generate_mipmaps()
	var m=StandardMaterial3D.new()
	m.albedo_texture=ImageTexture.create_from_image(img)
	m.normal_enabled=true;m.normal_texture=facade_normal(style,rows,bays);m.normal_scale=.6
	emissive.generate_mipmaps();m.emission_enabled=true;m.emission_texture=ImageTexture.create_from_image(emissive);m.emission=Color.WHITE;m.emission_energy_multiplier=.025
	m.roughness=.55 if style in ["tower","office"] else .83
	m.metallic=.12 if style in ["tower","office"] else .0
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	materials[key]=m
	return m

static func lamp_material(warm:bool=true)->StandardMaterial3D:
	var key="night-lamp:"+str(warm)
	if not materials.has(key):
		var m=StandardMaterial3D.new();m.albedo_color=Color("ead9ae") if warm else Color("e1eced")
		m.emission_enabled=true;m.emission=m.albedo_color;m.emission_energy_multiplier=.02
		m.roughness=.32;materials[key]=m
	return materials[key]

# Shared facade materials are updated at the sky cadence, not once per building.
static func set_night_lighting(darkness:float):
	for key in materials:
		if str(key).begins_with("facade-v011:"):
			materials[key].emission_energy_multiplier=.025+clampf(darkness,0,1)*.55
		elif str(key).begins_with("night-lamp:"):
			materials[key].emission_energy_multiplier=.02+clampf(darkness,0,1)*1.65

static func facade(parent:Node3D,dim:Vector2,pos:Vector3,yaw:float,style:String,color:Color,rows:int,bays:int):
	var n=MeshInstance3D.new()
	var cache_key=str(dim)
	if not quad_meshes.has(cache_key):
		var quad=QuadMesh.new();quad.size=dim;quad_meshes[cache_key]=quad
	n.mesh=quad_meshes[cache_key]
	n.position=pos
	n.rotation.y=yaw
	n.material_override=facade_material(style,color,rows,bays)
	parent.add_child(n)

static func building(parent:Node3D,x:float,z:float,w:float,h:float,dep:float,c:Color,style:String="office"):
	# Repeated footprints share materials. Roof elevations and the lot choose a skyline variant.
	var variant=posmod(roundi((x+z*2.0+h*3.0+w)*19),3)
	if w>.48 and dep>.46 and h>.38:
		var roof_y=h+.115
		var bay=Vector3(x+w*.29,roof_y,z-dep*.23)
		match variant:
			0:
				for n in 3:
					var panel=box(parent,Vector3(.27*w,.014,dep*.09),bay+Vector3(0,.028,n*dep*.12),Color("244661"))
					panel.rotation.x=-.28
			1:
				cyl(parent,.042,.18,bay+Vector3.UP*.09,Color("677d83"))
				cyl(parent,.05,.04,bay+Vector3.UP*.20,Color("b5c2bb"),.018)
			2:
				box(parent,Vector3(.23*w,.08,.19*dep),bay+Vector3.UP*.04,Color("566466"))
				cyl(parent,.009,.25,bay+Vector3.UP*.19,Color("b2bcb7"))
	var rows=clampi(int(h/.13),2,24)
	var bays=clampi(int(w/.16),2,7)
	surface_box(parent,Vector3(w+.065,.075,dep+.065),Vector3(x,.037,z),"paving")
	box(parent,Vector3(w,h,dep),Vector3(x,h/2+.04,z),c.darkened(.08))
	facade(parent,Vector2(w,h),Vector3(x,h/2+.04,z+dep/2+.003),0,style,c,rows,bays)
	facade(parent,Vector2(w,h),Vector3(x,h/2+.04,z-dep/2-.003),PI,style,c,rows,bays)
	var side_bays=clampi(int(dep/.16),2,7)
	facade(parent,Vector2(dep,h),Vector3(x+w/2+.003,h/2+.04,z),PI/2,style,c.darkened(.04),rows,side_bays)
	facade(parent,Vector2(dep,h),Vector3(x-w/2-.003,h/2+.04,z),-PI/2,style,c.darkened(.04),rows,side_bays)
	if style in ["tower","apartments"]:
		for j in range(1,rows,3):
			var y=.05+(h/rows)*j
			box(parent,Vector3(w*.88,.024,.10),Vector3(x,y,z+dep/2+.028),c.lightened(.10))
			box(parent,Vector3(w*.88,.024,.10),Vector3(x,y,z-dep/2-.028),c.lightened(.10))
	# Recessed entry glazing, divided doors and stone steps under a cantilevered canopy.
	box(parent,Vector3(w*.33,.155,.028),Vector3(x,.12,z+dep/2+.015),Color("293e48"))
	for side in [-1,1]:
		box(parent,Vector3(w*.133,.128,.008),Vector3(x+side*w*.077,.12,z+dep/2+.031),Color("71939d"))
		box(parent,Vector3(.009,.035,.012),Vector3(x+side*.018,.12,z+dep/2+.042),Color("c8c9bd"))
	box(parent,Vector3(w*.40,.028,.14),Vector3(x,.20,z+dep/2+.063),Color("8b9897"))
	box(parent,Vector3(w*.38,.018,.15),Vector3(x,.044,z+dep/2+.065),Color("a9a8a0"))
	if style in ["office","tower","apartments"]:
		# Recessed street-level landscaping, entry columns and canopy braces.
		for sign in [-1,1]:
			box(parent,Vector3(.028,.17,.033),Vector3(x+sign*w*.18,.118,z+dep/2+.049),c.lightened(.15))
			box(parent,Vector3(w*.16,.044,.075),Vector3(x+sign*w*.34,.062,z+dep/2+.053),Color("999b88"))
			box(parent,Vector3(w*.14,.028,.056),Vector3(x+sign*w*.34,.094,z+dep/2+.053),Color("4c6e49"))
	if style in ["tower","apartments"]:
		for j in range(1,rows,4):
			var y=.05+(h/rows)*j
			for side in [-1,1]:
				box(parent,Vector3(w*.88,.046,.008),Vector3(x,y+.036,z+side*(dep/2+.083)),Color("779099"))
				for end in [-1,1]:
					box(parent,Vector3(.014,.061,.072),Vector3(x+end*w*.43,y+.037,z+side*(dep/2+.05)),Color("c0c6be"))
	surface_box(parent,Vector3(w*.98,.045,dep*.98),Vector3(x,h+.065,z),"roof")
	for sign in [-1,1]:
		box(parent,Vector3(w,.035,.024),Vector3(x,h+.098,z+sign*dep/2),c.darkened(.25))
		box(parent,Vector3(.024,.035,dep),Vector3(x+sign*w/2,h+.098,z),c.darkened(.25))
	box(parent,Vector3(w*.24,.10,dep*.23),Vector3(x,h+.13,z),Color("667a7c"))
	for j in range(3):
		box(parent,Vector3(w*.18,.015,.013),Vector3(x,h+.187,z-dep*.07+j*dep*.06),Color("a0aaaa"))
	if style=="tower" or style=="office":
		# Rooftop machinery and a small maintenance screen.
		for i in range(2):
			box(parent,Vector3(w*.16,.075,dep*.17),Vector3(x-w*.27+i*w*.19,h+.12,z+dep*.24),Color("8b9899"))
		box(parent,Vector3(w*.42,.055,dep*.18),Vector3(x,h+.12,z-dep*.31),Color("6c8970"))
		for i in range(2):
			var fan=Vector3(x-w*.27+i*w*.19,h+.162,z+dep*.24)
			cyl(parent,w*.065,.012,fan,Color("4c585c"))
			for blade in range(3):
				box(parent,Vector3(w*.10,.007,.013),fan+Vector3(0,.012,0),Color("bec7c3"),blade*TAU/3)
	if style=="tower":
		if h>1.5:
			for j in range(3):
				var panel=box(parent,Vector3(w*.19,.018,dep*.21),Vector3(x-w*.29+j*w*.22,h+.105,z+dep*.32),Color("294867"))
				panel.rotation.x=.22
				box(parent,Vector3(w*.17,.012,.009),Vector3(panel.position.x,panel.position.y+.013,panel.position.z),Color("7294a3"))
		box(parent,Vector3(.018,.18,.018),Vector3(x+w*.28,h+.17,z-dep*.26),Color("737c7a"))
		var roof_light=box(parent,Vector3(.025,.018,.025),Vector3(x+w*.28,h+.265,z-dep*.26),Color("a64e42"))
static func pitched_roof(parent:Node3D,center:Vector3,w:float,d:float,h:float,color:Color):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a=Vector3(-w/2,0,-d/2);var b=Vector3(w/2,0,-d/2);var c=Vector3(0,h,-d/2)
	var e=Vector3(-w/2,0,d/2);var f=Vector3(w/2,0,d/2);var g=Vector3(0,h,d/2)
	for v in [a,b,c,e,g,f,a,c,g,a,g,e,c,b,f,c,f,g]:
		tool.add_vertex(v)
	tool.generate_normals()
	var n=MeshInstance3D.new()
	n.mesh=tool.commit()
	var matroof=mat(color)
	matroof.cull_mode=BaseMaterial3D.CULL_DISABLED
	n.material_override=matroof
	n.position=center
	parent.add_child(n)

# Preserve simulation catalog IDs while giving distinct industries and farms their own silhouettes.
static func visual_asset(definition:Dictionary)->String:
	var distinct={"wheat":"grain_field","produce":"vegetable_field","protein":"pasture","oilseed":"oilcrop","compost":"compost_yard","fish":"fishing_harbor","telecom":"telecom_mast","desal":"desalination","sewage":"sewage_works","water_reuse":"reclamation","park":"urban_park","gaswell":"gas_field","oilwell":"pumpjack","emergency_depot":"preserved_food_depot","agro_cooperative":"agro_cooperative","circular_goods":"circular_goods"}
	return distinct.get(definition.id,definition.asset)

# Low-rendering mode keeps recognizable massing and original facade
# textures while reducing mesh instances in dense megacity maps.
static func low_detail_site(kind:String,seq:int,level:int,under_construction:bool,condition:float)->Node3D:
	if under_construction or kind not in ["house","apartments","tower","office","solar","hybrid","wind","geothermal","deep_geothermal","substation","battery"]:return site(kind,seq,level,under_construction,condition)
	var node=Node3D.new()
	box(node,Vector3(1.86,.055,1.86),Vector3(0,.03,0),Color("9aada0"))
	if kind in ["house","apartments","tower","office"]:
		var h=.32 if kind=="house" else 1.0 if kind=="apartments" else 2.15 if kind=="tower" else 1.5
		h+=float(seq%13)/13*.25+(mini(level,5)-1)*.12
		for side in [-1,1]:
			var w=.72;var depth=.80;var y=h*(.72 if side==1 else 1.0)
			var x=side*.46;var z=side*.24
			var palette=[Color("b4c0be"),Color("99adb8"),Color("c3b5a2")]
			var col=palette[(seq+side+3)%palette.size()]
			box(node,Vector3(w,y,depth),Vector3(x,y/2+.055,z),col)
			var rows=clampi(int(y/.13),2,24)
			facade(node,Vector2(w,y),Vector3(x,y/2+.055,z+depth/2+.003),0,kind,col,rows,4)
			facade(node,Vector2(w,y),Vector3(x,y/2+.055,z-depth/2-.003),PI,kind,col,rows,4)
			facade(node,Vector2(depth,y),Vector3(x+w/2+.003,y/2+.055,z),PI/2,kind,col,rows,4)
			facade(node,Vector2(depth,y),Vector3(x-w/2-.003,y/2+.055,z),-PI/2,kind,col,rows,4)
			box(node,Vector3(w,.03,depth),Vector3(x,y+.075,z),col.darkened(.18))
	elif kind in ["solar","hybrid"]:
		for x in [-.52,.0,.52]:
			for z in [-.50,.5]:
				var panel=box(node,Vector3(.42,.065,.65),Vector3(x,.18,z),Color("3f607e"))
				panel.rotation.x=.25
	elif kind=="wind":
		for x in [-.52,.52]:
			cyl(node,.035,.88,Vector3(x,.46,0),Color("d0d6ce"))
			box(node,Vector3(.55,.025,.025),Vector3(x,.90,0),Color("dde2d8"),PI/3)
			box(node,Vector3(.025,.55,.025),Vector3(x,.90,0),Color("dde2d8"))
	else:
		for x in [-.51,.0,.51]:
			box(node,Vector3(.35,.38,1.25),Vector3(x,.24,0),Color("8ba5a5"))
			cyl(node,.057,.17,Vector3(x,.50,-.32),Color("697e7e"))
	if condition<.55:box(node,Vector3(.21,.12,.21),Vector3(.78,.12,.78),Color("c45443"))
	return node

static func site(kind:String,seq:int,level:int,under_construction:bool,condition:float)->Node3D:
	var root=Node3D.new()
	var lot=Color("9aada0")
	var dark=Color("314c53")
	var metal=Color("b4c0b9")
	var light=Color("e0d9c8")
	var orange=Color("c88651")
	var seed=float(seq%13)/13.0
	if under_construction:
		box(root,Vector3(1.84,.05,1.84),Vector3(0,.03,0),Color("b9a37b"))
		for x in range(3):
			for z in range(3):
				box(root,Vector3(.065,.52,.065),Vector3((x-1)*.56,.26,(z-1)*.56),dark)
		box(root,Vector3(1.35,.07,.065),Vector3(0,.57,-.55),orange)
		box(root,Vector3(.065,1.25,.065),Vector3(.65,.625,.54),Color("dfaf50"))
		box(root,Vector3(1.45,.07,.07),Vector3(.10,1.27,.54),Color("dfaf50"))
		return root
	if kind not in ["road","farm","forest","orchard","mine","solar","wind","dam","grain_field","vegetable_field","pasture","oilcrop","urban_park"]:
		box(root,Vector3(1.86,.055,1.86),Vector3(0,.03,0),lot)
	if kind=="road":
		surface_box(root,Vector3(1.96,.045,1.96),Vector3(0,.025,0),"asphalt")
		for j in range(4):
			box(root,Vector3(.022,.008,.19),Vector3(0,.052,-.70+j*.43),Color("e4d2a2"))
			box(root,Vector3(.19,.008,.022),Vector3(-.70+j*.43,.053,0),Color("e4d2a2"))
		surface_box(root,Vector3(.14,.06,1.92),Vector3(-.9,.038,0),"paving")
		surface_box(root,Vector3(.14,.06,1.92),Vector3(.9,.038,0),"paving")
		for j in range(5):
			for z in [-.74,.74]:
				box(root,Vector3(.095,.008,.13),Vector3(-.31+j*.155,.058,z),Color("e1dfcb"))
		for x in [-.78,.78]:
			cyl(root,.014,.27,Vector3(x,.20,-.72),dark)
			box(root,Vector3(.09,.025,.045),Vector3(x,.34,-.72),light)
	elif kind=="preserved_food_depot":
		surface_box(root,Vector3(1.78,.06,1.78),Vector3(0,.04,0),"paving")
		building(root,0,.43,1.57,.34,.74,Color("a3b4bb"),"industrial")
		for x in [-.58,-.20,.20,.58]:
			cyl(root,.145,.65,Vector3(x,.38,-.42),metal)
			cyl(root,.16,.16,Vector3(x,.79,-.42),Color("81969a"),.055)
			box(root,Vector3(.018,.57,.018),Vector3(x+.15,.36,-.42),dark)
		box(root,Vector3(1.47,.06,.07),Vector3(0,.81,-.42),dark)
		for x in [-.54,0,.54]:
			box(root,Vector3(.28,.17,.32),Vector3(x,.15,.82),Color("c28e52"))
			box(root,Vector3(.23,.13,.045),Vector3(x,.15,.98),Color("7f8b8b"))
	elif kind=="house":
		for x in [-.55,.52]:
			for z in [-.55,.52]:
				building(root,x,z,.60,.30+seed*.12,.61,Color("d0be9c"),"house")
				pitched_roof(root,Vector3(x,.39+seed*.12,z),.70,.72,.17,Color("995e4c").lerp(Color("6d7776"),seed*.6))
		tree(root,.05,.08,.68,Color("457653"))
	elif kind in ["apartments","tower","office"]:
		# Distinct urban parcels with pedestrian plazas, setback podiums, landscaped edges.
		var height=1.0 if kind=="apartments" else 2.1 if kind=="tower" else 1.5
		height+=seed*.4+(mini(level,5)-1)*.15
		var palette=[Color("b9c1bd"),Color("8ea5b5"),Color("bcae98"),Color("b4b9ab"),Color("879d9d")]
		var c1=palette[seq%palette.size()]
		if kind=="tower" and seq%3==0:
			building(root,-.45,-.30,.82,height*.56,.89,c1,"tower")
			building(root,-.45,-.30,.56,height,.63,c1.lightened(.08),"tower")
			building(root,.48,.31,.69,height*.65,.76,palette[(seq+2)%5],"tower")
		elif kind=="tower" and seq%3==1:
			building(root,-.47,-.30,.73,height,.78,c1,kind)
			building(root,.48,.31,.70,height*.48,.76,palette[(seq+2)%5],kind)
			box(root,Vector3(.68,.06,.73),Vector3(.48,height*.48+.13,.31),Color("5e875d"))
		else:
			building(root,-.47,-.30,.73,height,.78,c1,kind)
			building(root,.48,.31,.70,height*.72,.76,palette[(seq+2)%5],kind)
		surface_box(root,Vector3(1.68,.035,.16),Vector3(0,.072,.85),"paving")
		for x in [-.70,.70]:
			cyl(root,.012,.27,Vector3(x,.20,.78),Color("4c5756"))
			box(root,Vector3(.10,.025,.04),Vector3(x,.34,.78),Color("d8d4bc"))
		for x in [-.3,.19]:box(root,Vector3(.20,.035,.08),Vector3(x,.09,.76),Color("7d7565"))
		building(root,.45,-.61,.67,.24,.40,light)
		tree(root,-.5,.64,.68,Color("467858"))
		# Small planters, bollards and pedestrian plaza furniture on the actual 3D lot.
		for x in [-.78,-.23,.27,.79]:
			cyl(root,.016,.085,Vector3(x,.107,.92),Color("4c5554"))
		if kind!="apartments":
			surface_box(root,Vector3(.25,.023,.25),Vector3(.64,.078,.67),"paving")
			box(root,Vector3(.23,.045,.20),Vector3(.64,.11,.67),Color("879b78"))
			for q in [-.05,.05]:
				ball(root,.055,Vector3(.64+q,.155,.67),Color("4f774a"))
	elif kind in ["farm","orchard"]:
		box(root,Vector3(1.84,.06,1.84),Vector3(0,.03,0),Color("948753"))
		for j in range(7):
			box(root,Vector3(.16,.07,1.54),Vector3(-.74+j*.245,.075,0),Color("78964c").lerp(Color("bdab57"),float((j+seq)%4)*.18))
		if kind=="orchard":
			for x in [-.64,0.0,.64]:
				for z in [-.63,0.0,.63]: tree(root,x,z,.52,Color("528750"))
		else:
			box(root,Vector3(.48,.24,.50),Vector3(.60,.17,.6),orange)
			cyl(root,.14,.52,Vector3(.60,.26,-.6),metal)
	elif kind in ["grain_field","vegetable_field","oilcrop","pasture"]:
		# Brown soil and green/gold crops, drainage and agricultural structures.
		var field_color=Color("8b754b") if kind!="pasture" else Color("82965d")
		box(root,Vector3(1.84,.04,1.84),Vector3(0,.027,0),field_color)
		if kind=="pasture":
			for axis in [-1,1]:
				for j in range(7):
					box(root,Vector3(.025,.13,.025),Vector3(axis*.83,.10,-.83+j*.277),Color("aaa28a"))
					box(root,Vector3(.025,.13,.025),Vector3(-.83+j*.277,.10,axis*.83),Color("aaa28a"))
				box(root,Vector3(.018,.018,1.68),Vector3(axis*.83,.13,0),Color("bcb7a1"))
				box(root,Vector3(1.68,.018,.018),Vector3(0,.13,axis*.83),Color("bcb7a1"))
			building(root,-.43,-.55,.63,.24,.48,Color("ac8970"),"house")
			pitched_roof(root,Vector3(-.43,.31,-.55),.70,.56,.15,Color("7d6860"))
			for j in range(5):
				var x=-.58+(j%3)*.48;var z=.12+int(j/3)*.39
				var animal=Color("e4d9c8") if (j+seq)%2==0 else Color("725b49")
				box(root,Vector3(.19,.09,.11),Vector3(x,.13,z),animal)
				box(root,Vector3(.08,.07,.08),Vector3(x+.13,.17,z),animal.darkened(.16))
				for side in [-1,1]:
					for end in [-1,1]:box(root,Vector3(.018,.075,.022),Vector3(x+side*.064,.06,z+end*.035),Color("544c40"))
		else:
			for j in range(8):
				var crop_color=Color("b7a65c") if kind=="grain_field" else Color("65964d") if kind=="vegetable_field" else Color("c8ae51")
				var x=-.75+j*.20
				box(root,Vector3(.125,.043,1.53),Vector3(x,.062,-.03), crop_color.darkened(.10))
				for k in range(10):
					var z=-.70+k*.145
					var h=.055+float((j+k+seq)%4)*.012
					box(root,Vector3(.084,h,.058),Vector3(x,.085+h*.5,z),crop_color.lightened(float((j+k)%4)*.035))
			if kind=="vegetable_field":
				box(root,Vector3(.32,.018,1.47),Vector3(.73,.061,-.05),Color("5a8f9d"))
				for j in range(3):
					var z=-.66+j*.62
					box(root,Vector3(.29,.19,.51),Vector3(.63,.161,z),Color("c6dbd2"))
					pitched_roof(root,Vector3(.63,.26,z),.33,.56,.13,Color("dbe4d9"))
			else:
				cyl(root,.13,.41,Vector3(.70,.24,-.66),Color("b9c0b2"))
				cyl(root,.15,.1,Vector3(.70,.47,-.66),Color("aeb9aa"),.04)
				building(root,.65,.66,.33,.18,.31,Color("b19779"),"house")
				pitched_roof(root,Vector3(.65,.24,.66),.40,.38,.11,Color("965b46"))
	elif kind=="urban_park":
		box(root,Vector3(1.82,.045,1.82),Vector3(0,.03,0),Color("82965e"))
		for axis in [0,1]:
			var path=surface_box(root,Vector3(.15,.025,1.75),Vector3(0,.07,0),"paving")
			path.rotation.y=axis*PI/2
		for x in [-.55,.55]:
			for z in [-.55,.55]:
				tree(root,x,z,.82,Color("446e43"))
				box(root,Vector3(.31,.04,.09),Vector3(x,.13,z*.5),Color("947b59"))
		cyl(root,.22,.075,Vector3(0,.105,0),Color("b1b1a0"))
		cyl(root,.18,.012,Vector3(0,.15,0),Color("5b95a5"))
		cyl(root,.027,.20,Vector3(0,.19,0),Color("c2c1ae"))
	elif kind=="telecom_mast":
		building(root,-.42,.4,.62,.29,.57,Color("b4c0b9"),"office")
		var tower=Vector3(.42,.05,-.2)
		for x in [-.18,.18]:
			for z in [-.18,.18]:
				var leg=box(root,Vector3(.027,1.43,.027),tower+Vector3(x,.72,z),Color("9da8ad"))
				leg.rotation.z=-x*.23;leg.rotation.x=z*.23
		for j in range(7):
			var h=.18+j*.18
			box(root,Vector3(.31,.026,.035),tower+Vector3(0,h,.12),metal)
			box(root,Vector3(.035,.026,.31),tower+Vector3(.12,h,0),metal)
		for x in [-.09,.09]:box(root,Vector3(.095,.26,.075),tower+Vector3(x,1.47,.12),Color("d9ddd3"))
		cyl(root,.092,.025,tower+Vector3(0,1.63,0),Color("c9cfc9"))
	elif kind in ["gas_field","pumpjack"]:
		box(root,Vector3(1.72,.045,1.72),Vector3(0,.07,0),Color("b0a48a"))
		for x in [-.55,.55]:
			cyl(root,.17,.28,Vector3(x,.23,-.55),metal)
			if kind=="pumpjack":
				box(root,Vector3(.08,.62,.08),Vector3(x,.38,.17),orange)
				var beam=box(root,Vector3(.65,.075,.09),Vector3(x,.66,.17),Color("a27044"))
				beam.rotation.y=PI/2;beam.rotation.x=.17
				box(root,Vector3(.15,.19,.12),Vector3(x,.66,.49),dark)
				cyl(root,.024,.46,Vector3(x,.32,.49),metal)
			else:
				cyl(root,.06,.30,Vector3(x,.24,.32),metal)
				box(root,Vector3(.14,.08,.65),Vector3(x,.25,.04),Color("bca15f"))
		building(root,0,.12,.36,.22,.43,Color("a4ae9f"),"office")
	elif kind in ["desalination","sewage_works","reclamation"]:
		surface_box(root,Vector3(1.78,.04,1.78),Vector3(0,.07,0),"paving")
		if kind=="desalination":
			building(root,-.36,-.30,.88,.40,.91,Color("a8bdc5"),"office")
			for z in [-.63,-.22,.19,.61]:
				cyl(root,.125,.27,Vector3(.58,.23,z),metal)
				box(root,Vector3(.48,.042,.06),Vector3(.31,.37,z),Color("69939a"))
		else:
			for x in [-.47,.47]:
				for z in [-.43,.43]:
					cyl(root,.34,.19,Vector3(x,.17,z),Color("b3bdb5"))
					var wc=Color("748d69") if kind=="sewage_works" else Color("5a98a4")
					cyl(root,.295,.018,Vector3(x,.27,z),wc)
					box(root,Vector3(.59,.025,.05),Vector3(x,.29,z),Color("adb7b1"))
					cyl(root,.045,.08,Vector3(x,.31,z),dark)
	elif kind=="compost_yard":
		surface_box(root,Vector3(1.76,.04,1.76),Vector3(0,.075,0),"paving")
		for x in [-.55,0,.55]:
			for z in [-.42,.34]:
				var pile=cyl(root,.23,.20,Vector3(x,.19,z),Color("807055"),.12)
				box(root,Vector3(.48,.12,.025),Vector3(x,.15,z-.28),Color("909a87"))
		building(root,.57,.66,.39,.22,.33,Color("b5b1a0"),"office")
	elif kind=="fishing_harbor":
		box(root,Vector3(1.82,.04,1.82),Vector3(0,.06,0),Color("5e8a9b"))
		surface_box(root,Vector3(1.78,.045,.52),Vector3(0,.097,-.57),"paving")
		for x in [-.57,.02,.59]:
			box(root,Vector3(.26,.10,.62),Vector3(x,.14,.22),Color("e6e0ce"))
			box(root,Vector3(.23,.10,.28),Vector3(x,.23,.12),Color("658d99"))
			cyl(root,.017,.31,Vector3(x,.37,.20),metal)
			box(root,Vector3(.30,.035,.025),Vector3(x,.48,.20),metal)
		building(root,-.5,-.57,.55,.26,.44,Color("c4b597"),"office")
	elif kind=="circular_goods":
		surface_box(root,Vector3(1.80,.045,1.80),Vector3(0,.032,0),"paving")
		building(root,-.35,-.22,1.02,.48,1.36,Color("a3b1ae"),"industrial")
		for x in [.46,.74]:
			box(root,Vector3(.21,.17,.43),Vector3(x,.14,-.48),Color("8d9d9b"))
			for q in range(3):box(root,Vector3(.17,.028,.10),Vector3(x,.245,-.63+q*.12),Color("5f7475"))
		for z in [.23,.59]:
			box(root,Vector3(.52,.12,.27),Vector3(.53,.12,z),Color("738d9b"))
			for j in range(4):box(root,Vector3(.029,.13,.27),Vector3(.31+j*.14,.13,z),Color("aebaba"))
		box(root,Vector3(.55,.08,.28),Vector3(-.30,.12,.78),Color("c4b29a"))
	elif kind=="agro_cooperative":
		# Glasshouse roofs, varied crop rows, a packaging hall and local water tanks.
		surface_box(root,Vector3(1.80,.045,1.80),Vector3(0,.032,0),"paving")
		for x in [-.58,0,.58]:
			box(root,Vector3(.48,.035,.93),Vector3(x,.073,-.32),Color("8b7758"))
			for j in range(4):
				box(root,Vector3(.065,.06,.82),Vector3(x-.17+j*.113,.11,-.32),[Color("60864e"),Color("a2a151"),Color("8cad66")][(j+seq)%3])
			var glass=mat(Color("a4c5c2"),.15)
			for side in [-1,1]:
				var panel=box(root,Vector3(.27,.024,.96),Vector3(x+side*.135,.34,-.32),Color("a4c5c2"))
				panel.rotation.z=-side*.40;panel.material_override=glass
				for z in [-.77,-.29,.15]:box(root,Vector3(.018,.29,.018),Vector3(x+side*.23,.203,z),Color("7b8984"))
			box(root,Vector3(.018,.035,.99),Vector3(x,.395,-.32),Color("6c7d77"))
		building(root,-.35,.55,1.08,.32,.56,Color("b6b7a7"),"industrial")
		for x in [.41,.70]:cyl(root,.12,.40,Vector3(x,.25,.61),Color("7d9ba5"))
	elif kind=="regenerative_farm":
		box(root,Vector3(1.84,.06,1.84),Vector3(0,.03,0),Color("88734c"))
		for j in range(8):
			var color=Color("5f8247") if j%3==0 else Color("bca85a") if j%3==1 else Color("829e68")
			box(root,Vector3(.13,.06,1.62),Vector3(-.78+j*.20,.075,-.05),color)
			for k in range(6):
				box(root,Vector3(.11,.045,.035),Vector3(-.78+j*.20,.13,-.75+k*.27),color.lightened(.12))
		box(root,Vector3(.14,.02,1.68),Vector3(.87,.07,-.04),Color("438c98"))
		building(root,.68,.67,.32,.19,.31,light,"house")
		pitched_roof(root,Vector3(.68,.24,.67),.39,.38,.10,orange)
	elif kind=="aquifer":
		box(root,Vector3(1.74,.045,1.71),Vector3(0,.075,0),Color("b6b4a1"))
		for x in [-.54,.16]:
			cyl(root,.30,.20,Vector3(x,.16,-.44),dark)
			cyl(root,.265,.012,Vector3(x,.265,-.44),Color("418a9b"))
			cyl(root,.04,.43,Vector3(x,.29,-.44),metal)
			box(root,Vector3(.10,.08,.70),Vector3(x,.29,.02),metal)
		building(root,.44,.44,.67,.46,.69,Color("bac8c6"),"office")
		for x in [-.66,-.34]:cyl(root,.12,.24,Vector3(x,.21,.46),Color("d2d8d0"))
		tree(root,.76,-.68,.51,Color("4d835d"))
	elif kind=="bank":
		building(root,-.13,-.18,1.20,.32,1.07,Color("b3b1a5"),"office")
		building(root,-.13,-.21,.86,1.45+seed*.32,.81,Color("8da6b4"),"tower")
		for x in [-.60,-.36,-.12,.12,.36]:
			box(root,Vector3(.055,.26,.055),Vector3(x,.22,.43),light)
		box(root,Vector3(1.14,.045,.37),Vector3(-.13,.36,.49),Color("c4c2ad"))
		for j in range(4):box(root,Vector3(1.15,.028,.085),Vector3(-.13,.085+j*.026,.78-j*.07),Color("a7aca4"))
		tree(root,.64,.48,.63,Color("54805a"))
	elif kind=="renewal_works":
		box(root,Vector3(1.78,.035,1.77),Vector3(0,.068,0),Color("727976"))
		building(root,-.32,-.33,1.00,.48,.83,Color("99aba8"),"office")
		for x in [-.66,-.33,0.0]:
			box(root,Vector3(.28,.16,.035),Vector3(x,.19,.10),dark)
			box(root,Vector3(.26,.05,.81),Vector3(x,.57,-.33),Color("53737b"))
		for x in [.28,.77]:
			box(root,Vector3(.055,.66,.055),Vector3(x,.40,.37),orange)
		box(root,Vector3(.58,.06,.055),Vector3(.525,.73,.37),orange)
		for j in range(4):
			box(root,Vector3(.14,.12,.22),Vector3(.35+j%2*.22,.14,.65-int(j/2)*.30),Color("9e987b"))
		cyl(root,.12,.48,Vector3(.66,.28,-.55),metal)
	elif kind=="forest":
		for x in range(4):
			for z in range(4):
				tree(root,-.70+x*.46,-.70+z*.46,.65+float((x*z+seq)%5)*.13,Color("39775c").lerp(Color("7ca16b"),float((x+z)%4)*.15))
	elif kind=="mine":
		box(root,Vector3(1.86,.04,1.86),Vector3(0,.02,0),Color("a39477"))
		for j in range(4):
			box(root,Vector3(1.5-j*.30,.065,1.5-j*.30),Vector3(0,.04+j*.04,0),Color("887967").lerp(Color("c0ad8e"),j*.20))
		box(root,Vector3(.35,.18,.26),Vector3(.66,.14,.58),Color("dba44f"))
		box(root,Vector3(.68,.08,.1),Vector3(-.43,.46,-.28),dark,.4)
		box(root,Vector3(.1,.5,.1),Vector3(-.6,.25,-.38),dark)
	elif kind=="solar":
		box(root,Vector3(1.86,.045,1.86),Vector3(0,.03,0),Color("b2b48b"))
		for x in range(3):
			for z in range(4):
				var n=box(root,Vector3(.5,.035,.32),Vector3(-.59+x*.6,.19,-.68+z*.45),Color("254d71"))
				n.rotation.x=.28
				box(root,Vector3(.04,.19,.05),Vector3(n.position.x,.09,n.position.z),metal)
	elif kind=="wind":
		for x in [-.5,.5]:
			var z=.40 if x<0 else -.40
			cyl(root,.055,1.38,Vector3(x,.69,z),light,.031)
			ball(root,.09,Vector3(x,1.40,z),light)
			var rotor=Node3D.new();rotor.name="RotorWind"+str(x);rotor.position=Vector3(x,1.41,z+.09);root.add_child(rotor)
			for j in range(3):
				var n=box(rotor,Vector3(.055,.55,.035),Vector3.ZERO,light)
				n.rotation.z=j*TAU/3+.2
				n.position=Vector3(-sin(n.rotation.z)*.25,cos(n.rotation.z)*.25,0)
	elif kind=="hybrid":
		box(root,Vector3(1.86,.06,1.86),Vector3(0,.04,0),Color("8f9e74"))
		for x in [-.61,-.15,.31]:
			for z in [-.66,-.24,.17]:
				var panel=box(root,Vector3(.38,.032,.30),Vector3(x,.16,z),Color("24486b"))
				panel.rotation.x=.30
				box(root,Vector3(.035,.16,.04),Vector3(x,.09,z),metal)
				for j in range(3):box(root,Vector3(.006,.008,.28),Vector3(x-.12+j*.12,.18,z),Color("668796"))
		for x in [-.50,.48]:
			var z=.55 if x<0 else -.53
			cyl(root,.052,1.25,Vector3(x,.64,z),light,.029)
			ball(root,.075,Vector3(x,1.28,z),light)
			var rotor=Node3D.new();rotor.name="RotorHybrid"+str(x);rotor.position=Vector3(x,1.29,z+.075);root.add_child(rotor)
			for j in range(3):
				var blade=box(rotor,Vector3(.055,.49,.025),Vector3.ZERO,light)
				blade.rotation.z=j*TAU/3+.25
				blade.position=Vector3(-sin(blade.rotation.z)*.23,cos(blade.rotation.z)*.23,0)
		box(root,Vector3(.34,.18,.32),Vector3(.64,.12,.59),Color("a8b1ad"))
	elif kind=="mineral_recovery":
		box(root,Vector3(1.8,.06,1.8),Vector3(0,.045,0),Color("a19b85"))
		for x in [-.53,.0,.53]:
			cyl(root,.16,.49,Vector3(x,.29,-.52),Color("9bacae"))
			cyl(root,.18,.055,Vector3(x,.56,-.52),Color("6f8386"))
		box(root,Vector3(1.25,.38,.58),Vector3(0,.23,.04),Color("8d9991"))
		for x in [-.55,.15]:
			var conveyor=box(root,Vector3(.20,.10,.82),Vector3(x,.39,.42),Color("555e5e"))
			conveyor.rotation.x=-.28
			for y in [0,.25,.50]:box(root,Vector3(.25,.021,.024),Vector3(x,.44-y*.21,.12+y),orange)
		for x in [-.58,.55]:
			box(root,Vector3(.43,.10,.37),Vector3(x,.12,.67),Color("c4b89b"))
			ball(root,.16,Vector3(x,.19,.67),Color("b1a58a"))
	elif kind=="secure_repository":
		box(root,Vector3(1.84,.08,1.84),Vector3(0,.05,0),Color("8a9980"))
		for x in [-.47,.47]:
			for z in [-.47,.47]:
				box(root,Vector3(.83,.15,.83),Vector3(x,.13,z),Color("717e75"))
				box(root,Vector3(.74,.08,.74),Vector3(x,.24,z),Color("aeb9ae"))
				for q in [-.29,.29]:
					box(root,Vector3(.11,.035,.11),Vector3(x+q,.295,z+.27),Color("6e8588"))
		for x in [-.89,.89]:box(root,Vector3(.035,.17,1.8),Vector3(x,.15,0),metal)
		for z in [-.89,.89]:box(root,Vector3(1.8,.17,.035),Vector3(0,.15,z),metal)
		box(root,Vector3(.24,.23,.30),Vector3(0,.15,.78),Color("c9bd9c"))
	elif kind=="deep_geothermal":
		box(root,Vector3(1.82,.06,1.82),Vector3(0,.04,0),Color("858f79"))
		for x in [-.50,.50]:
			cyl(root,.19,.52,Vector3(x,.30,-.44),Color("93a9a9"))
			cyl(root,.17,.06,Vector3(x,.59,-.44),metal)
			for z in [-.13,.42]:
				cyl(root,.08,.33,Vector3(x,.21,z),Color("9eb3b1"))
				box(root,Vector3(.074,.065,.64),Vector3(x,.23,z-.25),Color("69898b"))
			var derrick=box(root,Vector3(.045,.76,.045),Vector3(x,.42,.62),metal)
			for side in [-1,1]:
				var brace=box(root,Vector3(.032,.65,.032),Vector3(x+side*.105,.38,.62),metal)
				brace.rotation.z=side*.28
		building(root,0,.02,.49,.36,.72,Color("bdc5b8"),"office")
	elif kind=="advanced_reactor":
		box(root,Vector3(1.8,.055,1.8),Vector3(0,.045,0),Color("aab1aa"))
		for x in [-.52,.52]:
			cyl(root,.29,.60,Vector3(x,.35,-.28),Color("9eaead"))
			ball(root,.29,Vector3(x,.64,-.28),Color("bfcbc5"))
			box(root,Vector3(.55,.27,.62),Vector3(x,.18,.48),Color("91a8a7"))
			cyl(root,.07,.55,Vector3(x,.29,.78),Color("677d7d"))
		box(root,Vector3(.72,.13,.18),Vector3(0,.16,.22),Color("d8d8ca"))
	elif kind=="geothermal":
		box(root,Vector3(1.72,.06,1.72),Vector3(0,.04,0),Color("8c967c"))
		for x in [-.55,0,.55]:
			cyl(root,.19,.38,Vector3(x,.23,-.42),Color("8ca9aa"))
			cyl(root,.07,.60,Vector3(x,.32,.52),Color("c2bb9e"))
			box(root,Vector3(.08,.08,.85),Vector3(x,.19,.03),Color("648989"))
		building(root,0,.0,.59,.37,.43,Color("b4bfae"),"office")
	elif kind=="recovery":
		box(root,Vector3(1.45,.41,.82),Vector3(0,.24,-.35),Color("9cac9f"))
		for x in [-.58,-.19,.19,.58]:
			box(root,Vector3(.30,.21,.48),Vector3(x,.17,.52),Color("486f72").lerp(Color("a89b58"),float(int(x*10+10)%4)/4))
			box(root,Vector3(.27,.05,.43),Vector3(x,.30,.52),Color("bdc5b1"))
		for j in range(5):box(root,Vector3(.03,.07,.80),Vector3(-.55+j*.27,.50,-.35),Color("bac7c1"))
		box(root,Vector3(1.42,.06,.13),Vector3(0,.37,.11),Color("c8a75d"))
	elif kind=="repository":
		box(root,Vector3(1.82,.08,1.82),Vector3(0,.05,0),Color("86917a"))
		for x in [-.50,.50]:
			for z in [-.50,.50]:
				box(root,Vector3(.76,.12,.76),Vector3(x,.11,z),Color("a39782"))
				for yy in [-.37,.37]:box(root,Vector3(.73,.13,.035),Vector3(x,.17,z+yy),Color("bdb7a6"))
				for xx in [-.37,.37]:box(root,Vector3(.035,.13,.73),Vector3(x+xx,.17,z),Color("bdb7a6"))
		box(root,Vector3(.32,.19,.24),Vector3(.0,.13,.05),Color("859b91"))
	elif kind=="campus":
		building(root,-.48,-.10,.65,.73,1.12,Color("bda88f"),"office")
		building(root,.48,-.10,.62,.51,1.12,Color("b6c4bf"),"office")
		box(root,Vector3(1.65,.04,.32),Vector3(0,.07,.66),Color("b8b19f"))
		for x in [-.65,.65]:tree(root,x,.68,.70,Color("537c55"))
	elif kind in ["nuclear","power","steel","oil"]:
		box(root,Vector3(1.2,.45,.90),Vector3(-.16,.25,-.3),Color("aeb9b6"))
		if kind=="nuclear":
			for x in [-.48,.48]:
				cyl(root,.28,.22,Vector3(x,.14,.36),Color("a5ada7"),.22)
				cyl(root,.22,.46,Vector3(x,.47,.36),Color("bec5bc"),.145)
				cyl(root,.145,.25,Vector3(x,.82,.36),Color("d0d0c8"),.24)
				cyl(root,.24,.055,Vector3(x,.96,.36),Color("8e9a97"))
		elif kind=="oil":
			for x in [-.48,.34]:
				cyl(root,.28,.55,Vector3(x,.29,.55),metal)
				cyl(root,.27,.12,Vector3(x,.60,.55),light,.05)
			cyl(root,.075,1.1,Vector3(.60,.55,-.62),orange)
		else:
			for j in range(3):
				cyl(root,.11,1.02+j*.15,Vector3(-.65+j*.56,.51+j*.075,.55),Color("b4b5a9"))
				cyl(root,.12,.09,Vector3(-.65+j*.56,1.0+j*.15,.55),orange)
		for j in range(4): box(root,Vector3(.18,.13,.42),Vector3(-.55+j*.34,.1,-.69),dark)
	elif kind in ["water","dam"]:
		box(root,Vector3(1.83,.045,1.83),Vector3(0,.04,0),lot)
		if kind=="dam":
			box(root,Vector3(1.75,.09,1.46),Vector3(0,.07,0),Color("47868b"))
			box(root,Vector3(1.8,.47,.18),Vector3(0,.26,.73),metal)
			for x in [-.60,0.0,.60]: box(root,Vector3(.10,.68,.14),Vector3(x,.34,.76),light)
		else:
			for x in [-.49,.49]:
				cyl(root,.39,.24,Vector3(x,.13,.22),metal)
				cyl(root,.32,.03,Vector3(x,.265,.22),Color("508990"))
				cyl(root,.345,.025,Vector3(x,.282,.22),Color("9eaca9"))
				box(root,Vector3(.68,.025,.028),Vector3(x,.302,.22),Color("a9b4b0"))
				box(root,Vector3(.035,.025,.55),Vector3(x,.302,.22),Color("a9b4b0"))
				cyl(root,.05,.045,Vector3(x,.32,.22),Color("657b7b"))
			box(root,Vector3(1.4,.34,.52),Vector3(0,.19,-.63),light)
			box(root,Vector3(1.35,.06,.45),Vector3(0,.39,-.63),dark)
	elif kind in ["rail","metro","bus","port","airport","intermodal"]:
		box(root,Vector3(1.8,.045,1.8),Vector3(0,.04,0),Color("6c7b78"))
		if kind=="port":
			for x in [-.57,.0,.57]:
				for z in [-.55,0.0]:
					box(root,Vector3(.44,.24,.27),Vector3(x,.19,z),orange.lerp(Color("426c80"),float((int(abs(x)*10)+int(abs(z)*10))%3)*.4))
			for x in [-.64,.64]:
				box(root,Vector3(.07,.9,.07),Vector3(x,.5,-.70),Color("e2b254"))
			box(root,Vector3(1.55,.08,.09),Vector3(0,.97,-.70),Color("e2b254"))
			# Container crane trolley, spreader and cables; a distinct passenger quay.
			box(root,Vector3(.22,.10,.18),Vector3(-.26,.98,-.70),dark)
			for x in [-.33,-.19]:
				box(root,Vector3(.012,.42,.012),Vector3(x,.70,-.70),dark)
			box(root,Vector3(.29,.035,.18),Vector3(-.26,.47,-.70),Color("d5b456"))
			box(root,Vector3(1.6,.06,.20),Vector3(0,.081,.83),Color("a6a59a"))
			for n in range(5):cyl(root,.025,.09,Vector3(-.65+n*.32,.16,.85),dark)
			# Passenger ferry model deliberately compact enough to fit the berth.
			var ferry=ball(root,.5,Vector3(.18,.17,.54),Color("324755"))
			ferry.scale=Vector3(1.25,.25,.30)
			box(root,Vector3(.85,.14,.25),Vector3(.18,.25,.54),light)
			box(root,Vector3(.69,.065,.255),Vector3(.18,.32,.54),Color("557b8d"))
			box(root,Vector3(.80,.025,.28),Vector3(.18,.37,.54),Color("e7e2d2"))
			box(root,Vector3(.07,.14,.06),Vector3(.30,.43,.54),Color("8d4c3c"))
		elif kind=="bus":
			for x in [-.52,.32]:
				box(root,Vector3(.55,.02,1.69),Vector3(x,.073,0),dark)
				for z in [-.52,.33]:
					box(root,Vector3(.24,.20,.53),Vector3(x,.20,z),Color("dde2d8"))
					box(root,Vector3(.25,.08,.43),Vector3(x,.25,z),Color("417c85"))
					box(root,Vector3(.26,.033,.51),Vector3(x,.15,z),Color("deb850"))
			box(root,Vector3(.15,.06,1.64),Vector3(-.10,.10,0),light)
			for z in [-.64,.0,.64]:
				box(root,Vector3(.05,.32,.05),Vector3(.67,.24,z),metal)
			box(root,Vector3(.45,.04,1.65),Vector3(.66,.41,0),Color("9ba69f"))
		elif kind in ["airport","intermodal"]:
			box(root,Vector3(.46,.04,1.8),Vector3(0,.08,0),dark)
			for j in range(5): box(root,Vector3(.025,.01,.18),Vector3(0,.106,-.72+j*.36),light)
			# Rounded fuselage with cockpit, swept wings, twin engines, tailplane.
			var fuselage=ball(root,.5,Vector3(.04,.23,.18),light)
			fuselage.scale=Vector3(.16,.15,.99)
			var cockpit=ball(root,.5,Vector3(.04,.25,-.23),Color("4d687b"))
			cockpit.scale=Vector3(.137,.09,.14)
			for side in [-1,1]:
				box(root,Vector3(.52,.024,.15),Vector3(.04+side*.28,.22,.20),light,-side*.28)
				box(root,Vector3(.22,.022,.10),Vector3(.04+side*.14,.25,.57),light,-side*.32)
				var engine=cyl(root,.048,.16,Vector3(.04+side*.23,.17,.22),metal)
				engine.rotation.x=PI/2
				var intake=cyl(root,.034,.013,Vector3(.04+side*.23,.17,.133),dark)
				intake.rotation.x=PI/2
			box(root,Vector3(.026,.20,.13),Vector3(.04,.34,.58),Color("497c94"))
			building(root,.64,-.28,.45,.34,.72,light,"office")
			box(root,Vector3(.48,.07,.15),Vector3(.51,.17,-.18),Color("a5b5b4"))
			cyl(root,.075,.42,Vector3(-.68,.24,-.61),metal)
			cyl(root,.115,.12,Vector3(-.68,.48,-.61),Color("4a6b7b"))
			if kind=="intermodal":
				for side in [-1,1]:box(root,Vector3(.025,.018,1.3),Vector3(-.60+side*.08,.096,.12),Color("aeb8b4"))
				box(root,Vector3(.18,.14,.47),Vector3(-.60,.17,.36),Color("d3d9cf"))
				box(root,Vector3(.19,.05,.40),Vector3(-.60,.22,.36),Color("517a91"))

		else:
			for x in [-.5,.5]:
				box(root,Vector3(.04,.027,1.77),Vector3(x-.13,.08,0),dark)
				box(root,Vector3(.04,.027,1.77),Vector3(x+.13,.08,0),dark)
				for j in range(6): box(root,Vector3(.40,.024,.035),Vector3(x,.07,-.75+j*.30),Color("a9a899"))
			var parked=Node3D.new();parked.name="ParkedRail";root.add_child(parked)
			for z in [-.58,0.0,.58]:
				box(parked,Vector3(.24,.18,.50),Vector3(-.5,.19,z),Color("c9d1cc"))
				box(parked,Vector3(.25,.07,.36),Vector3(-.5,.22,z+.02),Color("3e738a"))
			# Passenger platform with open-sided shelter and contrasting edge.
			box(root,Vector3(.44,.07,1.57),Vector3(.48,.12,0),light)
			box(root,Vector3(.027,.012,1.51),Vector3(.25,.163,0),Color("d8b956"))
			for z in [-.62,0,.62]:
				box(root,Vector3(.036,.30,.036),Vector3(.65,.30,z),metal)
				box(root,Vector3(.13,.045,.22),Vector3(.44,.21,z),Color("637a79"))
			box(root,Vector3(.54,.045,1.60),Vector3(.48,.47,0),Color("9aaeb2"))
	elif kind=="substation" or kind=="battery":
		for x in [-.54,0.0,.54]:
			for z in [-.50,.5]:
				box(root,Vector3(.34,.36,.66),Vector3(x,.21,z),Color("78949a"))
				cyl(root,.045,.17,Vector3(x,.49,z-.2),dark)
		box(root,Vector3(1.8,.05,.045),Vector3(0,.67,-.72),dark)
	elif kind in ["hospital","school","fire"]:
		building(root,-.15,-.19,1.28,.83 if kind=="hospital" else .45,.84,light)
		box(root,Vector3(.54,.19,.58),Vector3(.44,.15,.61),orange if kind=="fire" else Color("7fa4a6"))
		if kind=="hospital":
			box(root,Vector3(.37,.03,.11),Vector3(-.15,.925,-.19),Color("c9524b"))
			box(root,Vector3(.11,.03,.37),Vector3(-.15,.93,-.19),Color("c9524b"))
		tree(root,-.67,.65,.72,Color("47795a"))
	else:
		var c=Color("aab9b6").lerp(Color("a78e75"),seed)
		box(root,Vector3(1.52,.45,1.14),Vector3(-.08,.27,-.17),c)
		for j in range(4):
			box(root,Vector3(.33,.08,1.09),Vector3(-.65+j*.37,.54,-.17),Color("687e83"))
			box(root,Vector3(.22,.24,.032),Vector3(-.65+j*.37,.18,.42),dark)
		if kind=="factory":
			for j in range(12):
				box(root,Vector3(.015,.30,.019),Vector3(-.74+j*.123,.27,.414),Color("899a93"))
			cyl(root,.075,.72,Vector3(.67,.37,-.69),orange)
			for j in range(3):
				cyl(root,.075,.25,Vector3(-.52+j*.38,.68,-.37),Color("7d8d8d"))
			for j in range(2):
				box(root,Vector3(.05,.035,1.1),Vector3(-.68+j*.22,.60,-.10),Color("8f9b9c"))
			for j in range(3):
				box(root,Vector3(.06,.35,.07),Vector3(-.58+j*.48,.18,.46),Color("586d6c"))
		for x in [-.5,.0,.5]: box(root,Vector3(.32,.13,.30),Vector3(x,.12,.68),metal)
	if condition<.55:
		box(root,Vector3(.21,.12,.21),Vector3(.78,.12,.78),Color("c45443"))
	return root
