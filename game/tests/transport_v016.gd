extends SceneTree
var failures=0
func check(ok,title):
	if ok:print("PASS ",title)
	else:failures+=1;print("FAIL ",title)
func _initialize():
	var s=Civilization.new()
	var r=s.regions[0]
	r.tiles.clear()
	var lab=TrafficLab.new()
	var left="4,7"
	var right="14,7"
	r.tiles[left]=s.tile("res_low",0)
	r.tiles[right]=s.tile("market",0)
	for x in range(5,14):r.tiles[s.key(Vector2i(x,7))]=s.tile("road",0)
	for x in range(5,14):r.tiles[s.key(Vector2i(x,7))].road_class=17
	var outward=lab.solve(s,0,100)
	for x in range(5,14):r.tiles[s.key(Vector2i(x,7))].road_class=18
	var inbound=lab.solve(s,0,100)
	check(outward.modes.car.arrived>0 and inbound.modes.car.arrived==0,"one-way restrictions")
	for class_id in [14,15,16]:
		for x in range(5,14):r.tiles[s.key(Vector2i(x,7))].road_class=class_id
		var path=lab.solve(s,0,100)
		check(path.modes.car.arrived==0 and path.modes.walk.arrived>0,"restricted corridor "+str(class_id))
	for x in range(5,14):r.tiles[s.key(Vector2i(x,7))].road_class=0
	var normal=lab.solve(s,0,700)
	for x in range(5,14):r.tiles[s.key(Vector2i(x,7))].road_class=7
	var wide=lab.solve(s,0,700)
	check(wide.modes.car.waits<normal.modes.car.waits,"eight lanes reduce vehicle queue time")
	print("Traffic sample • two lanes ",normal.modes.car.waits," versus eight ",wide.modes.car.waits)
	r.tiles["9,7"].road_class=0
	var choke=lab.solve(s,0,700)
	check(choke.modes.car.waits>wide.modes.car.waits,"narrow merge limits flow")
	var closed=lab.solve(s,0,700,["9,7"])
	check(closed.modes.car.arrived==0,"bridge closure blocks traffic without a detour")
	for x in range(6,13):r.tiles[s.key(Vector2i(x,8))]=s.tile("road",0)
	var detour=lab.solve(s,0,700,["9,7"])
	check(detour.modes.car.arrived>0 and not detour.agents.any(func(a):return "9,7" in a.path),"traffic uses alternate route")
	for x in range(6,13):r.tiles[s.key(Vector2i(x,6))]=s.tile("road",0)
	var dense=lab.solve(s,0,700)
	check(dense.arrivals+dense.blocked==700 and dense.signal_switches>0,"downtown demand and signals")
	r.tiles["5,7"]=s.tile("bus",0)
	r.tiles["13,7"]=s.tile("bus",0)
	var regular=lab.solve(s,0,500)
	var response=s.Recovery.service(s,r,"bus",Vector2i(5,7),Vector2i(13,7),10)
	var frequent=lab.solve(s,0,500)
	check(response.begins_with("Scheduled") and frequent.schedule_wait_ticks<=regular.schedule_wait_ticks,"bus dispatch schedule")
	r.tiles["5,7"]=s.tile("goods",0)
	r.tiles["13,7"]=s.tile("freight",0)
	var industry=lab.solve(s,0,600)
	check(industry.modes.truck.requested==120 and industry.modes.truck.arrived>0,"industrial freight delivery")
	var overloaded=lab.solve(s,0,2000)
	check(overloaded.modes.truck.waits>industry.modes.truck.waits,"terminal overload increases queues")
	s.save_path="res://data/actual_v015_checkpoint.json"
	check(s.load_game().begins_with("Local"),"load mature network")
	var start=Time.get_ticks_msec()
	var total=0
	for index in range(8):
		var run=lab.solve(s,index,120)
		total+=run.arrivals+run.blocked
	check(total==960,"eight mature regional samples")
	print("Mature sample elapsed ms ",Time.get_ticks_msec()-start)
	quit(failures)
