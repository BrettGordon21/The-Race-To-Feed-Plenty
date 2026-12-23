extends SceneTree
func _initialize():
	var sim=Civilization.new();sim.save_path="user://v012_save_test.json"
	var dest=ProjectSettings.globalize_path(sim.save_path)
	for suffix in ["",".pending",".previous",".rollback"]:
		if FileAccess.file_exists(dest+suffix):DirAccess.remove_absolute(dest+suffix)
	assert(PlayerSave.write(sim).begins_with("Saved game"))
	var old_day=sim.day
	sim.simulate_day()
	assert(PlayerSave.write(sim).begins_with("Saved game"))
	assert(PlayerSave.valid(sim,dest) and PlayerSave.valid(sim,dest+".previous"))
	assert(PlayerSave.load_previous(sim).begins_with("Local") and sim.day==old_day)
	assert(PlayerSave.load_current(sim).begins_with("Local") and sim.day==old_day+1)
	# Reproduce interruption after the primary was renamed, before staging commits.
	assert(DirAccess.rename_absolute(dest,dest+".rollback")==OK)
	assert(PlayerSave.load_current(sim).begins_with("Local") and sim.day==old_day+1)
	assert(not FileAccess.file_exists(dest))
	assert(PlayerSave.write(sim).begins_with("Saved game"))
	# Corrupt current generation; recovery is explicit and doesn't replace it.
	var f=FileAccess.open(dest,FileAccess.WRITE);f.store_string("truncated");f.close()
	assert(PlayerSave.load_current(sim).begins_with("Save integrity failed"))
	assert(PlayerSave.load_previous(sim).begins_with("Local") and sim.day==old_day)
	assert(FileAccess.get_file_as_string(dest)=="truncated")
	for suffix in ["",".pending",".previous",".rollback"]:
		if FileAccess.file_exists(dest+suffix):DirAccess.remove_absolute(dest+suffix)
	print("V012 PLAYER SAVE PASS: verified staged save, previous generation, interruption recovery and explicit corrupted-primary recovery")
	quit()
