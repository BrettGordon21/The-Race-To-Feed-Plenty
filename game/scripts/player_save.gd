class_name PlayerSave
extends RefCounted
# The interactive save slot uses staged write/verification and a previous
# generation. The numerical engine/long-test checkpoint format is unchanged.
static func valid(sim:Civilization,path:String)->bool:
	if not FileAccess.file_exists(path):return false
	var raw=FileAccess.get_file_as_string(path)
	var parser=JSON.new()
	if parser.parse(raw)!=OK:return false
	var data=parser.data
	if not data is Dictionary or data.get("version",0)!=1:return false
	if not data.get("regions") is Array or data.regions.size()!=8 or not data.get("accounts") is Dictionary:return false
	if not (data.get("day") is float or data.get("day") is int) or not is_finite(float(data.day)) or data.day<0:return false
	return not sim.read_exact_snapshot(raw,data).is_empty()

static func write(sim:Civilization)->String:
	var original=sim.save_path;var dest=ProjectSettings.globalize_path(original)
	var staged=dest+".pending";var backup=dest+".previous";var rollback=dest+".rollback"
	sim.save_path=staged
	var message=sim.save_game()
	sim.save_path=original
	if not message.begins_with("Saved game") or not valid(sim,staged):return "Save verification failed; previous save retained."
	if FileAccess.file_exists(dest):
		# Keep the old readable generation before touching the current slot.
		if valid(sim,dest):
			if DirAccess.copy_absolute(dest,backup)!=OK or not valid(sim,backup):return "Could not protect the previous save; current save retained."
		if FileAccess.file_exists(rollback) and DirAccess.remove_absolute(rollback)!=OK:return "Could not clear a staging file; current save retained."
		if DirAccess.rename_absolute(dest,rollback)!=OK:return "Could not stage the previous save; current save retained."
	elif FileAccess.file_exists(rollback) and valid(sim,rollback) and not valid(sim,backup):
		if DirAccess.copy_absolute(rollback,backup)!=OK:return "Could not protect the recoverable previous save."
	if DirAccess.rename_absolute(staged,dest)!=OK:
		if FileAccess.file_exists(rollback) and not FileAccess.file_exists(dest):DirAccess.rename_absolute(rollback,dest)
		return "Could not finish saving; recoverable prior generation retained."
	if FileAccess.file_exists(rollback):DirAccess.remove_absolute(rollback)
	return "Saved game; previous valid generation protected."

static func load_current(sim:Civilization)->String:
	var original=sim.save_path
	if FileAccess.file_exists(original):
		if not valid(sim,original):return "Save integrity failed. Use Load previous save from the menu."
		return sim.load_game()
	# If the app stopped after staging the old slot, recover it without overwriting.
	var result=load_previous(sim)
	if result.begins_with("Local"):return result
	return "No local save found."

static func load_previous(sim:Civilization)->String:
	var original=sim.save_path
	for candidate in [original+".rollback",original+".previous"]:
		if not valid(sim,candidate):continue
		sim.save_path=candidate
		var result=sim.load_game()
		sim.save_path=original
		if result.begins_with("Local"):return "Local previous save loaded; the primary file was not overwritten."
	return "No intact previous save found."
