extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var sim=Civilization.new()
	sim.save_path="res://data/actual_v010_checkpoint.json"
	assert(sim.load_game().begins_with("Local"))
	var map=RegionalMap.new();root.add_child(map);map.setup(sim)
	var first=map.map_root.get_child(0).mesh
	var depth=map.depth_cache[0]
	map.clear_children(map.map_root);map.terrain_cache.clear();map.cached_terrain_order.clear();map.depth_cache.clear()
	var t=Time.get_ticks_usec()
	map.create_land()
	var cold=Time.get_ticks_usec()-t
	first=map.map_root.get_child(0).mesh;depth=map.depth_cache[0]
	map.clear_children(map.map_root)
	t=Time.get_ticks_usec();map.create_land()
	var warm=Time.get_ticks_usec()-t
	assert(is_same(first,map.map_root.get_child(0).mesh) and is_same(depth,map.depth_cache[0]) and map.terrain_cache_hits>0)
	print("V011 TERRAIN CACHE same indexed mesh and bathymetry texture: cold ",cold," us / warm ",warm," us (headless CPU only)")
	var road=AssetFoundry.surface_material("asphalt")
	var facade=AssetFoundry.facade_material("office",Color("#d1d9dd"),10,4)
	assert(road.normal_enabled and road.normal_texture!=null and facade.normal_enabled and facade.normal_texture!=null)
	assert(is_same(road,AssetFoundry.surface_material("asphalt")))
	var n=Node3D.new();root.add_child(n)
	AssetFoundry.facade(n,Vector2(1,2),Vector3.ZERO,0,"office",Color.WHITE,10,4)
	AssetFoundry.facade(n,Vector2(1,2),Vector3.ZERO,0,"office",Color.WHITE,10,4)
	assert(is_same(n.get_child(0).mesh,n.get_child(1).mesh))
	AssetFoundry.set_night_lighting(1)
	assert(facade.emission_energy_multiplier>.5)
	print("V011 MATERIAL CACHE: shared normal texture and quad mesh, responsive window emission")
	quit()
