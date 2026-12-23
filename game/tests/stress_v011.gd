extends SceneTree
## Independent finite reserve and bank crisis branches. Neither is part of endurance.
func _initialize():
	var s=Civilization.new();s.save_path=OS.get_environment("STRESS_START")
	if not s.load_game().begins_with("Local"):push_error("Cannot load stress anchor");quit(2);return
	var mode=OS.get_environment("STRESS_MODE")
	var days=130 if mode=="embargo" else 1825
	var d=AutoDirector.new(s);d.start(false,days)
	var first=s.day;var initial_days=s.regions.map(func(r):return s.reserve_days(r))
	var loss_total=0.0
	if mode!="embargo":
		for r in s.regions:
			var b=r.private
			var loss=minf(float(b.reserves),maxf(0,float(b.equity)-float(b.loans)*.045))
			b.equity-=loss;b.reserves-=loss;loss_total+=loss
		s.interest_rate=.10
		s.market_reserves.crude=0.0;s.market_reserves.gas=0.0
	var first_shortage=0;var min90=1.0;var minimum_region90=1.0;var minimum_food=1.0;var minwater=1.0;var minpower=1.0;var peak_poverty=0.0;var poverty_days=0;var min_credit=1.0;var min_hiring=1.0;var max_waste=0.0
	for n in range(days):
		if n==0:s.import_policy=false
		if mode!="embargo":
			if n==3:s.disaster(0,"Hurricane")
			if n==8:s.disaster(1,"Drought")
			if n==90:s.import_policy=true;s.interest_rate=.05
			if n==365:s.disaster(6,"Flood")
		d.before_day();s.simulate_day();d.after_day()
		if n<90:
			min90=minf(min90,float(s.stats.food))
			for r in s.regions:minimum_region90=minf(minimum_region90,float(r.stats.food))
		minimum_food=minf(minimum_food,float(s.stats.food));minwater=minf(minwater,float(s.stats.water));minpower=minf(minpower,float(s.stats.power))
		if first_shortage==0 and float(s.stats.food)<.999:first_shortage=n+1
		peak_poverty=maxf(peak_poverty,float(s.stats.poverty));max_waste=maxf(max_waste,float(s.stats.waste_pressure))
		if float(s.stats.poverty)>=.03:poverty_days+=1
		for r in s.regions:
			min_credit=minf(min_credit,float(r.private.credit));min_hiring=minf(min_hiring,float(r.macro.hiring))
		if (n+1)%30==0 or n==89:print("STRESS ",mode," day=",n+1," food=",s.stats.food," poverty=",s.stats.poverty," reserve=",s.regions.map(func(r):return s.reserve_days(r)).min()," flags=",d.issues)
	var end_days=s.regions.map(func(r):return s.reserve_days(r));var record={"mode":mode,"start":first,"end":s.day,"days":days,"initial_reserve_days":initial_days,"final_reserve_days":end_days,"minimum_food_first_90":min90,"minimum_regional_food_first_90":minimum_region90,"first_global_shortage":first_shortage,"minimum_food":minimum_food,"minimum_water":minwater,"minimum_power":minpower,"peak_poverty":peak_poverty,"poverty_failure_days":poverty_days,"maximum_waste":max_waste,"minimum_credit":min_credit,"minimum_hiring":min_hiring,"bank_loss_m":loss_total,"end_food":s.stats.food,"end_poverty":s.stats.poverty,"end_population":s.stats.pop,"threshold_failure_days":d.threshold_fail_days,"invariant_issues":d.issues,"fixed_postings":s.fixed_ledger.postings,"public_exact_residual":s.fixed_ledger.residual(),"macro":s.regions.map(func(r):return r.macro)}
	var out=OS.get_environment("STRESS_OUT")
	var f=FileAccess.open(out+".json",FileAccess.WRITE);f.store_string(JSON.stringify(record,"  ",false,true));f.close()
	s.save_path=out+".save.json";s.save_game()
	print("STRESS FINAL mode=",mode," 90-day food=",min90," local=",minimum_region90," first global shortage=",first_shortage," peak poverty=",peak_poverty," flags=",d.issues)
	quit(0 if d.issues.is_empty() and min90>=.999 and minimum_region90>=.999 else 1)
