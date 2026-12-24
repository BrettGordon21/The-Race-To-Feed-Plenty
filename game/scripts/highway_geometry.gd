extends RefCounted
const R=preload("res://scripts/road_catalog.gd")
const WHITE=Color("ebede3")
const GOLD=Color("edb841")
const STEEL=Color("a2abb1")

static func junction(r,p,sim):
	var node=Node3D.new()
	var own=R.profile(r.tiles[sim.key(p)])
	var wx=.48
	var wz=.48
	var exits=[]
	for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		var t=r.tiles.get(sim.key(p+d),{})
		if t.get("id","")!="road" or t.remaining>0:continue
		var width=maxf(R.WIDTH[own],R.WIDTH[R.profile(t)])
		if d.x==0:wx=maxf(wx,width)
		else:wz=maxf(wz,width)
		exits.append(d)
	if exits.is_empty():wx=R.WIDTH[own]
	var size=Vector3(wx,.124,wz)
	if own in [1,9]:AssetFoundry.box(node,size,Vector3.UP*.062,Color("968574"))
	else:AssetFoundry.surface_box(node,size,Vector3.UP*.062,"asphalt")
	if exits.size()>=3:
		for d in exits:
			var axis=Vector3(d.x,0,d.y)
			var side=Vector3(-d.y,0,d.x)
			var width=wz if d.x!=0 else wx
			var depth=wx if d.x!=0 else wz
			var pole=axis*(depth*.5+.065)+side*(width*.5+.045)
			AssetFoundry.cyl(node,.014,.45,pole+Vector3.UP*.235,STEEL)
			var head=AssetFoundry.box(node,Vector3(.055,.149,.041),pole+Vector3.UP*.46,Color("2a3338"))
			head.basis=Basis.looking_at(axis,Vector3.UP)
			for j in range(3):
				var light=AssetFoundry.ball(node,.014,pole+axis*.023+Vector3.UP*(.417+.043*j),Color("515a50"))
				light.name="SignalLamp"
				light.set_meta("axis",0 if d.x!=0 else 1)
				light.set_meta("lamp",j)
				light.set_meta("junction",sim.key(p))
			var stop=AssetFoundry.box(node,Vector3(width*.44,.006,.022),axis*(depth*.5-.037)-side*width*.25+Vector3.UP*.128,WHITE)
			stop.basis=head.basis
	elif exits.size()==2 and exits[0]==-exits[1] and own>=3:
		var dir=Vector3(exits[0].x,0,exits[0].y)
		var side=Vector3(-dir.z,0,dir.x)
		var divided=own in [4,5,6,7,13]
		if divided:
			var median=AssetFoundry.box(node,Vector3(.103,.068,.48),Vector3.UP*.145,Color("668649") if own==4 else STEEL)
			median.basis=Basis.looking_at(dir,Vector3.UP)
		for sign_dir in [-1,1]:
			var line=AssetFoundry.box(node,Vector3(.009,.005,.48),Vector3.UP*.128+side*sign_dir*(.084 if divided else .009),GOLD)
			line.basis=Basis.looking_at(dir,Vector3.UP)
	return node

