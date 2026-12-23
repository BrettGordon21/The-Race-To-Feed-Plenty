extends SceneTree
func _initialize():
	var sim=Civilization.new()
	var director=AutoDirector.new(sim)
	var duration=int(OS.get_environment("AUTOPLAY_DAYS")) if not OS.get_environment("AUTOPLAY_DAYS").is_empty() else 365
	director.start(true,duration)
	assert(sim.stats.buildings==0)
	assert(sim.stats.pop==40000)
	var initial=sim.stats.pop
	var start=Time.get_ticks_msec()
	for i in range(duration):
		director.before_day()
		sim.simulate_day()
		director.after_day()
		if sim.day%365==0:print("YEAR ",sim.day/365," pop=",sim.stats.pop," food=",sim.stats.food," water=",sim.stats.water," power=",sim.stats.power," sites=",sim.stats.buildings," cash=",sim.cash)
		if sim.day%3650==0:
			var checkpoint=FileAccess.open("user://century_renewable_checkpoint.json",FileAccess.WRITE)
			checkpoint.store_string(JSON.stringify(director.report()))
	assert(director.constructed>30)
	assert(sim.stats.buildings==director.constructed)
	assert(director.issues.is_empty())
	assert(not director.running)
	assert(sim.stats.pop>initial)
	assert(director.samples.size()>=int(duration/30)+1)
	var path=OS.get_environment("AUTOPLAY_OUTPUT")
	if not path.is_empty():
		var f=FileAccess.open(path,FileAccess.WRITE)
		f.store_string(JSON.stringify(director.report(),"  "))
	print("AUTOPLAY ",duration," DAYS: initial sites 0, built=",director.constructed," blocked=",director.blocked," pop=",sim.stats.pop," food=",sim.stats.food," water=",sim.stats.water," power=",sim.stats.power," cash=",sim.cash," ledger/stock errors=",director.issues.size()," elapsed ms=",Time.get_ticks_msec()-start)
	print("Autoplay report is a stress scenario, not proof of victory.")
	quit()
