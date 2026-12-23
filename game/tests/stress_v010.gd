extends SceneTree
func _initialize():
	var sim=Civilization.new()
	sim.save_path=OS.get_environment("STRESS_START") if not OS.get_environment("STRESS_START").is_empty() else "res://data/actual_v090_checkpoint.json"
	assert(sim.load_game().begins_with("Local"))
	var director=AutoDirector.new(sim);director.start(false,1825)
	sim.elections_enabled=true
	var start=sim.day
	var reserve_start=sim.regions.map(func(r):return sim.reserve_days(r))
	var loss_total=0.0
	# External bank asset shock: reduce both reserves and bank equity, without
	# inventing a withdrawal of protected household deposits.
	for r in sim.regions:
		var b=r.private
		var loss=minf(float(b.reserves),maxf(0,float(b.equity)-float(b.loans)*.05))
		b.reserves-=loss;b.equity-=loss;loss_total+=loss
		b.wholesale_loss=float(b.get("wholesale_loss",0))+loss
	sim.interest_rate=.10
	var prior_reserves=sim.market_reserves.duplicate()
	sim.market_reserves.crude=0.0;sim.market_reserves.gas=0.0
	# Severe but temporary market interruption, separate from the continuous test.
	var lowest_food=1.0;var lowest_water=1.0;var lowest_power=1.0
	var peak_poverty=0.0;var peak_waste=0.0;var poverty_days=0;var waste_days=0;var essentials_days=0
	for i in range(1825):
		if i==3:sim.disaster(0,"Hurricane")
		if i==8:sim.disaster(1,"Drought")
		if i==14:sim.import_policy=false
		if i==28:sim.import_policy=true
		if i==45:sim.interest_rate=.05
		if i==365:sim.disaster(6,"Flood")
		director.before_day();sim.simulate_day();director.after_day()
		lowest_food=minf(lowest_food,float(sim.stats.food));lowest_water=minf(lowest_water,float(sim.stats.water));lowest_power=minf(lowest_power,float(sim.stats.power))
		peak_poverty=maxf(peak_poverty,float(sim.stats.poverty));peak_waste=maxf(peak_waste,float(sim.stats.waste_pressure))
		if float(sim.stats.poverty)>=.03:poverty_days+=1
		if float(sim.stats.waste_pressure)>=.1:waste_days+=1
		if minf(float(sim.stats.food),minf(float(sim.stats.water),float(sim.stats.power)))<.999:essentials_days+=1
		if (i+1)%365==0:print("STRESS YEAR ",(i+1)/365," day ",sim.day," essentials ",sim.stats.food," ",sim.stats.water," ",sim.stats.power," poverty ",sim.stats.poverty," flags ",director.issues)
	var out=OS.get_environment("STRESS_OUT")
	var record={"start":start,"reserve_days_start":reserve_start,"reserve_days_end":sim.regions.map(func(r):return sim.reserve_days(r)),"end":sim.day,"days":sim.day-start,"bank_loss_m":loss_total,"initial_crude":prior_reserves.crude,"initial_gas":prior_reserves.gas,"final_crude":sim.market_reserves.crude,"final_gas":sim.market_reserves.gas,"peak_poverty":peak_poverty,"peak_waste":peak_waste,"poverty_failure_days":poverty_days,"waste_failure_days":waste_days,"essential_failure_days":essentials_days,"minimum_food":lowest_food,"minimum_water":lowest_water,"minimum_power":lowest_power,"final_food":sim.stats.food,"final_water":sim.stats.water,"final_power":sim.stats.power,"final_population":sim.stats.pop,"final_poverty":sim.stats.poverty,"invariant_issues":director.issues,"threshold_failure_days":director.report().threshold_failure_days,"migration":sim.migration_snapshot}
	var f=FileAccess.open(out+".json",FileAccess.WRITE);f.store_string(JSON.stringify(record,"  "));f.close()
	sim.save_path=out+".save.json";sim.save_game()
	print("STRESS RESULT ",record)
	quit(0 if director.issues.is_empty() else 1)
