extends SceneTree
func _initialize():
	var s=Civilization.new()
	s.save_path=OS.get_environment("START")
	s.load_game()
	var d=AutoDirector.new(s)
	d.start(false,365)
	var a=0
	var b=0
	var c=0
	for n in range(365):
		var t=Time.get_ticks_usec()
		d.before_day()
		a+=Time.get_ticks_usec()-t
		t=Time.get_ticks_usec()
		s.simulate_day()
		b+=Time.get_ticks_usec()-t
		t=Time.get_ticks_usec()
		d.after_day()
		c+=Time.get_ticks_usec()-t
	print("PROFILE microseconds ",a," ",b," ",c)
	print("PROFILE result ",s.day," ",s.stats)
	var dest=OS.get_environment("PROFILE_SAVE")
	if not dest.is_empty():s.save_path=dest;s.save_game()
	quit()
