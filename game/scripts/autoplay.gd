class_name AutoDirector
extends RefCounted
## Deterministic rule-based playtester. All decisions use the same public construction, finance,
## trade and repair APIs as the player; no instant buildings or injected population.
var sim:Civilization
var running=false
var stop_on_victory=false
var start_day=0
var end_day=365
var planned=0
var attempted=0
var constructed=0
var repairs=0
var upgrades=0
var import_orders=0
var blocked=0
var reasons={}
var built_by_type={}
var planning_region=0
var failures:Array=[]
var samples:Array=[]
var actions:Array=[]
var issues:Array=[]
var max_population=0.0
var min_food=1.0
var min_power=1.0
var min_water=1.0
var first_target=-1
var maximum_goal_days=0
var counts:Dictionary={}
var initial_sites=0
var strategy="Balanced"
var retrofits=0
var first_extended_day=-1
var min_after_target:Dictionary={}
var worst_waste=0.0
var test_start_pop=0.0
var demo_start=0.0
var max_samples=6500
var regional_min:Dictionary={}
var regional_min_day:Dictionary={}
var min_population=INF
var max_poverty=0.0
var max_market_poverty=0.0
var threshold_fail_days=0
var retrofit_generation:Dictionary={}
var retrofit_landfill:Dictionary={}
var forecast_fields:Dictionary={}
var scheduled_mature_visits:int=0
var urgent_visits:int=0
const FORECAST_KEYS=["housing","grid","generation","pressure","sewage","reclaim","pipe","intertie","health","education","passengers","jobs","capacity","water_out","power","storage","reservoir","disposal","landfill","flood_protect","shelter","fire","telecom"]
const RETROFIT_IDS={"nuclear":true,"gasplant":true,"coalplant":true,"recycle":true,"landfill":true,"waste_energy":true,"repository":true,"solar":true,"wind":true,"geothermal":true,"closed_cycle":true,"freight":true,"cold":true,"market":true}
var extended_history:Array=[]

var report_path="user://race_autoplay_report.json"
var base_plan=["road","gasplant","substation","waterworks","sewage","res_low","freight","market","school","hospital","cold","fire"]
var special=[
	["res_mid","metro","port","pump","telecom","park","bus","res_tower","res_lux","shelter","desal"],
	["wheat","produce","oilseed","mill","oil_mill","protein","fertilizer","reservoir"],
	["forest","sawmill","compost","forest","park","res_modular"],
	["iron","coal","quarry","sand","copper","lithium"],
	["steel","cement","concrete","glass","goods","medicine","copper_smelter","plastic","electronics","hydro"],
	["gaswell","oilwell","refinery","solar","wind","battery","battery_grid","coalplant","nuclear"],
	["port","port","airport","freight","metro","fish"],
	["recycle","compost","eaf","demolition","ewaste","park"]]
func _init(model:Civilization):
	sim=model
	for id in sim.catalog:
		var d=sim.catalog[id]
		if d.has("generation") and d.inputs.is_empty():
			var cf=float(d.capacity_factor)
			if id in ["wind","solar","hybrid_renewables"]:cf*=.65
			if id=="deep_geothermal":cf*=.85
			retrofit_generation[id]=float(d.generation)*cf
		if d.has("landfill"):retrofit_landfill[id]=float(d.landfill)
		var fields=[]
		for k in FORECAST_KEYS:
			if d.has(k) and float(d[k])!=0:fields.append(k)
		forecast_fields[id]=fields

func start(fresh:bool,duration:int,until_victory:bool=false):
	stop_on_victory=until_victory
	if fresh:sim.reset(true)
	sim.Objectives.reset(sim)
	start_day=sim.day
	demo_start=demo_balance()
	end_day=sim.day+duration
	running=true
	reasons.clear();built_by_type.clear()
	planned=0;scheduled_mature_visits=0;urgent_visits=0;attempted=0;constructed=0;repairs=0;upgrades=0;import_orders=0;blocked=0
	failures.clear();samples.clear();actions.clear();issues.clear()
	max_population=sim.stats.pop
	min_food=1.0;min_power=1.0;min_water=1.0;first_target=-1;maximum_goal_days=0
	initial_sites=sim.stats.buildings
	retrofits=0;first_extended_day=-1;min_after_target={};worst_waste=0;test_start_pop=sim.stats.pop;extended_history.clear();regional_min.clear();regional_min_day.clear();min_population=sim.stats.pop;max_poverty=0.0;max_market_poverty=0.0;threshold_fail_days=0
	sample()
	sim.notice("Autoplay started: %d days. Director uses ordinary construction and trade rules."%duration)

func has_site(r:Dictionary,id:String)->int:
	var amount=0
	for t in r.tiles.values():
		if t.id==id:amount+=int(t.level)
	return amount

func count_pending(r:Dictionary)->int:
	var count=0
	for t in r.tiles.values():
		if t.remaining>0:count+=1
	return count

