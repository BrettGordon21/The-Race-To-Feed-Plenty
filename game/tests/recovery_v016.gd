extends SceneTree
const I=preload("res://scripts/interchange.gd")
var failed=0
func check(ok:bool,title):
	if ok:print("PASS ",title)
	else:failed+=1;print("FAIL ",title)
func _initialize():call_deferred("run")
func run():
	var s=Civilization.new()
	s.reset(true)
	var r=s.regions[0]
	var ctr=Vector2i(8,8)
	r.inventory.asphalt=1e7
	r.inventory.concrete=1e7
	r.inventory.steel=1e7
	r.land_rights={}
	for d in I.layout():
		r.tiles.erase(s.key(ctr+d))
		r.land_rights[s.key(ctr+d)]=true
	var q=I.plan(s,0,ctr)
	check(q.error=="" and q.parts.size()==13,"13-parcel diamond preflight "+q.error)
	if q.error!="":quit(1);return
	var cash=s.cash
	check(I.build(s,0,ctr,q).ends_with("queued.") and absf(s.cash-cash+q.cost)<.001,"interchange charges quote")
	for d in I.layout():r.tiles[s.key(ctr+d)].remaining=0
	var view=RegionalMap.new()
	root.add_child(view)
	view.setup(s)
	view.set_process(false)
	var key=s.key(ctr)
	check(view.road_graph.has(key+":upper") and view.road_graph.has(key),"bridge and surface are separate graph nodes")
	var ramps=0
	for k in view.road_graph:
		for edge in view.road_graph[k]:
			if edge.get("ramp",false):ramps+=1
	check(ramps==8,"four directed two-segment ramps")
	for n in range(600):view.animate_street(.08)
	check(view.vehicles.any(func(v):return v.get("turns",0)>1),"agents traverse connected approach lanes")
	view.free()
	var a=s.Objectives.reasons({"pop":7999999999.99,"power":.9,"food":.7,"water":1,"poverty":.03,"waste_pressure":.1})
	check(a==[1,3,4,5],"simultaneous reasons and rounded residents")
	var option=s.Recovery.develop(s,r,0,2,false)
	check(option.begins_with("Zone "),"district price preview "+option)
	check(s.Recovery.develop(s,r,0,2,true).begins_with("District"),"district funded")
	check(s.Recovery.capacity(r,s.day).homes==0 and s.Recovery.capacity(r,s.day+180).homes==32e6,"district capacity commissioned only on completion")
	var empty=Civilization.new()
	empty.reset(true)
	var t=empty.regions[0]
	t.tiles.clear()
	for i in range(empty.Roads.NAMES.size()):
		var road=empty.tile("road",0)
		road.road_class=i
		t.tiles[empty.key(ctr)]=road
		if empty.cache.size()!=8:empty.cache.resize(8)
		empty.rebuild_cache(t)
		t.mobility_access=1
		var cap=empty.passenger_network.cap_for(empty,t)
		check(is_equal_approx(cap.car,400000*empty.Roads.TRIPS[i]),"passenger multiplier "+str(i))
	var world=Civilization.new()
	for entry in world.scenarios:
		check(world.start_scenario(entry.id).begins_with("Scenario started"),"launch "+entry.name)
		world.simulate_day()
		check(is_finite(world.scenario_value()),"score "+entry.name)
	quit(failed)
