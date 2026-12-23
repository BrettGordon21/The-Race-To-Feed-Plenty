extends SceneTree
# Deterministic, real-engine replay of the observed blackout at day 304523.
# Supply docs/ACTUAL_1000_SEGMENT_18.save.json as an absolute AUTOPLAY_START.
func _initialize():
	var s=Civilization.new()
	s.save_path=OS.get_environment("AUTOPLAY_START")
	if not s.load_game().begins_with("Local") or s.day!=303120:
		push_error("Use the exact audited day-303120 starting save.")
		quit(2);return
	# Isolate the grid intervention in this replay: household assistance was introduced later.
	s.social_safety_net=false
	s.smart_load_management=true
	var d=AutoDirector.new(s)
	d.start(false,304523-s.day)
	while s.day<304523:
		d.before_day();s.simulate_day();d.after_day()
	var r=s.regions[2]
	print("BLACKOUT REPLAY: day=",s.day," hazard=",r.hazard," generation MW=",r.stats.generation," grid MW=",r.stats.grid," average demand MW=",r.stats.demand," power coverage=",r.stats.power," shifted MWh=",s.shifted_peak_mwh)
	var ok=r.hazard=="Blackout" and float(r.stats.power)>=.999999 and s.shifted_peak_mwh>0 and d.issues.is_empty()
	print("PASS" if ok else "FAIL")
	quit(0 if ok else 1)
