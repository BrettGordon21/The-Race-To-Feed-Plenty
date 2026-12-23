extends SceneTree
func _initialize():
	var sim=Civilization.new()
	sim.disasters_enabled=false
	sim.import_policy=false
	var land_sites=0
	var types=["res_tower","wheat","produce","protein","waterworks","sewage","nuclear","substation","metro","freight","hospital","school","market","recycle","gaswell","mill","steel","concrete"]
	for r in sim.regions:
		r.pop=1000000000.0
		r.tiles.clear()
		for x in range(Civilization.SIZE):
			for y in range(Civilization.SIZE):
				var pos=Vector2i(x,y)
				if sim.terrain(r.id,pos)!="land": continue
				var id=types[(x*13+y*7+r.id)%types.size()]
				r.tiles[sim.key(pos)]=sim.tile(id,0,3)
				land_sites+=1
		sim.preview_region(r)
	sim.recompute_global()
	assert(sim.stats.pop==8000000000.0)
	var start=Time.get_ticks_msec()
	for i in range(3): sim.simulate_day()
	var elapsed=Time.get_ticks_msec()-start
	var ok=true
	for r in sim.regions:
		for g in r.inventory:
			if not is_finite(r.inventory[g]) or r.inventory[g]<-.0001: ok=false
	print("SCALE BENCHMARK: ",land_sites," active parcels; initial population 8B; 3 daily ticks in ",elapsed,"ms; finite/nonnegative inventory=",ok)
	print("This is a synthetic stress scenario, NOT a successful sustainable civilization.")
	quit(0 if ok else 1)
