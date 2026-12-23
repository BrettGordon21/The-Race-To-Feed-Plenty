extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS ",msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():
	var sim=Civilization.new()
	sim.save_path="res://data/actual_v090_checkpoint.json"
	check(sim.load_game().begins_with("Local"),"prior checkpoint initializes empty preserved stocks")
	var r=sim.regions[0]
	var pos=Vector2i.ZERO
	for k in r.tiles:
		if r.tiles[k].id=="cold":pos=sim.coords(k);break
	var old_cash=sim.cash
	r.inventory.concrete=10000000;r.inventory.steel=10000000
	check(sim.refit(0,pos,"emergency_depot").begins_with("Refit queued") and sim.cash<old_cash,"food depot requires real construction cash and materials")
	check(sim.get_tile(0,pos).id=="cold" and sim.get_tile(0,pos).get("upgrade_pending",false),"existing cold storage remains during refit")
	var t=sim.get_tile(0,pos)
	t.id="emergency_depot";t.remaining=0;t.upgrade_pending=false;t.erase("refit_to")
	sim.cache.resize(8)
	for region in sim.regions:sim.rebuild_cache(region)
	var prior=sim.cash
	sim.market_day=sim.day;sim.market_left=sim.market_config.daily.duplicate()
	r.trade_left=10000000.0
	sim.replenish_preserved_food()
	var total=0.0
	for g in sim.RESERVE_RATES:total+=float(r.emergency_food[g])
	check(total>0 and sim.cash<prior and sim.reserve_invariant(r),"preserved food is bought from finite market and invoiced")
	var q=float(r.emergency_food.staple)
	sim.import_policy=false;sim.replenish_preserved_food()
	check(float(r.emergency_food.staple)==q,"closed external market prevents reserve purchase")
	sim.save_path="user://reserve_test_v010.json";sim.save_game()
	var loaded=Civilization.new();loaded.save_path=sim.save_path
	check(loaded.load_game().begins_with("Local") and absf(float(loaded.regions[0].emergency_food.staple)-q)<.001,"reserve mass persists")
	var inv=float(r.inventory.staple)
	check(sim.demolish(0,pos).begins_with("Demolished") and absf(float(r.inventory.staple)-inv-q)<.001 and absf(float(r.emergency_food.staple))<.001,"decommissioning last depot releases actual food into ordinary stock")
	check(sim.reserve_invariant(r),"food mass reconciles after unloading")
	print("RESERVE TEST ",failures," failure(s)")
	quit(1 if failures else 0)
