extends SceneTree
func _initialize():
	var sim=Civilization.new()
	var r=sim.regions[0]
	var new_types=["aquifer_station","regenerative_farm","bank_branch","renewal_works"]
	for id in new_types:
		for g in sim.catalog[id].materials:r.inventory[g]=10000000.0
		var chosen=Vector2i(-1,-1)
		for y in range(20):
			for x in range(20):
				var p=Vector2i(x,y)
				if sim.terrain(0,p)=="land" and not r.tiles.has(sim.key(p)):
					chosen=p;break
			if chosen.x>=0:break
		assert(sim.build(0,chosen,id).begins_with("Construction queued"))
		print("PASS paid construction ",id)
	for n in range(110):sim.simulate_day()
	for id in new_types:
		var done=false
		for tile in r.tiles.values():
			if tile.id==id and tile.remaining==0:done=true
		assert(done)
		print("PASS completed construction ",id)
	assert(float(r.stats.industrial_water)>0)
	print("PASS regional industrial water deducted ",r.stats.industrial_water)
	quit()
