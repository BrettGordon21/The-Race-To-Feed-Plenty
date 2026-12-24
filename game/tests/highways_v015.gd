extends SceneTree
const Models=preload("res://scripts/district_models.gd")
var failures=0
func check(ok:bool,desc:String):
	if ok:print("PASS ",desc)
	else:print("FAIL ",desc);failures+=1
func _initialize():
	call_deferred("run")
func run():
	var s=Civilization.new()
	s.reset(true)
	var r=s.regions[0]
	var models=0
	for id in Models.COUNTS:
		for n in range(Models.COUNTS[id]):
			var mesh=Models.instance(id,n)
			if mesh.get_child_count()>0:models+=1
			mesh.free()
	check(models==227,"227 district and fleet glTF scenes load")
	check(s.scenarios.size()==40,"40 campaigns")
	check(s.FoodSecurity.admission(r,.8,1,1,false)==0,"shortage stops arrivals")
	s.FoodSecurity.observe(s,r,.05,120,1)
	check(r.hunger>0,"hunger persists")
	var start=s.cash
	s.FoodSecurity.expand(s,r)
	check(s.cash<start and s.FoodSecurity.capacity(r,s.day)==0 and s.FoodSecurity.capacity(r,s.day+90)>0,"farmland costs and commissioning")
	var p=Vector2i(4,8)
	for i in range(9):
		var t=s.tile("road",0)
		t.road_class=i
		r.tiles[s.key(p+Vector2i(i,0))]=t
	var side=s.tile("road",0)
	side.road_class=3
	r.tiles[s.key(p+Vector2i(6,-1))]=side
	var m=RegionalMap.new()
	root.add_child(m)
	m.setup(s)
	m.set_quality(2)
	m.set_process(false)
	check(m.visual_signals.has(s.key(p+Vector2i(6,0))),"wide junctions keep signal control")
	check(m.road_graph.has(s.key(p)),"mixed road classes connected")
	var lane=m.road_graph[s.key(p+Vector2i(7,0))][0]
	check(absf(lane.a.z-m.map_position(p).z)>.6,"motorway vehicles follow the outer lane")
	check(m.vehicles.any(func(v):return v.get("lane",0)==3),"inner motorway lanes carry traffic")
	var cash=s.cash
	r.inventory.asphalt=1000000
	var quote=s.Roads.rebuild(s,0,p,7,false)
	check(quote.begins_with("Rebuild as") and s.cash==cash,"rebuild quote is read only")
	var result=s.Roads.rebuild(s,0,p,7,true)
	check(result.begins_with("Rebuilt") and s.cash<cash and r.inventory.asphalt<1000000 and s.get_tile(0,p).road_class==7,"rebuild consumes asphalt and funds")
	m.refresh_sites()
	for n in range(240):m._process(.06)
	check(m.vehicles.any(func(v):return v.get("turns",0)>0),"traffic continues across mixed roads")
	var mixer=preload("res://scripts/city_audio.gd").new()
	root.add_child(mixer)
	mixer.update_mix(m,-25,.1)
	check(is_finite(mixer.motorway.volume_db),"road audio mix is finite")
	mixer.free()
	m.free()
	quit(failures)
