class_name Civilization
extends RefCounted

signal changed
const Recovery=preload("res://scripts/recovery.gd")
const Objectives=preload("res://scripts/objectives.gd")
const FoodSecurity=preload("res://scripts/food_security.gd")
const Roads=preload("res://scripts/road_catalog.gd")
const Trials=preload("res://scripts/resilience_trials.gd")
const SIZE = 20
const DAYS_PER_YEAR = 365
const TARGET = 8000000000.0
const SAVE_PATH = "user://race_to_feed_world_v1.json"
const GOODS = ["grain","staple","produce","protein","oilseed","food_oil","fertilizer","logs","timber","iron_ore","coal","limestone","aggregate","sand","copper_ore","lithium","rare_earth","phosphate","gas","crude","steel","scrap","cement","concrete","glass","copper","fuel","polymer","plastic","asphalt","electronics","batteries","goods","medicine","uranium","solid_waste","biowaste","e_waste","rubble","water","residue","tailings","hazardous_waste"]
const PRICES = {"grain":250,"staple":450,"produce":700,"protein":1600,"food_oil":1200,"fertilizer":420,"logs":120,"timber":500,"iron_ore":115,"coal":150,"limestone":25,"aggregate":25,"sand":30,"copper_ore":360,"lithium":12000,"rare_earth":9000,"phosphate":130,"gas":350,"crude":560,"steel":750,"scrap":300,"cement":115,"concrete":85,"glass":420,"copper":8500,"fuel":800,"polymer":1200,"plastic":1600,"asphalt":100,"electronics":15000,"batteries":7500,"goods":1800,"medicine":18000,"uranium":120000,"water":1.2}
var catalog: Dictionary = {}
var definitions: Array = []
var geography: Array = []
var regions: Array = []
var day: int = 0
var cash: float = 42000.0 # million dollars
var debt: float = 0.0
var tax_rate: float = .20
var gas_share: float = .25
var import_policy: bool = true
var rotation: bool = true
var disasters_enabled: bool = true
var log_entries: Array = []
var ledger: Array = []
var accounts: Dictionary = {}
var fixed_ledger=preload("res://scripts/fixed_ledger.gd").new()
var resilience=preload("res://scripts/resilience.gd").new()
var stats: Dictionary = {}
var goal_days: int = 0
var rng := RandomNumberGenerator.new()
var save_path: String = SAVE_PATH
var rust_path: String = OS.get_environment("RACE_FEED_RUST")
var rust_status: String = "Godot simulation / native audit not configured"
var native_day: int = -1
var transport_native_status:String="Godot passenger kernel / native not configured"
var network = preload("res://scripts/utility_network.gd").new()
var market_config:Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/external_market.json"))
var market_left:Dictionary={}
var market_reserves:Dictionary={}
var market_used:Dictionary={}
var cache:Array=[]
var utility_flow:Dictionary={}
var migrants:float=0.0
var migration_target:float=TARGET
var market_day:int=-1
var longest_goal_days:int=0
var interruption:Dictionary={}
var hazard_count:int=0
var fuel_used:Dictionary={}
var cargo_routes:Dictionary={}
const Outlook=preload("res://scripts/city_outlook.gd")
var outlook=Outlook.new()
var climate:float=0.0
var research:Dictionary={"closed_cycle":0.0,"circular_economy":0.0,"geothermal":0.0}
var research_focus:String="closed_cycle"
var research_budget:float=0.0
var waste_routing:bool=true
var waste_shipped:float=0.0
var recovered_mass:float=0.0
var scenario_id:String="standard"
var scenario_until:int=0
var scenario_region:int=0
var scenario_started:int=0
var scenario_result:String=""
var scenario_data:Dictionary={}
var scenarios:Array=JSON.parse_string(FileAccess.get_file_as_string("res://data/scenarios.json"))
var banking_reserve:float=0.0
var banking_deposits:float=0.0
var migration_policy:float=1.0
var elections_enabled:bool=false
var elections_won:int=0
var elections_held:int=0
var inflation:float=.02
var price_index:float=1.0
var interest_rate:float=.05
var policy_approval:float=.75
var gdp_annual:float=0.0
var milestones:Array=[]
var extended_goal_days:int=0
var longest_extended:int=0
var research_costs:Dictionary={"closed_cycle":120000.0,"circular_economy":45000.0,"geothermal":90000.0,"regenerative_materials":180000.0,"renewable_transition":240000.0}
var research_min_days:Dictionary={"closed_cycle":365,"circular_economy":180,"geothermal":365,"regenerative_materials":730,"renewable_transition":1095}
var tech_days:Dictionary={}
var economy_snapshot:Dictionary={}
var performance_mode:bool=false
var waste_prevention:float=0.0
var mineral_fill_used:float=0.0
var hazardous_stored:float=0.0
var process_requirements:Dictionary={}
var technology_defaults={"closed_cycle":0.0,"circular_economy":0.0,"geothermal":0.0,"regenerative_materials":0.0,"renewable_transition":0.0}
var journal_buffer:Dictionary={}
var in_daily_tick=false
var groundwater_protection=true
var auto_renewal=true
var agricultural_contracts=true
var external_soil=1.0
var external_food_today=0.0
var external_food_capacity=1.0
var external_food_investment=0.0
var food_security_stockpile=true
var smart_load_management=true
var social_safety_net=true
var household_support_cost_m=0.0
var regional_systems=preload("res://scripts/regional_systems.gd").new()
var trade_invoices:Dictionary={}
var trade_arrears:Dictionary={}
var trade_snapshot:Dictionary={}
var migration_snapshot:Dictionary={}
var firm_economy=preload("res://scripts/firm_economy.gd").new()
var passenger_network=preload("res://scripts/transport_network.gd").new()
var business_tax_rate:float=.12
var company_tax_collected:float=0.0
var transport_snapshot:Dictionary={}
var fiscal_baseline:Dictionary={}
var fiscal_history:Array=[]
var fiscal_snapshot:Dictionary={}
var retirement_age:int=65
var pensions_enabled:bool=true
var education_grants:bool=true
var preventive_health:bool=true
var pension_funding:float=1.0
var education_funding:float=1.0
var prevention_funding:float=1.0
var pension_cost_m:float=0.0
var university_cost_m:float=0.0
var prevention_cost_m:float=0.0
var cumulative_graduates:float=0.0
var election_history:Array=[]
var last_turnout:float=0.0
var support_eligible_person_days=0.0
var shifted_peak_mwh=0.0
var demand_response_cost_m=0.0
var buffer_food_purchased=0.0
var buffer_food_cost_m=0.0
var renewal_orders=0
var renewal_completed=0
var renewal_mass=0.0
var renewal_recovered=0.0
var renewal_residue=0.0
var ecology_cost_m=0.0
var neighbor_keys:Dictionary={}
var cap_fields:Dictionary={}
var site_metadata:Dictionary={}
var parcel_coords:Dictionary={}
var legal_parcels:Array=[]
var component_lifetimes:Dictionary={}
var freight_cache:Dictionary={}
var mobility_cache:Dictionary={}
const FOOD_MARKET=["grain","staple","produce","protein","oilseed","food_oil"]
const CAP_FIELDS=["grid","storage","pressure","housing","health","education","fire","telecom","passengers","park","shelter","cold","reservoir","income","pipe","intertie","sewage","reclaim","disposal","landfill","flood_protect","bank_capacity","university","reserve_storage"]


func market_take(g:String,amount:float)->float:
	if market_day!=day:
		market_day=day
		market_left=market_config.daily.duplicate()
		for good in market_left:
			var test=outlook.civic.state.stress
			if test=="trade_ban" or (test=="food_ban" and good in FOOD_MARKET):market_left[good]=0
			if test=="independence" and good in FOOD_MARKET:market_left[good]*=.05
			if test=="combined" and day%365<90:market_left[good]*=.15
			if outlook.civic.state.difficulty in ["Expert","Realistic"]:market_left[good]*=.75 if outlook.civic.state.difficulty=="Expert" else .5
			if outlook.civic.state.stress=="trade":market_left[good]*=.1
			if outlook.civic.state.stress=="food" and good in FOOD_MARKET:market_left[good]*=.1
		var harvest=(.98+.01*(1+sin(day*TAU/365.0)))*(.75+.25*external_soil)
		for food in FOOD_MARKET:market_left[food]*=harvest*external_food_capacity
		if scenario_until>day and scenario_data.has("market"):
			for good in market_left:
				var kind=str(scenario_data.market)
				if kind=="all" or (kind=="food" and good in ["grain","staple","produce","protein","oilseed","food_oil","fertilizer"]) or (kind=="fuel" and good in ["gas","crude","fuel","coal"]):
					market_left[good]*=float(scenario_data.multiplier)
	var n=minf(amount,float(market_left.get(g,0)))
	n=minf(n,float(market_reserves.get(g,INF)))
	market_left[g]=float(market_left.get(g,0))-n
	if market_reserves.has(g):market_reserves[g]-=n
	market_used[g]=float(market_used.get(g,0))+n
	if g in FOOD_MARKET:external_food_today+=n
	return n


func _init():
	definitions = JSON.parse_string(FileAccess.get_file_as_string("res://data/buildings.json"))
	geography = JSON.parse_string(FileAccess.get_file_as_string("res://data/regions.json"))
	for d in definitions:
		catalog[d.id] = d
		component_lifetimes[d.id]=calculate_component_life(d.id)
		var req:Dictionary=d.inputs.duplicate()
		if d.water>0:req["water"]=float(req.get("water",0))+float(d.water)
		process_requirements[d.id]=req
		var fields=[]
		for k in CAP_FIELDS:
			if d.has(k) and float(d[k])!=0:fields.append(k)
		cap_fields[d.id]=fields
		site_metadata[d.id]={"freight":float(d.get("capacity",0)),"passenger_hub":d.id=="road" or float(d.get("passengers",0))>0,"housing":float(d.get("housing",0)),"road":d.id=="road","fertile":d.get("land","")=="fertile","uses_power":float(d.power)>0,"service":d.category=="Services","manufacturing":d.category=="Manufacturing","resource":d.get("resource",""),"recycle_residue":d.id in ["recycle","compost","ewaste"],"recover":d.id in ["recycle","compost","ewaste","circular_sort","ash_recovery","mineral_recovery","demolition","eaf","renewal_works"],"regenerative":d.id in ["regenerative_farm","agro_cooperative"]}
	for y in range(SIZE):
		for x in range(SIZE):
			var pos=Vector2i(x,y)
			var neighbors=[]
			for delta in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:neighbors.append(key(pos+delta))
			neighbor_keys[key(pos)]=neighbors
			parcel_coords[key(pos)]=pos
	reset()

func refresh_land():
	legal_parcels.clear()
	for i in range(8):
		var parcels=[]
		for k in parcel_coords:
			var p:Vector2i=parcel_coords[k]
			if terrain(i,p)=="land":parcels.append([k,p,shore(i,p)])
		legal_parcels.append(parcels)

func reset(empty_world:bool=false):
	rng.seed = 718216
	regions.clear()
	refresh_land()
	cache.clear()
	mobility_cache.clear();freight_cache.clear()
	groundwater_protection=true;auto_renewal=true;agricultural_contracts=true;external_soil=1;external_food_today=0;external_food_capacity=1.0;external_food_investment=0.0
	social_safety_net=true;household_support_cost_m=0;support_eligible_person_days=0
	trade_invoices={};trade_arrears={};trade_snapshot={};migration_snapshot={}
	business_tax_rate=.12;company_tax_collected=0;transport_snapshot={};fiscal_baseline={};fiscal_history=[];fiscal_snapshot={}
	retirement_age=65;pensions_enabled=true;education_grants=true;preventive_health=true
	pension_funding=1.0;education_funding=1.0;prevention_funding=1.0
	pension_cost_m=0;university_cost_m=0;prevention_cost_m=0;cumulative_graduates=0;election_history=[];last_turnout=0
	smart_load_management=true;shifted_peak_mwh=0.0;demand_response_cost_m=0.0
	food_security_stockpile=true;buffer_food_purchased=0;buffer_food_cost_m=0
	renewal_orders=0;renewal_completed=0;renewal_mass=0;renewal_recovered=0;renewal_residue=0;ecology_cost_m=0
	market_day=-1
	market_reserves=market_config.finite_reserves.duplicate()
	market_used.clear()
	utility_flow.clear()
	ledger.clear()
	log_entries.clear()
	accounts = {"Cash":0.0,"Opening equity":0.0}
	fixed_ledger.initialize(accounts,0)
	cash = 42000.0
	debt = 0.0
	day = 0
	native_day=-1
	goal_days = 0
	longest_goal_days=0
	interruption.clear()
	hazard_count=0
	fuel_used.clear()
	cargo_routes.clear()
	outlook=Outlook.new()
	climate=0
	research=technology_defaults.duplicate();waste_prevention=0;mineral_fill_used=0;hazardous_stored=0
	research_focus="closed_cycle";research_budget=0;tech_days={};waste_routing=true;waste_shipped=0;recovered_mass=0;scenario_id="standard";scenario_until=0;scenario_region=0;scenario_started=0;scenario_data={};scenario_result="";banking_reserve=0;banking_deposits=0;migration_policy=1;migration_target=TARGET;elections_enabled=false;elections_won=0;elections_held=0
	inflation=.02;price_index=1;interest_rate=.05;policy_approval=.75;gdp_annual=0;milestones=[];economy_snapshot.clear();extended_goal_days=0;longest_extended=0
	tax_rate = .20
	gas_share = .25
	import_policy = true
	rotation = true
	disasters_enabled = true
	post("Cash","Opening equity",cash,"Initial capital",false)
	fixed_ledger.baseline=fixed_ledger.balances.duplicate(true)
	for geo in geography:
		var inventory = {}
		for g in GOODS:
			inventory[g] = 0.0
		for g in PRICES:
			inventory[g] = 150000.0
		for g in ["concrete","steel","timber","glass","copper","asphalt","aggregate","cement","sand"]:
			inventory[g] = 2500000.0
		inventory["water"] = 4000000.0
		inventory["uranium"] = 1500.0
		inventory["medicine"] = 20000.0
		var region = {"id":int(geo.id),"pop":350000.0 if geo.id == 0 else 110000.0,"initial_pop":350000.0 if geo.id == 0 else 110000.0,"tiles":{},"inventory":inventory,"reserves":geo.reserves.duplicate(true),"soil":1.0,"skills":.70,"wealth":.52,"unrest":.06,"disease":.015,"age":.18,"air":.08,"heat":.10,"grid_charge":0.0,"stats":{},"hazard":"","hazard_days":0,"hazard_intensity":0.0,"trade_left":0.0,"imports":0.0,"exports":0.0,"land_index":1.0,"water_level":1.0}
		regions.append(region)
		initialize_region_systems(region)
	# Distributed starter settlements. Positions selected from valid land.
	var starters = [
		["res_mid","road","road","bus","metro","market","hospital","school","waterworks","sewage","gasplant","substation","pump","cold","port","fire","telecom"],
		["res_low","road","freight","wheat","produce","protein","oilseed","mill","oil_mill","cold","waterworks","sewage","wind","substation","fertilizer","school"],
		["res_low","road","freight","forest","forest","sawmill","waterworks","sewage","wind","substation","fire","compost"],
		["res_low","road","freight","iron","coal","quarry","sand","copper","lithium","waterworks","sewage","gasplant","substation","fire"],
		["res_mid","road","freight","steel","cement","concrete","glass","copper_smelter","plastic","goods","medicine","electronics","waterworks","sewage","gasplant","substation"],
		["res_low","road","freight","gaswell","oilwell","refinery","solar","wind","gasplant","substation","waterworks","sewage","battery","battery_grid"],
		["res_mid","road","port","port","freight","airport","cold","market","waterworks","sewage","gasplant","substation","telecom","fire"],
		["res_low","road","freight","recycle","compost","eaf","demolition","ewaste","waterworks","sewage","gasplant","substation","park","hospital"]
	]
	for i in range(8):
		if empty_world:
			regions[i].pop=5000.0
			regions[i].initial_pop=5000.0
			regions[i].erase("private")
			initialize_region_systems(regions[i])
			preview_region(regions[i])
			regions[i].stats.merge({"food":1.0,"water":0.0,"power":0.0,"health":0.0,"sanitation":0.0,"employment":0.0,"transport":.05},true)
			continue
		for j in range(starters[i].size()):
			var id = starters[i][j]
			var pos = starter_pos(i,j,id)
			regions[i].tiles[key(pos)] = tile(id,0)
		preview_region(regions[i])
	notice("Founding world: eight unbuilt regions, pioneer settlements and initial supplies." if empty_world else "Mission started. Eight regions, one interconnected economy. Build capacity before inviting population growth.")
	recompute_global()
	outlook.unlock(stats.pop)
	fiscal_baseline=accounts.duplicate()
	changed.emit()