func choose_position(index:int,id:String)->Vector2i:
	var r=sim.regions[index]
	var best=Vector2i(-1,-1)
	var best_score=-1e20
	var is_shore:bool=sim.catalog[id].get("shore",false)
	# On an ordinary full regional map no legal parcel remains. Verify every
	# key once, then spare the repeated scoring/search work.
	if r.tiles.size()==sim.legal_parcels[index].size():
		var all_legal=true
		for entry in sim.legal_parcels[index]:
			if not r.tiles.has(entry[0]):all_legal=false;break
		if all_legal:return best
	var avoid_shore:bool=sim.geography[index].coastal>.6 and not is_shore
	for entry in sim.legal_parcels[index]:
		if r.tiles.has(entry[0]):continue
		if (is_shore and not entry[2]) or (avoid_shore and entry[2]):continue
		var p:Vector2i=entry[1]
		var score=-p.distance_to(Vector2i(10,10))
		var road_neighbors=0
		var occupied=0
		for nk in sim.neighbor_keys[entry[0]]:
			var t=r.tiles.get(nk,{})
			if not t.is_empty():
				occupied+=1
				if t.id=="road":road_neighbors+=1
		score+=occupied*.55+road_neighbors*2
		if id=="road":score+=occupied*1.4
		if sim.catalog[id].category in ["Extraction","Manufacturing","Power"]:score+=p.distance_to(Vector2i(10,10))*.85
		if score>best_score:best_score=score;best=p
	return best

func record(message:String):
	actions.push_front("D%04d • %s"%[sim.day,message])
	if actions.size()>100:actions.pop_back()

func fail(message:String):
	blocked+=1
	var reason=str(planning_region)+" / "+message
	reasons[reason]=int(reasons.get(reason,0))+1
	failures.push_front("Day %d: %s"%[sim.day,message])
	if failures.size()>100:failures.pop_back()

func try_build(i:int,id:String)->bool:
	var r=sim.regions[i]
	var d=sim.catalog[id]
	if sim.day<r.get("blocked_until",{}).get(id,0):
		sim.outlook.civic.state.security.skipped+=1
		return false
	if not sim.technology_ready(id):return false
	planning_region=i
	var maximum=sim.maximum_scale(id)
	var scale=maximum if r.pop>=10000000 else (2 if r.pop>=1000000 else 1)
	if id in ["road","park"]:scale=1
	var code=1.12
	if r.tiles.size()>=sim.legal_parcels[i].size() and id not in ["road","park"]:
		maximum=sim.density_limit(i,id)
		if r.get("density",0)<3 and sim.cash>20000 and sim.day>=r.get("next_zone",0):
			var existing=false
			for site in r.tiles.values():
				if site.id==id and site.level>=maximum and site.remaining==0:
					existing=true
					break
			if existing:
				record(sim.zone(i))
				r.next_zone=sim.day+365
				maximum=sim.density_limit(i,id)
	# Expand existing districts first when land becomes scarce; retain prior capacity while work proceeds.
	if r.tiles.size()>135 or (r.pop>10000000 and id in ["desal","water_link","water_reuse","nuclear","substation","freight"]):
		for k in r.tiles:
			var t=r.tiles[k]
			if t.id==id and t.level<maximum and t.remaining==0:
				var required={}
				for g in d.materials:required[g]=float(d.materials[g])*.85
				r.protected=required
				var ready=true
				for g in required:
					if float(r.inventory[g])<required[g]:
						sim.fetch(r,g,required[g])
						if float(r.inventory[g])<required[g]:ready=false
				if not ready:
					if not r.has("blocked_until"):r.blocked_until={}
					r.blocked_until[id]=sim.day+90
					fail("Expansion material reserve: "+d.name)
					return false
				if sim.cash<float(d.cost)*.88:sim.borrow(float(d.cost)*.88-sim.cash+500)
				if sim.upgrade(i,sim.coords(k)).begins_with("Expansion"):
					upgrades+=1;r.protected.clear();record("Expanded "+d.name);return true
				break
	if d.get("sea_only",false) and sim.geography[i].coastal<.6:return false
	var p=choose_position(i,id)
	if p.x<0 and not d.get("shore",false):
		for entry in sim.legal_parcels[i]:
			if not r.tiles.has(entry[0]):
				p=entry[1]
				break
	if p.x<0 and sim.cash>20000 and r.get("land_rights",{}).size()<12 and sim.day>=r.get("next_purchase",0):
		r.next_purchase=sim.day+365
		var result_land=sim.outlook.civic.acquire(sim,i)
		if result_land.begins_with("Prepared"):
			record(result_land)
			p=choose_position(i,id)
			if p.x<0 and not d.get("shore",false):
				for entry in sim.legal_parcels[i]:
					if not r.tiles.has(entry[0]):p=entry[1];break
	if p.x<0:
		r.protected.clear()
		if not r.has("blocked_until"):r.blocked_until={}
		r.blocked_until[id]=sim.day+180
		fail("No buildable parcel for "+d.name)
		return false
	var cost=sim.construction_cost(i,id,scale,code)
	if sim.cash<cost+50:
		sim.borrow(cost+1000-sim.cash)
	if sim.cash<cost+50:
		fail("Capital too low for "+d.name)
		return false
	r.protected={}
	for g in d.materials:r.protected[g]=float(d.materials[g])*scale*code
	for g in d.materials:
		var deficit=maxf(0,float(d.materials[g])*scale*code-float(r.inventory.get(g,0)))
		if deficit>0:
			import_orders+=1
			sim.fetch(r,g,float(d.materials[g])*scale*code)
			var result="Material order"
			if result.begins_with("Imported"):record(sim.geography[i].name+" "+result)
			if float(r.inventory.get(g,0))+0.00001<float(d.materials[g])*scale*code:
				fail("Supply constraint: "+d.name+" needs "+g)
				return false
	attempted+=1
	var result=sim.build(i,p,id,scale,code)
	if result.begins_with("Construction queued"):
		constructed+=1
		built_by_type[id]=int(built_by_type.get(id,0))+1
		r.protected.clear()
		record(sim.geography[i].name+" • "+d.name+" queued")
		return true
	fail(result)
	return false

