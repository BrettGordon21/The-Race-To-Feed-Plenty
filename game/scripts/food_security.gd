extends RefCounted
# All volumes are tonnes, land units are satellite farming districts, money is $M.
const FEEDS=50000000.0
const DISTRICT_COST=8500.0
const LIMIT=64
const INPUT_WATER=.013
const INPUT_POWER=.000025

static func expand(sim,r)->String:
	if r.get("farm_count",0)>=LIMIT:return "No agricultural concessions remain."
	if sim.day<r.get("commission_day",0):return "Finishing the current agricultural district."
	if sim.cash<DISTRICT_COST:return "Insufficient capital."
	sim.post("Construction assets","Cash",DISTRICT_COST,"Agricultural district • "+sim.geography[r.id].name)
	r.commission_day=sim.day+90
	r.farm_count=r.get("farm_count",0)+1
	return "New farm district opens in 90 days."

static func capacity(r,day:int)->float:
	return r.get("extra_services",{}).get("farm",0)+FEEDS*maxf(0,r.get("farm_count",0)-(1 if r.get("commission_day",0)>day else 0))

static func harvest(sim,r,capacity_today:float,power:float,labor:float):
	var inventory=r.inventory
	var weather=.62 if r.hazard=="Drought" else .85 if r.hazard=="Flood" else 1.0
	var yield_factor=(.85+.15*r.soil)*(.92+.08*r.skills)*(.94+.06*float(r.get("season",0)))
	var potential=minf(capacity_today,r.pop*1.12)*power*weather*yield_factor*(1+.03*sim.outlook.civic.level(0)+.01*sim.outlook.civic.bonus(0)+.005*sim.outlook.civic.bonus(11))*(.65+.35*labor)
	# Preserve household drinking water first. Each district employs local workers.
	var available=maxf(0,inventory.water-r.pop*.15)
	var actual=minf(potential,minf(available/INPUT_WATER,maxf(0,sim.cash)*1e6/.22))
	r.farm_output=0.0
	if actual<1:return
	inventory.water-=actual*INPUT_WATER
	sim.post("Farm operations","Cash",actual*.22/1e6,"Domestic food production")
	for g in sim.RESERVE_RATES:
		var rate=sim.RESERVE_RATES[g]
		var amount=minf(rate*actual,maxf(0,rate*r.pop*3-inventory[g]))
		inventory[g]+=amount
		r.farm_output+=amount
	sim.outlook.civic.state.production+=r.farm_output
	sim.outlook.civic.state.security.harvest+=r.farm_output

static func admission(r,food:float,water:float,power:float,closed:bool)->float:
	if closed or food<.90 or water<.90 or power<.70:return 0
	return clampf(1-2.5*r.get("hunger",0),0,1)

static func observe(sim,r,food:float,kcal:float,protein:float):
	var deficit=1-minf(food,minf(kcal/2100,protein/55))
	var last=float(r.get("hunger",0))
	r.hunger=lerpf(last,clampf(deficit,0,1),1.0/(30 if deficit>last else 120))
	var s=sim.outlook.civic.state.security
	if food<.90:s.shortage_region_days+=1
	s.lowest_kcal=minf(s.lowest_kcal,kcal)
	if last<.3 and r.hunger>=.3:sim.outlook.civic.journal(sim.day,"Nutrition emergency • "+sim.geography[r.id].name)
	if last>=.05 and r.hunger<.05:sim.outlook.civic.journal(sim.day,"Nutrition recovered • "+sim.geography[r.id].name)

static func plan(sim,step:int):
	var office=sim.outlook.civic
	var st=office.state
	if step%30==1:
		if sim.stats.pop>100000000 and sim.cash>20000:
			if st.focus<0:
				for branch in [0,1,5,3,6,2,7,8,9,10,4,11]:
					if office.level(branch)<10:
						st.focus=branch
						st.previous_focus=branch
						break
			if sim.elections_enabled and st.pledge=="":st.pledge="food"
			if sim.hazardous_stored>0 and st.repository-st.sealed<10000000 and sim.cash>100000:office.commission(sim)
		for r in sim.regions:
			var ratio=1.22 if r.stats.food<.999 or st.stress in ["independence","food_ban","trade_ban"] else .95
			if r.pop>10000000 and sim.cash>50000 and r.get("farm_count",0)*FEEDS<ratio*r.pop:
				expand(sim,r)
	if step%90!=1 or sim.stats.pop<100000000:return
	# Stock regional construction yards from surplus materials.
	for commodity in ["timber","asphalt","steel","concrete"]:
		var donor=0
		var receiver=0
		for area in sim.regions:
			if area.inventory[commodity]>sim.regions[donor].inventory[commodity]:donor=area.id
			if area.inventory[commodity]<sim.regions[receiver].inventory[commodity]:receiver=area.id
		if sim.regions[donor].inventory[commodity]>500000 and sim.regions[receiver].inventory[commodity]<100000:
			sim.outlook.schedule(sim,donor,receiver,commodity,500,true,true)
	# Send real surplus from the best stocked source to the lowest stocked region.
	for g in sim.RESERVE_RATES:
		var src=0
		var dst=0
		var high=-1.0
		var low=INF
		for r in sim.regions:
			var days=r.inventory[g]/maxf(1,r.pop*sim.RESERVE_RATES[g])
			if days>high:high=days;src=r.id
			if days<low:low=days;dst=r.id
		if high>2.0 and high>low and src!=dst:
			sim.outlook.schedule(sim,src,dst,g,maxf(1,sim.regions[dst].pop*sim.RESERVE_RATES[g]*.03),true,true)
