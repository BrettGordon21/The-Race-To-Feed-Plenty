extends SceneTree
# Export unposed individual original models plus an articulated posed sample
# for offline showcase; running game constructs the same geometry directly.
func _initialize():
	var map=RegionalMap.new()
	root.add_child(map)
	map.setup(Civilization.new())
	# The actual animation constructors use map-local geometry and material caches.
	var stage=Node3D.new();root.add_child(stage)
	var a=Vector3.ZERO;var b=Vector3(0,0,-2)
	var origin=map.transport_root
	map.transport_root=stage
	map.vehicles.clear();map.road_count=0;map.pedestrian_count=0;map.transit_count=0
	map.road_vehicle(a,b,false,1,"A","B")
	map.road_vehicle(a,b,true,2,"A","B")
	map.road_vehicle(a,b,false,3,"A","B",true)
	for n in range(4):map.pedestrian(a,b,n)
	map.rail_vehicle(a,b,false,0)
	map.rail_vehicle(a,b,true,1)
	map.aircraft_departure(a,b)
	map.ferry_departure(a,b)
	var names=["compact_car","transit_bus","cargo_truck","pedestrian_01","pedestrian_02","pedestrian_03","pedestrian_04","passenger_rail","freight_rail","airliner","ferry"]
	var out=OS.get_environment("RACE_ACTOR_OUTPUT")
	assert(not out.is_empty())
	for i in range(map.vehicles.size()):
		var v=map.vehicles[i];var node:Node3D=v.node
		node.name=names[i];node.transform=Transform3D.IDENTITY
		if v.get("kind","")=="walk":
			var angle=.38 if i%2==0 else -.30
			v.legs[0][0].rotation.x=angle;v.legs[1][0].rotation.x=-angle
			v.legs[0][1].rotation.x=maxf(0,-angle)*.5;v.legs[1][1].rotation.x=maxf(0,angle)*.5
			v.arms[0].rotation.x=-angle*.4;v.arms[1].rotation.x=angle*.4
		var gltf=GLTFDocument.new();var state=GLTFState.new()
		var err=gltf.append_from_scene(node,state)
		if err==OK:err=gltf.write_to_filesystem(state,out.path_join(names[i]+".glb"))
		assert(err==OK)
		print("ACTOR EXPORT ",names[i]," ",err)
	map.transport_root=origin
	quit()
