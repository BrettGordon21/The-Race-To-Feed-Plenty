extends SceneTree
func _initialize():
	var out=OS.get_environment("DISPATCH_OUT")
	var rows=[]
	for seed in range(1,5):
		var s=Civilization.new();s.save_path="res://data/actual_v011_checkpoint.json"
		if not s.load_game().begins_with("Local"):quit(2);return
		s.rng.seed=seed
		var d=AutoDirector.new(s);d.start(false,60)
		# A controlled independent shock: disable five-sixths of regional generation,
		# preserving batteries and every other region. No real lineage is modified.
		var r=s.regions[5]
		s.disaster(5,"Blackout")
		for t in r.tiles.values():
			if s.catalog[t.id].has("generation"):t.condition=minf(float(t.condition),.15)
		s.rebuild_cache(r,false)
		var local_min=1.0;var global_min=1.0;var min_food=1.0;var min_water=1.0
		var lost_load=0.0;var loss=0.0;var battery=0.0;var charge=0.0;var transfer=0.0;var curtail=0.0;var capacity_loss=0.0
		var start=s.day
		var storage_before=float(r.grid_charge)
		for n in range(60):
			# The first three days intentionally disable repairs to measure physical response.
			if n>=3:d.before_day()
			s.simulate_day();d.after_day()
			local_min=minf(local_min,float(r.stats.power));global_min=minf(global_min,float(s.stats.power));min_food=minf(min_food,float(s.stats.food));min_water=minf(min_water,float(s.stats.water))
			loss+=float(s.utility_flow.power.loss)*24;transfer+=float(s.utility_flow.power.received)*24
			for reg in s.regions:
				var p=reg.power_dispatch
				lost_load+=maxf(0,float(p.requested_mwh)-float(p.served_mwh))
				battery+=float(p.battery_mwh)+float(p.pre_dispatch_battery_mwh)
				capacity_loss+=float(p.get("storage_capacity_loss_mwh",0))
				charge+=float(p.charging_input_mwh);curtail+=float(p.curtailed_mwh)+float(p.grid_rejected_generation_mwh)
		var row={"seed":seed,"start_day":start,"end_day":s.day,"min_local_power":local_min,"min_global_power":global_min,"min_food":min_food,"min_water":min_water,"unserved_mwh":lost_load,"line_loss_mwh":loss,"interregional_received_mwh":transfer,"battery_discharge_mwh":battery,"storage_remaining_after_blackout_mwh":storage_before,"capacity_loss_mwh":capacity_loss,"battery_charge_input_mwh":charge,"curtailment_mwh":curtail,"end_local_power":r.stats.power,"threshold_failure_days":d.threshold_fail_days,"flags":d.issues,"exact_public_residual":s.fixed_ledger.residual()}
		rows.append(row);print("DISPATCH STRESS ",row)
		if not d.issues.is_empty() or loss<=0 or battery<=0 or lost_load<=0:quit(1);return
	var f=FileAccess.open(out,FileAccess.WRITE);f.store_string(JSON.stringify(rows,"  ",false,true));f.close()
	print("V012 DISPATCH STRESS PASS")
	quit()