const RESERVE_RATES={"staple":.00045,"produce":.00030,"protein":.00012,"food_oil":.000035}
func initialize_region_systems(r:Dictionary):
	if not r.has("emergency_food"):
		r.emergency_food={}
		r.emergency_food_purchased={}
		r.emergency_food_used={}
		r.emergency_food_spoiled={}
		r.emergency_food_cost=0.0
		for g in RESERVE_RATES:
			r.emergency_food[g]=0.0;r.emergency_food_purchased[g]=0.0;r.emergency_food_used[g]=0.0;r.emergency_food_spoiled[g]=0.0
	var geo=geography[int(r.id)]
	var capacity=float(geo.reserves.freshwater)
	if not r.has("aquifer"):
		var total=float(r.reserves.freshwater)
		r.aquifer=total*.60
		r.reserves.freshwater=total*.40
	r.aquifer_capacity=capacity*.60
	r.surface_capacity=capacity*.40
	# Electrical-equivalent heat stock is a stylized geological reservoir, not an engineering estimate.
	r.heat_recharge_mwh=(1100000.0+float(geo.renewable)*850000.0)*24
	r.heat_capacity_mwh=r.heat_recharge_mwh*365*20
	if not r.has("heat_stock_mwh"):r.heat_stock_mwh=r.heat_capacity_mwh
	if not r.has("water_extracted"):r.water_extracted=0.0
	if not r.has("thermal_extracted"):r.thermal_extracted=0.0
	if not r.has("soil_organic"):r.soil_organic=clampf(float(r.soil),.1,1)
	if not r.has("soil_erosion"):r.soil_erosion=0.0
	if not r.has("private"):
		var households=float(r.pop)*2500/1000000
		var business=float(r.pop)*1500/1000000
		var equity=(households+business)*.12
		r.private={"household":households,"business":business,"reserves":households+business+equity,"loans":0.0,"equity":equity,"defaults":0.0,"sales":0.0,"wages":0.0,"credit":1.0}
	if not r.has("renewal_backlog"):r.renewal_backlog=0
	if not r.has("mobility_access"):r.mobility_access=1.0
	ensure_cohorts(r)
	resilience.ensure(r)

# Three continuous age cohorts, not individually tracked citizens. Population flows
# preserve the identical regional birth/death/displacement/migration accounting.
func ensure_cohorts(r:Dictionary):
	var pop=maxf(0,float(r.pop))
	if not r.has("cohorts"):
		var child=clampf(float(r.get("children_share",.21)),0,.8)
		var senior=clampf(float(r.get("senior_share",.16)),0,1-child)
		r.cohorts={"children":pop*child,"adults":pop*(1-child-senior),"seniors":pop*senior}
	var c:Dictionary=r.cohorts
	var total=float(c.children)+float(c.adults)+float(c.seniors)
	if absf(total-pop)>maxf(.001,pop*1e-10):
		if total>0:
			for k in c:c[k]=float(c[k])*pop/total
		else:c={"children":pop*.21,"adults":pop*.63,"seniors":pop*.16};r.cohorts=c
	if not r.has("pension_coverage"):r.pension_coverage=0.0
	if not r.has("university_access"):r.university_access=0.0
	if not r.has("prevention_coverage"):r.prevention_coverage=0.0
	if not r.has("graduates"):r.graduates=0.0

func workforce_fraction(r:Dictionary)->float:
	# Age structure changes participation, but not the baseline calibrated jobs scale.
	var c=r.cohorts
	return clampf((float(c.adults)*.80+float(c.seniors)*.10)/maxf(1,float(r.pop)),.49,.55)

# Age-specific daily mortality hazards (illustrative simulation constants).
# Approximately 0.6, 2.4 and 47.5 annual deaths per thousand in the three
# cohorts before a shared infectious-disease, hunger or water-shortage penalty.
const CHILD_MORTALITY=.0000016
const ADULT_MORTALITY=.0000067
const SENIOR_MORTALITY=.0001300

func cohort_mortality(r:Dictionary,risk:float)->float:
	var c=r.cohorts
	return float(c.children)*(CHILD_MORTALITY+risk)+float(c.adults)*(ADULT_MORTALITY+risk)+float(c.seniors)*(SENIOR_MORTALITY+risk)

func admit_migrants(natural_change:float,district_limit:float)->float:
	migrants-=natural_change
	var admitted=minf(maxf(0,migrants),maxf(0,district_limit))
	migrants-=admitted
	return admitted

func demographic_tick(r:Dictionary,births:float,deaths:float,migration:float,displaced:float,risk:float=0.0):
	var c:Dictionary=r.cohorts
	var child=float(c.children)
	var adult=float(c.adults)
	var senior=float(c.seniors)
	var weighted=cohort_mortality(r,risk)
	if weighted>0:
		child=maxf(0,child-deaths*child*(CHILD_MORTALITY+risk)/weighted)
		adult=maxf(0,adult-deaths*adult*(ADULT_MORTALITY+risk)/weighted)
		senior=maxf(0,senior-deaths*senior*(SENIOR_MORTALITY+risk)/weighted)
	child+=births
	var adult_transition=minf(child,child/(18*365.0))
	var retirement_transition=minf(adult,adult/(maxf(1,retirement_age-18)*365.0))
	child-=adult_transition;adult+=adult_transition-retirement_transition;senior+=retirement_transition
	var living=child+adult+senior
	var retain=clampf(1-displaced/maxf(1,living),0,1)
	child=child*retain+migration*.21;adult=adult*retain+migration*.70;senior=senior*retain+migration*.09
	# Normalize only for extreme shortage/capped population/roundoff.
	living=child+adult+senior
	var scale=float(r.pop)/maxf(.00001,living)
	c.children=child*scale;c.adults=adult*scale;c.seniors=senior*scale
	r.children_share=float(c.children)/maxf(1,float(r.pop));r.senior_share=float(c.seniors)/maxf(1,float(r.pop))

func age_policy_month(r:Dictionary):
	ensure_cohorts(r)
	var senior=float(r.cohorts.seniors)
	var pop=float(r.pop)
	var b:Dictionary=r.private
	# A public pension credits private deposits and matched bank reserves. Mature
	# governments fund services in order; no money is created for benefits.
	var due=senior*30*.65/1000000
	var paid=minf(due*pension_funding,maxf(0,cash-100)) if pensions_enabled else 0.0
	r.pension_coverage=paid/maxf(.00001,due)
	if paid>0:
		post("Public pensions","Cash",paid,"Monthly retirement benefit")
		b.household+=paid;b.reserves+=paid;pension_cost_m+=paid
	var learners=float(r.cohorts.adults)*.085
	var seats=minf(learners,float(r.stats.get("university_seats",0)))
	var tuition=seats*30*.80/1000000
	var grant=minf(tuition*education_funding,maxf(0,cash-100)) if education_grants else 0.0
	r.university_access=clampf(seats/maxf(1,learners)*(.50+.50*grant/maxf(.00001,tuition)),0,1)
	if grant>0:
		post("Higher education grants","Cash",grant,"Monthly university teaching and scholarships")
		b.household+=grant;b.reserves+=grant;university_cost_m+=grant
	var qualified=learners*float(r.university_access)*30/(4*365.0)
	r.graduates+=qualified;cumulative_graduates+=qualified
	var health_demand=pop*30*.15/1000000
	var prevention=minf(health_demand*prevention_funding,maxf(0,cash-100))*float(r.stats.get("health",0)) if preventive_health else 0.0
	r.prevention_coverage=clampf(prevention/maxf(.00001,health_demand),0,1)
	if prevention>0:
		post("Preventive healthcare","Cash",prevention,"Monthly vaccination and screening services")
		b.business+=prevention;b.reserves+=prevention;prevention_cost_m+=prevention

func component_life(id:String)->int:
	return int(component_lifetimes[id])

func calculate_component_life(id:String)->int:
	var d=catalog[id]
	if id in ["battery","battery_grid","electronics","solar","hybrid_renewables"]:return 365*25
	if d.category in ["Power","Water","Manufacturing","Recovery"]:return 365*40
	if d.category=="Housing":return 365*65
	if id=="road":return 365*18
	return 365*45

func component_start(r:Dictionary,k:String,t:Dictionary)->int:
	# Legacy repairs are known but component replacement dates were not recorded.
	# Stagger initial component service dates deterministically, within one lifetime.
	if not t.has("component_day"):
		var life=component_life(t.id)
		t.component_day=day-mini(maxi(0,int(t.age)),int(abs((k+str(r.id)).hash())%life))
	return int(t.component_day)

func renew_site(i:int,p:Vector2i,planned:bool=false)->String:
	var r=regions[i];var k=key(p);var t=get_tile(i,p)
	if t.is_empty() or t.remaining>0 or int(t.get("renewal_days",0))>0:return "Renewal unavailable."
	var d=catalog[t.id]
	var life=component_life(t.id)
	if planned and day-component_start(r,k,t)<life:return "Renewal not due."
	var fraction=.12 if d.category=="Housing" else .18
	var expenditure=float(d.cost)*float(t.level)*fraction*.65
	if cash<expenditure:return "Renewal funding unavailable."
	var bill={}
	for g in d.materials:
		var need=float(d.materials[g])*float(t.level)*fraction
		bill[g]=need
		if planned:fetch(r,g,need)
		if float(r.inventory.get(g,0))<need:return "Renewal material shortage: "+g
	for g in bill:
		var mass=float(bill[g])
		r.inventory[g]-=mass;renewal_mass+=mass
	t.renewal_recovery=bill
	post("Asset renewal expense","Cash",expenditure,"Staged renewal "+d.name)
	t.renewal_days=clampi(int(float(d.days)*.16),5,60)
	t.component_day=day
	renewal_orders+=1
	if cache.size()==8:cache[i]=null
	return "Renewal queued."

func recharge_water(r:Dictionary,geo:Dictionary):
	var rain=.88+.12*sin(day*TAU/365.0+float(r.id))
	if r.hazard=="Drought":rain*=.25
	var recharge=float(geo.reserves.freshwater)*.00023*rain
	if outlook.civic.state.stress=="water":recharge*=.05
	r.reserves.freshwater=minf(float(r.surface_capacity),float(r.reserves.freshwater)+recharge*.65)
	r.aquifer=minf(float(r.aquifer_capacity),float(r.aquifer)+recharge*.35)

func withdraw_freshwater(r:Dictionary,requested:float,aquifer_only:bool=false,protect:bool=false)->float:
	var n=maxf(0,requested)
	if outlook.civic.state.stress=="water":n*=.25
	var surface=0.0 if aquifer_only else minf(n,float(r.reserves.freshwater))
	r.reserves.freshwater-=surface
	var accessible=maxf(0,float(r.aquifer)-(float(r.aquifer_capacity)*.15 if protect else 0.0))
	var groundwater=minf(n-surface,accessible)
	r.aquifer-=groundwater
	r.water_extracted+=surface+groundwater
	return surface+groundwater

func thermal_supply(r:Dictionary,potential_mw:float)->float:
	var generated=minf(maxf(0,potential_mw),float(r.heat_stock_mwh)/24)
	r.heat_stock_mwh=maxf(0,float(r.heat_stock_mwh)-generated*24)
	r.thermal_extracted+=generated*24
	return generated

func ecology_tick():
	# Finite paid hinterland development: additional irrigation, storage and planted land
	# increase renewable food throughput gradually, subject to the same soil and disaster factors.
	if agricultural_contracts and float(stats.get("pop",0))>8500000000 and external_food_capacity<1.15 and cash>=160:
		var expansion=minf(.00035,1.15-external_food_capacity)
		var investment=160*expansion/.00035
		post("External farm capacity investment","Cash",investment,"Hinterland food production expansion")
		external_food_investment+=investment;external_food_capacity+=expansion
	var utilization=clampf(external_food_today/10000000.0,0,1)
	var cost=external_food_today*3/1000000
	var funded=agricultural_contracts and cash>=cost
	if funded and cost>0:
		post("Agricultural regeneration expense","Cash",cost,"External sustainable supply contract")
		ecology_cost_m+=cost
	external_soil=clampf(external_soil-utilization*.000016+(utilization*(.000018+.00070*(1-external_soil)) if funded else .000001),.25,1)
	external_food_today=0

func private_month(r:Dictionary):
	age_policy_month(r)
	firm_economy.month(self,r)

# Month-end statement based on actual signed public ledger account changes.
# Borrowing and reserve movements are financing flows, not operating revenue.
func fiscal_month():
	fiscal_snapshot=fixed_ledger.statement(day)
	fiscal_history.append(fiscal_snapshot)
	if fiscal_history.size()>120:fiscal_history.pop_front()
	fiscal_baseline=accounts.duplicate()

func key(pos: Vector2i) -> String:
	return "%d,%d" % [pos.x,pos.y]

func coords(k: String) -> Vector2i:
	if parcel_coords.has(k):return parcel_coords[k]
	var a = k.split(",")
	return Vector2i(int(a[0]),int(a[1]))

func tile(id: String, days: int, level: int=1) -> Dictionary:
	return {"id":id,"level":level,"remaining":days,"duration":days,"condition":1.0,"activity":1.0,"age":0,"code":catalog[id].get("code",.78)}

func terrain(region: int, p: Vector2i) -> String:
	if region<regions.size() and regions[region].has("land_rights") and regions[region].land_rights.has(key(p)):return "land"
	var kind: String = geography[region].terrain
	if kind == "coastal" and p.x >= 17 + int(1.4*sin(p.y*.7)):
		return "water"
	if kind == "river" and abs(p.x - (13+int(1.6*sin(p.y*.43)))) <= 0:
		return "water"
	if kind == "mountain" and p.y < 3 + int(2*sin(p.x*.6)):
		return "ridge"
	return "land"

func shore(region: int, p: Vector2i) -> bool:
	for delta in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
		var q: Vector2i = p+delta
		if q.x>=0 and q.x<SIZE and q.y>=0 and q.y<SIZE and terrain(region,q)=="water":
			return true
	return false

func starter_pos(i:int,j:int,id:String)->Vector2i:
	if catalog[id].get("shore",false):
		for y in range(3,SIZE):
			for x in range(SIZE):
				var p = Vector2i(x,y)
				if terrain(i,p)=="land" and shore(i,p) and not regions[i].tiles.has(key(p)):
					return p
	for n in range(400):
		var p = Vector2i(5+(j*3+n)%10,5+int((j*3+n)/10)%11)
		if terrain(i,p)=="land" and not regions[i].tiles.has(key(p)):
			return p
	return Vector2i(0,0)

func post(debit: String, credit: String, amount: float, memo: String, change_cash: bool=true):
	if amount <= 0.00001:
		return
	var minor=fixed_ledger.post(debit,credit,amount)
	accounts[debit]=fixed_ledger.value(fixed_ledger.balances[debit])
	accounts[credit]=fixed_ledger.value(fixed_ledger.balances[credit])
	if change_cash and (debit=="Cash" or credit=="Cash"):cash=accounts.Cash
	ledger.append({"day":day,"debit":debit,"credit":credit,"amount":fixed_ledger.value(minor),"minor":minor,"memo":memo})
	if not in_daily_tick and ledger.size()>1000: ledger=ledger.slice(-1000)

func notice(message: String):
	log_entries.push_front({"day":day,"text":message})
	if log_entries.size()>100: log_entries.pop_back()

