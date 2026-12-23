extends SceneTree
# Prolonged embargo: intentionally verifies no unlimited emergency supplies.
func _initialize():
	var s=Civilization.new()
	s.save_path=OS.get_environment("STRESS_START")
	assert(s.load_game().begins_with("Local"))
	var d=AutoDirector.new(s);d.start(false,45)
	var first=s.day;var start_mass=0.0
	for r in s.regions:
		for g in s.RESERVE_RATES:start_mass+=float(r.emergency_food[g])
	s.import_policy=false
	var min_before_14=1.0;var minimum=1.0;var depleted=0
	for i in range(45):
		d.before_day();s.simulate_day();d.after_day()
		if i<14:min_before_14=minf(min_before_14,float(s.stats.food))
		minimum=minf(minimum,float(s.stats.food))
		if s.stats.food<.999 and depleted==0:depleted=i+1
		if (i+1)%7==0:print("EMBARGO day ",i+1," food=",s.stats.food," min reserve=",s.regions.map(func(r):return s.reserve_days(r)).min())
	var mass=0.0
	for r in s.regions:
		for g in s.RESERVE_RATES:mass+=float(r.emergency_food[g])
	print("FINITE RESERVES: start=",start_mass," end=",mass," first 14-day minimum=",min_before_14," minimum=",minimum," first shortage day=",depleted," flags=",d.issues)
	var passed=start_mass>0 and mass<start_mass and depleted>0 and d.issues.is_empty()
	var out=OS.get_environment("STRESS_OUT")
	var f=FileAccess.open(out,FileAccess.WRITE)
	if f:f.store_string(JSON.stringify({"start":first,"end":s.day,"minimum_food_first_14_days":min_before_14,"minimum_food_45d":minimum,"first_shortage_day":depleted,"starting_mass_t":start_mass,"remaining_mass_t":mass,"flags":d.issues,"pass":passed},"  "))
	quit(0 if passed else 1)
