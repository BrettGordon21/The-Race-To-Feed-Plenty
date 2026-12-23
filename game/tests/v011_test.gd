extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS ",msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():
	var sim=Civilization.new()
	sim.save_path="res://data/actual_v010_checkpoint.json"
	check(sim.load_game().begins_with("Local"),"immutable v0.10 checkpoint migrates")
	check(sim.fixed_ledger.audit(sim.accounts,sim.cash),"legacy public balances reconciled as exact integer limbs")
	check(sim.fixed_ledger.opening_day==1180580,"opening migration day retained")
	var old_cash=sim.cash
	sim.post("Cent verification asset","Cent verification liability",.00001234,"Controlled 12.34 dollar test")
	check(sim.fixed_ledger.balances["Cent verification asset"]==[0,1234] and sim.fixed_ledger.balances["Cent verification liability"]==[-1,99998766],"small signed postings preserve 1,234 cents exactly")
	check(sim.cash==old_cash and sim.fixed_ledger.residual()==[0,0],"noncash double entry does not affect cash")
	var statement=sim.fixed_ledger.statement(sim.day)
	check(statement.fixed.residual==[0,0] and statement.fixed.lines["Cent verification asset"]==[0,1234],"cent-exact statement balances")
	var r=sim.regions[0];sim.regional_systems.ensure(r)
	for metric in ["food","water","power","health","employment"]:r.stats[metric]=.20
	r.stats.poverty=.5;r.government.consecutive_terms=8
	var incumbent=r.government.party
	sim.regional_systems.election(sim,r)
	var votes=r.government.last_election.shares;var total=0.0
	for share in votes.values():total+=float(share)
	var platform=sim.regional_systems.PLATFORMS[r.government.party]
	check(votes.size()==3 and absf(total-1.0)<1e-12 and r.government.party!=incumbent,"three competitive parties and normalized votes; controlled low-confidence turnover")
	check(r.government.tax_rate==platform.tax and r.government.funding==platform.funding and r.government.reserve_target==platform.reserve and r.government.agro_goal==platform.agro,"winning platform enacts actual regional policy")
	var path="user://v011_ledger_test.json"
	sim.save_path=path;check(sim.save_game().begins_with("Saved"),"save writes")
	var loaded=Civilization.new();loaded.save_path=path
	check(loaded.load_game().begins_with("Local") and loaded.fixed_ledger.balances["Cent verification asset"]==[0,1234] and loaded.fixed_ledger.audit(loaded.accounts,loaded.cash),"small cents and opening ledger survive JSON")
	var raw=JSON.parse_string(FileAccess.get_file_as_string(path))
	# Strip lossless envelope here to independently exercise the ledger validator.
	for field in ["exact_state","exact_state_size","projection_sha256"]:raw.erase(field)
	raw.fixed_ledger.balances.Cash[1]=int(raw.fixed_ledger.balances.Cash[1])+1
	var bad=FileAccess.open("user://v011_corrupt_test.json",FileAccess.WRITE);bad.store_string(JSON.stringify(raw,"",false,true));bad.close()
	var corrupt=Civilization.new();corrupt.save_path="user://v011_corrupt_test.json"
	check(not corrupt.load_game().begins_with("Local"),"one-cent corruption is rejected, even at federation scale")
	raw=JSON.parse_string(FileAccess.get_file_as_string(path))
	for field in ["exact_state","exact_state_size","projection_sha256"]:raw.erase(field)
	raw.fixed_ledger.baseline.Cash[1]=int(raw.fixed_ledger.baseline.Cash[1])+1
	bad=FileAccess.open("user://v011_corrupt_base.json",FileAccess.WRITE);bad.store_string(JSON.stringify(raw,"",false,true));bad.close()
	corrupt.save_path="user://v011_corrupt_base.json"
	check(not corrupt.load_game().begins_with("Local"),"one-cent month baseline corruption is rejected")
	print("V011 TEST ",failures," failure(s)")
	quit(1 if failures else 0)
