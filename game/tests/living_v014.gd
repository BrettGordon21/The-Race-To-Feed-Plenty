extends SceneTree
var failures=0
func check(ok:bool,description:String):
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",description)

func _initialize():
	var s=Civilization.new()
	var office=s.outlook.civic
	var r=s.regions[0]
	var projects=preload("res://scripts/city_projects.gd").new()
	var order=projects.begin(s,0)
	for x in [1,2]:
		var p=Vector2i(x,1)
		s.build(0,p,"road")
		projects.record(s,order,p)
	var paid=s.cash
	projects.undo(s)
	check(projects.redo(s,0)=="Construction restored." and s.cash==paid,"batch redo charges original price")
	projects.undo(s)
	s.zone(0)
	check(projects.redo(s,0)!="Construction restored.","intervening ledger event prevents redo")
	check(s.density_limit(0,"substation")==11 and s.density_limit(0,"road")==s.maximum_scale("road"),"district reinforcement limits")
	var sum_stock=0.0
	r.inventory.produce=r.pop*.0003*.35+200
	for area in s.regions:
		area.trade_left=200
		sum_stock+=area.inventory.produce+area.inventory.biowaste
	s.outlook.schedule(s,0,1,"produce",500,true)
	s.day=1
	s.outlook.dispatch(s)
	check(s.outlook.transit.size()==1 and is_equal_approx(s.outlook.transit[0].tonnes,200),"perishables protect local needs")
	s.outlook.contracts.clear()
	s.save_path="user://living_test_%s.json"%OS.get_process_id()
	s.save_game()
	check(s.load_game().begins_with("Local") and s.outlook.transit.size()==1 and s.regions[0].density==1,"transit and rights survive reload")
	s.day=10
	s.outlook.dispatch(s)
	office=s.outlook.civic
	for area in s.regions:sum_stock-=area.inventory.produce+area.inventory.biowaste
	check(absf(sum_stock)<.001 and office.state.spoiled>0 and s.outlook.transit.is_empty(),"arrival converts spoilage to waste even after cancellation")
	s.hazardous_stored=20000
	office.commission(s)
	office.state.focus=0
	office.state.progress=364
	s.day=365
	office.tick(s)
	check(is_equal_approx(s.hazardous_stored+office.state.sealed,20000) and office.state.sealed==10000,"permanent disposal conserves material")
	check(office.level(0)==1 and office.state.history.size()==1,"funded research and annual history")
	check(s.fixed_ledger.audit(s.accounts,s.cash),"exact ledger after civic projects")
	office.state.pledge="food"
	s.regions[0].stats.food=.9
	check(office.mandate(s)<0,"one region can break a promise")
	var prior=s.legal_parcels[0].size()
	check(office.acquire(s,0).begins_with("Prepared") and s.legal_parcels[0].size()==prior+1,"eligible coastal expansion")
	check(office.fund(s,0,"grant").begins_with("Treasury") and s.regions[0].government.grants==1000,"regional development grant issued")
	office.fund(s,0,"reserve")
	office.fund(s,0,"release")
	check(s.regional_systems.invariant(s) and s.fixed_ledger.audit(s.accounts,s.cash),"public grant and reserve conservation")
	s.save_game()
	s.reset()
	check(s.legal_parcels[0].size()==prior,"reset restores old coastline")
	check(s.load_game().begins_with("Local") and s.legal_parcels[0].size()==prior+1,"coastal rights persist")
	s.day=729
	s.external_food_today=1234
	s.simulate_day()
	check(s.outlook.civic.state.history.back()[8]>=1234,"year-end import observation precedes ecological reset")
	check(s.regions[0].stats.calories>0 and s.regions[0].stats.protein_g>0,"measured nutrition")
	check(s.scenarios.size()>=26,"expanded campaigns")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(s.save_path))
	quit(failures)
