extends SceneTree
const I=preload("res://scripts/interchange.gd")
const Models=preload("res://scripts/district_models.gd")
func _initialize():call_deferred("run")
func run():
	var s=Civilization.new()
	s.reset(true)
	var v=RegionalMap.new()
	root.add_child(v)
	v.setup(s)
	v.set_process(false)
	v.clear_children(v.transport_root)
	v.road_graph.clear()
	v.vehicles.clear()
	v.quality=2
	v.road_count=0
	v.height_grid.clear()
	var district=v.transport_root
	var p=Vector2i(10,10)
	var mid=v.map_position(p)
	AssetFoundry.box(district,Vector3(38,.22,38),mid-Vector3.UP*.11,Color("728454"))
	I.render(v,p)
	for dir in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
		var k=5 if dir.x!=0 else 3
		for n in range(2,8):
			var a=v.map_position(p+dir*n)+Vector3.UP*.101
			var b=v.map_position(p+dir*(n+1))+Vector3.UP*.101
			v.Highway.deck(v,a,b,k,p+dir*n)
			I.link_lanes(v,a,b,s.key(p+dir*n),s.key(p+dir*(n+1)),k,true)
	for j in range(38):v.animate_street(.08)
	var ids=["res_tower","res_mid","school","market","res_low","park","hospital","bank_branch"]
	for x in range(-7,8):
		for z in range(-7,8):
			if x==0 or z==0 or abs(x)+abs(z)<4:continue
			var serial=abs(19*x+13*z)
			var pos=mid+Vector3(x*2,0,z*2)
			if abs(x)+abs(z)==4 or serial%5==0:
				for j in range(5):
					var tree=load("res://assets/districts/canopy_%02d.glb"%((serial+3*j)%100)).instantiate()
					district.add_child(tree)
					tree.position=pos+Vector3(cos(j*4)*.65,0,sin(j*4)*.65)
			elif x*x+z*z<54:
				var site=Models.instance(ids[serial%ids.size()],serial)
				district.add_child(site)
				site.position=pos
				site.rotation.y=PI/2*(serial%4)
	district.position=-mid
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	var error=doc.append_from_scene(district,state)
	if error==OK:error=doc.write_to_filesystem(state,"/tmp/diamond16.glb")
	v.free()
	quit(error)
