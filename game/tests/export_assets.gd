extends SceneTree
func _initialize():
	var out_dir=OS.get_environment("RACE_ASSET_OUTPUT")
	if out_dir.is_empty():
		push_error("Set RACE_ASSET_OUTPUT to an absolute output directory.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	var model=Civilization.new()
	var count=0
	for def in model.definitions:
		for variant in range(3):
			var scene=AssetFoundry.site(AssetFoundry.visual_asset(def),count*9+variant*5,variant+1,false,1.0)
			scene.name=def.id+("_v%d"%(variant+1) if variant>0 else "")
			var gltf=GLTFDocument.new()
			var state=GLTFState.new()
			var error=gltf.append_from_scene(scene,state)
			if error==OK:error=gltf.write_to_filesystem(state,out_dir.path_join(scene.name+".glb"))
			scene.free()
			if error!=OK:
				push_error("Asset export failed: "+def.id)
				quit(1)
				return
			count+=1
	print("EXPORTED ",count," original GLB assets")
	quit()
