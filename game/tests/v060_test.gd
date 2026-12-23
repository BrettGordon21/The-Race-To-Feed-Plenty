extends SceneTree
var failures=0
func check(ok:bool,description:String):
	if ok:print("PASS ",description)
	else:failures+=1;push_error("FAIL "+description)
func _initialize():
	var sim=Civilization.new()
	check(sim.catalog.size()==90,"90 site definitions")
	check(not sim.technology_ready("hybrid_renewables") and not sim.technology_ready("mineral_recovery"),"new technologies initially locked")
	sim.save_path="res://data/extended_world.json"
	check(sim.load_game().begins_with("Local"),"mature treasury test fixture loads")
	for r in sim.regions:r.university_access=1.0
	sim.research_focus="regenerative_materials";sim.research_budget=400
	var funds=sim.cash
	for day in range(730):sim.research_tick()
	check(sim.technology_ready("mineral_recovery") and sim.cash<funds,"paid mineral research unlocks after time")
	sim.research_focus="renewable_transition"
	for day in range(1095):sim.research_tick()
	check(sim.technology_ready("deep_geothermal"),"paid energy transition research")
	var r=sim.regions[0]
	var pos=Vector2i(0,0)
	r.tiles[sim.key(pos)]=sim.tile("closed_cycle",0)
	r.inventory.concrete=10000000;r.inventory.steel=10000000;r.inventory.copper=1000000
	var cash=sim.cash
	var steel=float(r.inventory.steel)
	check(sim.refit(0,pos,"deep_geothermal").begins_with("Refit queued"),"paid closed-cycle to deep geothermal refit starts")
	var t=sim.get_tile(0,pos)
	check(t.id=="closed_cycle" and t.remaining>0 and t.upgrade_pending,"old plant remains active during refit")
	check(sim.cash<cash and absf(r.inventory.steel-(steel-sim.catalog.deep_geothermal.materials.steel*.65))<.001,"new refit consumes materials and cash")
	var m=sim.catalog.mineral_recovery
	check(absf(m.inputs.tailings-m.outputs.aggregate-m.outputs.hazardous_waste)<.001,"beneficiation conserves modeled tailings mass")
	check(sim.catalog.deep_geothermal.inputs.is_empty() and sim.catalog.hybrid_renewables.inputs.is_empty(),"replacements use no fresh uranium")
	check(sim.catalog.secure_repository.landfill>sim.catalog.repository.landfill,"containment expansion is finite and larger")
	var s=sim.regions[1]
	s.tiles[sim.key(pos)]=sim.tile("repository",0)
	s.landfill_used=900000000.0
	s.inventory.concrete=10000000;s.inventory.steel=10000000;s.inventory.plastic=1000000
	check(sim.refit(1,pos,"secure_repository").begins_with("Refit queued") and s.landfill_used==900000000.0,"repository refit preserves accumulated waste")
	sim.waste_prevention=.4;sim.mineral_fill_used=1234;sim.hazardous_stored=123
	var path="user://v060_test_save.json";sim.save_path=path;sim.save_game()
	var next=Civilization.new();next.save_path=path
	check(next.load_game().begins_with("Local") and absf(next.waste_prevention-.4)<.001 and next.mineral_fill_used==1234 and next.hazardous_stored==123,"new material accounting persists")
	next.reset()
	check(next.waste_prevention==0 and not next.technology_ready("mineral_recovery"),"new world resets policy and research")
	next.save_path="res://data/extended_world.json"
	check(next.load_game().begins_with("Local") and next.regions[0].inventory.has("hazardous_waste") and next.research.has("renewable_transition"),"v0.5 save migration supplies new commodity and technology")
	var a=AutoDirector.new(next);a.start(false,365)
	for day in range(365):
		a.before_day();next.simulate_day();a.after_day()
	check(a.issues.is_empty() and next.stats.pop>next.TARGET,"actual 365-day legacy world simulation: intact accounts/inventory/population")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("V060 TEST: ",failures," failure(s)")
	quit(1 if failures else 0)
