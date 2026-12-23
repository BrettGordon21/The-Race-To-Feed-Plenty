extends RefCounted

# Imported scenes are kept inside res:// for desktop exports. The source
# models live in assets/3d and assets/actors at the repository root.
const MODELS={
	"school":preload("res://assets/models/school.glb"),
	"hospital":preload("res://assets/models/hospital.glb"),
	"bank_branch":preload("res://assets/models/bank_branch.glb"),
	"compact_car":preload("res://assets/models/compact_car.glb"),
	"cargo_truck":preload("res://assets/models/cargo_truck.glb"),
	"transit_bus":preload("res://assets/models/transit_bus.glb")
}

static func instance(id:String)->Node3D:
	var model=MODELS[id].instantiate()
	model.set_meta("model_id",id)
	return model
