extends SceneTree
func _initialize():
	var s=Civilization.new()
	for id in ["aquifer_crisis","credit_crisis","soil_crisis","millennium"]:
		assert(s.start_scenario(id).begins_with("Scenario started"))
		s.simulate_day()
		print("PASS ",id," value=",s.scenario_value()," day=",s.day)
	quit()