func get_tile(i:int,p:Vector2i)->Dictionary:
	return regions[i].tiles.get(key(p),{})

func density_limit(i:int,id:String)->int:
	return maximum_scale(id)+(0 if id in ["road","park"] else int(regions[i].get("density",0)))

func zone(i:int)->String:
	var r=regions[i]
	if r.get("density",0)>=3:return "Regional density limit reached."
	if cash<5000:return "Insufficient funds for foundations."
	post("Construction assets","Cash",5000,"District reinforcement "+geography[i].name)
	r.density=int(r.get("density",0))+1
	changed.emit()
	return "Reinforced district. One additional upgrade level unlocked."

func maximum_scale(id:String)->int:
	var d=catalog[id]
	if id=="emergency_depot":return 10
	return 10 if d.category in ["Water","Power","Transport","Services","Recovery"] and id not in ["road","park"] else 5

func construction_cost(i:int,id:String,level:int,code:float)->float:
	# Land purchase is a fraction of the site cost and responds to regional desirability.
	return float(catalog[id].cost)*level*code*(.90+.10*float(regions[i].land_index))

func location_error(i:int,p:Vector2i,id:String)->String:
	if p.x<0 or p.x>=SIZE or p.y<0 or p.y>=SIZE: return "Outside regional limits."
	var r = regions[i]
	var d = catalog[id]
	if terrain(i,p)!="land": return "This parcel cannot carry construction."
	if r.tiles.has(key(p)): return "Parcel is already occupied. Select Upgrade or Demolish."
	if d.get("sea_only",false) and geography[i].coastal<.6: return "Requires a marine coastline."
	if d.get("shore",false) and not shore(i,p): return "Requires a parcel adjacent to water."
	return ""

func placement_error(i:int,p:Vector2i,id:String,level:int=1,code:float=1.0)->String:
	if not catalog.has(id): return "Unknown construction type."
	if not technology_ready(id):return "Research this technology first."
	if level<1 or level>maximum_scale(id):return "This building type has a smaller maximum cluster scale."
	var problem=location_error(i,p,id)
	if problem!="":return problem
	var r=regions[i]
	var d=catalog[id]
	var cost = construction_cost(i,id,level,code)
	if cash<cost: return "Insufficient capital."
	for g in d.materials:
		if float(r.inventory.get(g,0)) + .00001 < float(d.materials[g])*level*code:
			return "Local material shortage: %s. Transfer or import materials first." % g.replace("_"," ")
	return ""

func build(i:int,p:Vector2i,id:String,level:int=1,code:float=1.0,orientation:int=0,road_class:int=0)->String:
	var problem=placement_error(i,p,id,level,code)
	if problem!="":return problem
	var r=regions[i]
	var d=catalog[id]
	var cost=construction_cost(i,id,level,code)
	for g in d.materials: r.inventory[g] = maxf(0,float(r.inventory[g])-float(d.materials[g])*level*code)
	post("Construction assets","Cash",cost,"%s — %s"%[geography[i].name,d.name])
	var nd = tile(id,maxi(1,int(d.days*sqrt(level)*(1-.05*outlook.civic.level(9)-.01*outlook.civic.bonus(9)))),level)
	nd.code = clampf(float(d.get("code",.78))*code,.42,1.0)
	nd.component_day=day
	if id=="road":nd.road_class=clampi(road_class,0,Roads.NAMES.size()-1)
	nd.build_code=code
	if orientation!=0 and id!="road":nd.orientation=posmod(orientation,4)
	r.tiles[key(p)] = nd
	if cache.size()==8:cache[i]=null
	notice("%s: construction started on %s." %[geography[i].name,d.name])
	changed.emit()
	return "Construction queued — %d days." % nd.remaining

func upgrade(i:int,p:Vector2i)->String:
	var t = get_tile(i,p)
	if t.is_empty() or t.remaining>0: return "Select an operational site."
	if t.level>=density_limit(i,t.id): return "Maximum cluster scale reached."
	var d = catalog[t.id]
	var cost = float(d.cost)*.88
	if cash<cost: return "Insufficient capital."
	for g in d.materials:
		if regions[i].inventory.get(g,0)<d.materials[g]*.85: return "Local shortage: "+g
	for g in d.materials: regions[i].inventory[g]-=d.materials[g]*.85
	post("Construction assets","Cash",cost,"Expand "+d.name)
	t.upgrade_pending=true
	t.remaining=maxi(2,int(d.days*.45));t.duration=t.remaining
	if cache.size()==8:cache[i]=null
	notice("%s expansion to scale %d queued."%[d.name,t.level+1])
	changed.emit()
	return "Expansion queued."

func technology_ready(id:String)->bool:
	if id=="closed_cycle":return research.closed_cycle>=1
	if id in ["ash_recovery","circular_sort","repository"]:return research.circular_economy>=1
	if id=="geothermal":return research.geothermal>=1
	if id in ["hybrid_renewables","deep_geothermal"]:return research.get("renewable_transition",0)>=1
	if id in ["mineral_recovery","secure_repository"]:return research.get("regenerative_materials",0)>=1
	return true

func refit_material_fraction(id:String)->float:
	return .65 if id in ["hybrid_renewables","deep_geothermal","mineral_recovery","secure_repository"] else .25

func refit(i:int,p:Vector2i,id:String)->String:
	var t=get_tile(i,p)
	if t.is_empty() or t.remaining>0 or not technology_ready(id):return "Refit unavailable."
	var allowed={"nuclear":["closed_cycle"],"recycle":["circular_sort","ash_recovery"],"gasplant":["geothermal"],"coalplant":["geothermal"],"landfill":["repository","secure_repository"],"repository":["secure_repository"],"solar":["hybrid_renewables"],"wind":["hybrid_renewables"],"geothermal":["deep_geothermal"],"closed_cycle":["deep_geothermal"],"waste_energy":["mineral_recovery"],"ash_recovery":["mineral_recovery"],"freight":["intermodal_terminal"],"cold":["emergency_depot"],"market":["agro_cooperative","circular_goods"]}
	if not allowed.get(t.id,[]).has(id):return "Incompatible retrofit."
	var d=catalog[id]
	var scale=float(t.level)
	var fraction=refit_material_fraction(id)
	var cost=float(d.cost)*scale*(.80 if fraction>.25 else .50)
	if cash<cost:return "Insufficient capital."
	for g in d.materials:
		if regions[i].inventory[g]<float(d.materials[g])*scale*fraction:return "Refit material shortage: "+g
	for g in d.materials:regions[i].inventory[g]-=float(d.materials[g])*scale*fraction
	post("Construction assets","Cash",cost,"Refit "+d.name)
	t.refit_to=id;t.remaining=int(d.days);t.duration=t.remaining;t.upgrade_pending=true
	if cache.size()==8:cache[i]=null
	changed.emit()
	return "Refit queued."

func research_tick():
	if not research_costs.has(research_focus) or research[research_focus]>=1 or research_budget<=0:return
	var cost=float(research_costs[research_focus])
	var invest=minf(maxf(0,cash),minf(research_budget,cost*(1-research[research_focus])))
	if invest<=0:return
	tech_days[research_focus]=int(tech_days.get(research_focus,0))+1
	var higher_ed=0.0
	for r in regions:higher_ed+=float(r.pop)*float(r.get("university_access",0))
	var research_capacity=.80+.20*clampf(higher_ed/maxf(1,float(stats.get("pop",0))),0,1)
	var work=minf(invest/cost,research_capacity/float(research_min_days[research_focus]))
	post("Research expense","Cash",work*cost,"Research "+research_focus)
	research[research_focus]=minf(1.0,research[research_focus]+work)
	if research[research_focus]>=.999999:
		research[research_focus]=1.0
		notice("Technology unlocked: "+research_focus.replace("_"," "))

func repair(i:int,p:Vector2i)->String:
	var t=get_tile(i,p)
	if t.is_empty(): return "Select a site."
	var cost=float(catalog[t.id].cost)*float(t.level)*(1-float(t.condition))*.35
	if cash<cost: return "Insufficient capital."
	post("Maintenance expense","Cash",cost,"Repair "+catalog[t.id].name)
	t.condition=1.0
	if cache.size()==8:cache[i]=null
	changed.emit()
	return "Condition restored."

func demolish(i:int,p:Vector2i)->String:
	var t=get_tile(i,p)
	if t.is_empty(): return "No structure."
	var d=catalog[t.id]
	regions[i].inventory.rubble+=float(d.materials.get("concrete",0))*t.level*.75
	regions[i].inventory.scrap+=float(d.materials.get("steel",0))*t.level*.4
	regions[i].tiles.erase(key(p))
	if t.id=="emergency_depot":
		# Decommissioning releases food beyond the remaining physical capacity
		# into ordinary inventory, where normal spoilage and distribution apply.
		var r=regions[i]
		var remaining_capacity=0.0
		for site in r.tiles.values():
			if site.id=="emergency_depot" and (site.remaining<=0 or site.get("upgrade_pending",false)):remaining_capacity+=float(catalog.emergency_depot.reserve_storage)*float(site.level)
		var total=0.0
		for g in RESERVE_RATES:total+=float(r.emergency_food[g])
		var overflow=maxf(0.0,total-remaining_capacity)/maxf(1.0,total)
		if overflow>0:
			if not r.has("emergency_food_unloaded"):r.emergency_food_unloaded={}
			for g in RESERVE_RATES:
				var released=float(r.emergency_food[g])*overflow
				r.emergency_food[g]-=released;r.inventory[g]+=released
				r.emergency_food_unloaded[g]=float(r.emergency_food_unloaded.get(g,0))+released
	if cache.size()==8:cache[i]=null
	post("Demolition expense","Cash",float(d.cost)*.025,"Demolish "+d.name)
	preview_region(regions[i])
	notice("Demolished "+d.name+"; recoverable rubble and scrap added.")
	changed.emit()
	return "Demolished; recoverable materials added."

func borrow(amount:float):
	var limit=maxf(100000.0,stats.get("pop",0)*.025)
	var issued=minf(amount,maxf(0,limit-debt))
	if issued<=0.0:
		notice("Bond issue denied: public debt ceiling reached.")
		return
	post("Cash","Public debt",issued,"Municipal bond issue")
	debt+=issued
	notice("Issued $%.1fM in public debt."%issued)
	changed.emit()

func repay(amount:float):
	var paid=minf(amount,minf(cash,debt))
	post("Public debt","Cash",paid,"Debt principal repayment")
	debt-=paid
	changed.emit()

func import_goods(i:int,g:String,amount:float)->String:
	if not PRICES.has(g): return "Commodity not traded."
	var r=regions[i]
	var cap=maxf(0.0,available_trade(r)-r.imports-r.exports)
	var delivered=market_take(g,minf(amount,minf(cap,maxf(0,cash)*1000000/float(PRICES[g]))))
	if delivered<=0: return "No freight capacity or cash remaining today."
	r.inventory[g]+=delivered
	r.imports+=delivered
	r.trade_left=maxf(0,r.trade_left-delivered)
	post("Imported inventory","Cash",delivered*PRICES[g]/1000000, "Import "+g)
	changed.emit()
	return "Imported %s %s."%[str(int(delivered)),g]

func export_goods(i:int,g:String,amount:float)->String:
	if not PRICES.has(g): return "Commodity not traded."
	var r=regions[i]
	var sold=minf(amount,minf(float(r.inventory.get(g,0)),maxf(0,available_trade(r)-r.imports-r.exports)))
	if sold<=0: return "No inventory or freight capacity."
	r.inventory[g]-=sold
	r.exports+=sold
	r.trade_left=maxf(0,r.trade_left-sold)
	post("Cash","Export revenue",sold*PRICES[g]*.87/1000000,"Export "+g)
	changed.emit()
	return "Exported %s %s."%[str(int(sold)),g]

func network_info(r:Dictionary)->Dictionary:
	var nodes={}
	for k in r.tiles:
		var t=r.tiles[k]
		if t.remaining<=0 and float(catalog[t.id].get("capacity",0))>0:
			nodes[k]=t
	var visited={}
	var links=0
	var components=0
	for k in nodes:
		if visited.has(k):continue
		components+=1
		var queue=[k]
		visited[k]=true
		while not queue.is_empty():
			var n=queue.pop_back()
			var p=coords(n)
			for dir in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				var q=key(p+dir)
				if nodes.has(q):
					links+=1
					if not visited.has(q):visited[q]=true;queue.append(q)
	return {"nodes":nodes.size(),"links":int(links/2),"components":components}

func available_trade(r:Dictionary)->float:
	var total=35000.0
	for k in r.tiles:
		var t=r.tiles[k]
		var cap=float(catalog[t.id].get("capacity",0))
		if (t.remaining>0 and not t.get("upgrade_pending",false)) or cap<=0:continue
		# A connected local road/rail/terminal receives a modest throughput benefit.
		# Long-distance flow remains aggregate, not shipment pathfinding.
		var connected=false
		for nk in neighbor_keys.get(k,[]):
			var neighbor=r.tiles.get(nk,{})
			if not neighbor.is_empty() and neighbor.remaining<=0 and catalog[neighbor.id].get("capacity",0)>0:
				connected=true;break
		if t.id=="road":cap*=Roads.FREIGHT[Roads.profile(t)]
		total+=cap*t.level*t.condition*(1.0 if connected else .82)
	return total

func transfer(src:int,dst:int,g:String,amount:float)->String:
	if src==dst or not GOODS.has(g) or g=="water": return "Choose distinct regions and a non-piped commodity."
	var a=regions[src]
	var b=regions[dst]
	var path=network.route(src,dst)
	var route_cap=INF
	for index in path:
		var rr=regions[index]
		route_cap=minf(route_cap,maxf(0,float(rr.trade_left) if day>0 else available_trade(rr)-rr.imports-rr.exports))
	var unit_fee=10+6*(path.size()-1)
	var delivered=minf(maxf(0,amount),minf(a.inventory[g],minf(route_cap,maxf(0,cash)*1000000/unit_fee)))
	if delivered<=0: return "Insufficient stock or route freight capacity."
	a.inventory[g]-=delivered
	b.inventory[g]+=delivered
	a.exports+=delivered
	b.imports+=delivered
	for index in path:regions[index].trade_left=maxf(0,float(regions[index].trade_left)-delivered)
	var edge="%d:%d"%[src,dst]
	cargo_routes[edge]=float(cargo_routes.get(edge,0))+delivered
	regional_systems.record_trade(self,src,dst,g,delivered)
	post("Freight expense","Cash",delivered*unit_fee/1000000,"Transfer "+g)
	if not in_daily_tick:changed.emit()
	return "Transferred %d tonnes."%delivered

func preview_region(r:Dictionary):
	var capacity=0.0
	var jobs=0.0
	for t in r.tiles.values():
		if t.remaining<=0 or t.get("upgrade_pending",false):
			var d=catalog[t.id]
			capacity+=float(d.get("housing",0))*t.level*t.condition
			jobs+=float(d.jobs)*t.level
	if r.stats.is_empty():
		r.stats={"housing":capacity,"jobs":jobs,"food":1.0,"water":1.0,"power":1.0,"health":1.0,"sanitation":1.0,"employment":.85,"transport":.8,"generation":0.0,"demand":0.0,"freight":available_trade(r),"traffic":0.0,"price":1.0,"food_days":0.0,"poverty":.12,"education":r.skills,"waste":0.0}
	else:
		r.stats.housing=capacity
		r.stats.jobs=jobs

