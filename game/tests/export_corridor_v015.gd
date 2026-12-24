extends SceneTree
# Export a display block made from actual game geometry for offline lighting tests.
const Models=preload("res://scripts/district_models.gd")
func _initialize():
	call_deferred("run")
func run():
	var city=Civilization.new()
	city.reset(true)
	var view=RegionalMap.new()
	root.add_child(view)
	view.setup(city)
	view.set_process(false)
	view.clear_children(view.transport_root)
	var district=view.transport_root
	AssetFoundry.box(district,Vector3(28,.12,28),Vector3(0,-.07,0),Color("788758"))
	var names=["market","res_mid","res_tower","park","hospital","bank_branch","res_low","goods","school","bus","res_mid","park"]
	for z in range(-5,6):
		for x in [-2,-1,1,2]:
			var id=names[posmod(z+3*x+5,names.size())]
			var site=Models.instance(id,abs(z*7+x))
			district.add_child(site)
			site.position=Vector3(2*x,0,2*z)
			site.rotation.y=-signi(x)*PI/2
		var a=Vector3(0,.101,z*2-1)
		var b=Vector3(0,.101,z*2+1)
		view.Highway.deck(view,a,b,7,Vector2i(0,z+1))
		for lane in range(8):
			if posmod(z*13+lane*5,7)<4:continue
			var model="compact_car"
			if lane in [0,7]:model="cargo_truck" if z%3!=0 else "transit_bus"
			var v=Models.instance(model,abs(7*z+3*lane))
			district.add_child(v)
			v.position=Vector3((1 if lane>3 else -1)*(.1675+.185*(lane%4 if lane>3 else 3-lane)),.117,2*z+sin(lane*5+z)*.58)
			if lane<4:v.rotation.y=PI
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	var error=doc.append_from_scene(district,state)
	if error==OK:error=doc.write_to_filesystem(state,"/tmp/district15.glb")
	view.free()
	quit(error)