func pending_category(r:Dictionary,ids:Array)->bool:
	for t in r.tiles.values():
		if t.remaining>0 and t.id in ids:return true
	return false

func retrofit_region(i:int):
	var r=sim.regions[i]
	var ash=0.0;var minerals=0.0;var circular=0.0;var disposal=0.0;var nonfuel=0.0;var pending_count=0;var intermodal=0
	var load=maxf(r.pop*.00070,float(r.stats.get("demand",0))*1.08)
	var candidates=[]
	var depots=0
	var cooperatives=0
	var circular_goods=0
	var depot_capacity=0.0
	var depot_key=""
	for k in r.tiles:
		var t=r.tiles[k]
		if t.remaining<=0 and RETROFIT_IDS.has(t.id):candidates.append(k)
		var id=t.get("refit_to",t.id)
		var level=float(t.level)
		if t.remaining>0:pending_count+=1
		if id=="intermodal_terminal":intermodal+=1
		if id=="emergency_depot":
			depots+=1
			depot_capacity+=float(sim.catalog.emergency_depot.reserve_storage)*(level+(1 if t.get("upgrade_pending",false) and not t.has("refit_to") else 0))
			if t.id==id and t.remaining<=0 and t.level<sim.maximum_scale(id):depot_key=k
		if id=="agro_cooperative":cooperatives+=1
		if id=="circular_goods":circular_goods+=int(t.level)
		if id=="ash_recovery":ash+=level
		if id=="mineral_recovery":minerals+=level
		if retrofit_landfill.has(id):disposal+=float(retrofit_landfill[id])*level
		if retrofit_generation.has(id):nonfuel+=float(retrofit_generation[id])*level
	var need_minerals=maxf(1,r.pop*.00055/180000)
	var need_disposal=maxf(0,r.pop*.00006*365*50)
	var orders=0
	# Existing warehouses expand in paid, staged increments; their live capacity stays in use.
	if depot_key!="" and depot_capacity<r.pop*.000905*float(r.get("government",{}).get("reserve_target",92))*1.04 and r.pop>100000000 and pending_count<20:
		var depot=sim.catalog.emergency_depot
		for g in depot.materials:sim.fetch(r,g,float(depot.materials[g])*.85)
		if sim.upgrade(i,sim.coords(depot_key)).begins_with("Expansion"):
			upgrades+=1;orders+=1;pending_count+=1;record("Paid resilience depot expansion")
	for k in candidates:
		if orders>=4 or pending_count>=20:break
		var t=r.tiles[k]
		if t.remaining>0 or not RETROFIT_IDS.has(t.id):continue
		var dest=""
		if t.id=="cold" and depots==0 and r.pop>100000000 and sim.research.get("regenerative_materials",0)>=1 and float(r.stats.food)>=.999:
			dest="emergency_depot";depots+=1
		elif t.id=="market" and circular_goods<ceili(float(r.pop)*.00019/7000.0) and r.pop>100000000 and float(r.stats.food)>=.999 and sim.reserve_days(r)>=30:
			dest="circular_goods";circular_goods+=int(t.level)
		elif t.id=="market" and cooperatives<int(r.get("government",{}).get("agro_goal",2)) and r.pop>100000000 and float(r.stats.food)>=.999 and float(r.stats.power)>=.999 and sim.research.get("regenerative_materials",0)>=1:
			dest="agro_cooperative";cooperatives+=1
		elif t.id=="freight" and intermodal==0 and r.pop>100000000 and sim.research.get("renewable_transition",0)>=1 and float(r.stats.food)>=.999 and float(r.stats.water)>=.999 and float(r.stats.power)>=.999 and float(r.stats.employment)>.95:
			dest="intermodal_terminal";intermodal+=1
		elif t.id=="nuclear" and sim.technology_ready("closed_cycle"):dest="closed_cycle"
		elif t.id in ["gasplant","coalplant"] and sim.technology_ready("geothermal") and r.pop>10000000:dest="geothermal"
		elif t.id=="recycle" and sim.technology_ready("ash_recovery") and ash<maxf(1,r.pop*.0005/180000):
			dest="ash_recovery";ash+=int(t.level)
		elif t.id=="recycle" and sim.technology_ready("circular_sort"):dest="circular_sort"
		elif t.id=="landfill" and sim.technology_ready("repository") and r.get("landfill_used",0)>r.stats.get("landfill_remaining",0):dest="repository"
		elif sim.technology_ready("mineral_recovery") and minerals<need_minerals and t.id=="waste_energy":
			dest="mineral_recovery"
		elif sim.technology_ready("secure_repository") and t.id=="repository" and disposal-float(r.get("landfill_used",0))<need_disposal:dest="secure_repository"
		elif sim.technology_ready("hybrid_renewables") and nonfuel<load*1.90 and t.id in ["solar","wind"]:dest="hybrid_renewables"
		elif sim.technology_ready("deep_geothermal") and nonfuel<load*1.90 and t.id=="geothermal":dest="deep_geothermal"
		# Only retire the fuel-dependent fleet after substantial modeled non-fuel reserve is in service.
		elif sim.technology_ready("deep_geothermal") and t.id=="closed_cycle" and nonfuel<load*2.10:dest="deep_geothermal"
		if dest=="":continue
		var d=sim.catalog[dest]
		var ready=true
		for g in d.materials:
			var need=float(d.materials[g])*float(t.level)*sim.refit_material_fraction(dest)
			sim.fetch(r,g,need)
			if r.inventory[g]<need:ready=false
		if ready and sim.refit(i,sim.coords(k),dest).begins_with("Refit queued"):
			retrofits+=1;orders+=1;pending_count+=1;record("Paid refit: "+d.name)
			if dest=="mineral_recovery":minerals+=float(t.level)
			if dest=="secure_repository":disposal+=(d.landfill-sim.catalog[t.id].landfill)*float(t.level)
			if dest in ["hybrid_renewables","deep_geothermal"]:
				var old=sim.catalog[t.id]
				var factor=.65 if dest=="hybrid_renewables" else .85
				var old_factor=.65 if t.id in ["solar","wind","hybrid_renewables"] else (.85 if t.id=="deep_geothermal" else 1.0)
				var prior=float(old.get("generation",0))*float(old.get("capacity_factor",1))*float(t.level)*old_factor if old.inputs.is_empty() else 0.0
				nonfuel+=float(d.generation)*float(d.capacity_factor)*float(t.level)*factor-prior