func fetch(r:Dictionary,g:String,need:float)->float:
	if need<=0: return 0.0
	var stock=float(r.inventory.get(g,0))
	var missing=maxf(0,need-stock)
	if missing<=0 or g=="water": return minf(need,stock)
	var household_food=RESERVE_RATES.has(g)
	var reserve_rate=2.0*float(RESERVE_RATES.get(g,0.0))
	# Regional freight is capacity constrained at both ends. Preserve a 2-day domestic staple reserve.
	for other in regions:
		if missing<=.001:break
		if other.id==r.id:continue
		var exporter_stock=float(other.inventory.get(g,0))
		if exporter_stock<=0:continue
		var reserve=float(other.pop)*reserve_rate
		if other.has("protected"):reserve=maxf(reserve,float(other.protected.get(g,0)))
		var available=maxf(0,exporter_stock-reserve)
		if available<=0:continue
		var path=network.route(other.id,r.id)
		var route_cap=INF
		for index in path:
			var node=regions[index]
			var reserved=0.0 if household_food else float(node.get("food_freight_reserve",0))
			route_cap=minf(route_cap,maxf(0,float(node.trade_left)-reserved))
		var moved=minf(missing,minf(available,route_cap))
		if moved<=0: continue
		other.inventory[g]-=moved
		r.inventory[g]+=moved
		for index in path:regions[index].trade_left-=moved
		var edge="%d:%d"%[other.id,r.id]
		cargo_routes[edge]=float(cargo_routes.get(edge,0))+moved
		regional_systems.record_trade(self,int(other.id),int(r.id),g,moved)
		other.exports+=moved
		r.imports+=moved
		missing-=moved
		post("Freight expense","Cash",moved*(10+6*(path.size()-1))/1000000,"Interregional "+g)
	if missing>0 and import_policy and PRICES.has(g):
		var capacity=maxf(0,float(r.trade_left)-(0.0 if household_food else float(r.get("food_freight_reserve",0))))
		var bought=market_take(g,minf(missing,minf(capacity,maxf(0,cash)*1000000/float(PRICES[g]))))
		if bought>0:
			r.inventory[g]+=bought
			r.trade_left-=bought
			r.imports+=bought
			post("Imported inventory","Cash",bought*PRICES[g]/1000000,"External "+g)
	if g=="goods" or g=="medicine":resilience.release(r,g,maxf(0,need-float(r.inventory.get(g,0))))
	return minf(need,float(r.inventory.get(g,0)))

func consume(r:Dictionary,g:String,need:float)->float:
	var inventory:Dictionary=r.inventory
	var protected=float(r.get("protected",{}).get(g,0))
	var required=need+protected
	var stock=float(inventory.get(g,0))
	# Identical arithmetic to fetch's sufficient-stock path, without a second
	# dictionary lookup and function call for the common in-stock case.
	var available=required if required>0 and stock>=required else fetch(r,g,required)
	var amount=minf(need,maxf(0,available-protected))
	inventory[g]=maxf(0,float(inventory.get(g,0))-amount)
	return amount

func flow_ratio(r:Dictionary, requirements:Dictionary, factor:float)->float:
	var ratio=1.0
	var inventory:Dictionary=r.inventory
	var reservations:Dictionary=r.get("protected",{})
	for g in requirements:
		var need:float=float(requirements[g])*factor
		if need>0:
			var protected:float=float(reservations.get(g,0))
			var required:float=need+protected
			var available:float=required if float(inventory.get(g,0))>=required else fetch(r,g,required)
			ratio=minf(ratio,maxf(0,available-protected)/need)
	return clampf(ratio,0,1)

func active(r:Dictionary)->Array:
	var out=[]
	for t in r.tiles.values():
		if (t.remaining==0 or t.get("upgrade_pending",false)) and t.condition>.10: out.append(t)
	return out

# Aggregate identical operating clusters weekly; resource consumption and demographics still tick daily.
func rebuild_cache(r:Dictionary,age_tick:bool=false):
	var grouped={}
	var cap={}
	for k in CAP_FIELDS:cap[k]=0.0
	var jobs=0.0
	var demand=0.0
	var industry_water=0.0
	var nonprocess_water=0.0
	var upkeep=0.0
	var highrise=0.0
	var building_queue=[]
	var replacement_queue=[]
	var road_trips=0.0
	var hub_positions=[]
	var access=mobility_cache.get(r.id,{})
	var covered:Dictionary=access.get("covered",{})
	var accessible=0.0
	var freight=35000.0
	var transport_sites=[]
	var transport_signature=[]
	var wear=.000595*(1+float(r.air)*.4)
	var tiles:Dictionary=r.tiles
	for k in tiles:
		var t:Dictionary=tiles[k]
		var remaining:int=int(t.remaining)
		var upgrading:bool=t.get("upgrade_pending",false)
		var ready:bool=remaining<=0 or upgrading
		var condition:float=float(t.condition)
		if age_tick and (remaining==0 or upgrading):
			t.age+=7
			condition=maxf(.12,condition-wear)
			t.condition=condition
		var renewal:bool=int(t.get("renewal_days",0))>0
		if remaining>0:building_queue.append(t)
		if renewal:replacement_queue.append(t)
		var id:String=t.id
		var meta:Dictionary=site_metadata[id]
		var transport_cap:float=meta.freight
		if meta.road:transport_cap*=Roads.FREIGHT[Roads.profile(t)]
		if transport_cap>0 and ready:
			transport_sites.append([k,transport_cap,t])
			transport_signature.append(k if remaining<=0 else k+"~")
		if not ready or condition<=.10:continue
		var physical:float=float(t.level)
		var level:float=physical*condition*(.92 if renewal else 1.0)
		if meta.road:road_trips+=400000*level*(1+.01*outlook.civic.bonus(5))*Roads.TRIPS[Roads.profile(t)]
		if meta.passenger_hub:hub_positions.append(parcel_coords[k] if parcel_coords.has(k) else coords(k))
		if meta.housing>0 and covered.has(parcel_coords[k] if parcel_coords.has(k) else coords(k)):accessible+=float(meta.housing)*level
		if not grouped.has(id):grouped[id]={"id":id,"level":0.0,"effective":0.0,"condition":1.0,"activity":1.0}
		var group:Dictionary=grouped[id]
		group.level+=physical
		group.effective+=level
	# The connectivity graph depends on completed transport sites, not daily wear.
	var freight_topology=freight_cache.get(r.id,{})
	if freight_topology.is_empty() or freight_topology.signature!=transport_signature:
		var finished={}
		for k in transport_signature:
			if not k.ends_with("~"):finished[k]=true
		var connected={}
		for item in transport_sites:
			var link=false
			for nk in neighbor_keys.get(item[0],[]):
				if finished.has(nk):link=true;break
			connected[item[0]]=link
		freight_topology={"signature":transport_signature,"connected":connected}
		freight_cache[r.id]=freight_topology
	for item in transport_sites:
		var t=item[2]
		freight+=float(item[1])*t.level*t.condition*(1.0 if freight_topology.connected[item[0]] else .82)
	var producers=[]
	var water_sites=[]
	var nonprocess_jobs=0.0
	var waste_processing={}
	for t in grouped.values():
		t.condition=t.effective/maxf(1,t.level)
		var d:Dictionary=catalog[t.id]
		t.definition=d;t.recipe=process_requirements[t.id];t.meta=site_metadata[t.id]
		var level:float=t.effective
		jobs+=float(d.jobs)*level
		for k in cap_fields[t.id]:cap[k]+=float(d.get(k,0))*(float(t.level) if k in ["landfill","reserve_storage"] else level)
		demand+=float(d.power)*level*(1-.005*outlook.civic.bonus(2))
		industry_water+=float(process_requirements[t.id].get("water",0))*level
		upkeep+=float(d.cost)*float(t.level)*.000046
		if t.id in ["res_tower","res_lux"]:highrise+=float(d.housing)*level
		if d.has("water_out"):water_sites.append(t)
		if d.has("generation") or d.has("water_out") or d.has("housing") or (d.inputs.is_empty() and d.outputs.is_empty() and d.category!="Services"):
			nonprocess_jobs+=d.jobs*t.effective
			nonprocess_water+=float(d.water)*level
		else:producers.append(t)
		for g in d.inputs:
			if g in ["tailings","residue","solid_waste","biowaste","e_waste","hazardous_waste"]:waste_processing[g]=float(waste_processing.get(g,0))+float(d.inputs[g])*level
	var generators=[]
	for id in ["solar","wind","hybrid_renewables","hydro","geothermal","deep_geothermal","waste_energy","closed_cycle","nuclear","gasplant","coalplant"]:
		if grouped.has(id):generators.append(grouped[id])
	if r.has("district"):
		var district=Recovery.capacity(r,day)
		cap.housing+=district.homes
		jobs+=district.jobs
		nonprocess_jobs+=district.jobs
		demand+=district.power
		freight+=district.freight
		cap.park+=district.green
		r.extra_services=district
		upkeep+=district.homes*.0000002+district.jobs*.0000001
	r.stats.housing=cap.housing
	r.stats.jobs=jobs
	if access.is_empty() or access.hubs!=hub_positions:
		covered={}
		for hub in hub_positions:
			for dy in range(-5,6):
				var dx_limit=5-absi(dy)
				for dx in range(-dx_limit,dx_limit+1):
					covered[hub+Vector2i(dx,dy)]=true
		access={"hubs":hub_positions,"covered":covered}
		mobility_cache[r.id]=access
		# Topology is normally stable. Only a changed hub layout requires a second
		# traversal; otherwise the identical housing sum was accumulated above.
		accessible=0.0
		for k in tiles:
			var t=tiles[k]
			if not (t.remaining<=0 or t.get("upgrade_pending",false)) or float(t.condition)<=.10:continue
			var housing=float(site_metadata[t.id].housing)
			if housing>0 and covered.has(parcel_coords[k] if parcel_coords.has(k) else coords(k)):
				var level=float(t.level)*float(t.condition)*(.92 if int(t.get("renewal_days",0))>0 else 1.0)
				accessible+=housing*level
	if r.has("district") and not hub_positions.is_empty():accessible+=r.extra_services.homes
	r.mobility_access=accessible/maxf(1,float(cap.housing))
	cache[r.id]={"tile_count":tiles.size(),"queue":building_queue,"replacement_queue":replacement_queue,"generators":generators,"sites":grouped.values(),"producers":producers,"water_sites":water_sites,"nonprocess_jobs":nonprocess_jobs,"waste_processing":waste_processing,"cap":cap,"demand":demand,"industry_water":industry_water,"nonprocess_water":nonprocess_water,"road_trips":road_trips,"upkeep":upkeep,"highrise":highrise,"freight":freight}

# Pay for scheduling a bounded share of flexible peak-period load into the early shoulder.
# Total energy requested remains unchanged. This cannot create extra grid/generation capacity.
func schedule_load(demand:float,grid:float,energy:float)->Array:
	var loads=[demand*.80,demand,demand*1.20,demand]
	if not smart_load_management or research.get("renewable_transition",0)<1 or demand<=0:return loads
	var limit=minf(grid,energy)
	var excess=maxf(0,loads[2]-limit)
	var spare=maxf(0,limit-loads[0])
	var shift=minf(demand*.06,minf(excess,spare))
	var cost=shift*6*15/1000000
	if shift>0 and cash>=cost:
		loads[0]+=shift;loads[2]-=shift
		shifted_peak_mwh+=shift*6;demand_response_cost_m+=cost
		post("Grid demand response expense","Cash",cost,"Flexible intraday load scheduling")
	return loads

# Readable MWh audit of each dispatch day; independent of the public currency ledger.
func dispatch_invariant()->bool:
	if not utility_flow.has("power"):return false
	var before=0.0;var after=0.0
	for r in regions:
		var d:Dictionary=r.get("power_dispatch",{})
		if d.is_empty() or int(d.get("day",-1))!=day:return false
		var scale=maxf(1,float(d.grid_input_mwh)+float(d.initial_stored_mwh)+float(d.requested_mwh))
		var tolerance=maxf(.001,scale*1e-10)
		for g in ["grid_input_mwh","direct_mwh","battery_mwh","charging_input_mwh","curtailed_mwh","initial_stored_mwh","final_stored_mwh","served_mwh","requested_mwh","grid_source_mwh","charge_loss_mwh"]:
			if not is_finite(float(d[g])) or float(d[g])<-.001:return false
		var mix=0.0
		for value in d.mix_mw.values():
			if not is_finite(float(value)) or float(value)<0:return false
			mix+=float(value)
		if absf(mix-float(d.generation_mw))>tolerance:return false
		if absf(float(d.grid_input_mwh)-float(d.direct_mwh)-float(d.charging_input_mwh)-float(d.curtailed_mwh))>tolerance:return false
		if d.has("storage_before_damage_mwh"):
			for field in ["storage_before_damage_mwh","storage_capacity_loss_mwh","generation_to_grid_mwh","grid_rejected_generation_mwh","pre_dispatch_battery_mwh"]:
				if not is_finite(float(d[field])) or float(d[field])<-.001:return false
			if absf(float(d.storage_before_damage_mwh)-float(d.storage_capacity_loss_mwh)-float(d.pre_dispatch_battery_mwh)-float(d.initial_stored_mwh))>tolerance:return false
			if absf(float(d.grid_source_mwh)-float(d.generation_to_grid_mwh)-float(d.pre_dispatch_battery_mwh))>tolerance:return false
			if absf(float(d.generation_mw)*24-float(d.generation_to_grid_mwh)-float(d.grid_rejected_generation_mwh))>tolerance:return false
		if absf(float(d.initial_stored_mwh)-float(d.battery_mwh)+float(d.charging_input_mwh)-float(d.charge_loss_mwh)-float(d.final_stored_mwh))>tolerance:return false
		if absf(float(d.served_mwh)-float(d.direct_mwh)-float(d.battery_mwh))>tolerance or float(d.served_mwh)>float(d.requested_mwh)+tolerance:return false
		if d.slots.size()!=4:return false
		var requested=0.0;var served=0.0
		for row in d.slots:
			requested+=float(row.demand_mw)*6;served+=(float(row.direct_mw)+float(row.battery_mw))*6
			if float(row.direct_mw)+float(row.battery_mw)>float(row.demand_mw)+tolerance:return false
		if absf(requested-float(d.requested_mwh))>tolerance or absf(served-float(d.served_mwh))>tolerance:return false
		before+=float(d.grid_source_mwh);after+=float(d.grid_input_mwh)
	return absf(before-after-float(utility_flow.power.get("loss",0))*24)<=maxf(.001,before*1e-10)

