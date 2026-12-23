extends SceneTree
var failures=0
func check(ok:bool,message:String):
	if ok:print("PASS ",message)
	else:failures+=1;push_error("FAIL "+message)
func _initialize():
	var s=Civilization.new()
	s.reset(true)
	check(absf(float(s.regions[0].cohorts.children)+float(s.regions[0].cohorts.adults)+float(s.regions[0].cohorts.seniors)-5000)<.001,"fresh cohort counts match pioneer population immediately")
	check(absf(float(s.regions[0].private.household)-12.5)<.001,"fresh household deposits match actual pioneer population")
	s.import_policy=false
	s.disasters_enabled=false
	var r:Dictionary=s.regions[0]
	r.tiles.clear()
	r.pop=100000.0
	r.skills=1.0
	r.soil=1.0
	r.soil_organic=1.0
	r.tiles["0,0"]=s.tile("medicine",0)
	r.inventory.water=1000000.0
	r.inventory.gas=100000.0
	r.inventory.plastic=100000.0
	s.cache.resize(8)
	s.rebuild_cache(r)
	var before=float(r.inventory.water)
	var initial_medicine=float(r.inventory.medicine)
	var population=float(r.pop)
	s.sim_region(r,{"weather":1.0,"generation":500.0,"actual_demand":500.0,"grid":500.0,"emissions":0.0,"power":1.0,"water_supply":0.0,"sewage":0.0,"reuse":0.0,"pipe":0.0,"intertie":0.0,"water_need":population*.15+45000})
	check(absf(float(r.stats.industrial_water)-45000)<.001,"recipe and operating water counted once")
	check(absf(before-float(r.inventory.water)-population*.15-45000)<.001,"potable and industrial water stock reconcile")
	check(absf(float(r.wastewater)-(population*.15*.8+45000*.6))<.001,"actual sewage returns reconcile")
	check(absf(float(r.inventory.medicine)-initial_medicine-650)<.001,"recipe production correct")
	check(absf(float(s.cache[0].industry_water)-45000)<.001,"utility forecast includes explicit recipe water")
	# A hospital must not report service without its physical medicine inputs.
	r.tiles.clear()
	r.tiles["0,0"]=s.tile("hospital",0)
	r.inventory.water=1000000.0
	for region in s.regions:region.inventory.medicine=0.0
	s.rebuild_cache(r)
	s.sim_region(r,{"weather":1.0,"generation":500.0,"actual_demand":500.0,"grid":500.0,"emissions":0.0,"power":1.0,"water_supply":0.0,"sewage":0.0,"reuse":0.0,"pipe":0.0,"intertie":0.0,"water_need":float(r.pop)*.15+15000})
	check(r.stats.health==0.0,"medicine-starved hospital cannot provide full health coverage")
	r.inventory.medicine=1000.0;r.inventory.water=1000000.0
	s.sim_region(r,{"weather":1.0,"generation":500.0,"actual_demand":500.0,"grid":500.0,"emissions":0.0,"power":1.0,"water_supply":0.0,"sewage":0.0,"reuse":0.0,"pipe":0.0,"intertie":0.0,"water_need":float(r.pop)*.15+15000})
	check(r.stats.health>.99,"supplied hospital delivers medical coverage")
	# Verify reserve purchases are genuinely residual and cannot bypass shortage or freight.
	s.reset()
	s.simulate_day()
	for rr in s.regions:
		rr.stats.food=1.0
		rr.inventory.staple=0.0
		rr.trade_left=0.0
	s.market_day=s.day
	s.market_left={"staple":2500.0,"produce":0.0,"protein":0.0,"food_oil":0.0}
	var rr:Dictionary=s.regions[0]
	rr.trade_left=100.0
	s.regions[1].stats.food=.95
	var purchased=s.buffer_food_purchased
	s.replenish_food_buffer()
	check(s.buffer_food_purchased==purchased,"a regional shortage suppresses reserve purchases")
	s.regions[1].stats.food=1.0
	s.replenish_food_buffer()
	check(s.buffer_food_purchased>purchased and s.buffer_food_purchased-purchased<=100.001 and rr.trade_left>=-.001,"reserve uses residual freight and market quota")
	check(s.buffer_food_cost_m>0 and s.market_left.staple<2500,"reserve is paid and deducted from market stock")
	# Bound and pay for an actual temporal demand shift, with no energy creation.
	s.research.renewable_transition=1.0
	var loads=s.schedule_load(100,116,120)
	check(absf(loads[0]+loads[1]+loads[2]+loads[3]-400)<.001,"flexible load shifts preserve total energy")
	check(loads[0]==84.0 and loads[2]==116.0 and s.shifted_peak_mwh>=24 and s.demand_response_cost_m>0,"bounded paid peak shift respects grid capacity")
	var before_shift=s.shifted_peak_mwh;var before_cost=s.demand_response_cost_m
	loads=s.schedule_load(100,150,116)
	check(loads[0]==84.0 and loads[2]==116.0 and absf(loads[0]+loads[1]+loads[2]+loads[3]-400)<.001,"generation-constrained shift conserves total demand")
	check(s.shifted_peak_mwh-before_shift==24.0 and s.demand_response_cost_m>before_cost,"generation-constrained shift is paid")
	s.smart_load_management=false
	loads=s.schedule_load(100,116,120)
	check(loads[0]==80.0 and loads[2]==120.0,"disabled demand response leaves the original load profile")
	# Test the public-to-private transfer and private banking accounting identity.
	s.social_safety_net=true
	var bank:Dictionary=s.regions[0].private
	var starting_reserves=float(bank.reserves);var starting_households=float(bank.household)
	var starting_cash=s.cash
	var relief=s.household_support(s.regions[0],.035,1.0,1000000)
	check(relief<.035 and relief>.030,"bounded household support affects only a modeled fraction")
	check(s.cash<starting_cash and bank.reserves>starting_reserves and bank.household>starting_households,"public household transfer is paid to private deposits")
	check(absf(bank.reserves+bank.loans-bank.household-bank.business-bank.equity)<.001,"household transfer preserves bank balance identity")
	# Demographic flow and paid policy effects.
	var person:Dictionary=s.regions[0]
	s.ensure_cohorts(person)
	var orig=float(person.pop)
	var old_children=float(person.cohorts.children)
	person.pop=orig+1000-500+100-50
	s.demographic_tick(person,1000,500,100,50)
	var c=person.cohorts
	check(absf(c.children+c.adults+c.seniors-person.pop)<.001 and c.children>old_children,"aging, migration, births and deaths reconcile across cohorts")
	var older={"cohorts":{"children":0.0,"adults":0.0,"seniors":100000.0}}
	var adult_only={"cohorts":{"children":0.0,"adults":100000.0,"seniors":0.0}}
	check(s.cohort_mortality(older,0)>s.cohort_mortality(adult_only,0)*10,"age-specific mortality reflects higher senior risk")
	check(s.cohort_mortality(adult_only,.0001)>s.cohort_mortality(adult_only,0),"shared service risk increases mortality")
	s.migrants=-100.0
	check(s.admit_migrants(-50.0,1000.0)==0.0 and s.migrants==-50.0,"no external admission above the target")
	check(s.admit_migrants(-80.0,1000.0)==30.0 and s.migrants==0.0,"admission fills only the newly available target headroom")
	var early=person.duplicate(true);var late=person.duplicate(true)
	s.retirement_age=60;s.demographic_tick(early,0,0,0,0)
	s.retirement_age=70;s.demographic_tick(late,0,0,0,0)
	check(float(early.cohorts.seniors)>float(late.cohorts.seniors),"retirement-age policy changes age transition")
	s.retirement_age=65
	person.stats.health=1.0;person.stats.education=1.0
	s.rebuild_cache(person)
	person.stats.university_seats=s.cache[0].cap.university
	var deposit=float(person.private.household)
	var bank_start=float(person.private.reserves)
	var cash_before=s.cash
	s.age_policy_month(person)
	check(s.pension_cost_m>0 and s.prevention_cost_m>0 and person.pension_coverage>.999,"funded pension and preventive care reach eligible residents")
	check(s.cash<cash_before and person.private.household>deposit and person.private.reserves>bank_start,"paid social programs reconcile public and private finances")
	var bank2=person.private
	check(absf(bank2.reserves+bank2.loans-bank2.household-bank2.business-bank2.equity)<.001,"pension, university and healthcare transfers preserve bank balance")
	check(s.university_cost_m>0 and person.graduates>0,"university affiliates provide funded places and graduations")
	s.pensions_enabled=false;s.preventive_health=false;s.education_grants=false
	var spend=s.pension_cost_m+s.university_cost_m+s.prevention_cost_m
	s.age_policy_month(person)
	check(person.pension_coverage==0 and person.prevention_coverage==0 and absf(spend-s.pension_cost_m-s.university_cost_m-s.prevention_cost_m)<.001,"disabled policies do not debit the treasury")
	s.retirement_age=68
	# Check candidate coordinates/terrain against the original public API.
	var legal=0
	for i in range(8):
		for parcel in s.legal_parcels[i]:
			legal+=1
		for y in range(20):
			for x in range(20):
				var p=Vector2i(x,y)
				if s.terrain(i,p)=="land":legal-=1
	check(legal==0,"legal parcel cache reconciles with terrain")
	s.interruption={"day":99,"food":.75}
	s.save_path="user://v080_test_save.json";s.save_game()
	var saved=Civilization.new();saved.save_path=s.save_path
	check(saved.load_game().begins_with("Local") and int(saved.interruption.get("day",-1))==99 and absf(float(saved.interruption.get("food",0))-.75)<.001,"last service interruption persists")
	check(saved.retirement_age==68 and not saved.pensions_enabled and saved.cumulative_graduates>0,"demographic and policy settings persist")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(s.save_path))
	print("V080 TEST: ",failures," failure(s)")
	quit(1 if failures else 0)
