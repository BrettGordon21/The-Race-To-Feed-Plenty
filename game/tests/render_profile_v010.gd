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
	var terrain=map.map_root.get_child(0).mesh.surface_get_arrays(0)
	assert(terrain[Mesh.ARRAY_VERTEX].size()==25921 and terrain[Mesh.ARRAY_INDEX].size()==153600)
	var v=terrain[Mesh.ARRAY_VERTEX];var idx=terrain[Mesh.ARRAY_INDEX];var n=terrain[Mesh.ARRAY_NORMAL]
	assert((v[idx[1]]-v[idx[0]]).cross(v[idx[2]]-v[idx[0]]).dot(n[idx[0]])<0)
	print("INDEXED TERRAIN: ",v.size()," vertices, ",idx.size()/3," triangles; clockwise surface winding checked")
	var balanced=meshes(map.site_root)+meshes(map.transport_root)
	var balanced_time=Time.get_ticks_msec()-t
	await process_frame
	t=Time.get_ticks_msec()
	map.set_quality(0)
	var low_terrain=map.map_root.get_child(0).mesh.surface_get_arrays(0)
	assert(low_terrain[Mesh.ARRAY_VERTEX].size()==9409)
	print("LOW TERRAIN: ",low_terrain[Mesh.ARRAY_VERTEX].size()," vertices")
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