func simulate_day():
	in_daily_tick=true
	day+=1
	scenario_tick()
	var stress=outlook.civic.state.stress
	if stress!="":Trials.shock(self,stress)
	var difficulty=outlook.civic.state.difficulty
	if difficulty in ["Hard","Expert","Realistic"] and day%(180 if difficulty=="Hard" else 90)==0:disaster(int(day/90)%8,"random")
	if difficulty=="Sandbox" and cash<1000000:post("Cash","Sandbox subsidy",1000000,"Sandbox only")
	if difficulty=="Easy" and day%30==0:post("Cash","Starter subsidy",1000,"Development aid")
	if stress=="hazards" and day%30==0:disaster(int(day/30)%8,"random")
	if stress=="depression":
		for economy_region in regions:economy_region.private.credit=minf(economy_region.private.credit,.5)
	if stress=="containment" and day%365==0 and outlook.civic.state.repository-outlook.civic.state.sealed<10000000:outlook.civic.commission(self)
	if outlook.civic.state.target>0:migration_target=outlook.civic.state.target
	research_tick()
	climate=minf(1.0,float(day)/73000.0)
	if cache.size()!=8:cache.resize(8)
	migrants=migration_target-float(stats.get("pop",0))
	for r in regions:
		if r.has("lines"):Recovery.operate(self,r)
		r.imports=0.0
		r.exports=0.0
		resilience.tick_supplies(r)
		r.hazard_days=maxi(0,int(r.hazard_days)-1)
		if r.hazard_days==0:r.hazard=""
		var geo=geography[r.id]
		if r.has("district") and r.district.values().any(func(b):return b.ready==day):cache[r.id]=null
		var refresh=cache[r.id]==null or day%7==1
		if not refresh and int(cache[r.id].get("tile_count",r.tiles.size()))!=r.tiles.size():refresh=true
		if disasters_enabled and rng.randf()<.004:
			disaster(r.id,"random")
			refresh=true
		var current=cache[r.id]
		if current!=null and int(current.get("tile_count",r.tiles.size()))!=r.tiles.size():current=null
		if current==null:
			var builds=[]
			var renewals=[]
			for t in r.tiles.values():
				if t.remaining>0:builds.append(t)
				if int(t.get("renewal_days",0))>0:renewals.append(t)
			current={"queue":builds,"replacement_queue":renewals}
		for t in current.replacement_queue:
			t.renewal_days=maxi(0,int(t.renewal_days)-1)
			if t.renewal_days==0:
				for g in t.get("renewal_recovery",{}):
					var mass=float(t.renewal_recovery[g]);var recovered=mass*.72
					if g=="steel":r.inventory.scrap+=recovered
					elif g in ["concrete","aggregate","asphalt","cement","sand"]:r.inventory.rubble+=recovered
					elif g in ["copper","glass","plastic","timber"]:r.inventory[g]+=recovered
					else:recovered=0.0
					r.inventory.residue+=mass-recovered
					renewal_recovered+=recovered;renewal_residue+=mass-recovered
				t.erase("renewal_recovery")
				t.condition=1.0;renewal_completed+=1;refresh=true
		for t in current.queue:
			t.remaining=maxi(0,int(t.remaining)-(1 if r.hazard_days==0 or day%2==0 else 0))
			if t.remaining==0:
				if t.has("refit_to"):
					t.id=t.refit_to;t.erase("refit_to");t.upgrade_pending=false;t.condition=1.0;t.component_day=day
				elif t.get("upgrade_pending",false):t.level+=1;t.upgrade_pending=false
				refresh=true
		if refresh:rebuild_cache(r,day%7==1)
		r.trade_left=cache[r.id].freight*(1+.05*outlook.civic.level(5))
		# Reserve just the unstocked household food requirement, not extra food or market purchases.
		r.food_freight_reserve=0.0
		for g in RESERVE_RATES:
			r.food_freight_reserve+=maxf(0,float(r.pop)*float(RESERVE_RATES[g])-float(r.inventory[g]))
		r.food_freight_reserve=minf(float(r.trade_left),float(r.food_freight_reserve))
		r.reserves.forest=minf(geo.reserves.forest,r.reserves.forest+geo.reserves.forest*.000055)
		r.reserves.fish=minf(geo.reserves.fish,r.reserves.fish+geo.reserves.fish*.00009)
		recharge_water(r,geo)
		r.heat_stock_mwh=minf(float(r.heat_capacity_mwh),float(r.heat_stock_mwh)+float(r.heat_recharge_mwh))
	var states=[]
	for r in regions:
		var c=cache[r.id]
		var cap=c.cap
		var weather=1.0-float(r.hazard_intensity)*.35 if r.hazard_days>0 else 1.0
		var season=sin(day*TAU/365.0+r.id*.35)
		r.season=season
		var farm_load=FoodSecurity.capacity(r,day)
		var demand=farm_load*FoodSecurity.INPUT_POWER+float(r.pop)*.00048*(1.0+float(r.heat)*.55)*(1.0-.20*gas_share)+c.demand
		var generation=0.0
		var emissions=0.0
		var generation_mix={}
		var generation_available={}
		# Dispatch non-fuel generation first. Fuel plants only generate for projected load
		# and modest export/storage reserve, rather than burning fuel at idle nameplate.
		var generation_target=demand*1.15
		for t in c.generators:
			var d:Dictionary=t.definition
			var level=t.effective
			var cf=float(d.capacity_factor)*(1+.02*outlook.civic.level(2))
			if outlook.civic.state.stress=="renewable" and d.id not in ["hydro","geothermal","deep_geothermal","hybrid_renewables","solar","wind"]:continue
			if d.asset in ["solar","wind","hybrid"]:cf*=.75+geography[r.id].renewable*.35+.12*sin(day*.13+r.id)+(.06*season if d.asset=="solar" else -.04*season)
			if d.id=="hydro" and r.hazard=="Drought":cf*=.45
			if d.id=="deep_geothermal":cf*=.85+.15*float(geography[r.id].renewable)
			var potential=float(d.generation)*cf*level*weather
			var operating=1.0 if d.inputs.is_empty() or d.id=="waste_energy" else clampf((generation_target-generation)/maxf(.001,potential),0,1)
			# Dispatch finite conductive heat only for load, intraday peak and a modest export reserve.
			if d.id in ["geothermal","deep_geothermal"]:
				var heat_target=demand*1.32+minf(cap.intertie,demand*.18)
				operating=clampf((heat_target-generation)/maxf(.001,potential),0,1)
			var fuel_level=level*operating
			var ratio=flow_ratio(r,d.inputs,fuel_level)
			for g in d.inputs:
				var used=consume(r,g,float(d.inputs[g])*fuel_level*ratio)
				fuel_used[g]=float(fuel_used.get(g,0))+used
				if d.id=="waste_energy":r.inventory.residue+=used*.22
			var produced=potential*operating*ratio
			if d.id in ["geothermal","deep_geothermal"]:produced=thermal_supply(r,produced)
			generation+=produced
			generation_mix[d.id]=produced
			generation_available[d.id]=potential
			emissions+=produced*float(d.get("emissions",.015))
		var grid=800.0+cap.grid
		var usable=minf(grid,generation)
		# A grid outage does not magically delete a charged battery. Actual damages
		# derate accessible storage; capacity made inaccessible is explicitly logged.
		var storage_before=maxf(0,float(r.grid_charge))
		r.grid_charge=minf(storage_before,maxf(0,float(cap.storage)))
		var storage_capacity_loss=storage_before-float(r.grid_charge)
		var battery=minf(float(r.grid_charge)/24,minf(maxf(0,demand-usable),maxf(0,grid-usable)))
		r.grid_charge=maxf(0,float(r.grid_charge)-battery*24)
		states.append({"energy":usable+battery,"grid_source":usable+battery,"generation_to_grid":usable,"storage_before":storage_before,"storage_capacity_loss":storage_capacity_loss,"pre_dispatch_battery":battery*24,"generation_mix":generation_mix,"generation_available":generation_available,"demand":minf(demand*1.18,grid),"actual_demand":demand,"intertie":minf(cap.intertie,grid),"generation":generation,"grid":grid,"weather":weather,"emissions":emissions})
	# Exchange headroom for modeled intraday peak load as well as average demand.
	# Each region retains its own forecast before exporting any surplus.
	utility_flow.power=network.share(states,"energy","demand","intertie",.025)
	for r in regions:
		var v=states[r.id]
		var c=cache[r.id]
		var cap=c.cap
		var pop=float(r.pop)
		var served=0.0
		var stored=minf(cap.storage,float(r.grid_charge))
		var initial_storage=stored
		var direct_total=0.0;var battery_total=0.0;var charge_input=0.0;var curtailed=0.0
		var slots=[]
		for load in schedule_load(float(v.actual_demand),float(v.grid),float(v.energy)):
			var direct=minf(load,minf(v.energy,v.grid))
			var battery_mw=minf(maxf(0,load-direct),minf(stored/6,maxf(0,v.grid-direct)))
			stored=maxf(0,stored-battery_mw*6)
			var after_discharge=stored
			stored=minf(cap.storage,stored+maxf(0,v.energy-direct-battery_mw)*6*.88)
			served+=(direct+battery_mw)*6
			var charged=maxf(0,(stored-after_discharge)/.88)
			var unused=maxf(0,float(v.energy)*6-direct*6-charged)
			direct_total+=direct*6;battery_total+=battery_mw*6;charge_input+=charged;curtailed+=unused
			slots.append({"demand_mw":load,"direct_mw":direct,"battery_mw":battery_mw,"charge_mwh":charged,"curtailment_mwh":unused,"stored_mwh":stored})
		v.power=clampf(served/maxf(1,v.actual_demand*24),0,1)
		r.grid_charge=stored
		r.power_dispatch={"day":day,"generation_mw":v.generation,"potential_mw":v.generation_available,"mix_mw":v.generation_mix,"grid_source_mwh":float(v.grid_source)*24,"generation_to_grid_mwh":float(v.generation_to_grid)*24,"storage_before_damage_mwh":v.storage_before,"storage_capacity_loss_mwh":v.storage_capacity_loss,"grid_input_mwh":float(v.energy)*24,"grid_rejected_generation_mwh":maxf(0,float(v.generation)-float(v.grid))*24,"pre_dispatch_battery_mwh":v.pre_dispatch_battery,"direct_mwh":direct_total,"battery_mwh":battery_total,"charging_input_mwh":charge_input,"charge_loss_mwh":charge_input*.12,"curtailed_mwh":curtailed,"initial_stored_mwh":initial_storage,"final_stored_mwh":stored,"served_mwh":served,"requested_mwh":float(v.actual_demand)*24,"slots":slots}
		ensure_cohorts(r)
		var essential_labor=clampf((pop*workforce_fraction(r)*float(r.skills)+40000)/maxf(1,minf(r.stats.jobs,pop*.12+40000)),.05,1)
		var scale=v.power*v.weather*essential_labor
		var supply=0.0
		for t in c.water_sites:
			var d:Dictionary=t.definition
			var out=float(d.water_out)*t.effective*scale
			if d.get("resource","") in ["freshwater","aquifer"]:
				if r.hazard=="Drought":out*=.25
				# Protect a strategic aquifer floor unless potable storage is below one day.
				var protect=groundwater_protection and float(r.inventory.water)>=pop*.15
				out=withdraw_freshwater(r,out,d.resource=="aquifer",protect)
			supply+=out
		var prev=float(r.get("wastewater",0))
		v.sewage=minf(prev,cap.sewage*scale)
		v.reuse=minf(v.sewage*.82,cap.reclaim*scale)
		v.water_supply=supply
		v.water_stock=float(r.inventory.water)+supply+v.reuse
		v.water_need=pop*.15+c.industry_water*scale+FoodSecurity.capacity(r,day)*FoodSecurity.INPUT_WATER
		v.reserve_target=minf(maxf(5000000,pop*.30)+cap.reservoir,pop*.15*8.0)
		v.pipe=cap.pipe*v.power*v.weather
	utility_flow.water=network.share(states,"water_stock","water_need","pipe",.02,"reserve_target",day%8)
	for r in regions:r.inventory.water=states[r.id].water_stock
	for offset in range(regions.size()):
		var r=regions[(day+offset)%regions.size()]
		sim_region(r,states[r.id])
	if waste_routing:route_waste()
	if food_security_stockpile:
		replenish_food_buffer()
		replenish_preserved_food()
		resilience.replenish(self)
	outlook.dispatch(self)
	outlook.civic.record_day(self)
	ecology_tick()
	if debt>0:post("Interest expense","Cash",debt*interest_rate/365,"Public debt interest")
	if day%30==0:
		transport_snapshot=passenger_network.solve(self)
		regional_systems.settle_trade(self)
		firm_economy.prepare_market(self)
		for r in regions:
			resilience.month(self,r)
			private_month(r)
		for r in regions:
			regional_systems.government_month(self,r)
			resilience.stabilize(self,r)
		regional_systems.migrate(self)
		fiscal_month()
		update_economy()
	if elections_enabled and day%1460==0:
		for r in regions:regional_systems.election(self,r)
		update_economy(false)
		last_turnout=clampf(.50+.30*policy_approval,.30,.85)
		elections_held+=1
		var won=policy_approval+outlook.civic.mandate(self)>=.50
		if won:elections_won+=1;notice("Election: public mandate renewed.")
		else:notice("Election: confidence lost. Review public services and policy.")
		election_history.append({"day":day,"approval":policy_approval,"turnout":last_turnout,"mandate":won})
		if election_history.size()>256:election_history.pop_front()
	recompute_global()
	if day%30==0:
		for area in regions:
			Recovery.households(self,area)
			var water_total=area.aquifer+area.reserves.freshwater
			area.net_water=water_total-area.get("last_water",water_total)
			area.last_water=water_total
	Recovery.research(self,outlook.civic.state)
	outlook.civic.tick(self)
	outlook.observe(self)
	var failed=Objectives.observe(self)
	if failed.is_empty() or (failed.size()==1 and failed[0]==5):
		goal_days+=1
		longest_goal_days=maxi(longest_goal_days,goal_days)
		if goal_days==36500:notice("VICTORY • Eight billion lives sustained for 100 years.")
	else:
		if goal_days>0:interruption={"day":day,"streak":goal_days,"population":stats.pop,"food":stats.food,"water":stats.water,"power":stats.power,"poverty":stats.poverty,"regions":regions.map(func(r):return {"id":r.id,"water":r.stats.water,"power":r.stats.power,"food":r.stats.food,"hazard":r.hazard,"pressure":r.stats.get("pressure_coverage",0),"stock":r.inventory.water})}
		goal_days=0
	if failed.is_empty():
		extended_goal_days+=1;longest_extended=maxi(longest_extended,extended_goal_days)
	else:extended_goal_days=0
	if scenario_id!="standard":finish_scenario()
	if day%30==0:notice("Month-end: %s residents · food %.1f%% · treasury $%.0fM."%[fmt(stats.pop),stats.food*100,cash])
	in_daily_tick=false
	if ledger.size()>1000:ledger=ledger.slice(-1000)

# Targeted public support is a paid transfer to households, not a free victory bonus.
# A deliberately illustrative income-gap response: 12% of covered poor residents move above
# the modeled threshold, limited when essential services fail.
func household_support(r:Dictionary,pre_transfer:float,essentials:float,population:float)->float:
	if not social_safety_net or pre_transfer<=.025 or population<=0:return pre_transfer
	var eligible=population*pre_transfer
	var cost=eligible*2.0/1000000
	var paid=minf(cost,maxf(0,cash-100))
	if paid<=0:return pre_transfer
	var coverage=paid/maxf(.000001,cost)
	post("Household income support","Cash",paid,"Targeted daily household assistance")
	r.private.reserves+=paid
	r.private.household+=paid
	household_support_cost_m+=paid
	support_eligible_person_days+=eligible*coverage
	return clampf(pre_transfer-pre_transfer*.12*coverage*clampf(essentials,0,1),0,1)