func plan_region(i:int):
	var r=sim.regions[i]
	if r.pop>10000000:retrofit_region(i)
	if sim.resilience.plan_supplies(sim,r):record("Paid strategic civil supply warehouse contract")
	var totals={}
	var pending={}
	var c={}
	for k in FORECAST_KEYS:c[k]=0.0
	var waiting=0
	var renewal_queue=0
	var due=0
	var effective={}
	var physical={}
	for k in r.tiles:
		var t=r.tiles[k]
		if sim.auto_renewal and t.remaining<=0 and sim.day-(int(t.component_day) if t.has("component_day") else sim.component_start(r,k,t))>=int(sim.component_lifetimes[t.id]):
			due+=1
			if renewal_queue<2 and sim.renew_site(i,sim.coords(k),true).begins_with("Renewal queued"):
				renewal_queue+=1
		var future_id=t.get("refit_to",t.id)
		var future_level=int(t.level)+(1 if t.get("upgrade_pending",false) and not t.has("refit_to") else 0)
		totals[future_id]=int(totals.get(future_id,0))+future_level
		if t.remaining>0:
			waiting+=1
			pending[future_id]=true
		elif t.condition<.94 and sim.cash>500:
			if sim.repair(i,sim.coords(k)).begins_with("Condition"):repairs+=1
		var l=float(future_level)*t.condition
		effective[future_id]=float(effective.get(future_id,0))+l
		physical[future_id]=float(physical.get(future_id,0))+future_level
	r.renewal_backlog=maxi(0,due-renewal_queue)
	for id in effective:
		var d=sim.catalog[id]
		var l=float(effective[id])
		for field in forecast_fields[id]:
			if field=="generation":c[field]+=float(d.get(field,0))*float(d.get("capacity_factor",1))*l
			elif field=="landfill":c[field]+=float(d.get(field,0))*float(physical[id])
			else:c[field]+=float(d.get(field,0))*l
	if waiting>=10:return
	# One project per planning visit, with pending capacity included in forecasts.
	var pop=float(r.pop)
	var target=maxf(250000.0,minf(c.housing,pop*1.35)+pop*.12)
	var s=r.stats
	var choice=""
	for id in ["road","gasplant","substation","waterworks","sewage","res_low","freight","market","school","hospital","cold","fire","water_link","water_reuse","grid_link","pump"]:
		if not totals.has(id):
			if id=="freight" and totals.has("intermodal_terminal"):continue
			if id=="cold" and totals.has("emergency_depot"):continue
			if id=="gasplant" and (totals.has("closed_cycle") or totals.has("geothermal") or totals.has("nuclear") or totals.has("deep_geothermal") or totals.has("hybrid_renewables")):continue
			choice=id;break
	if choice=="":
		var predicted_demand=target*.00062+c.power
		var safety=1.12 if strategy=="Survivalist" else 1.0
		var inland=sim.geography[i].coastal<.6
		if c.capacity < maxf(250000,target*.005+150000):choice="port" if not inland and int(totals.get("port",0))<10 else "freight"
		elif c.grid<predicted_demand*1.45*safety:choice="substation"
		elif c.generation<predicted_demand*1.48*safety:choice=("deep_geothermal" if sim.technology_ready("deep_geothermal") else ("closed_cycle" if sim.technology_ready("closed_cycle") else "nuclear")) if pop>=2000000 else "gasplant"
		elif c.pressure<target*1.24:choice="pump"
		elif c.sewage<target*.155:choice="sewage"
		elif c.reclaim<target*.125:choice="water_reuse"
		elif c.pipe<maxf(20000000,maxf(target*.15,float(sim.stats.pop)*(.10 if not inland else .075))):choice="water_link"
		elif c.intertie<maxf(22000,predicted_demand*.26):choice="grid_link"
		elif not inland and c.water_out<maxf(target*.18,float(sim.stats.pop)*.067):choice="desal"
		elif c.capacity < target*.005+150000:choice="port" if not inland and int(totals.get("port",0))<10 else "freight"
		elif pop>20000000 and c.reservoir<target*.15*7:choice="reservoir"
		elif pop>20000000 and c.storage<predicted_demand*(8 if strategy=="Survivalist" else 3):choice="battery_grid"
		elif c.jobs<target*(.50 if strategy=="Industrialist" else .46):choice="market"
		elif c.health<target*(1.12 if strategy=="Humanitarian" else .98):choice="hospital"
		elif c.education<target:choice="school"
		elif c.passengers<target*(.90 if strategy=="Urban planner" else .75):choice="metro"
		elif not totals.has("battery_grid") and pop>50000000:choice="battery_grid"
		elif pop>100000000 and sim.technology_ready("geothermal") and sim.market_reserves.uranium<3000000 and c.generation<predicted_demand*1.85:choice="geothermal"
		elif pop>100000000 and not totals.has("hybrid_renewables") and float(totals.get("wind",0))*2500*.34 < predicted_demand*(.26 if strategy=="Environmentalist" else .19):choice="wind"
		elif pop>100000000 and not totals.has("hybrid_renewables") and float(totals.get("solar",0))*2100*.24 < predicted_demand*(.26 if strategy=="Environmentalist" else .19):choice="solar"
		elif pop>100000000 and float(totals.get("recycle",0))*24000+float(totals.get("circular_sort",0))*36000 < pop*.0011*.95:choice="circular_sort" if sim.technology_ready("circular_sort") else "recycle"
		elif pop>100000000 and float(totals.get("compost",0))*5000 < pop*.00024*.9:choice="compost"
		elif pop>100000000 and float(totals.get("ewaste",0))*1300 < pop*.000015*.9:choice="ewaste"
		elif pop>100000000 and not sim.technology_ready("mineral_recovery") and float(totals.get("waste_energy",0))*30000 < pop*.0011*.12:choice="waste_energy"
		elif pop>100000000 and sim.technology_ready("mineral_recovery") and float(totals.get("mineral_recovery",0))*180000<pop*.00055:choice="mineral_recovery"
		elif pop>100000000 and sim.technology_ready("ash_recovery") and float(totals.get("ash_recovery",0))*180000<pop*.0004:choice="ash_recovery"
		elif pop>10000000 and (c.disposal<target*.0008 or c.landfill-float(r.get("landfill_used",0))<target*.0008*365*5):choice="secure_repository" if sim.technology_ready("secure_repository") else ("repository" if sim.technology_ready("repository") else "landfill")
		elif pop>100000000 and c.shelter<target*.18:choice="shelter"
		elif pop>100000000 and c.fire<target*.15:choice="fire"
		elif pop>100000000 and not inland and c.flood_protect<target*.18:choice="coast_guard"
		elif pop>100000000 and c.telecom<target*.20:choice="telecom"
		elif c.housing<pop*(1.32 if sim.stats.pop<sim.TARGET*.998 else 1.10)+200000 and s.power>.80 and s.water>.80 and s.food>.86:choice="res_tower" if pop>2000000 else "res_mid"
		else:
			for id in special[i]:
				if not totals.has(id) and (id!="desal" or not inland):
					choice=id;break
		if choice=="" and sim.stats.pop<sim.TARGET*.998 and c.housing<pop*1.60+100000:choice="res_tower" if pop>2000000 else "res_mid"
	if choice!="":
		# Large construction can require multiple days of freight; accumulate materials normally.
		if not try_build(i,choice) and r.get("blocked_until",{}).get(choice,0)>sim.day:
			for fallback in special[i]:
				if not totals.has(fallback) and sim.day>=r.blocked_until.get(fallback,0):
					try_build(i,fallback)
					break

