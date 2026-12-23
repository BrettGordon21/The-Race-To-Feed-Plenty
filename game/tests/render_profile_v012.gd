extends SceneTree
func _initialize():call_deferred("run")
func mesh_count(n:Node)->int:
	var count=1 if n is MeshInstance3D else 0
	for c in n.get_children():count+=mesh_count(c)
	return count
func run():
	var sim=Civilization.new();sim.save_path="res://data/actual_v011_checkpoint.json"
	assert(sim.load_game().begins_with("Local"))
	var map=RegionalMap.new();root.add_child(map);map.setup(sim);map.set_process(false)
	var now_day=sim.day;var now_rng=sim.rng.state;var now_cash=sim.cash
	var max_roads=0;var max_walkers=0;var max_transit=0;var max_ms=0.0
	for i in range(8):
		map.show_region(i)
		assert(map.road_count<=map.MAX_ROAD_AGENTS and map.pedestrian_count<=map.MAX_PEDESTRIANS and map.transit_count<=map.MAX_TRANSIT_AGENTS)
		assert(map.road_count>0 and map.vehicles.any(func(v):return v.get("kind","")=="station_rail"))
		max_roads=maxi(max_roads,map.road_count);max_walkers=maxi(max_walkers,map.pedestrian_count);max_transit=maxi(max_transit,map.transit_count)
		var stamp=Time.get_ticks_usec()
		for n in range(120):map._process(.016)
		var cost=float(Time.get_ticks_usec()-stamp)/120000
		max_ms=maxf(max_ms,cost)
		var full=mesh_count(map.site_root)+mesh_count(map.transport_root)
		map.set_quality(0);map._process(.1)
		var low=mesh_count(map.site_root)+mesh_count(map.transport_root)
		assert(low<full and map.pedestrian_count==0 and (not is_instance_valid(map.plume_root) or not map.plume_root.visible))
		assert(map.batched_instance_count>map.batched_group_count and map.batched_group_count>0)
		var count=0
		for batch in map.site_batch_root.get_children():count+=batch.multimesh.instance_count
		assert(count==map.batched_instance_count)
		var first=map.site_batch_root.get_child(0)
		assert(first.get_meta("submitted_transforms")[0].is_equal_approx(map.site_batch_root.global_transform.affine_inverse()*map.batched_originals[0].global_transform))
		# Dummy rendering server does not provide GPU buffer readback; check submitted CPU transforms.
		assert(not map.batched_originals[0].visible)
		print("REGION ",i," balanced meshes ",full," low ",low," batched ",map.batched_instance_count," into ",map.batched_group_count," groups; visual CPU ms/frame ",cost)
		map.set_quality(1)
		assert(map.batched_group_count>0 and map.site_batch_root.get_child_count()==map.batched_group_count)
		assert(map.batched_instance_count>map.batched_group_count)
		map.restore_site_batches()
		assert(map.batched_group_count==0 and map.site_batch_root.get_child_count()==0)
		await process_frame
	assert(sim.day==now_day and sim.rng.state==now_rng and sim.cash==now_cash)
	# Each vehicle shell's winding is clockwise with outward face normals.
	for key in ["compact-lower","compact-cabin","compact-roof"]:
		var mesh=AssetFoundry.meshes.get("vehicle-shell:"+key)
		assert(mesh!=null)
		var arrays=mesh.surface_get_arrays(0);var verts=arrays[Mesh.ARRAY_VERTEX];var normals=arrays[Mesh.ARRAY_NORMAL]
		for n in range(0,verts.size(),3):
			assert((verts[n+1]-verts[n]).cross(verts[n+2]-verts[n]).dot(normals[n])<0)
	print("V012 RENDER PREBETA: max ",max_roads," roads / ",max_walkers," walkers / ",max_transit," transit; max display CPU ",max_ms," ms/frame, headless only; mesh winding valid.")
	quit()