func sim_region(r:Dictionary,v:Dictionary):
	var geo=geography[r.id]
	var s=r.stats
	var c=cache[r.id]
	var sites=c.sites
	var cap=c.cap
	var capacity=cap
	var pop=float(r.pop)
	var weather=v.weather
	var generation=v.generation
	var demand=v.actual_demand
	var grid=v.grid
	var emissions=v.emissions
	var power=v.power
	ensure_cohorts(r)
	var labor=(1-.45*r.get("hunger",0))*clampf((pop*workforce_fraction(r)*float(r.skills)+40000)/maxf(1,s.jobs),.05,1)
	var water_supply=v.water_supply
	var sewage=v.sewage
	var water_need=pop*.15*(1-.02*outlook.civic.level(3)-.005*outlook.civic.bonus(3))
	if Recovery.policy(r,"Water conservation") and cash>pop*.0000001:
		post("Water efficiency","Cash",pop*.0000001,"Leak detection and low-flow fixtures")
		water_need*=.90
	var highrise=minf(pop,c.highrise*pop/maxf(1,float(s.housing)))
	var pressure_factor=clampf((float(cap.pressure)*power+maxf(0,pop-highrise))/maxf(1,pop),.0,1)
	var drinking=consume(r,"water",water_need*pressure_factor)
	var water=clampf(drinking/maxf(1,water_need),0,1)
	var sanitation=clampf(sewage/maxf(1,pop*.12),0,1)*water
	var other_water_need=float(c.nonprocess_water)*power*weather*labor
	var other_water=consume(r,"water",other_water_need) if other_water_need>0 else 0.0
	var service_water_ratio=other_water/maxf(.001,other_water_need) if other_water_need>0 else 1.0
	var industrial_water=other_water
	var gas_needed=pop*.00013*gas_share
	var gas_heat=consume(r,"gas",gas_needed)/maxf(.00001,gas_needed) if gas_needed>0 else 1.0
	# Production: perishable food and consumer goods flow from upstream assets.
	var damage=0.0
	var farm_pressure=0.0
	var regenerative=0.0
	var total_actual_jobs=0.0
	var actual_health=0.0
	var actual_education=0.0
	var actual_university=0.0
	for t in c.producers:
		var d:Dictionary=t.definition
		var meta:Dictionary=t.meta
		var factor=float(t.level)*t.condition*weather*labor
		if meta.uses_power: factor*=power
		# Process water is part of the shared input ratio below; do not derate or debit it twice.
		if meta.manufacturing:factor*=1+.02*outlook.civic.level(4)
		if meta.fertile:
			factor*=1+.03*outlook.civic.level(0)+.01*outlook.civic.level(11)
			factor*=float(geo.fertility)*float(r.soil)*(.65+.35*float(r.soil_organic))*(1.0+.08*float(r.get("season",0))-.04*climate)
			if r.hazard=="Drought": factor*=.42
		var service_factor=factor
		if d.id=="circular_goods":
			# Avoid unbounded manufactures: only produce up to a two-day local buffer.
			var demand_goods=maxf(0,pop*.00019*2.0-float(r.inventory.goods))
			factor=minf(factor,demand_goods/float(d.outputs.goods))
		var requirements:Dictionary=t.recipe
		var ratio=flow_ratio(r,requirements,factor)
		var outputs: Dictionary = d.outputs
		if meta.resource!="" and not outputs.is_empty():
			var extraction=0.0
			for g in outputs: extraction+=float(outputs[g])*factor
			ratio=minf(ratio,float(r.reserves.get(d.resource,0))/maxf(.00001,extraction))
		ratio=clampf(ratio,0,1)
		var actual=factor*ratio
		# Services use the same paid inputs as production. A hospital with no medicine
		# cannot report full medical coverage, and education needs staffed, supplied seats.
		if meta.service:
			actual_health+=float(d.get("health",0))*actual
			actual_education+=float(d.get("education",0))*actual
			actual_university+=float(d.get("university",0))*actual
		for g in requirements:
			var used=consume(r,g,float(requirements[g])*actual)
			if g=="water":industrial_water+=used
		if meta.resource!="" and not outputs.is_empty():
			var extracted=0.0
			for g in outputs: extracted+=float(outputs[g])*actual
			r.reserves[d.resource]=maxf(0,r.reserves[d.resource]-extracted)
		for g in outputs:
			var harvest=float(outputs[g])*actual
			if d.id=="circular_goods" and g=="goods":r.civil_supply.local_produced+=harvest
			if d.id=="agro_cooperative":
				var crop_phase=float(r.get("season",0))
				var variation={"staple":.12,"produce":-.12,"protein":.04,"food_oil":-.06}
				harvest*=1+float(variation.get(g,0))*crop_phase
				r.agro_harvest[g]+=harvest
			if g in RESERVE_RATES:outlook.civic.state.production+=harvest
			r.inventory[g]+=harvest
		if meta.recycle_residue:
			var input_mass=0.0
			var output_mass=0.0
			for g in d.inputs:input_mass+=float(d.inputs[g])*actual
			for g in outputs:output_mass+=float(outputs[g])*actual
			r.inventory.residue+=maxf(0,input_mass-output_mass)*(0.25 if d.id=="compost" else 1.0)
		if meta.recover:
			for g in outputs:
				if g not in ["residue","tailings","hazardous_waste"]:recovered_mass+=float(outputs[g])*actual
		t.activity=clampf(actual/maxf(1,float(t.level)),0,1)
		if d.id=="circular_goods":
			# Service/repair jobs are supplied by actual available goods, not idle production.
			var retail=service_factor*clampf(float(r.inventory.goods)/maxf(1,pop*.00008),0,1)
			total_actual_jobs+=float(d.jobs)*(.97*retail+.03*actual)
		else:total_actual_jobs+=float(d.jobs)*float(t.level)*t.activity
		if meta.manufacturing: emissions+=float(d.power)*actual*.7
		if meta.fertile:
			r.soil=maxf(.35,float(r.soil)-(.000018 if rotation else .00018)*actual)
			farm_pressure+=actual
			if meta.regenerative:regenerative+=actual
		damage+=1-t.condition
	r.soil=minf(1,float(r.soil)+(.0004 if rotation else .00001))
	var erosion=farm_pressure*.000006*(.25 if rotation else 1.0)*(1.5 if r.hazard=="Drought" else 1.0)
	erosion=maxf(0,erosion-regenerative*.000004)
	r.soil_erosion+=erosion
	r.soil_organic=clampf(float(r.soil_organic)-erosion+(.000025 if rotation else .000002),.20,1)
	if r.get("farm_count",0)>0 or r.get("extra_services",{}).get("farm",0)>0:FoodSecurity.harvest(self,r,FoodSecurity.capacity(r,day),power,labor)
	# Population consumption in tonnes/day. Nutrition is a fictional population coverage index.
	if Recovery.policy(r,"Emergency meals") and cash>100:
		var available=minf(r.inventory.grain,pop*.00045-r.inventory.staple)
		var ration=minf(available,maxf(0,cash-100)*1e6/75)*power
		if ration>0:
			post("Emergency kitchens","Cash",ration*75/1e6,"Local milling and meal service")
			r.inventory.grain-=ration
			r.inventory.staple+=ration*.9
			r.inventory.biowaste+=ration*.1
			r.meals=r.get("meals",0)+ration*.9
	var needs={"staple":pop*.00045,"produce":pop*.00030,"protein":pop*.00012,"food_oil":pop*.000035}
	var diet=0.0
	var kcal=0.0
	var protein_g=0.0
	var nutrition={"staple":[3450,90],"produce":[450,12],"protein":[1800,200],"food_oil":[8840,0]}
	var min_food=1.0
	for g in needs:
		var eaten=consume(r,g,needs[g])
		var spoiled=float(r.emergency_food[g])*.00015
		r.emergency_food[g]-=spoiled;r.emergency_food_spoiled[g]+=spoiled;r.inventory.biowaste+=spoiled
		var released=minf(float(r.emergency_food[g]),maxf(0,float(needs[g])-eaten))
		r.emergency_food[g]-=released;r.emergency_food_used[g]+=released
		var coverage=(eaten+released)/maxf(.001,needs[g])
		var kg=(eaten+released)*1000/maxf(1,pop)
		kcal+=kg*nutrition[g][0]
		protein_g+=kg*nutrition[g][1]
		diet+=coverage*.25
		min_food=minf(min_food,coverage)
	r.food_freight_reserve=0.0
	s.calories=kcal
	s.protein_g=protein_g
	s.diet_balance=min_food
	var food=clampf(diet*.65+min_food*.35,0,1)
	FoodSecurity.observe(self,r,food,kcal,protein_g)
	var cold_coverage=clampf(float(capacity.cold)*power/maxf(1,r.inventory.produce+r.inventory.protein),0,1)
	var spoil=.006+(1-cold_coverage)*.055
	for g in ["produce","protein"]:
		var wasted=r.inventory[g]*spoil
		r.inventory[g]-=wasted
		r.inventory.biowaste+=wasted
	var consumer_ratio=consume(r,"goods",pop*.00008)/maxf(.001,pop*.00008)
	var prevention=clampf(waste_prevention,0,.50) if research.get("regenerative_materials",0)>=1 else 0.0
	var prevention_cost=pop*prevention*.12/1000000
	if cash<prevention_cost:prevention=0.0
	else:post("Waste prevention expense","Cash",prevention_cost,"Repair and reuse services")
	r.inventory.solid_waste+=pop*.0011*(1-prevention)
	r.inventory.biowaste+=pop*.00024*(1-prevention*.25)
	r.inventory.e_waste+=pop*.000015*(1-prevention)
	# Recovered aggregate is consumed in the existing public infrastructure stock:
	# modeled resurfacing, flood defenses and repair; do not import solely for this sink.
	var fill_capacity=pop*.00055*power*water*(1+.025*outlook.civic.bonus(4))
	var rubble_fill=minf(float(r.inventory.rubble),fill_capacity)
	r.inventory.rubble-=rubble_fill
	var fill=minf(float(r.inventory.aggregate),fill_capacity-rubble_fill)
	r.inventory.aggregate-=fill
	mineral_fill_used+=fill+rubble_fill
	var landfill_remaining=maxf(0,cap.landfill-float(r.get("landfill_used",0)))
	var disposal=minf(landfill_remaining,cap.disposal*power*weather)
	for waste in ["hazardous_waste","tailings","residue","solid_waste","biowaste","e_waste"]:
		# Prefer tomorrow's local recycling; permanent disposal is a last resort.
		var retained=0.0 if waste=="hazardous_waste" else float(c.waste_processing.get(waste,0))*1.5
		var removed=minf(disposal,maxf(0,float(r.inventory.get(waste,0))-retained))
		if waste=="hazardous_waste":hazardous_stored+=removed
		r.inventory[waste]=float(r.inventory.get(waste,0))-removed
		disposal-=removed
		r.landfill_used=float(r.get("landfill_used",0))+removed
	Recovery.circular(self,r,power,water)
	var waste_pressure=clampf((r.inventory.solid_waste+r.inventory.residue+r.inventory.biowaste+r.inventory.tailings+r.inventory.e_waste+r.inventory.hazardous_waste)/maxf(1,pop*.00134*30),0,1)
	var farm_jobs=float(c.nonprocess_jobs)*power*labor*service_water_ratio
	var credit=float(r.private.credit)
	if Recovery.policy(r,"Credit guarantees") and credit<.9 and cash>pop*.00000025:
		post("Credit support","Cash",pop*.00000025,"Business guarantee premiums")
		credit=minf(.9,credit+.2)
	var service_jobs=pop*.22*clampf(power*water*food,.05,1)*credit
	if r.has("extra_services"):
		actual_health+=r.extra_services.care*power*water
		actual_education+=r.extra_services.school*power*water
	var employment=clampf((total_actual_jobs+farm_jobs+service_jobs)/maxf(1,pop*workforce_fraction(r)*(.48/.52)),0,1)*float(r.macro.get("hiring",1))
	var health=clampf(actual_health*(1+.02*outlook.civic.level(7)+.01*outlook.civic.bonus(7))/maxf(1,pop),0,1)
	var education=clampf(actual_education*(1+.01*outlook.civic.bonus(8))/maxf(1,pop),0,1)
	# Freight tonnage is never counted as passenger trips. District access is an approximate
	# distance model; the detailed route/queue diagnostic is available in the mobility panel.
	var transport=clampf((float(capacity.passengers)*power+float(c.road_trips))/maxf(1,pop*.75),.05,1)*clampf(float(r.mobility_access),.05,1)
	r.air=clampf(lerpf(float(r.air),emissions/maxf(1000,pop*.003)+(.15*(1-transport))+waste_pressure*.075,.08)-float(capacity.park)*.003,0,1)
	r.heat=clampf(lerpf(float(r.heat),pop/maxf(1,s.housing)*.3+emissions/maxf(100000,pop*.04),.025)-float(capacity.park)*.004,0,1)
	r.heat=clampf(float(r.heat)+.00015*climate+maxf(0,float(r.get("season",0)))*.0002,0,1)
	if r.hazard=="Heat wave": r.heat=minf(1,float(r.heat)+.1)
	r.disease=clampf(lerpf(float(r.disease),.01+(1-sanitation)*.22+(1-food)*.11+r.air*.05+(1-health)*.055-float(r.prevention_coverage)*.002,.11),0,.65)
	r.skills=clampf(lerpf(float(r.skills),.56+education*.44+float(r.university_access)*.04*(1-education),.0018),.35,1)
	r.wealth=clampf(lerpf(float(r.wealth),employment*.45+food*.2+power*.12+consumer_ratio*.15+transport*.08,.025),.02,1)
	var market_poverty=clampf((1-float(r.wealth))*.45+(1-employment)*.22+(1-food)*.25+tax_rate*.06,0,1)
	var poverty=household_support(r,market_poverty,minf(food,minf(water,power)),pop)
	r.unrest=clampf(lerpf(float(r.unrest),poverty*.44+(1-food)*.30+(1-water)*.17+(1-transport)*.06,.10),0,1)
	var suitability=pow(food*water*power*gas_heat,.25)*(.45+.55*employment)*(1-r.unrest*.7)
	poverty=Recovery.relief(self,r,poverty,minf(food,minf(water,power)))
	var free=maxf(0,s.housing-pop)
	# Fertility is an aggregate working-age population rate, not a fixed per-capita addition.
	var births=(1-.8*r.hunger)*float(r.cohorts.adults)*.000068*(.5+.5*food)
	var mortality_risk=.00055*r.hunger*r.hunger+float(r.disease)*.00010+(1-food)*.00050+(1-water)*.00080
	var deaths=cohort_mortality(r,mortality_risk)
	var displaced=maxf(0,pop-s.housing)*.008
	# Signed admission headroom matters: when the world exceeds the admission target,
	# natural losses do not magically create new external migrants until the gap closes.
	var security=outlook.civic.state.security
	var allowance=FoodSecurity.admission(r,food,water,power,security.closed)
	var migration=admit_migrants(births-deaths-displaced,allowance*minf(free,maxf(0,free*.00185*suitability*migration_policy)))
	security.births+=births
	security.deaths+=deaths
	security.arrivals+=migration
	security.displaced+=displaced
	r.pop=clampf(pop+births-deaths+migration-displaced,0,TARGET)
	demographic_tick(r,births,deaths,migration,displaced,mortality_risk)
	r.age=clampf(float(r.age)+.000001*(health-.5),.10,.35)
	r.land_index=clampf(.70+transport*.55+float(r.wealth)*.65+(power+water)*.25-float(r.air)*.58-float(r.unrest)*.35+float(capacity.park)*.02,.3,2.5)
	var local_tax=tax_rate*clampf(.7+.5*r.wealth,.75,1.25) if outlook.civic.state.progressive else tax_rate
	var revenue=pop*employment*float(r.wealth)*local_tax*135*clampf(float(r.land_index),.7,1.5)/1000000+float(capacity.income)*employment
	var expenses=pop*(1.2+health*.6+education*.4)/1000000
	expenses+=c.upkeep
	# Timed public transport, municipal collection, maintenance and public-service outlay.
	expenses+=pop*(.45*transport+.3*(1-waste_pressure))/1000000
	r.wage=25+75*employment*r.skills
	r.affordability=clampf((1-poverty)*(1-food*.0)*minf(1.0,s.housing/maxf(1,pop*1.10)),0,1)
	post("Cash","Tax & operating revenue",revenue,geo.name+" revenue")
	post("Public operations","Cash",expenses,geo.name+" services")
	# Excess water spills at storage cap, avoiding unbounded accumulation.
	r.wastewater=drinking*.80+industrial_water*.60
	r.inventory.water=minf(r.inventory.water,maxf(5000000,pop*.30)+capacity.reservoir)
	s.merge({"food":food,"water":water,"power":power,"health":health,"sanitation":sanitation,"employment":employment,"transport":transport,"generation":generation,"demand":demand,"freight":c.freight,"water_reuse":v.reuse,"pipe":v.pipe,"intertie":v.intertie,"water_need":v.water_need,"traffic":1-transport,"price":1+(1-food)*3,"poverty":poverty,"market_poverty":market_poverty,"education":education,"waste":r.inventory.solid_waste,"food_days":minf(r.inventory.staple/maxf(.001,needs.staple),minf(r.inventory.produce/maxf(.001,needs.produce),r.inventory.protein/maxf(.001,needs.protein))),"revenue":revenue,"expenses":expenses,"water_supply":water_supply,"industrial_water":industrial_water,"service_water_coverage":service_water_ratio,"sewage":sewage,"grid":grid,"gas":gas_heat,"pressure_coverage":pressure_factor,"water_reserve_days":r.inventory.water/maxf(1,water_need),"battery_mwh":r.grid_charge,"landfill_remaining":maxf(0,cap.landfill-float(r.get("landfill_used",0))),"waste_pressure":waste_pressure,"wage":r.wage,"affordability":r.affordability,"children":r.children_share,"seniors":r.senior_share,"workforce":workforce_fraction(r),"university_access":r.university_access,"university_seats":actual_university,"pension_coverage":r.pension_coverage,"peak_mw":demand*1.2},true)

