extends SceneTree
func _initialize():
	var s=Civilization.new()
	var source=OS.get_environment("POLICY_START")
	if source.is_empty():source="res://data/actual_v090_checkpoint.json"
	s.save_path=source
	assert(s.load_game().begins_with("Local"))
	var d=AutoDirector.new(s)
	d.start(false,365*5)
	s.elections_enabled=true
	s.pension_funding=.50;s.education_funding=.65;s.prevention_funding=.75;s.business_tax_rate=.25
	var phase_one={}
	for i in range(365*5):
		if i==365*2:
			phase_one={"pension":s.regions[0].pension_coverage,"education":s.regions[0].university_access,"prevention":s.regions[0].prevention_coverage,"company_tax":s.company_tax_collected}
			s.pension_funding=1;s.education_funding=1;s.prevention_funding=1;s.business_tax_rate=.12
		d.before_day();s.simulate_day();d.after_day()
	assert(d.issues.is_empty())
	assert(absf(float(phase_one.pension)-.50)<.001)
	assert(s.regions[0].pension_coverage>.999)
	assert(s.regions[0].prevention_coverage>=float(phase_one.prevention)-.001)
	assert(s.company_tax_collected>float(phase_one.company_tax))
	var report={"reduced_budget_phase":phase_one,"restored_budget_phase":{"pension":s.regions[0].pension_coverage,"education":s.regions[0].university_access,"prevention":s.regions[0].prevention_coverage,"company_tax":s.company_tax_collected},"actual":d.report()}
	var path=OS.get_environment("POLICY_OUTPUT")
	if not path.is_empty():
		var fp=FileAccess.open(path,FileAccess.WRITE);fp.store_string(JSON.stringify(report,"  "));fp.close()
		s.save_path=path+".save.json";s.save_game()
	print("POLICY V090 FIVE-YEAR PASS: reduced ",phase_one,"; restored ",report.restored_budget_phase,"; issues ",d.issues)
	quit()