func before_day():
	if not running:return
	planned+=1
	sim.Recovery.plan(sim,planned,strategy)
	sim.FoodSecurity.plan(sim,planned)
	if sim.cash<800:
		var old=sim.debt
		sim.borrow(5000)
		if sim.debt>old:record("Issued public debt to finance infrastructure")
	# Electric heat minimises dependence on finite fuel; still pays the higher grid demand.
	if sim.day==0:sim.gas_share=0
	if sim.stats.pop>10000000:
		sim.research_budget=400
		var order=["closed_cycle","circular_economy","geothermal","regenerative_materials","renewable_transition"]
		if strategy=="Environmentalist":order=["circular_economy","geothermal","closed_cycle","regenerative_materials","renewable_transition"]
		for tech in order:
			if sim.research[tech]<1:sim.research_focus=tech;break
	if sim.research.get("regenerative_materials",0)>=1 and sim.stats.pop>100000000:sim.waste_prevention=.40
	sim.agricultural_contracts=true;sim.auto_renewal=true
	# Keep a modest admission buffer over the minimum victory population.
	sim.migration_target=sim.TARGET*1.01
	if strategy=="Economist":sim.tax_rate=.22
	elif strategy=="Industrialist":sim.tax_rate=.19
	elif strategy=="Urban planner":sim.tax_rate=.21
	elif strategy=="Humanitarian":sim.tax_rate=.17
	elif strategy=="Survivalist":sim.tax_rate=.20;sim.gas_share=0
	# Mature civilizations repay bonds rather than paying perpetual interest.
	if sim.outlook.civic.state.stress!="debt" and sim.day%365==0 and sim.cash>sim.debt*2 and sim.debt>0:sim.repay(sim.debt)

	for j in range(8):
		var i=(sim.day+j)%8
		var r=sim.regions[i]
		var interval=7 if sim.stats.pop>=sim.TARGET*.98 else 3
		# Mature healthy regions perform routine planning every four weeks. All
		# daily resource, demographic, wear, hazard and accounting ticks still run.
		# Any local service interruption or maintenance backlog restores urgent visits.
		var mature=sim.stats.pop>=sim.TARGET and float(r.stats.food)>=.999 and float(r.stats.water)>=.999 and float(r.stats.power)>=.999 and float(r.stats.poverty)<.025 and float(r.stats.health)>=.90 and int(r.hazard_days)==0 and int(r.get("renewal_backlog",0))<=3
		if mature:interval=28
		elif int(r.hazard_days)>0 or minf(float(r.stats.food),minf(float(r.stats.water),float(r.stats.power)))<.999:interval=3
		if sim.day%interval==i%interval:
			if mature:scheduled_mature_visits+=1
			else:urgent_visits+=1
			plan_region(i)

