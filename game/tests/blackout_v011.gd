extends SceneTree
## Matched controlled 30-day blackout replays, from one actual mature state.
func _initialize():
	var start=OS.get_environment("BLACKOUT_START")
	var out=OS.get_environment("BLACKOUT_OUT")
	var rows=[]
	for seed in range(1,9):
		var s=Civilization.new();s.save_path=start
		if not s.load_game().begins_with("Local"):quit(2);return
		s.rng.seed=seed
		var d=AutoDirector.new(s);d.start(false,30)
		var start_shift=s.shifted_peak_mwh
		var cost=s.demand_response_cost_m
		s.disaster(5,"Blackout")
		var intensity=s.regions[5].hazard_intensity
		var initial_hazard_days=s.regions[5].hazard_days
		var local=1.0;var global_power=1.0;var minfood=1.0;var minwater=1.0
		for n in range(30):
			d.before_day();s.simulate_day();d.after_day()
			local=minf(local,float(s.regions[5].stats.power));global_power=minf(global_power,float(s.stats.power));minfood=minf(minfood,float(s.stats.food));minwater=minf(minwater,float(s.stats.water))
		var row={"seed":seed,"start_day":s.day-30,"days":30,"severity":intensity,"hazard_days":initial_hazard_days,"minimum_local_power":local,"minimum_global_power":global_power,"minimum_food":minfood,"minimum_water":minwater,"threshold_failure_days":d.threshold_fail_days,"shifted_mwh":s.shifted_peak_mwh-start_shift,"paid_cost_m":s.demand_response_cost_m-cost,"end_power":s.stats.power,"invariant_flags":d.issues,"public_exact_residual":s.fixed_ledger.residual()}
		rows.append(row);print("BLACKOUT ",row)
		if not d.issues.is_empty():quit(1);return
	var f=FileAccess.open(out,FileAccess.WRITE);f.store_string(JSON.stringify(rows,"  ",false,true));f.close()
	quit()