static func deck(view,a:Vector3,b:Vector3,k:int,p:Vector2i):
	var w=R.WIDTH[k]
	var side=(b-a).cross(Vector3.UP).normalized()
	var up=Vector3.UP
	var divided=k in [4,5,6,7,13]
	var inner=.075 if divided else .0
	var outer=w*.5-(.055 if divided else .03)
	var lanes=int(R.LANES[k]/2)
	view.route_foundation(a,b,w+.015)
	var deck_mesh=view.route_strip(a,b,w,.045,Color("968574") if k in [1,9] else Color.WHITE,"" if k in [1,9] else "asphalt")
	deck_mesh.set_meta("road_class",k)
	deck_mesh.set_meta("grade_start",a)
	deck_mesh.set_meta("grade_end",b)
	if k in [14,15,16,17,18]:
		var color=Color("963f34") if k==14 else Color("397b65") if k==15 else Color("c9b4a1") if k==16 else Color("494f50")
		view.route_strip(a+up*.025,b+up*.025,w-.018,.007,color)
		if k in [15,16]:
			if view.quality>0:
				view.pedestrian(a+up*.033,b+up*.033,view.vehicles.size()+1)
			return
		if k in [17,18]:
			var travel=(b-a).normalized()*(1 if k==17 else -1)
			for sign_dir in [-1,1]:
				var mid=(a+b)*.5+side*sign_dir*.093+up*.033
				view.route_strip(mid-travel*.14,mid+travel*.14,.025,.006,WHITE)
				for arm in [-1,1]:
					view.route_strip(mid+travel*.14,mid+travel*.03+side*arm*.046,.025,.006,WHITE)
			return
	if k in [1,9]:
		for n in [-3,-1,1,3]:
			var rut=side*n*.047+up*.024
			view.route_strip(a+rut,b+rut,.032,.003,Color("857561"))
		return
	if divided:
		view.route_strip(a+up*.044,b+up*.044,.103,.068,Color("668649") if k==4 else STEEL)
		if k==4:
			for f in [.24,.76]:
				var center=a.lerp(b,f)
				AssetFoundry.box(view.transport_root,Vector3(.028,.21,.028),center+up*.16,Color("68513a"))
				AssetFoundry.box(view.transport_root,Vector3(.16,.195,.16),center+up*.31,Color("447545"))
	for sign_dir in [-1,1]:
		var lateral=side*sign_dir
		var edge=lateral*outer+up*.026
		view.route_strip(a+edge,b+edge,.012,.005,WHITE)
		var mid=lateral*(inner+.009)+up*.026
		view.route_strip(a+mid,b+mid,.009,.005,GOLD)
		for n in range(1,lanes):
			var lane=lateral*lerpf(inner,outer,float(n)/lanes)+up*.026
			for f in [.12,.37,.62,.87]:
				view.route_strip(a.lerp(b,f)+lane,a.lerp(b,f+.105)+lane,.011,.005,WHITE)
		if k in [5,6,7,8,12,13]:
			var rail=lateral*(w*.5-.012)
			view.route_strip(a+rail+up*.093,b+rail+up*.093,.015,.034,STEEL)
			for f in [.08,.36,.64,.92]:
				var base=a.lerp(b,f)+rail
				AssetFoundry.box(view.transport_root,Vector3(.014,.069,.014),base+up*.055,STEEL)
				AssetFoundry.box(view.transport_root,Vector3(.017,.009,.017),base+up*.113,GOLD)
		elif k in [2,3,4,10,11]:
			var walk=lateral*(w*.5+.068)+up*.01
			view.route_strip(a+walk,b+walk,.136,.069,Color.WHITE,"paving")
			if view.quality>0:view.pedestrian(a+walk+up*.035,b+walk+up*.035,view.vehicles.size()+1)
	if k in [5,6,7,8,12,13] and (p.x+p.y)%4==0:
		var center=(a+b)*.5
		for s in [-1,1]:
			AssetFoundry.box(view.transport_root,Vector3(.029,.53,.029),center+up*.265+side*s*w*.49,STEEL)
		view.route_strip(center-side*w*.5+up*.467,center+side*w*.5+up*.467,.04,.037,STEEL)
		var board=AssetFoundry.box(view.transport_root,Vector3(minf(.74,w*.94),.19,.028),center+up*.58,Color("135b44"))
		board.basis=Basis.looking_at(Vector3(b.x-a.x,0,b.z-a.z),up)
		for s in [-1,1]:
			var cap=Vector3(0,.077,.016*s)
			AssetFoundry.box(board,Vector3(minf(.71,w*.9),.008,.004),cap,WHITE)
			for arrow in [-1,1]:
				var centerline=Vector3(arrow*minf(.31,w*.388),0,.017*s)
				AssetFoundry.box(board,Vector3(.014,.095,.004),centerline,WHITE)
				for arm in [-1,1]:
					var mark=AssetFoundry.box(board,Vector3(.014,.057,.004),centerline+Vector3(arm*.018,.027,0),WHITE)
					mark.rotation.z=arm*.75
			var label=Label3D.new()
			label.font_size=44
			label.pixel_size=.00145
			label.text="CARGO ↑" if k==8 else "M%d   ↑   %d lanes"%[k,lanes]
			label.position.z=.016*s
			if s<0:label.rotation.y=PI
			board.add_child(label)
