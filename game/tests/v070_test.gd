extends SceneTree
var failures=0
func check(ok:bool,message:String):
	if ok:print("PASS ",message)
	else:failures+=1;push_error("FAIL "+message)
func _initialize():
	var sim=Civilization.new()
	sim.save_path="res://data/extended_world.json"
	check(sim.load_game().begins_with("Local"),"legacy world migrates")
	var r=sim.regions[0]
	check(r.aquifer>=0 and r.aquifer<=r.aquifer_capacity and r.reserves.freshwater<=r.surface_capacity+.01,"groundwater and surface stocks split")
	r.reserves.freshwater=10;r.aquifer=12
	check(sim.withdraw_freshwater(r,50)==22 and r.aquifer==0 and r.reserves.freshwater==0,"freshwater cannot exceed combined stocks")
	r.aquifer=r.aquifer_capacity*.10
	check(sim.withdraw_freshwater(r,100,true,true)==0,"strategic aquifer reserve protected outside emergencies")
	r.heat_stock_mwh=240
	check(sim.thermal_supply(r,100)==10 and r.heat_stock_mwh==0,"geothermal cannot generate beyond heat stock")
	sim.recharge_water(r,sim.geography[0])
	check(r.aquifer>0 and r.reserves.freshwater>0,"rain and aquifer recharge")
	sim.simulate_day()
	var b=r.private
	for n in range(24):sim.private_month(r)
	check(b.loans>0 and b.defaults>0 and absf(b.reserves+b.loans-b.household-b.business-b.equity)<.01,"bank lending, default and accounting identity")
	var pos=Vector2i(0,0);r.tiles[sim.key(pos)]=sim.tile("road",0)
	var d=sim.catalog.road
	for g in d.materials:r.inventory[g]=100000000
	var before=sim.renewal_mass;var recovered=sim.renewal_recovered
	check(sim.renew_site(0,pos).begins_with("Renewal queued"),"paid replacement queued")
	check(sim.renewal_mass>before and sim.renewal_recovered==recovered,"old stock recovered only at project completion")
	for n in range(65):sim.simulate_day()
	check(sim.renewal_completed>0 and sim.renewal_recovered+sim.renewal_residue>0,"component replacement completes and recovers mass")
	check(absf(sim.renewal_mass-sim.renewal_recovered-sim.renewal_residue)<.01,"completed replacement mass reconciles")
	sim.external_food_today=10000000;sim.external_soil=.8;sim.agricultural_contracts=false;sim.ecology_tick()
	check(sim.external_soil<.8,"unsupported imported food degrades soil")
	sim.external_food_today=10000000;sim.agricultural_contracts=true;var old=sim.external_soil;sim.ecology_tick()
	check(sim.external_soil>old,"funded contracts restore soil")
	var t=TrafficLab.new().solve(sim,0,40)
	check(t.arrivals+t.blocked==40 and t.modes.has("truck") and t.modes.has("metro"),"modal traffic arrivals and blocked count reconcile")
	var path="user://v070_test_save.json";sim.save_path=path;sim.save_game()
	var restored=Civilization.new();restored.save_path=path
	check(restored.load_game().begins_with("Local") and restored.regions[0].private.loans>0 and restored.renewal_completed==sim.renewal_completed,"private and renewal state persists")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("V070 TEST: ",failures," failure(s)")
	quit(1 if failures else 0)
