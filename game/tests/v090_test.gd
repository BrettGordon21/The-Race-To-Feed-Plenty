extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS ",msg)
	else:failures+=1;push_error("FAIL "+msg)

func _initialize():
	var sim=Civilization.new()
	var transport=sim.passenger_network
	var firms=sim.firm_economy
	var a=transport.local_passengers(1000,{"walk":50,"metro":200,"bus":160,"car":100})
	check(a==[50.0,200.0,160.0,80.0,490.0,0.0],"shared bus and car road capacity")
	a=transport.local_passengers(100,{"walk":100,"metro":100,"bus":100,"car":100})
	check(a==[12.0,62.0,18.0,8.0,100.0,89.75],"passengers cannot exceed requested trips")
	sim.cache.resize(8)
	for r in sim.regions:
		r.pop=1000000.0
		r.tiles.clear()
		for x in range(5):
			r.tiles[sim.key(Vector2i(x,6))]=sim.tile(["road","bus","metro","port","airport"][x],0,2)
		r.tiles["0,5"]=sim.tile("res_tower",0,2)
		r.stats.power=1.0;r.stats.food=1.0;r.stats.water=1.0;r.stats.employment=.90;r.stats.health=1.0
		sim.rebuild_cache(r)
	sim.day=30
	sim.transport_snapshot=transport.solve(sim)
	check(transport.world_invariant(sim),"interregional departures, arrivals and rail intermediate capacities reconcile")
	var moved=0.0
	for r in sim.regions:
		check(transport.invariant(r),"regional passenger capacity "+str(r.id))
		moved+=r.journey.external_served
	check(moved>0,"interregional network moves passengers")
	# The operational activity factor is calculated from actual fuel/utility inputs.
	for group in sim.cache[0].sites:
		if group.id in ["airport","bus"]:group.activity=0.0
	var starved=transport.cap_for(sim,sim.regions[0])
	check(starved.air==0.0 and starved.bus==0.0,"fuel-starved aircraft and motor coaches cannot carry passengers")
	for group in sim.cache[0].sites:group.activity=1.0
	if FileAccess.file_exists("/bin/false"):
		sim.rust_path="/bin/false"
		var fallback=transport.solve(sim)
		check(fallback.served>0 and sim.transport_native_status.begins_with("Native transport unavailable"),"failed native command uses functional Godot passenger fallback")
		sim.rust_path=""

	var original=float(sim.transport_snapshot.rows[0].external_arrivals)
	sim.transport_snapshot.rows[0].external_arrivals+=100
	check(not transport.world_invariant(sim),"mismatched arrival count is detected")
	sim.transport_snapshot.rows[0].external_arrivals=original
	var r=sim.regions[0]
	firms.ensure(r)
	var previous_tax=sim.company_tax_collected
	var previous_cash=sim.cash
	firms.month(sim,r)
	check(firms.invariant(r),"sector deposits and loans reconcile to banking aggregate")
	check(firms.global_invariant(sim),"company-tax ledger and sum of independent sector payments reconcile")
	check(sim.company_tax_collected>previous_tax and sim.cash>previous_cash,"paid profits tax enters public cash")
	var procurement=0.0;var received=0.0
	for f in r.firms.values():
		procurement+=f.procurement;received+=f.contract_revenue
	check(absf(procurement-received)<.001 and procurement>0,"company-to-company paid procurement conserves funds")
	var tax=sim.company_tax_collected
	sim.business_tax_rate=0.0
	firms.month(sim,r)
	check(sim.company_tax_collected==tax,"zero company tax stops company tax receipts")
	# Funding sliders must change actual cash and coverage, not merely display.
	sim.pensions_enabled=true;sim.education_grants=false;sim.preventive_health=false
	sim.pension_funding=.50
	sim.ensure_cohorts(r)
	var pension_due=float(r.cohorts.seniors)*30*.65/1000000
	var pension_paid=sim.pension_cost_m
	sim.age_policy_month(r)
	check(absf((sim.pension_cost_m-pension_paid)-pension_due*.50)<.000001 and absf(r.pension_coverage-.50)<.000001,"50 percent retirement budget pays half the benefit and changes coverage")
	sim.fiscal_month()
	check(absf(sim.fiscal_snapshot.balance_error)<.001,"public revenue, spending, financing and cash reconcile")
	# Two neighboring residential/office parcels do not create an imaginary road.
	var lab=preload("res://scripts/traffic_lab.gd").new()
	var nodes={"0,0":"res_mid","1,0":"office","2,0":"market"}
	check(lab.find_path(sim,nodes,"0,0","2,0","car").is_empty(),"drivers cannot travel through unrelated buildings")
	check(lab.find_path(sim,nodes,"0,0","2,0","walk").size()==3,"sidewalk paths can connect adjacent developments")
	nodes["1,0"]="road"
	check(lab.find_path(sim,nodes,"0,0","2,0","car").size()==3,"road-connected drivers can reach destination")
	nodes={"0,0":"res_mid","1,0":"metro","2,0":"metro","3,0":"office"}
	var trip=lab.multi_trip(sim,nodes,"0,0","3,0",["1,0","2,0"],"metro")
	check(trip.path.size()==4 and trip.edge_modes==["walk","metro","walk"],"train sample walks to stops, rides real rail and walks to destination")
	sim.save_path="user://v090_test.json";sim.save_game()
	var copy=Civilization.new();copy.save_path=sim.save_path
	check(copy.load_game().begins_with("Local"),"new snapshot reloads")
	check(copy.pension_funding==.50 and copy.business_tax_rate==0 and absf(copy.company_tax_collected-sim.company_tax_collected)<.000001,"company tax policy and receipts persist")
	check(copy.firm_economy.invariant(copy.regions[0]) and copy.passenger_network.world_invariant(copy),"business accounts and passenger network persist")
	print("V090 TEST: ",failures," failure(s)")
	quit(1 if failures>0 else 0)
