extends RefCounted
const Models=preload("res://scripts/district_models.gd")
const SITES=["res_low","res_mid","res_tower","res_mid","market","bank_branch","goods","electronics","wheat","freight","shelter","school","hospital","park","park"]
const CENTER=Vector3(42,0,0)
const HEIGHT=.72

static func block_at(camera,pixel)->int:
	var point=Plane(Vector3.UP,HEIGHT).intersects_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel))
	if point==null:return -1
	var x=floori((point.x-22)/8)
	var z=floori((point.z+20)/8)
	return x+5*z if x>=0 and z>=0 and x<5 and z<5 else -1

static func refresh(view,r):
	var blocks=r.get("district",{})
	var stamp=str(view.region)+"/"+str(view.quality)
	for key in blocks:
		var b=blocks[key]
		stamp+=":%s-%s-%s"%[key,b.zone,b.ready<=view.sim.day]
	if view.annex_stamp==stamp:return
	view.annex_stamp=stamp
	var root=view.annex_root
	view.clear_children(root)
	if blocks.is_empty():return
	AssetFoundry.box(root,Vector3(40,1.5,40),CENTER+Vector3.UP*(HEIGHT-.76),Color("6c834c"))
	var entrance=Vector3(21,HEIGHT,0)
	AssetFoundry.surface_box(root,Vector3(2.2,.12,.68),entrance,"asphalt")
	for i in range(6):
		var lane=-20+8*i
		for axis in [0,1]:
			var point=CENTER+Vector3(lane if axis==0 else 0,HEIGHT,0 if axis==0 else lane)
			var size=Vector3(.46,.055,40) if axis==0 else Vector3(40,.056,.46)
			AssetFoundry.surface_box(root,size,point,"asphalt")
			var stripe=Vector3(.018,.006,40) if axis==0 else Vector3(40,.006,.018)
			AssetFoundry.box(root,stripe,point+Vector3.UP*.032,Color("e3b451"))
	AssetFoundry.surface_box(root,Vector3(4.2,.08,.67),Vector3(24,HEIGHT,0),"asphalt")
	for key in blocks:
		var number=int(key)
		var b=blocks[key]
		var origin=Vector3(26+8*(number%5),HEIGHT,-16+8*int(number/5))
		var ready=b.ready<=view.sim.day
		var kind=int(b.zone)
		for n in range(16):
			var serial=number*16+n+view.region*53
			var pos=origin+Vector3((n%4-1.5)*1.81,0,(int(n/4)-1.5)*1.81)
			if not ready:
				AssetFoundry.box(root,Vector3(1.32,.12+.06*(n%3),1.32),pos+Vector3.UP*.06,Color("b6a188"))
				continue
			var id="market" if kind==3 and n%3==0 else SITES[kind]
			if view.quality==0:
				var h=1.6 if kind==2 else .32
				AssetFoundry.box(root,Vector3(1.26,h,1.2),pos+Vector3.UP*h*.5,Color("839659") if kind in [8,13,14] else Color("bcc4be"))
				continue
			var scene=Models.instance(id,serial)
			root.add_child(scene)
			scene.position=pos
			scene.scale=Vector3.ONE*.87
			scene.rotation.y=PI/2*(n%4)
			if view.quality==2 and n%4==0:
				var tree=load("res://assets/districts/canopy_%02d.glb"%(serial%100)).instantiate()
				root.add_child(tree)
				tree.position=pos+Vector3(-.76,.01,.77)
				var street=load("res://assets/districts/street_%03d.glb"%((serial+number)%150)).instantiate()
				root.add_child(street)
				street.position=pos+Vector3(.32,.01,.81)
