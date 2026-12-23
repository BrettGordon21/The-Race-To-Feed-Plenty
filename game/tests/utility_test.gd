extends SceneTree
var failed=0
func check(ok:bool,description:String):
	if ok:print("PASS ",description)
	else:failed+=1;push_error("FAIL "+description)
func _initialize():
	var net=UtilityNetwork.new()
	check(net.route(0,3).size()>2,"multi-hop route across regions")
	var states=[]
	for i in range(8):states.append({"supply":0.0,"need":0.0,"cap":100.0})
	states[0].supply=500.0
	states[3].need=200.0
	var flow=net.share(states,"supply","need","cap",.02)
	check(flow.sent<=100.001 and flow.received<flow.sent,"route has finite throughput and transit losses")
	check(absf(states[0].supply+states[3].supply+flow.loss-500.0)<.00001,"network conserves source water plus delivery and leakage")
	check(states[3].supply<200,"unmet need is not generated magically")
	states[0].supply=500.0;states[0].cap=0;states[3].supply=0
	flow=net.share(states,"supply","need","cap",.02)
	check(flow.received==0,"missing interconnector prevents delivery")
	var reserve_states=[]
	for i in range(8):reserve_states.append({"supply":0.0,"need":0.0,"cap":100.0,"reserve":0.0})
	reserve_states[0].supply=500
	reserve_states[6].need=50
	reserve_states[6].reserve=100
	var reserve_flow=net.share(reserve_states,"supply","need","cap",.02,"reserve")
	check(reserve_flow.sent<=100.01 and reserve_states[6].supply>50,"reserve fill reuses residual capacity rather than inventing new throughput")
	var alternate_cap=[100.0,0.0,100.0,100.0,100.0,100.0,100.0,100.0]
	var alternate=net.feasible_route(0,3,alternate_cap)
	check(not alternate.is_empty() and not 1 in alternate,"alternate path bypasses exhausted transit node")
	var sim=Civilization.new()
	var daily=sim.market_config.daily.iron_ore
	sim.market_reserves.iron_ore=daily+10
	check(sim.market_take("iron_ore",daily*2)==daily,"daily external supply quota enforced")
	check(sim.market_take("iron_ore",1)==0,"same-day quota cannot be reused")
	sim.day+=1
	check(sim.market_take("iron_ore",100)==10,"finite external deposit enforced")
	check(sim.market_reserves.iron_ore==0,"exhausted mineral reserve does not become negative")
	check(sim.market_take("water",500000)==0,"water cannot be silently imported by freight")
	sim.reset()
	check(sim.maximum_scale("nuclear")==10 and sim.maximum_scale("res_tower")==5,"large utility complexes do not increase tower height limits")
	check(sim.build(0,Vector2i(0,0),"res_tower",10).begins_with("This building"),"oversized housing construction rejected")
	var road_key=""
	for k in sim.regions[0].tiles:
		if sim.regions[0].tiles[k].id=="road":road_key=k;break
	var road=sim.regions[0].tiles[road_key]
	var old_capacity=sim.available_trade(sim.regions[0])
	check(sim.upgrade(0,sim.coords(road_key)).begins_with("Expansion"),"normal funded in-place expansion starts")
	check(road.level==1 and road.remaining>0 and road.get("upgrade_pending",false),"old capacity stays operational during expansion")
	check(absf(sim.available_trade(sim.regions[0])-old_capacity)<10000,"freight continues during expansion")
	sim.disasters_enabled=false
	for day in range(10):sim.simulate_day()
	check(road.level==2 and road.remaining==0,"expanded capacity activates on completion")
	print("UTILITY TEST RESULT: ",failed," failure(s)")
	quit(1 if failed else 0)