func demo_balance()->float:
	var s=sim.outlook.civic.state.security
	return s.births-s.deaths+s.arrivals-s.displaced

func after_day():
	if not running:return
	max_population=maxf(max_population,sim.stats.pop)
	if absf(sim.stats.pop-test_start_pop-(demo_balance()-demo_start))>maxf(.1,sim.stats.pop*1e-8):issue("Demographic flows do not reconcile")
	min_population=minf(min_population,sim.stats.pop)
	max_poverty=maxf(max_poverty,float(sim.stats.poverty))
	if sim.extended_goal_days==0:threshold_fail_days+=1
	min_food=minf(min_food,sim.stats.food)
	min_water=minf(min_water,sim.stats.water)
	min_power=minf(min_power,sim.stats.power)
	if first_target<0 and sim.stats.pop>=sim.TARGET:first_target=sim.day
	maximum_goal_days=maxi(maximum_goal_days,sim.goal_days)
	if sim.stats.pop>=sim.TARGET:
		if first_extended_day<0:first_extended_day=sim.day
		for g in ["food","water","power"]:min_after_target[g]=minf(float(min_after_target.get(g,1)),float(sim.stats[g]))
		worst_waste=maxf(worst_waste,float(sim.stats.get("waste_pressure",0)))
	var sum=0.0
	for k in sim.accounts:sum+=float(sim.accounts[k])
	if not sim.fixed_ledger.audit(sim.accounts,sim.cash):issue("Exact public ledger mismatch")
	if not sim.dispatch_invariant():issue("Electricity dispatch or storage mass/energy mismatch")
	if absf(sum)>maxf(.0001,absf(sim.cash)*.000000001):issue("Unbalanced financial accounts")
	if absf(float(sim.accounts.Cash)-sim.cash)>maxf(.0001,absf(sim.cash)*.000000001):issue("Cash mismatch")
	var weighted_market_poverty=0.0
	for r in sim.regions:
		weighted_market_poverty+=float(r.stats.get("market_poverty",r.stats.poverty))*float(r.pop)
		if not is_finite(r.pop) or r.pop<0:issue("Invalid population")
		var cohort_total=0.0
		for k in ["children","adults","seniors"]:
			var count=float(r.cohorts[k])
			cohort_total+=count
			if not is_finite(count) or count<-.001:issue("Invalid demographic cohort")
		if absf(cohort_total-float(r.pop))>maxf(.001,float(r.pop)*1e-9):issue("Demographic population mismatch")
		for g in r.inventory:
			if not is_finite(r.inventory[g]) or r.inventory[g]<-.001:issue("Invalid stock: "+g)
		for g in r.reserves:
			if not is_finite(r.reserves[g]) or r.reserves[g]<-.001:issue("Invalid reserve: "+g)
		if not is_finite(r.aquifer) or not is_finite(r.heat_stock_mwh) or r.aquifer<-.001 or r.heat_stock_mwh<-.001 or r.aquifer>r.aquifer_capacity+.001 or r.heat_stock_mwh>r.heat_capacity_mwh+.001:issue("Invalid groundwater or heat stock")
		if not regional_min.has(str(r.id)):
			regional_min[str(r.id)]={"food":1.0,"water":1.0,"power":1.0}
			regional_min_day[str(r.id)]={"food":sim.day,"water":sim.day,"power":sim.day}
		var daily_min:Dictionary=regional_min[str(r.id)]
		for g in ["food","water","power"]:
			var current=float(r.stats.get(g,1))
			if current<daily_min[g]:
				daily_min[g]=current
				regional_min_day[str(r.id)][g]=sim.day
		if not is_finite(float(r.private.reserves)) or not is_finite(float(r.private.loans)) or not is_finite(float(r.private.equity)):issue("Nonfinite bank balance")
		if sim.day%30==0 and not sim.reserve_invariant(r):issue("Preserved food mass mismatch")
		if sim.day%30==0 and not sim.resilience.invariant(r):issue("Civil supply mass or storage mismatch")
		if sim.day%30==0 and not sim.firm_economy.invariant(r):issue("Company balance mismatch")
		if sim.day%30==0 and not sim.passenger_network.invariant(r):issue("Passenger flow mismatch")
		var b=r.private
		var imbalance=absf(float(b.reserves)+float(b.loans)-float(b.household)-float(b.business)-float(b.equity))
		if imbalance>maxf(.001,float(b.reserves)*.00000001):issue("Unbalanced private bank")
	max_market_poverty=maxf(max_market_poverty,weighted_market_poverty/maxf(1,sim.stats.pop))
	for good in sim.market_reserves:
		if not is_finite(sim.market_reserves[good]) or sim.market_reserves[good]<-.001:issue("Invalid external reserve: "+good)
	if not is_finite(sim.cash) or not is_finite(sim.debt):issue("Nonfinite public finance")
	if sim.day%30==0 and not sim.regional_systems.invariant(sim):issue("Regional fiscal/trade/migration conservation mismatch")
	if sim.day%30==0 and not sim.firm_economy.global_invariant(sim):issue("Company tax receipt mismatch")
	if sim.day%30==0 and not sim.passenger_network.world_invariant(sim):issue("Interregional passenger conservation mismatch")
	if sim.day%30==0 and not sim.fiscal_snapshot.is_empty() and sim.fiscal_snapshot.get("fixed",{}).get("residual",[0,0])!=[0,0]:issue("Exact monthly fiscal statement mismatch")
	if sim.day%(90 if end_day-start_day>36500 else 30)==0 or sim.day>=end_day:sample()
	if sim.day>=end_day or (stop_on_victory and sim.goal_days>=36500):
		running=false
		write_report()
		sim.notice("Autoplay test finished. Inspect results in Auto Test.")

