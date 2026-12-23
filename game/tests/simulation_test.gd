extends SceneTree

var errors=0
func check(ok:bool,message:String):
	if ok: print("PASS ",message)
	else:
		errors+=1
		push_error("FAIL "+message)

func _initialize():
	var sim=Civilization.new()
	sim.save_path="user://race_feed_test_%d.json"%Time.get_ticks_usec()
	check(sim.regions.size()==8,"eight interconnected regions")
	check(sim.catalog.size()==90,"90 construction definitions")
	var r=sim.regions[0]
	var empty=Vector2i(0,0)
	var before=sim.cash
	var amt=r.inventory.asphalt
	var reply=sim.build(0,empty,"road")
	check(reply.begins_with("Construction queued"),"place valid road")
	check(sim.cash<before and r.inventory.asphalt==amt-8000,"construction reserves cash and materials")
	check(sim.build(0,empty,"road").begins_with("Parcel"),"duplicate parcel rejected")
	var reserved=sim.cash
	check(sim.build(0,Vector2i(19,0),"res_mid").begins_with("This parcel"),"water parcel rejected")
	check(sim.cash==reserved,"rejected build is atomic")
	sim.disasters_enabled=false
	sim.simulate_day()
	sim.simulate_day()
	check(sim.get_tile(0,empty).remaining==0,"construction completes after elapsed days")
	var stock0=sim.regions[0].inventory.steel
	var stock1=sim.regions[1].inventory.steel
	var moved=sim.transfer(0,1,"steel",1000)
	check(moved.begins_with("Transferred") and absf(sim.regions[0].inventory.steel+sim.regions[1].inventory.steel-stock0-stock1)<.001,"regional transfer conserves material")
	var w0=float(sim.regions[0].inventory.solid_waste)
	var w1=float(sim.regions[1].inventory.solid_waste)
	var waste_move=sim.transfer(0,1,"solid_waste",100)
	check(waste_move.begins_with("Transferred") and absf(sim.regions[0].inventory.solid_waste+sim.regions[1].inventory.solid_waste-w0-w1)<.001,"manual waste transfer conserves stock")
	check(sim.transfer(0,1,"solid_waste",-100).begins_with("Insufficient"),"negative transfer rejected")
	var no_money=sim.cash
	check(sim.import_goods(0,"steel",100).begins_with("Imported") and sim.cash<no_money,"import debits treasury")
	check(sim.export_goods(0,"steel",100).begins_with("Exported"),"export succeeds")
	var d=sim.debt
	sim.borrow(5000)
	check(sim.debt==d+5000,"bond issue")
	sim.repay(1000)
	check(sim.debt==d+4000,"principal repayment")
	var mine_region=sim.regions[3]
	var reserves=mine_region.reserves.iron_ore
	for i in range(30): sim.simulate_day()
	check(mine_region.reserves.iron_ore<reserves,"mineral extraction depletes reserves")
	check(sim.stats.pop>0 and sim.stats.pop<Civilization.TARGET,"population evolves")
	for region in sim.regions:
		for g in Civilization.GOODS:
			check(is_finite(region.inventory[g]) and region.inventory[g]>=-0.00001,"nonnegative stock "+str(region.id)+"/"+g)
		for g in region.reserves:
			check(region.reserves[g]>=0,"nonnegative deposit "+str(region.id)+"/"+g)
	var trial=0.0
	for account in sim.accounts: trial+=sim.accounts[account]
	check(absf(trial)<0.00001,"double-entry trial balance")
	check(absf(sim.accounts.Cash-sim.cash)<0.00001,"cash account reconciles")
	sim.disaster(0,"Earthquake")
	check(sim.regions[0].hazard=="Earthquake" and sim.regions[0].hazard_days>0,"disaster alters region")
	var saved_day=sim.day
	var saved_pop=sim.stats.pop
	check(sim.save_game().begins_with("Saved"),"save successful")
	var restored=Civilization.new()
	restored.save_path=sim.save_path
	check(restored.load_game().begins_with("Local"),"load successful")
	check(restored.day==saved_day and absf(restored.stats.pop-saved_pop)<.01,"save restores simulation state")
	check(restored.get_tile(0,empty).id=="road","save restores built tiles")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(sim.save_path))
	# Empty-region stress: no sites, no local power; no crash.
	restored.regions[0].tiles.clear()
	restored.simulate_day()
	check(restored.regions[0].stats.housing==0 and restored.regions[0].stats.power<=1,"empty region handles zero capacity")
	var network_region=restored.regions[0]
	network_region.tiles.clear()
	network_region.tiles["0,0"]=restored.tile("road",0)
	network_region.tiles["2,0"]=restored.tile("road",0)
	var separated=restored.available_trade(network_region)
	var before_network=restored.network_info(network_region)
	network_region.tiles.erase("2,0")
	network_region.tiles["1,0"]=restored.tile("road",0)
	var connected=restored.available_trade(network_region)
	var after_network=restored.network_info(network_region)
	check(before_network.components==2 and before_network.links==0,"disconnected road components")
	check(after_network.components==1 and after_network.links==1 and connected>separated,"connected road throughput bonus")
	print("SIMULATION TEST RESULT: ",errors," failure(s)")
	quit(1 if errors else 0)
