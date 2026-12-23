extends SceneTree
func expand_foliage(map:RegionalMap):
	for child in map.foliage_root.get_children():
		if child is MultiMeshInstance3D:
			var data:Array=child.get_meta("source_instances")
			var original_mesh=child.get_meta("source_mesh")
			for i in range(data.size()):
				var item=MeshInstance3D.new()
				item.mesh=original_mesh
				item.transform=data[i][0]
				# Color quantization limits material count in the preview.
				var color=data[i][1]
				color=Color(roundf(color.r*12)/12,roundf(color.g*12)/12,roundf(color.b*12)/12)
				item.material_override=AssetFoundry.mat(color)
				map.foliage_root.add_child(item)
			map.foliage_root.remove_child(child)
			child.free()

# The installed Blender importer predates KHR_node_visibility; invisible
# runtime-only effects do not belong in this static demonstration.
func prune_hidden(node:Node):
	for child in node.get_children():
		if child is Node3D and not child.visible:
			node.remove_child(child)
			child.free()
		else:prune_hidden(child)

func _initialize():
	var map=RegionalMap.new()
	root.add_child(map)
	var sim=Civilization.new()
	# Offline demonstration of a developed mixed-use coastal district; not a simulation save.
	var planned=[["res_tower",4],["res_tower",3],["res_mid",2],["res_lux",3],["market",3],["metro",2],["road",1],["road",1],["hospital",2],["school",2],["res_tower",4],["res_mid",3],["res_tower",5],["agro_cooperative",4],["res_modular",2],["park",1],["research_campus",2],["bus",2],["res_tower",5],["res_lux",4],["market",3],["res_mid",3],["res_tower",4],["res_tower",3],["hospital",2],["park",1],["metro",2],["waterworks",2],["sewage",2],["road",1],["road",1],["circular_goods",3],["substation",2],["telecom",2],["res_mid",3],["res_tower",4],["res_modular",2],["res_lux",3],["freight",2],["deep_geothermal",2],["hybrid_renewables",2],["secure_repository",2],["mineral_recovery",2],["bank_branch",2],["regenerative_farm",2],["aquifer_station",2],["renewal_works",2]]
	var z=0
	for entry in planned:
		var p=Vector2i(4+z%9,5+int(z/9))
		if sim.terrain(0,p)=="land":sim.regions[0].tiles[sim.key(p)]=sim.tile(entry[0],0,entry[1])
		z+=1
	# Deliberate demonstration district with a real connected arterial and separate productive farms.
	for x in range(4,13):
		var pos=Vector2i(x,8)
		if sim.terrain(0,pos)=="land":sim.regions[0].tiles[sim.key(pos)]=sim.tile("road",0)
	for y in range(4,12):
		var pos=Vector2i(8,y)
		if sim.terrain(0,pos)=="land":sim.regions[0].tiles[sim.key(pos)]=sim.tile("road",0)
	for entry in [["wheat",12,12],["produce",13,12],["protein",12,13],["oilseed",13,13],["regenerative_farm",14,12],["urban_placeholder",10,12],["telecom",14,8],["desal",16,8],["fish",16,11],["port",16,10],["intermodal_terminal",14,10],["metro",5,10],["metro",6,10],["emergency_depot",7,10],["bus",9,10],["freight",9,7]]:
		var pos=Vector2i(entry[1],entry[2])
		var id="park" if entry[0]=="urban_placeholder" else entry[0]
		if sim.terrain(0,pos)=="land":sim.regions[0].tiles[sim.key(pos)]=sim.tile(id,0,5 if id=="emergency_depot" else 2)
	sim.preview_region(sim.regions[0])
	map.setup(sim)
	for n in range(100):map._process(.06)
	map.set_process(false)
	map.remove_child(map.selector)
	map.selector.free()
	expand_foliage(map)
	# Vertex-coloured terrain and original geometry, with preview-specific water material.
	var ground=StandardMaterial3D.new()
	ground.vertex_color_use_as_albedo=true
	ground.roughness=1.0
	map.map_root.get_child(0).material_override=ground
	var water=StandardMaterial3D.new()
	water.albedo_color=Color("356e7c")
	water.roughness=.4
	map.map_root.get_child(1).material_override=water
	if OS.get_environment("RACE_PREVIEW_NIGHT")=="1":
		AssetFoundry.set_night_lighting(1.0)
	prune_hidden(map)
	var out=OS.get_environment("RACE_PREVIEW_OUTPUT")
	var gltf=GLTFDocument.new()
	var state=GLTFState.new()
	var error=gltf.append_from_scene(map,state)
	if error==OK:error=gltf.write_to_filesystem(state,out)
	print("REGION PREVIEW EXPORT ",error)
	quit(error)