func issue(message:String):
	if not issues.has(message):issues.append(message)

func sample():
	sim.recompute_global()
	samples.append({"day":sim.day,"population":sim.stats.pop,"housing":sim.stats.housing,"sites":sim.stats.buildings,"food":sim.stats.food,"water":sim.stats.water,"power":sim.stats.power,"poverty":sim.stats.poverty,"cash_m":sim.cash,"debt_m":sim.debt,"goal_days":sim.goal_days,"regions":sim.regions.map(func(r):return {"id":r.id,"pop":r.pop,"water":r.stats.get("water",0),"power":r.stats.get("power",0),"food":r.stats.get("food",0),"housing":r.stats.housing,"sites":r.tiles.size(),"generation":r.stats.get("generation",0),"demand":r.stats.get("demand",0),"water_supply":r.stats.get("water_supply",0),"water_reuse":r.stats.get("water_reuse",0),"pipe":r.stats.get("pipe",0),"freight":r.stats.get("freight",0),"jobs":r.stats.jobs,"employment":r.stats.get("employment",0),"health":r.stats.get("health",0),"sanitation":r.stats.get("sanitation",0),"water_reserve_days":r.stats.get("water_reserve_days",0),"food_reserve_days":r.stats.get("food_days",0),"preserved_food_days":sim.reserve_days(r),"battery_mwh":r.stats.get("battery_mwh",0),"landfill_remaining":r.stats.get("landfill_remaining",0),"waste_pressure":r.stats.get("waste_pressure",0),"pressure":r.stats.get("pressure_coverage",0)})})
	if samples.size()>max_samples:samples.pop_front()

func coverage()->Dictionary:
	var types={}
	for r in sim.regions:
		for t in r.tiles.values():
			types[t.id]=int(types.get(t.id,0))+1
	var missing=[]
	for id in sim.catalog:
		if not types.has(id):missing.append(id)
	return {"built_types":types,"unexercised_types":missing,"total_possible":sim.catalog.size()}