# Strategic reserve purchase only after EVERY region has received today's meals.
# Import only unused daily market quota and residual freight; never preempt a hungry region.
func replenish_food_buffer():
	if not import_policy:return
	for r in regions:
		if float(r.stats.food)<.999:return
	if market_day!=day:return
	var rates=RESERVE_RATES
	for offset in range(regions.size()):
		var r=regions[(day+offset)%regions.size()]
		for g in rates:
			var daily=float(r.pop)*float(rates[g])
			var storage_days=2.0 if g in ["staple","food_oil"] else .35
			if g in ["produce","protein"]:
				# Cold-store capacity caps perishable reserve; no speculative overbuying.
				var cold=float(cache[r.id].cap.cold)*float(r.stats.power)*.5
				storage_days=minf(storage_days,cold/maxf(1,daily))
			var deficit=maxf(0,daily*storage_days-float(r.inventory[g]))
			var amount=minf(deficit,minf(daily*.035,minf(float(r.trade_left),maxf(0,cash)*1000000/float(PRICES[g]))))
			if amount<=.001:continue
			var bought=market_take(g,amount)
			if bought<=0:continue
			var cost=bought*float(PRICES[g])/1000000
			r.inventory[g]+=bought
			r.trade_left-=bought;r.imports+=bought
			buffer_food_purchased+=bought;buffer_food_cost_m+=cost
			post("Imported inventory","Cash",cost,"Strategic food reserve "+g)
		var days=INF
		for g in rates:days=minf(days,float(r.inventory[g])/maxf(1,float(r.pop)*float(rates[g])))
		r.stats.food_days=days

func reserve_days(r:Dictionary)->float:
	var days=INF
	for g in RESERVE_RATES:days=minf(days,float(r.emergency_food[g])/maxf(1,float(r.pop)*float(RESERVE_RATES[g])))
	return days

func reserve_invariant(r:Dictionary)->bool:
	for g in RESERVE_RATES:
		var n=float(r.emergency_food[g])
		var p=float(r.emergency_food_purchased[g])
		if not is_finite(n) or n<-.001 or absf(p-float(r.emergency_food_used[g])-float(r.emergency_food_spoiled[g])-float(r.get("emergency_food_unloaded",{}).get(g,0))-n)>maxf(.01,p*1e-9):return false
	return true

func replenish_preserved_food():
	# Preserve actual purchased food, after routine consumption and freight.
	# A depot cannot conjure food: finite market quota, cash and cargo govern every delivery.
	if not import_policy or market_day!=day:return
	for offset in range(regions.size()):
		var r=regions[(day+offset)%regions.size()]
		if float(r.stats.food)<.999:continue
		var cap=float(cache[r.id].cap.reserve_storage)
		if cap<=0:continue
		var target_days=outlook.civic.state.security.reserve_days
		var stock_days=minf(target_days if target_days>0 else float(r.get("government",{}).get("reserve_target",92)),cap/maxf(1,float(r.pop)*.000905))
		for g in RESERVE_RATES:
			var daily=float(r.pop)*float(RESERVE_RATES[g])
			var gap=maxf(0,daily*stock_days-float(r.emergency_food[g]))
			var unit_price=float(PRICES[g])+15.0
			var n=minf(gap,minf(daily*.25,minf(float(r.trade_left),maxf(0,cash)*1000000/unit_price)))
			if n<=.001:continue
			var bought=market_take(g,n)
			if bought<=0:continue
			var cost=bought*unit_price/1000000
			r.emergency_food[g]+=bought;r.emergency_food_purchased[g]+=bought
			r.emergency_food_cost+=cost;r.trade_left-=bought;r.imports+=bought
			post("Imported inventory","Cash",cost,"Preserved food purchase and processing "+g)

func route_waste():
	var goods=["hazardous_waste","tailings","residue","solid_waste","biowaste","e_waste"]
	var disposal_room=[]
	var process_room=[]
	for b in regions:
		var c=cache[b.id];var cap=c.cap
		var remain=maxf(0,minf(maxf(0,cap.landfill-float(b.get("landfill_used",0))),cap.disposal)*float(b.stats.power))
		var processing={}
		for g in goods:
			var process=float(c.waste_processing.get(g,0))*float(b.stats.power)
			processing[g]=maxf(0,process-float(b.inventory[g]))
			remain-=maxf(0,float(b.inventory[g])-process)
		disposal_room.append(maxf(0,remain));process_room.append(processing)
	for r in regions:
		for g in goods:
			var retained=float(cache[r.id].waste_processing.get(g,0))*1.5
			var excess=maxf(0,float(r.inventory[g])-retained-r.pop*.00008)
			if excess<1000:continue
			for b in regions:
				if b.id==r.id or excess<1 or b.trade_left<=0:continue
				var process=float(process_room[b.id][g])
				var intake=process+float(disposal_room[b.id])
				if intake<=0:continue
				var path=network.route(r.id,b.id)
				var room=INF
				for i in path:room=minf(room,float(regions[i].trade_left))
				var fee=10+6*(path.size()-1)
				var moved=minf(excess,minf(intake,minf(room,maxf(0,cash)*1000000/fee)))
				if moved<=0:continue
				r.inventory[g]-=moved;b.inventory[g]+=moved;excess-=moved
				var recycled=minf(process,moved)
				process_room[b.id][g]-=recycled
				disposal_room[b.id]=maxf(0,float(disposal_room[b.id])-moved+recycled)
				for i in path:regions[i].trade_left-=moved
				r.exports+=moved;b.imports+=moved;waste_shipped+=moved
				post("Freight expense","Cash",moved*fee/1000000,"Waste routing "+g)

func start_scenario(id:String)->String:
	var selected={}
	for entry in scenarios:
		if entry.id==id:selected=entry;break
	if selected.is_empty():return "Unknown scenario."
	if selected.start in ["benchmark","mature"]:
		var local_path=save_path
		save_path="res://data/actual_1000_checkpoint.json" if selected.start=="mature" else "res://data/victory_world.json"
		var result=load_game()
		save_path=local_path
		if not result.begins_with("Local"):return "Benchmark unavailable."
	else:reset()
	scenario_data=selected.duplicate(true)
	scenario_id=id;scenario_started=day;scenario_until=day+int(selected.days);scenario_result=""
	extended_goal_days=0
	if selected.has("rate"):interest_rate=selected.rate
	if id in ["green","oil"]:gas_share=0
	if selected.has("trial"):Trials.configure(self,selected.trial)
	if id=="housing":cash=maxf(0,cash);notice("Housing target: capacity 110% of population.")
	if id=="aquifer_crisis":
		for r in regions:r.aquifer*=.01;r.reserves.freshwater*=.10
	if id=="credit_crisis":
		for r in regions:
			var b=r.private
			# Loss on modeled external liquid financial holdings, not a withdrawal of household deposits.
			var loss=minf(float(b.reserves),maxf(0,float(b.equity)-float(b.loans)*.05))
			b.reserves-=loss;b.equity-=loss;b["wholesale_loss"]=float(b.get("wholesale_loss",0))+loss
	if id=="soil_crisis":
		external_soil=.56;agricultural_contracts=false
	if id=="landfill":
		for r in regions:
			# The benchmark contains actual saturated landfills and waste stocks.
			r.stats.waste_pressure=clampf(float(r.stats.get("waste_pressure",0)),0,1)
	notice("Scenario: "+selected.name)
	changed.emit()
	return "Scenario started: "+selected.name

func scenario_tick():
	if scenario_data.is_empty() or day>scenario_until:return
	if scenario_data.has("hazards") and (day-scenario_started-1)%int(scenario_data.interval)==0:
		var index=int((day-scenario_started-1)/int(scenario_data.interval))
		disaster(int(scenario_data.regions[index%scenario_data.regions.size()]),str(scenario_data.hazards[index%scenario_data.hazards.size()]))

func scenario_value()->float:
	if scenario_data.is_empty():return 0
	match str(scenario_data.goal):
		"self_supply":return minf(float(stats.food),outlook.civic.state.security.harvest/maxf(1,outlook.civic.state.security.harvest+outlook.civic.state.total_imports))
		"aquifer":return regions.reduce(func(a,r):return a+r.aquifer,0.0)/maxf(1,regions.reduce(func(a,r):return a+r.aquifer_capacity,0.0))
		"shipment_count":return outlook.civic.state.security.shipments
		"research_count":return outlook.civic.state.levels.reduce(func(a,n):return a+n,0)
		"debt_clear":return 1 if debt<1 else 0

		"housing":return float(stats.housing)/maxf(1,stats.pop)
		"waste":return float(stats.get("waste_pressure",1))
		"green":
			var air=0.0
			for r in regions:air+=r.pop*r.air
			return maxf(float(stats.get("waste_pressure",1)),air/maxf(1,stats.pop))
		"bank_capital":
			var ratio=INF
			for r in regions:
				ratio=minf(ratio,float(r.private.equity)/maxf(1,float(r.private.loans)))
			return ratio
		"soil_recovery":return minf(external_soil,float(stats.food))
		"extended":return float(extended_goal_days)
		_:return float(stats.get(scenario_data.goal,0))

func finish_scenario():
	Objectives.campaign(self)

func reserve_deposit(amount:float)->String:
	var n=minf(maxf(0,amount),maxf(0,cash))
	if n<=0:return "No available capital."
	post("Reserve deposits","Cash",n,"Deposit into central reserve")
	banking_reserve+=n;banking_deposits+=n
	return "Reserve deposit recorded."

func reserve_withdraw(amount:float)->String:
	var n=minf(maxf(0,amount),banking_reserve)
	if n<=0:return "No reserve funds."
	post("Cash","Reserve deposits",n,"Withdraw central reserve")
	banking_reserve-=n;banking_deposits-=n
	return "Reserve withdrawal recorded."

func update_economy(advance_prices:bool=true):
	# Scenario-level macroeconomic indicators, not a full macroeconomic equilibrium model.
	var pop=0.0
	for r in regions:pop+=float(r.pop)
	var jobs=0.0;var value=0.0;var need=0.0;var approval=0.0
	for r in regions:
		jobs+=r.pop*float(r.stats.get("employment",0))*workforce_fraction(r)*(.48/.52)
		value+=float(r.pop)*float(r.stats.get("employment",0))*float(r.get("wage",25))*2.2*365/1000000
		need+=r.pop*(1-float(r.stats.get("food",0)))
		approval+=r.pop*clampf(-.55*(1-r.stats.food)-.3*r.get("hunger",0)+.18+.30*float(r.wealth)-.22*float(r.unrest)+.13*float(r.stats.get("water",0))+.13*float(r.stats.get("health",0))+.10*float(r.stats.get("education",0))+.08*float(r.pension_coverage)+.05*float(r.university_access)-.15*tax_rate-.02*business_tax_rate+.02*(float(r.get("firm_month",{}).get("payroll_coverage",1))-.5),0,1)
	gdp_annual=value
	inflation=clampf(.02+need/maxf(1,pop)*.24+(tax_rate-.20)*.1,-.02,.35)
	if advance_prices:
		var basket=0.0
		for r in regions:basket+=float(r.pop)*float(r.get("market_price",1))
		basket=clampf(basket/maxf(1,pop),.75,1.50)
		var previous=price_index if price_index>=.75 and price_index<=1.50 else basket
		inflation=clampf(pow(basket/maxf(.001,previous),365.0/30)-1,-.35,.50)
		price_index=basket
	policy_approval=approval/maxf(1,pop)
	economy_snapshot={"gdp_m":gdp_annual,"price_index":price_index,"inflation":inflation,"employment":jobs,"approval":policy_approval,"rate":interest_rate,"pension_cost_m":pension_cost_m,"university_cost_m":university_cost_m,"prevention_cost_m":prevention_cost_m,"graduates":cumulative_graduates,"turnout":last_turnout}
	for goal in [1000000,10000000,100000000,1000000000,8000000000]:
		if pop>=goal and not milestones.has(str(goal)):milestones.append(str(goal));notice("Population milestone: "+fmt(goal))
	
func sustainability()->Dictionary:
	var waste=1-float(stats.get("waste_pressure",0))
	var social=1-float(stats.get("poverty",0))
	var metrics={"food":stats.get("food",0),"water":stats.get("water",0),"power":stats.get("power",0),"health":stats.get("health",0),"equality":social,"waste":waste,"employment":stats.get("employment",0),"approval":policy_approval}
	var score=0.0
	for k in metrics:score+=float(metrics[k])
	return {"score":score/metrics.size()*100,"metrics":metrics,"extended_days":extended_goal_days,"longest_extended":longest_extended}

func disaster(i:int,kind:String):
	if not in_daily_tick and cache.size()==8:cache[i]=null
	var r=regions[i]
	var geo=geography[i]
	if kind=="random":
		var options=["Fire","Heat wave","Drought","Epidemic","Blackout"]
		if geo.coastal>.6: options.append_array(["Hurricane","Tsunami","Hurricane"])
		if geo.seismic>.4: options.append_array(["Earthquake","Earthquake"])
		if geo.terrain=="plains": options.append_array(["Tornado","Tornado"])
		if geo.terrain=="river": options.append("Flood")
		kind=options[rng.randi_range(0,options.size()-1)]
	hazard_count+=1
	var severity=rng.randf_range(.25,.65)
	r.hazard=kind
	r.hazard_days=rng.randi_range(3,15)
	r.hazard_intensity=severity
	var fire_cover=0.0
	var shelter=0.0
	var flood_protect=0.0
	for t in active(r):
		fire_cover+=float(catalog[t.id].get("fire",0))*t.level
		shelter+=float(catalog[t.id].get("shelter",0))*t.level
		flood_protect+=float(catalog[t.id].get("flood_protect",0))*t.level*t.condition
	var damage_ratio=severity*(1-clampf(shelter/maxf(1,r.pop),0,.65))
	for k in r.tiles:
		var t=r.tiles[k]
		var d=catalog[t.id]
		var vulnerability=1-float(t.code)*.72
		if kind in ["Tsunami","Hurricane","Flood"]:
			vulnerability*=(1.5 if shore(i,coords(k)) else .6)*(1-clampf(flood_protect/maxf(1,r.pop),0,.65))
		if kind=="Fire":
			var adjacent=0
			for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				if r.tiles.has(key(coords(k)+o)): adjacent+=1
			vulnerability*=float(adjacent+1)*.4*(1-clampf(fire_cover/maxf(1,r.pop),0,.8))
		if kind=="Blackout": vulnerability*=1.6 if d.category=="Power" else .12
		if kind in ["Drought","Epidemic","Heat wave"]: vulnerability*=.15
		t.condition=maxf(.10,float(t.condition)-damage_ratio*vulnerability*rng.randf_range(.2,.9))
	if kind=="Epidemic": r.disease=minf(.6,float(r.disease)+severity*.22)
	if kind=="Drought":
		r.reserves.freshwater*=1-severity*.18
		r.aquifer*=1-severity*.025
	# A blackout damages converter/grid conditions above; surviving storage
	# is conserved and only accessible capacity is derated at dispatch.
	notice("ALERT • %s: %s, %d-day disruption. Inspect and repair damaged infrastructure."%[geo.name,kind,r.hazard_days])
	changed.emit()

func native_audit():
	if rust_path.is_empty() or native_day==day or (native_day>=0 and day%30!=0): return
	native_day=day
	if not FileAccess.file_exists(rust_path):
		rust_status="Rust executable not found; Godot fallback"
		return
	var args=PackedStringArray(["summary"])
	for r in regions:
		var s=r.stats
		args.append(",".join(PackedStringArray([str(r.pop),str(s.food),str(s.water),str(s.power),str(s.health),str(s.poverty),str(s.employment),str(s.sanitation),str(s.housing),str(s.jobs)])))
	var output=[]
	var result=OS.execute(rust_path,args,output,true)
	if result!=0 or output.is_empty():
		rust_status="Native audit unavailable; Godot fallback"
		return
	var values=str(output[0]).strip_edges().split(",")
	if values.size()!=10:
		rust_status="Native response invalid; Godot fallback"
		return
	var keys=["pop","food","water","power","health","poverty","employment","sanitation","housing","jobs"]
	for i in range(keys.size()):
		if not values[i].is_valid_float() or absf(float(values[i])-float(stats[keys[i]]))>maxf(.00001,absf(float(stats[keys[i]]))*.00000001):
			rust_status="Native cross-check mismatch; Godot fallback"
			return
	# Use the independently calculated values once validated against the fallback.
	for i in range(keys.size()):
		stats[keys[i]]=float(values[i])
	rust_status="Rust aggregation verified / day "+str(day)

