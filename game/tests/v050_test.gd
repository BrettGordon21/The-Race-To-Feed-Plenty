extends SceneTree
var issues=0
func check(ok:bool,message:String):
	if ok:print("PASS ",message)
	else:issues+=1;push_error("FAIL "+message)
func _initialize():
	var sim=Civilization.new()
	check(sim.scenarios.size()>=12,"12 scenario campaigns")
	check(not sim.technology_ready("closed_cycle"),"advanced fuel cycle locked initially")
	var day=sim.day
	sim.borrow(100000)
	var cash=sim.cash
	check(sim.reserve_deposit(1000).begins_with("Reserve") and sim.cash==cash-1000 and sim.banking_reserve==1000,"central reserve deposit balances")
	check(sim.reserve_withdraw(1000).begins_with("Reserve") and sim.cash==cash,"reserve withdrawal")
	sim.research_focus="closed_cycle";sim.research_budget=400
	for n in range(365):sim.research_tick()
	check(not sim.technology_ready("closed_cycle"),"university access constrains research throughput")
	for n in range(92):sim.research_tick()
	check(sim.technology_ready("closed_cycle"),"paid research unlocks technology")
	check(sim.cash<cash,"research costs money")
	sim.reset()
	var traffic=TrafficLab.new().solve(sim,0,60)
	check(traffic.arrivals+traffic.blocked==60,"individual sample trip conservation")
	check(sim.start_scenario("blackout").begins_with("Scenario started"),"benchmark scenario loads")
	check(sim.scenario_id=="blackout" and sim.scenario_until-sim.day==730,"scenario clock")
	var before=sim.hazard_count
	sim.simulate_day()
	check(sim.hazard_count>before,"scenario triggers network outage")
	for scenario in sim.scenarios:
		check(sim.start_scenario(scenario.id).begins_with("Scenario started"),"campaign launch: "+scenario.id)
		sim.simulate_day()
		check(sim.day>sim.scenario_started,"campaign advances: "+scenario.id)
	sim.start_scenario("blackout");sim.simulate_day()
	var path="user://v050_test_save.json";sim.save_path=path;sim.save_game()
	var next=Civilization.new();next.save_path=path
	check(next.load_game().begins_with("Local") and next.scenario_id=="blackout" and next.scenario_started==sim.scenario_started,"scenario state survives save/load")
	check(next.regions[0].inventory.has("tailings"),"old saves migrate new inventory")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("V050 TEST: ",issues," failure(s)")
	quit(0 if issues==0 else 1)
