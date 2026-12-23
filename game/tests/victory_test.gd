extends SceneTree
func _initialize():
	var sim=Civilization.new()
	var director=AutoDirector.new(sim)
	var duration=int(OS.get_environment("AUTOPLAY_DAYS")) if not OS.get_environment("AUTOPLAY_DAYS").is_empty() else 365*220
	var out=OS.get_environment("AUTOPLAY_OUTPUT")
	director.start(true,duration)
	var start=Time.get_ticks_msec()
	for i in range(duration):
		director.before_day()
		sim.simulate_day()
		director.after_day()
		if sim.day%365==0:print("YEAR ",sim.day/365," population=",sim.stats.pop," water=",sim.stats.water," power=",sim.stats.power," food=",sim.stats.food," goal_days=",sim.goal_days," longest=",sim.longest_goal_days," sites=",sim.stats.buildings," reserves uranium=",sim.market_reserves.uranium," last reset=",sim.interruption.get("day",-1))
		if sim.day%3650==0:
			var checkpoint=FileAccess.open(out+".checkpoint",FileAccess.WRITE)
			if checkpoint:checkpoint.store_string(JSON.stringify(director.report()))
			sim.save_path=out+".checkpoint.save.json"
			sim.save_game()
		if sim.goal_days>=36500:
			director.running=false
			director.sample()
			break
	director.running=false
	director.sample()
	var f=FileAccess.open(out,FileAccess.WRITE)
	if f:f.store_string(JSON.stringify(director.report(),"  "))
	sim.save_path=out+".save.json"
	sim.save_game()
	print("FINAL DAY ",sim.day," VICTORY=",sim.longest_goal_days>=36500," goal streak=",sim.goal_days," longest=",sim.longest_goal_days," pop=",sim.stats.pop," flags=",director.issues," elapsed ms=",Time.get_ticks_msec()-start)
	quit(1 if not director.issues.is_empty() else (0 if sim.longest_goal_days>=36500 else 2))