func recompute_global():
	var pop=0.0
	var weighted={"food":0.0,"water":0.0,"power":0.0,"health":0.0,"poverty":0.0,"employment":0.0,"sanitation":0.0}
	var total_housing=0.0
	var total_jobs=0.0
	var buildings=0
	for r in regions:
		pop+=r.pop
		total_housing+=r.stats.housing
		total_jobs+=r.stats.jobs
		buildings+=r.tiles.size()
		for g in weighted: weighted[g]+=r.pop*float(r.stats.get(g,0))
	for g in weighted: weighted[g]/=maxf(1,pop)
	stats=weighted
	var wp=0.0
	for r in regions:wp+=r.pop*float(r.stats.get("waste_pressure",0))
	stats.waste_pressure=wp/maxf(1,pop)
	stats.merge({"pop":pop,"housing":total_housing,"jobs":total_jobs,"buildings":buildings,"cash":cash},true)
	native_audit()

func fmt(n:float)->String:
	if abs(n)>=1e9: return "%.2fB"%(n/1e9)
	if abs(n)>=1e6: return "%.2fM"%(n/1e6)
	if abs(n)>=1e3: return "%.1fK"%(n/1e3)
	return "%.0f"%n

# Persist live aggregate operating capacities and queue identities. Rebuilding
# a cache on an arbitrary reload day changes its scheduled weekly refresh.
func operating_cache_snapshot()->Array:
	if cache.size()!=regions.size():return []
	var result=[]
	for r in regions:
		var c=cache[r.id]
		if c==null:result.append(null);continue
		var row=c.duplicate()
		for field in ["sites","generators","water_sites","producers","queue","replacement_queue"]:row.erase(field)
		row.sites=[]
		for group in c.sites:
			row.sites.append({"id":group.id,"level":group.level,"effective":group.effective,"condition":group.condition,"activity":group.activity})
		for field in ["generators","water_sites","producers"]:
			row[field]=[]
			for group in c[field]:row[field].append(group.id)
		row.queue=[];row.replacement_queue=[]
		for k in r.tiles:
			var tile=r.tiles[k]
			for t in c.queue:
				if is_same(t,tile):row.queue.append(k);break
			for t in c.replacement_queue:
				if is_same(t,tile):row.replacement_queue.append(k);break
		result.append(row)
	return result

func restore_operating_cache(saved:Array)->bool:
	if saved.is_empty():return true
	if saved.size()!=regions.size():return false
	cache.resize(regions.size())
	for r in regions:
		var row=saved[r.id]
		if row==null:cache[r.id]=null;continue
		if not row is Dictionary:return false
		var groups={};var c=row.duplicate()
		c.tile_count=int(row.get("tile_count",r.tiles.size()))
		c.sites=[]
		for group in row.sites:
			var id:String=group.id
			if not catalog.has(id):return false
			var t=group.duplicate()
			t.definition=catalog[id];t.recipe=process_requirements[id];t.meta=site_metadata[id]
			groups[id]=t;c.sites.append(t)
		for field in ["generators","water_sites","producers"]:
			c[field]=[]
			for id in row[field]:
				if not groups.has(id):return false
				c[field].append(groups[id])
		for field in ["queue","replacement_queue"]:
			c[field]=[]
			for k in row[field]:
				if not r.tiles.has(k):return false
				c[field].append(r.tiles[k])
		cache[r.id]=c
	return true

# JSON is retained as the readable audit projection. Its parser can round
# double values by an ULP, so use a compressed, lossless Variant state on
# new saves. Validate both views against the same exact projection hash.
func write_exact_snapshot(f:FileAccess,data:Dictionary):
	var projection=JSON.stringify(data,"",false,true)
	var binary=var_to_bytes(data)
	var encoded=Marshalls.raw_to_base64(binary.compress(FileAccess.COMPRESSION_ZSTD))
	f.store_string(projection.trim_suffix("}")+",\"exact_state\":"+JSON.stringify(encoded)+",\"exact_state_size\":"+str(binary.size())+",\"projection_sha256\":"+JSON.stringify(projection.sha256_text())+"}")

func read_exact_snapshot(raw:String,data:Dictionary)->Dictionary:
	if not data.has("exact_state"):return data
	var marker=raw.rfind(",\"exact_state\":")
	if marker<0:return {}
	var projection=raw.substr(0,marker)+"}"
	if projection.sha256_text()!=data.get("projection_sha256",""):return {}
	var size=int(data.get("exact_state_size",0))
	if size<=0 or size>67108864:return {}
	var bytes=Marshalls.base64_to_raw(str(data.exact_state)).decompress(size,FileAccess.COMPRESSION_ZSTD)
	if bytes.size()!=size:return {}
	var state=bytes_to_var(bytes)
	if not state is Dictionary or JSON.stringify(state,"",false,true).sha256_text()!=data.projection_sha256:return {}
	return state

func save_game()->String:
	var f=FileAccess.open(save_path,FileAccess.WRITE)
	if f==null: return "Could not open save file."
	write_exact_snapshot(f,{"version":1,"outlook":outlook.snapshot(),"utility_flow":utility_flow,"operating_cache":operating_cache_snapshot(),"fixed_ledger":fixed_ledger.snapshot(),"trade_invoices":trade_invoices,"trade_arrears":trade_arrears,"trade_snapshot":trade_snapshot,"migration_snapshot":migration_snapshot,"business_tax_rate":business_tax_rate,"company_tax_collected":company_tax_collected,"transport_snapshot":transport_snapshot,"fiscal_baseline":fiscal_baseline,"fiscal_history":fiscal_history,"fiscal_snapshot":fiscal_snapshot,"retirement_age":retirement_age,"pensions_enabled":pensions_enabled,"education_grants":education_grants,"preventive_health":preventive_health,"pension_funding":pension_funding,"education_funding":education_funding,"prevention_funding":prevention_funding,"pension_cost_m":pension_cost_m,"university_cost_m":university_cost_m,"prevention_cost_m":prevention_cost_m,"cumulative_graduates":cumulative_graduates,"election_history":election_history,"last_turnout":last_turnout,"social_safety_net":social_safety_net,"household_support_cost_m":household_support_cost_m,"support_eligible_person_days":support_eligible_person_days,"smart_load_management":smart_load_management,"shifted_peak_mwh":shifted_peak_mwh,"demand_response_cost_m":demand_response_cost_m,"food_security_stockpile":food_security_stockpile,"buffer_food_purchased":buffer_food_purchased,"buffer_food_cost_m":buffer_food_cost_m,"groundwater_protection":groundwater_protection,"auto_renewal":auto_renewal,"agricultural_contracts":agricultural_contracts,"external_soil":external_soil,"external_food_today":external_food_today,"external_food_capacity":external_food_capacity,"external_food_investment":external_food_investment,"renewal_orders":renewal_orders,"renewal_completed":renewal_completed,"renewal_mass":renewal_mass,"renewal_recovered":renewal_recovered,"renewal_residue":renewal_residue,"ecology_cost_m":ecology_cost_m,"waste_prevention":waste_prevention,"mineral_fill_used":mineral_fill_used,"hazardous_stored":hazardous_stored,"research":research,"research_focus":research_focus,"research_budget":research_budget,"tech_days":tech_days,"waste_routing":waste_routing,"waste_shipped":waste_shipped,"recovered_mass":recovered_mass,"scenario_id":scenario_id,"scenario_region":scenario_region,"scenario_until":scenario_until,"scenario_started":scenario_started,"scenario_data":scenario_data,"scenario_result":scenario_result,"banking_reserve":banking_reserve,"banking_deposits":banking_deposits,"migration_policy":migration_policy,"migration_target":migration_target,"elections_enabled":elections_enabled,"elections_won":elections_won,"elections_held":elections_held,"price_index":price_index,"inflation":inflation,"interest_rate":interest_rate,"milestones":milestones,"extended_goal_days":extended_goal_days,"longest_extended":longest_extended,"longest_goal":longest_goal_days,"interruption":interruption,"hazard_count":hazard_count,"fuel_used":fuel_used,"cargo_routes":cargo_routes,"market_reserves":market_reserves,"market_used":market_used,"market_day":market_day,"market_left":market_left,"day":day,"cash":cash,"debt":debt,"regions":regions,"tax":tax_rate,"gas":gas_share,"imports":import_policy,"rotation":rotation,"disasters":disasters_enabled,"ledger":ledger,"accounts":accounts,"log":log_entries,"goal":goal_days,"rng":str(rng.state)})
	return "Saved game to your local profile."

func load_game()->String:
	if not FileAccess.file_exists(save_path): return "No local save found."
	var raw=FileAccess.get_file_as_string(save_path)
	var data=JSON.parse_string(raw)
	if not data is Dictionary or data.get("version",0)!=1 or data.get("regions",[]).size()!=8: return "Invalid or incompatible save."
	data=read_exact_snapshot(raw,data)
	if data.is_empty():return "Save integrity verification failed."
	cache.clear()
	mobility_cache.clear();freight_cache.clear()
	business_tax_rate=clampf(float(data.get("business_tax_rate",.12)),0,.35)
	company_tax_collected=float(data.get("company_tax_collected",0));transport_snapshot=data.get("transport_snapshot",{});utility_flow=data.get("utility_flow",{})
	trade_invoices=data.get("trade_invoices",{});trade_arrears=data.get("trade_arrears",{});trade_snapshot=data.get("trade_snapshot",{});migration_snapshot=data.get("migration_snapshot",{})
	fiscal_baseline=data.get("fiscal_baseline",data.accounts.duplicate());fiscal_history=data.get("fiscal_history",[]);fiscal_snapshot=data.get("fiscal_snapshot",{})
	retirement_age=clampi(int(data.get("retirement_age",65)),60,70)
	pensions_enabled=data.get("pensions_enabled",true);education_grants=data.get("education_grants",true);preventive_health=data.get("preventive_health",true)
	pension_funding=clampf(float(data.get("pension_funding",1)),0,1);education_funding=clampf(float(data.get("education_funding",1)),0,1);prevention_funding=clampf(float(data.get("prevention_funding",1)),0,1)
	pension_cost_m=float(data.get("pension_cost_m",0));university_cost_m=float(data.get("university_cost_m",0));prevention_cost_m=float(data.get("prevention_cost_m",0));cumulative_graduates=float(data.get("cumulative_graduates",0));election_history=data.get("election_history",[]);last_turnout=float(data.get("last_turnout",0))
	social_safety_net=data.get("social_safety_net",true);household_support_cost_m=float(data.get("household_support_cost_m",0));support_eligible_person_days=float(data.get("support_eligible_person_days",0))
	smart_load_management=data.get("smart_load_management",true);shifted_peak_mwh=float(data.get("shifted_peak_mwh",0));demand_response_cost_m=float(data.get("demand_response_cost_m",0))
	food_security_stockpile=data.get("food_security_stockpile",true);buffer_food_purchased=float(data.get("buffer_food_purchased",0));buffer_food_cost_m=float(data.get("buffer_food_cost_m",0))
	groundwater_protection=data.get("groundwater_protection",true);auto_renewal=data.get("auto_renewal",true);agricultural_contracts=data.get("agricultural_contracts",true)
	external_soil=float(data.get("external_soil",1));external_food_today=float(data.get("external_food_today",0));external_food_capacity=float(data.get("external_food_capacity",1));external_food_investment=float(data.get("external_food_investment",0))
	renewal_orders=int(data.get("renewal_orders",0));renewal_completed=int(data.get("renewal_completed",0));renewal_mass=float(data.get("renewal_mass",0));renewal_recovered=float(data.get("renewal_recovered",0));renewal_residue=float(data.get("renewal_residue",0));ecology_cost_m=float(data.get("ecology_cost_m",0))
	research=data.get("research",technology_defaults.duplicate())
	for tech in technology_defaults:
		if not research.has(tech):research[tech]=0.0
	waste_prevention=float(data.get("waste_prevention",0));mineral_fill_used=float(data.get("mineral_fill_used",0));hazardous_stored=float(data.get("hazardous_stored",0))
	research_focus=data.get("research_focus","closed_cycle");research_budget=float(data.get("research_budget",0));tech_days=data.get("tech_days",{})
	waste_routing=data.get("waste_routing",true);waste_shipped=float(data.get("waste_shipped",0));recovered_mass=float(data.get("recovered_mass",0))
	scenario_id=data.get("scenario_id","standard");scenario_region=int(data.get("scenario_region",0));scenario_until=int(data.get("scenario_until",0));scenario_started=int(data.get("scenario_started",0));scenario_data=data.get("scenario_data",{});scenario_result=data.get("scenario_result","");banking_reserve=float(data.get("banking_reserve",0));banking_deposits=float(data.get("banking_deposits",0));migration_policy=float(data.get("migration_policy",1));migration_target=float(data.get("migration_target",TARGET));elections_enabled=data.get("elections_enabled",false);elections_won=int(data.get("elections_won",0));elections_held=int(data.get("elections_held",0))
	price_index=float(data.get("price_index",1));inflation=float(data.get("inflation",.02));interest_rate=float(data.get("interest_rate",.05))
	milestones=data.get("milestones",[]);extended_goal_days=int(data.get("extended_goal_days",0));longest_extended=int(data.get("longest_extended",0))
	market_day=int(data.get("market_day",-1))
	market_left=data.get("market_left",{})
	market_reserves=data.get("market_reserves",market_config.finite_reserves.duplicate())
	market_used=data.get("market_used",{})
	day=int(data.day)
	native_day=-1
	cash=float(data.cash)
	debt=float(data.debt)
	regions=data.regions
	for r in regions:
		r.id=int(r.id)
		initialize_region_systems(r)
		for g in GOODS:
			if not r.inventory.has(g):r.inventory[g]=0.0
	tax_rate=data.tax
	gas_share=data.gas
	import_policy=data.imports
	rotation=data.rotation
	disasters_enabled=data.disasters
	ledger=data.ledger
	accounts=data.accounts
	if data.has("fixed_ledger"):
		if not fixed_ledger.restore(data.fixed_ledger):return "Invalid fixed-point public ledger."
		# JSON float projection can round one ULP differently at very large balances.
		# Integer limbs are authoritative; reject material discrepancies before projection.
		var projected=fixed_ledger.projection()
		if projected.size()!=accounts.size():return "Public ledger account set mismatch."
		for k in projected:
			if not accounts.has(k) or absf(float(accounts[k])-float(projected[k]))>maxf(.00000001,absf(float(projected[k]))*4e-16):return "Public ledger projection mismatch."
		if absf(cash-float(projected.Cash))>maxf(.00000001,absf(float(projected.Cash))*4e-16):return "Public cash projection mismatch."
		accounts=projected;cash=accounts.Cash
	else:
		fixed_ledger.initialize(accounts,day)
		accounts=fixed_ledger.projection();cash=accounts.Cash
		fiscal_baseline=accounts.duplicate()
	log_entries=data.log
	goal_days=int(data.goal)
	longest_goal_days=int(data.get("longest_goal",goal_days))
	interruption=data.get("interruption",{})
	hazard_count=int(data.get("hazard_count",0))
	fuel_used=data.get("fuel_used",{})
	cargo_routes=data.get("cargo_routes",{})
	outlook=Outlook.new()
	refresh_land()
	outlook.restore(data.get("outlook",{}),0)
	rng.state=int(data.rng)
	if not restore_operating_cache(data.get("operating_cache",[])):return "Invalid operating cache."
	recompute_global()
	outlook.unlock(stats.pop)
	update_economy(false)
	inflation=float(data.get("inflation",.02));economy_snapshot.inflation=inflation
	changed.emit()
	return "Local save restored."
