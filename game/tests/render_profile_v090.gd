extends SceneTree
func meshes(node:Node)->int:
	var n=1 if node is MeshInstance3D else 0
	for child in node.get_children():n+=meshes(child)
	return n
func _initialize():
	call_deferred("run")
func run():
	var s=Civilization.new()
	s.save_path="res://data/actual_v090_checkpoint.json"
	assert(s.load_game().begins_with("Local"))
	var map=RegionalMap.new()
	root.add_child(map)
	var t=Time.get_ticks_msec()
	map.setup(s)
	var balanced=meshes(map.site_root)+meshes(map.transport_root)
	var balanced_time=Time.get_ticks_msec()-t
	await process_frame
	t=Time.get_ticks_msec()
	map.set_quality(0)
	var low=meshes(map.site_root)+meshes(map.transport_root)
	var low_time=Time.get_ticks_msec()-t
	await process_frame
	assert(low<balanced)
	# A one-parcel condition change rebuilds only that parcel, not all 338.
	var key=s.regions[0].tiles.keys()[0]
	var unchanged=s.regions[0].tiles.keys()[1]
	var old_node=map.site_nodes[unchanged]
	s.regions[0].tiles[key].condition=.4
	t=Time.get_ticks_msec()
	map.refresh_sites()
	var one_parcel_ms=Time.get_ticks_msec()-t
	assert(map.last_rebuilt_parcels==1)
	assert(is_same(old_node,map.site_nodes[unchanged]))
	print("INCREMENTAL REFRESH: ",map.last_rebuilt_parcels," changed parcel, ",one_parcel_ms," ms; other parcels retained")

	assert(map.site_root.get_child_count()==s.regions[0].tiles.size())
	print("GRAPHICS PROFILE mature region: balanced ",balanced," MeshInstance3D nodes / ",balanced_time," ms initial build; low ",low," nodes / ",low_time," ms refresh; mesh reduction ",100*(1-float(low)/balanced),"% (headless construction, not GPU FPS)")
	quit()
