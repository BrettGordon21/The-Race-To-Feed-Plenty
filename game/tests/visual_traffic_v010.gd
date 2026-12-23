extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var s=Civilization.new()
	s.reset(true)
	var r=s.regions[0]
	var center=Vector2i(8,8)
	for off in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		r.tiles[s.key(center+off)]=s.tile("road",0)
	var map=RegionalMap.new();root.add_child(map);map.setup(s)
	map.set_process(false)
	var junction=s.key(center)
	assert(map.visual_signals.has(junction))
	var car={}
	for v in map.vehicles:
		if v.get("road",false) and v.get("junction","")==junction:car=v;break
	assert(not car.is_empty())
	var signal_state=map.visual_signals[junction]
	car.phase=.82;signal_state.axis=1-int(car.axis);signal_state.next=-1
	map._process(.04)
	assert(absf(float(car.phase)-.82)<1e-9)
	signal_state.axis=int(car.axis)
	map._process(.04)
	assert(float(car.phase)>.82)
	print("PASS representative car waits at red and moves on green")
	map.zoom=4.4
	AssetFoundry.set_night_lighting(1.0)
	assert(AssetFoundry.lamp_material().emission_energy_multiplier>1.0)
	map.update_night_lights(1.0,.5)
	assert(map.night_light_pool.size()==8 and map.night_light_pool[0].visible)
	map.update_night_lights(0.0,.5)
	assert(not map.night_light_pool[0].visible)
	print("PASS bounded nighttime street lighting and emissive lamp material")
	map.update_rain(true,.1);assert(map.rain_root.visible and map.rain_root.multimesh.instance_count==320)
	map.set_quality(0);map.update_rain(true,.1);assert(not map.rain_root.visible)
	print("PASS storm rain is bounded and disabled in low detail")
	quit()