func report()->Dictionary:
	return {"review":sim.outlook.civic.state.get("review",{}),"scenario_result":sim.scenario_result,"scenario":sim.scenario_id,"security":sim.outlook.civic.state.security,"difficulty":sim.outlook.civic.state.difficulty,"imports_t":sim.outlook.civic.state.total_imports,"food_output_t":sim.outlook.civic.state.production,"blocked_reasons":reasons,"built_by_type":built_by_type,"routine_planning_visits":scheduled_mature_visits,"urgent_planning_visits":urgent_visits,"fiscal":sim.fiscal_snapshot,"company_tax_collected":sim.company_tax_collected,"passenger_network":sim.transport_snapshot,"demographics":sim.regions.map(func(r):return {"region":r.id,"cohorts":r.cohorts,"pension_coverage":r.pension_coverage,"university_access":r.university_access,"prevention_coverage":r.prevention_coverage,"graduates":r.graduates}),"election_history":sim.election_history,"pension_cost_m":sim.pension_cost_m,"university_cost_m":sim.university_cost_m,"prevention_cost_m":sim.prevention_cost_m,"cumulative_graduates":sim.cumulative_graduates,"regional_minimum_daily_coverage":regional_min,"regional_minimum_days":regional_min_day,"minimum_population":min_population,"maximum_poverty":max_poverty,"maximum_market_poverty":max_market_poverty,"household_support_cost_m":sim.household_support_cost_m,"support_eligible_person_days":sim.support_eligible_person_days,"threshold_failure_days":threshold_fail_days,"strategy":strategy,"initial_population":test_start_pop,"retrofits":retrofits,"research":sim.research,"waste_shipped":sim.waste_shipped,"shifted_peak_mwh":sim.shifted_peak_mwh,"demand_response_cost_m":sim.demand_response_cost_m,"food_buffer_purchased":sim.buffer_food_purchased,"food_buffer_cost_m":sim.buffer_food_cost_m,"renewal_orders":sim.renewal_orders,"renewal_completed":sim.renewal_completed,"renewal_mass":sim.renewal_mass,"renewal_recovered":sim.renewal_recovered,"renewal_residue":sim.renewal_residue,"external_soil":sim.external_soil,"external_food_capacity":sim.external_food_capacity,"external_food_investment":sim.external_food_investment,"ecology_cost_m":sim.ecology_cost_m,"mineral_fill_used":sim.mineral_fill_used,"hazardous_stored":sim.hazardous_stored,"waste_prevention":sim.waste_prevention,"recovered_mass":sim.recovered_mass,"extended_goal_days":sim.extended_goal_days,"longest_extended":sim.longest_extended,"min_after_target":min_after_target,"worst_waste":worst_waste,"sustainability":sim.sustainability(),"economy":sim.economy_snapshot,"coverage":coverage(),"start_day":start_day,"end_day":sim.day,"target_day":end_day,"running":running,"initial_sites":initial_sites,"constructed":constructed,"attempted":attempted,"blocked":blocked,"repair_orders":repairs,"upgrade_orders":upgrades,"import_orders":import_orders,"peak_population":max_population,"min_food":min_food,"min_water":min_water,"min_power":min_power,"first_target_day":first_target,"maximum_sustainable_goal_days":maximum_goal_days,"external_imports":sim.market_used,"remaining_external_reserves":sim.market_reserves,"last_utility_flows":sim.utility_flow,"hazards":sim.hazard_count,"fuel_used":sim.fuel_used,"cargo_routes":sim.cargo_routes,"last_streak_interruption":sim.interruption,"victory":sim.longest_goal_days>=36500,"invariant_issues":issues,"samples":samples,"recent_constraints":failures,"recent_actions":actions}

func write_report()->String:
	var f=FileAccess.open(report_path,FileAccess.WRITE)
	if f==null:return "Could not write report."
	f.store_string(JSON.stringify(report(),"  "))
	return "Report saved: "+ProjectSettings.globalize_path(report_path)

func summary()->String:
	var target_text="Not reached" if first_target<0 else "Day %d (year %.2f)"%[first_target,float(first_target)/365]
	var duration=maxi(1,end_day-start_day)
	var progress=clampf(float(sim.day-start_day)/duration,0,1)
	var worst_local=1.0
	for m in regional_min.values():
		worst_local=minf(worst_local,minf(m.food,minf(m.water,m.power)))
	return "[b]%s[/b]  •  day %d / %d (%.2f%% done)\nConstruction: %d  |  Expansions: %d  |  Blocked decisions: %d\nImports: %d   |   Repairs: %d\nPopulation: %s  •  Peak: %s\nCurrent food %.2f%%  •  Water %.2f%%  •  Power %.2f%%\nLowest regional essential coverage %.3f%%  |  Failed global threshold days: %d\nFirst 8B: %s  |  Extended qualifying streak: %d days\nAccounting / stock invariant failures: %d  |  Building types exercised: %d/%d"%["AUTOPLAY ACTIVE" if running else "AUTOPLAY IDLE",sim.day,end_day,progress*100,constructed,upgrades,blocked,import_orders,repairs,sim.fmt(sim.stats.pop),sim.fmt(max_population),sim.stats.food*100,sim.stats.water*100,sim.stats.power*100,worst_local*100,threshold_fail_days,target_text,sim.extended_goal_days,issues.size(),coverage().built_types.size(),sim.catalog.size()]
