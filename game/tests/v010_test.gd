extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS ",msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():
	var sim=Civilization.new();sim.save_path="res://data/actual_v090_checkpoint.json"
	check(sim.load_game().begins_with("Local"),"exact v090 save can migrate")
	var a=sim.regions[0];var b=sim.regions[1]
	for r in sim.regions:
		sim.firm_economy.ensure(r);sim.regional_systems.ensure(r)
	# Create a known finite link with spare destination capacity.
	var old_pop=float(a.pop)+float(b.pop)
	var old_money=float(a.private.household)+float(b.private.household)
	var ah=a.stats.housing;var bh=b.stats.housing
	a.stats.housing=a.pop*.90;b.stats.housing=b.pop*1.20
	a.hazard_days=20
	sim.transport_snapshot={"links":[{"from":0,"to":1,"mode":"rail","passengers":100000.0}]}
	sim.regional_systems.migrate(sim)
	check(a.relocation.last_out>0 and absf(float(a.relocation.last_out)-float(b.relocation.last_in))<.001,"constrained relocation moves actual residents")
	check(absf(float(a.pop)+float(b.pop)-old_pop)<.001 and absf(float(a.private.household)+float(b.private.household)-old_money)<.001,"people and deposits conserved")
	check(sim.regional_systems.invariant(sim),"regional relocation invariant")
	a.stats.housing=ah;b.stats.housing=bh
	# Record an actual delivered shipment invoice. Force it above the buyer's
	# liquid capital, then verify the matched receivable survives and is collected.
	var original_bank=float(a.private.reserves)+float(b.private.reserves)
	var buyer_cash=float(b.private.business)
	sim.trade_invoices={"0:1":buyer_cash+1000.0}
	sim.regional_systems.settle_trade(sim)
	check(float(b.trade_finance.unsettled)>0 and absf(float(a.trade_finance.receivable)-float(b.trade_finance.unsettled))<.001,"unpaid trade invoice remains matched payable/receivable")
	check(absf(float(a.private.reserves)+float(b.private.reserves)-original_bank)<.001,"trade paid using conserved bank reserves")
	check(sim.regional_systems.invariant(sim),"trade ledger invariant")
	var owed=float(b.trade_finance.unsettled)
	# Supply bank-matched external capital for the controlled follow-up payment.
	b.private.business+=owed;b.private.reserves+=owed
	sim.regional_systems.settle_trade(sim)
	check(float(b.trade_finance.unsettled)<.001 and float(a.trade_finance.receivable)<.001,"arrears settled with subsequent available capital")
	# Local government borrows from central treasury; later actual wage tax repays it.
	sim.firm_economy.month(sim,a);a.government.cash=0.0;a.government.tax_rate=0.0
	sim.regional_systems.government_month(sim,a)
	check(float(a.government.debt)>0 and absf(float(a.government.debt)-float(sim.accounts["Regional loan receivable"]))<.001,"regional borrowing creates equal central receivable")
	var outstanding=float(a.government.debt)
	a.government.tax_rate=.08;a.firm_month.wages=a.pop*200/1000000
	sim.regional_systems.government_month(sim,a)
	check(float(a.government.debt)<outstanding and sim.regional_systems.invariant(sim),"regional tax finances debt repayment and services")
	# Confirm measured price competition and native fallback.
	var f=a.firms.food_retail
	f.enterprises[0].quote=.80;f.enterprises[1].quote=1.40;f.enterprises[2].inactive=5
	var shares=sim.firm_economy.quote_weights(f,.10)
	check(float(shares[3])>float(shares[4]) and float(shares[4])>float(shares[5]),"price competition and temporary failure influence market shares")
	check(absf(float(shares[3])+float(shares[4])+float(shares[5])-1)<1e-10,"market shares conserve demand")
	if FileAccess.file_exists("/bin/false"):
		sim.rust_path="/bin/false";sim.firm_economy.prepare_market(sim)
		check(sim.firm_economy.native_status.begins_with("Native competition unavailable") and sim.firm_economy.prepared_market.size()==48,"invalid native executable preserves the 48 deterministic sector allocations")
		sim.rust_path=""
	# Force a controlled loss of confidence; elected local policy must react.
	var prior_stats=a.stats.duplicate()
	var party=str(a.government.party);a.government.tax_rate=.03
	var prior_elections=int(a.government.elections)
	for metric in ["food","water","power","health","employment"]:a.stats[metric]=.2
	a.stats.poverty=.5
	sim.regional_systems.election(sim,a)
	check(int(a.government.elections)==prior_elections+1 and a.government.party!=party and absf(float(a.government.tax_rate)-.03)>.001,"lost regional mandate changes party and local tax policy")
	a.stats=prior_stats
	var caps=sim.passenger_network.scheduled_caps({"bus":149.0,"metro":3001.0,"rail":1299.0,"ship":999.0,"air":999.0})
	check(caps.bus==144 and caps.metro==2400 and caps.rail==680 and caps.ship==840 and caps.air==840,"scheduled seats cannot exceed terminal capacity")
	sim.save_path="user://v010_regression_save.json";sim.save_game()
	var restored=Civilization.new();restored.save_path=sim.save_path
	check(restored.load_game().begins_with("Local") and absf(float(restored.regions[0].government.debt)-float(a.government.debt))<.001,"regional government and firms persist")
	print("V010 TEST ",failures," failure(s)")
	quit(1 if failures else 0)
