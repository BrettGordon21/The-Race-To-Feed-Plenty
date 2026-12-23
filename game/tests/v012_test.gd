extends SceneTree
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
	var center=Vector2i(8,8)
	for off in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN,Vector2i(2,0),Vector2i(2,1),Vector2i(1,1)]:
		r.tiles[s.key(center+off)]=s.tile("road",0)
	# One nearby housing site establishes a sidewalk along an actual adjacent parcel.
	r.tiles[s.key(center+Vector2i(0,2))]=s.tile("res_low",0)
	r.tiles[s.key(center+Vector2i(-1,2))]=s.tile("res_low",0)
	r.tiles[s.key(center+Vector2i(3,0))]=s.tile("freight",0)
	r.tiles[s.key(center+Vector2i(0,-2))]=s.tile("bus",0)
	r.tiles[s.key(center+Vector2i(3,1))]=s.tile("deep_geothermal",0)
	r.power_dispatch={"mix_mw":{"deep_geothermal":50.0},"potential_mw":{"deep_geothermal":100.0}}
	var model_day=s.day;var model_cash=s.cash;var model_rng=s.rng.state
	var model_tiles=JSON.stringify(r.tiles)
	var map=RegionalMap.new();root.add_child(map);map.setup(s);map.set_process(false)
	check(map.road_graph.has(s.key(center)) and map.road_graph[s.key(center)].size()>=3,"registered road graph contains actual intersection")
	var road_agents=[];var walkers=[]
	for v in map.vehicles:
		if v.get("road",false):road_agents.append(v)
		if v.get("kind","")=="walk":walkers.append(v)
	if walkers.is_empty():map.pedestrian(Vector3(0,.2,0),Vector3(0,.2,1),77);walkers.append(map.vehicles[-1])
	check(not road_agents.is_empty() and map.road_count<=map.MAX_ROAD_AGENTS,"bounded traffic representative agents")
	check(road_agents.any(func(v):return v.get("truck",false)),"visible freight truck uses a connected road")
	check(road_agents.any(func(v):return v.get("bus",false)),"visible transit bus uses a connected road")
	var roads_only=true
	for from in map.road_graph:
		for edge in map.road_graph[from]:
			roads_only=roads_only and r.tiles[from].id=="road" and r.tiles[edge.to].id=="road"
	check(roads_only,"vehicle lanes never enter terminal platforms or occupied building parcels")
	var deck_count=0;var edge_count=0;var grade_ok=true
	for from in map.road_graph:edge_count+=map.road_graph[from].size()
	for child in map.transport_root.get_children():
		if not child.has_meta("grade_start"):continue
		deck_count+=1
		var a:Vector3=child.get_meta("grade_start");var b:Vector3=child.get_meta("grade_end")
		var pa=Vector2i(roundi(a.x/map.TILE+9.5),roundi(a.z/map.TILE+9.5))
		var pb=Vector2i(roundi(b.x/map.TILE+9.5),roundi(b.z/map.TILE+9.5))
		var ca=map.map_position(pa);var cb=map.map_position(pb)
		grade_ok=grade_ok and absf(a.y-ca.y-.101)<.00001 and absf(b.y-cb.y-.101)<.00001
		grade_ok=grade_ok and absf(Vector2(a.x-ca.x,a.z-ca.z).length()-.238)<.00001 and absf(Vector2(b.x-cb.x,b.z-cb.z).length()-.238)<.00001
	check(grade_ok and deck_count*2==edge_count,"one graded deck per real road link; both ends meet the junction-cap elevations")
	var largest_jump=0.0
	var largest_walk_jump=0.0
	var walk=walkers[0]
	var first_direction=float(walk.direction);var turned_walker=false
	var max_stride=0.0
	for n in range(1800):
		var before=road_agents.map(func(v):return v.node.position)
		var old=walk.node.position
		map._process(.06)
		for i in range(road_agents.size()):
			largest_jump=maxf(largest_jump,before[i].distance_to(road_agents[i].node.position))
		largest_walk_jump=maxf(largest_walk_jump,old.distance_to(walk.node.position))
		turned_walker=turned_walker or float(walk.direction)!=first_direction
		max_stride=maxf(max_stride,absf(walk.legs[0][0].rotation.x))
	var turns=0
	var valid_routes=true
	for v in road_agents:
		turns+=int(v.turns)
		var found=false
		for edge in map.road_graph.get(v.from,[]):
			if edge.to==v.junction:found=true;break
		valid_routes=valid_routes and found
	check(turns>0 and valid_routes,"traffic completes connected turns without leaving the road graph")
	check(largest_jump<.12,"vehicle motion is continuous: max step %.5f"%largest_jump)
	check(turned_walker and max_stride>.35 and largest_walk_jump<.05,"articulated pedestrian reverses continuously, with an animated gait")
	check(model_day==s.day and model_cash==s.cash and model_rng==s.rng.state and model_tiles==JSON.stringify(r.tiles),"visual processing is isolated from simulation day, cash, RNG and construction state")
	check(is_instance_valid(map.plume_root) and map.plume_root.multimesh.visible_instance_count>0 and map.plume_root.multimesh.visible_instance_count<=map.MAX_PLUME_PARTICLES,"operating thermal facilities produce a bounded visual steam layer")
	r.power_dispatch.mix_mw.deep_geothermal=0.0
	map._process(.1)
	check(not map.plume_root.visible,"zero modeled thermal production hides steam")
	var old=walk.node.position
	var gait=walk.gait
	map.animate=false;map._process(1.0)
	check(old==walk.node.position and gait==walk.gait,"motion switch freezes representative traffic and pedestrians")
	map.animate=true
	r.hazard="Hurricane";r.hazard_intensity=.80
	map._process(.1);var first=map.weather_amount
	for n in range(60):map._process(.1)
	check(first>0 and first<.10 and map.weather_amount>.95 and map.rain_root.visible,"hurricane fades to heavy rain and wind")
	r.hazard="";map._process(.1)
	check(map.weather_amount>.8,"weather fades rather than instantly resetting")
	# Unrelated parcel construction must not restart established road traffic.
	var vehicle=road_agents[0]
	var position=vehicle.node.position
	r.tiles[s.key(Vector2i(2,2))]=s.tile("park",0)
	map.refresh_sites()
	check(map.vehicles.any(func(v):return v.node==vehicle.node) and position==vehicle.node.position,"unrelated parcel refresh preserves existing road actor and transform")
	# Route geometry must be refreshed when a live road neighbor becomes a non-road site.
	var before_sig=map.site_signatures[s.key(center)]
	r.tiles[s.key(center+Vector2i.LEFT)].id="res_low"
	map.refresh_sites()
	check(before_sig!=map.site_signatures[s.key(center)] and map.road_graph[s.key(center)].size()==3,"changed transport type updates junction geometry")
	map.queue_free()
	# Use an actual mature fixture for detailed electricity dispatch balances.
	var m=Civilization.new();m.save_path="res://data/actual_v011_checkpoint.json"
	check(m.load_game().begins_with("Local"),"v0.11 fixture migration loads")
	var d=AutoDirector.new(m);d.start(false,90)
	for n in range(90):
		d.before_day();m.simulate_day();d.after_day()
	check(d.issues.is_empty() and m.dispatch_invariant(),"90 actual days reconcile generation, transfer, storage, charge loss and load")
	var pd=m.regions[0].power_dispatch
	var initial=float(pd.direct_mwh)
	pd.direct_mwh=initial+100.0
	check(not m.dispatch_invariant(),"deliberate 100 MWh corruption detected")
	pd.direct_mwh=initial
	check(m.dispatch_invariant(),"restored electricity audit passes")
	m.save_path="user://v012_dispatch_fixture.json"
	check(m.save_game().begins_with("Saved game"),"save of dispatch fixture")
	var reload=Civilization.new();reload.save_path=m.save_path
	var loaded=reload.load_game()
	check(loaded.begins_with("Local") and reload.utility_flow==m.utility_flow and reload.dispatch_invariant(),"saved utility flows reconcile immediately on reload")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	print("V012 TEST ",failures," failure(s); route transitions ",turns,"; vehicle jump ",largest_jump,"; walking jump ",largest_walk_jump)
	quit(failures)
