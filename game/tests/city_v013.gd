extends SceneTree

var failures=0

func check(value:bool,message:String):
	if not value:failures+=1
	print("PASS " if value else "FAIL ",message)

func _initialize():
	call_deferred("run")

func run():
	var sim=Civilization.new()
	sim.reset(false)
	var projects=preload("res://scripts/city_projects.gd").new()
	var r=sim.regions[0]
	var site=Vector2i(1,1)
	var cash=sim.cash
	var stock=r.inventory.duplicate()
	var before=r.tiles.size()
	var order=projects.begin(sim,0)
	for point in [site,Vector2i(2,1)]:
		var result=sim.build(0,point,"road")
		check(result.begins_with("Construction queued"),"queue road")
		projects.record(sim,order,point)
	check(projects.can_undo(sim),"same-day receipt")
	projects.undo(sim)
	check(sim.cash==cash and sim.fixed_ledger.audit(sim.accounts,sim.cash),"refund balances")
	check(r.inventory==stock and r.tiles.size()==before and not projects.can_undo(sim),"batch undo once")
	var key=r.tiles.keys().filter(func(k):return r.tiles[k].id.begins_with("res_"))[0]
	var source=sim.coords(key)
	var building=r.tiles[key]
	var fee=projects.move_cost(sim,building)
	check(projects.move_error(sim,0,source,Vector2i(19,9))!="","reject offshore relocation")
	projects.relocate(sim,0,source,site)
	check(is_same(building,sim.get_tile(0,site)) and sim.get_tile(0,source).is_empty(),"preserve relocated site")
	check(is_equal_approx(cash-sim.cash,fee) and sim.fixed_ledger.audit(sim.accounts,sim.cash),"move fee balanced")
	order=projects.begin(sim,0)
	sim.build(0,source,"road")
	projects.record(sim,order,source)
	sim.simulate_day()
	check(not projects.can_undo(sim),"no refund after a day")
	var outlook=sim.outlook
	outlook.schedule(sim,0,1,"water",100)
	check(outlook.contracts.is_empty(),"no piped freight")
	outlook.schedule(sim,0,1,"timber",100)
	outlook.schedule(sim,0,1,"timber",100)
	check(outlook.contracts.size()==1,"duplicate route blocked")
	r.inventory.timber=1200
	for region in sim.regions:region.trade_left=50
	var imported=sim.regions[1].inventory.timber
	outlook.dispatch(sim)
	check(outlook.throughput(0)==50 and outlook.throughput(1)==50,"freight respects capacity at both ends")
	check(r.inventory.timber==1150 and sim.regions[1].inventory.timber==imported+50,"stock conserved")
	check(sim.fixed_ledger.audit(sim.accounts,sim.cash),"freight settlement balanced")
	outlook.dispatch(sim)
	check(outlook.throughput(0)==0,"no phantom deliveries when capacity exhausted")
	sim.simulate_day()
	check(not outlook.forecast("population").is_empty(),"population forecast")
	check(outlook.unlock(8000000000.0) and not outlook.unlock(8000000000.0),"milestones awarded once")
	sim.save_path="user://city_v013_test_%s.json"%OS.get_process_id()
	sim.save_game()
	var loaded=Civilization.new()
	loaded.save_path=sim.save_path
	check(loaded.load_game().begins_with("Local"),"restore city")
	check(loaded.outlook.snapshot()==sim.outlook.snapshot(),"outlook and freight survive saves")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(sim.save_path))
	print("CITY V013 failures ",failures)
	quit(failures)
