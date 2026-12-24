extends RefCounted

const BRANCHES=["Farming","Preservation","Energy","Water","Manufacturing","Transport","Recovery","Health","Education","Construction","Computing","Orbital research"]
const PROJECTS=[
	"Drip irrigation|Soil sensors|Precision planting|Robotic harvest|Vertical farms|Aquaponics|Seed vaults|Greenhouse recovery|Adaptive lighting|Orchard robotics",
	"Cold storage|Smart packaging|Flash freezing|Fermentation|Controlled atmospheres|Fruit drying|Vacuum cooling|Solar cold rooms|Smart inventories|Closed cold chains",
	"Smart meters|Efficient turbines|Solar tracking|Thermal batteries|Fusion materials|Load forecasts|Grid forming inverters|Ultra high voltage|Heat recovery|Seasonal storage",
	"Leak detection|Greywater|Membrane filters|Desalination|Closed loops|Pipe relining|Smart valves|Managed recharge|Moisture recovery|Precision filtration",
	"Machine tools|Process sensors|Robotics|Additive manufacturing|Adaptive factories|Optical inspection|Precision casting|Robot assemblers|Tool recycling|Industrial symbiosis",
	"Route planning|Rail signalling|Smart ports|Electric freight|Autonomous fleets|Route consolidation|Smart junctions|Express corridors|Freight automation|Terminal optimization",
	"Waste sorting|Leachate capture|Vitrification|Deep repositories|Remote inspections|Site remediation|Geological mapping|Containment robots|Long term monitoring|Resource parks",
	"Vaccination access|Mobile clinics|Preventive care|Telemedicine|Early diagnosis|Community nursing|Screening centers|Emergency routing|Assistive robotics|Coordinated care",
	"Library networks|Digital classes|Trade schools|Research grants|Open science|Technical institutes|Scholarships|Shared laboratories|Industry fellowships|Virtual campuses",
	"Prefabrication|Modular floors|Recycled steel|Site robots|Printed structures|Lifting systems|New composites|Site prefabrication|Automated logistics|Modular utilities",
	"Data centres|Distributed control|Sensor fusion|Predictive logistics|Industrial AI|Distributed planning|Efficient processors|Shared data|Forecast ensembles|Digital twins",
	"Remote sensing|Weather satellites|Soil mapping|Crop surveys|Orbital observatories|Infrared imaging|Land cover surveys|Drought forecasting|Agricultural telemetry|Water mapping"]
var state={"security":{"births":0.0,"deaths":0.0,"arrivals":0.0,"displaced":0.0,"shortage_region_days":0,"lowest_kcal":1e6,"harvest":0.0,"shipments":0,"shipped":0.0,"skipped":0,"closed":false,"reserve_days":0},"production":0.0,"total_imports":0.0,"events":[],"recent":[],"difficulty":"Standard","progressive":false,"difficulty_locked":false,"levels":[0,0,0,0,0,0,0,0,0,0,0,0],"focus":-1,"progress":0,"repository":0.0,"sealed":0.0,"target":0.0,"history":[],"pledge":"","results":[],"stress":"","start":0,"imports":0.0,"food_days":0,"reserve":0.0,"delayed":0,"spoiled":0.0}

func bonus(i:int)->int:
	return state.labs.levels[i] if state.has("labs") else 0

func level(i:int)->int:
	return int(state.levels[i])

func commission(sim)->String:
	if sim.cash<10000:return "Need $10,000M."
	sim.post("Construction assets","Cash",10000,"Geological repository")
	state.repository+=100000000.0
	return "100 million tonnes of permanent capacity commissioned."

func mandate(sim)->float:
	if state.pledge=="":return 0.0
	var met=true
	for r in sim.regions:
		if float(r.stats.get(state.pledge,0))<.999:met=false
	journal(sim.day,"Election • "+state.pledge+(" kept" if met else " missed"))
	state.results.append([sim.day,state.pledge,met])
	if state.results.size()>64:state.results.pop_front()
	return .04 if met else -.12

func tick(sim):
	var i=int(state.focus)
	if i>=0 and level(i)<10 and sim.cash>=10:
		sim.post("Research expense","Cash",10,"Applied research "+BRANCHES[i])
		state.progress+=1+.1*level(8)+.05*level(10)+.025*bonus(10)
		if state.progress>=365*(level(i)+1):
			state.levels[i]+=1
			state.progress=0
			journal(sim.day,PROJECTS[i].split("|")[level(i)-1])
			sim.notice(BRANCHES[i]+" • research completed")
			if level(i)==10:state.focus=-1
	if state.repository>state.sealed and sim.hazardous_stored>0:
		var tonnes=minf(minf(state.repository-state.sealed,sim.hazardous_stored),minf((10000+2000*level(6)+500*bonus(6))*(4 if state.stress=="containment" else 1),maxf(0,sim.cash)*10000))
		if tonnes>=1:
			sim.post("Waste expense","Cash",tonnes*.0001,"Permanent isolation")
			sim.hazardous_stored-=tonnes
			state.sealed+=tonnes
	if sim.stats.food<.999:state.food_days+=1
	if sim.day%365==0:
		state.history.append([sim.day,sim.stats.pop,sim.cash,sim.stats.food,sim.stats.power,sim.stats.water,sim.stats.poverty,sim.hazardous_stored,state.imports])
		if state.history.size()>2000:state.history.pop_front()
		state.imports=0.0

func quality(r)->float:
	var s=r.stats
	return .15*s.food+.15*minf(1,s.housing/maxf(1,r.pop))+.15*s.employment+.1*s.health+.1*float(s.get("education",0))+.1*s.power+.1*(1-clampf(r.air,0,1))+.05*s.water+.05*s.sanitation+.05*(1-s.poverty)

func acquire(sim,index:int)->String:
	var r=sim.regions[index]
	if sim.cash<2500:return "Insufficient public capital."
	if not r.has("land_rights"):r.land_rights={}
	if r.land_rights.size()>=12:return "Regional reclamation limit reached."
	for k in sim.parcel_coords:
		var p=sim.parcel_coords[k]
		if sim.terrain(index,p)=="land" or r.tiles.has(k):continue
		if sim.geography[index].terrain=="river":continue
		var eligible=false
		var conflicts=false
		for neighbor in sim.neighbor_keys[k]:
			if not sim.parcel_coords.has(neighbor):continue
			var adjacent=sim.parcel_coords[neighbor]
			if sim.terrain(index,adjacent)=="land":eligible=true
			if r.tiles.has(neighbor) and sim.catalog[r.tiles[neighbor].id].get("shore",false):conflicts=true
		if not eligible or conflicts:continue
		sim.post("Construction assets","Cash",2500,"Prepare parcel "+k)
		r.land_rights[k]=true
		sim.refresh_land()
		sim.changed.emit()
		return "Prepared new land at "+k
	return "No suitable unprotected shore or hillside."

func fund(sim,index:int,action:String)->String:
	var amount=1000.0
	if action=="release":
		amount=minf(amount,state.reserve)
		if amount<=0:return "No reserve to release."
		sim.post("Cash","Reserve deposits",amount,"Emergency release")
		state.reserve-=amount
	elif sim.cash<amount:return "Insufficient funds."
	elif action=="reserve":
		sim.post("Reserve deposits","Cash",amount,"Ring-fenced emergency reserve")
		state.reserve+=amount
	elif action=="grant":
		sim.regional_systems.ensure(sim.regions[index])
		var g=sim.regions[index].government
		sim.post("Regional equalization grants","Cash",amount,"Development grant")
		g.cash+=amount
		g.grants+=amount
	else:return "Unknown funding action."
	sim.changed.emit()
	return "Treasury transfer completed."

func record_day(sim):
	state.imports+=sim.external_food_today
	state.total_imports+=sim.external_food_today
	if sim.day%30==0:
		state.recent.append([sim.day,sim.stats.pop,sim.cash,sim.stats.food,sim.stats.power,sim.stats.water,sim.stats.poverty,sim.hazardous_stored,state.imports])
		if state.recent.size()>120:state.recent.pop_front()

func journal(day:int,event:String):
	state.events.append([day,event])
	if state.events.size()>200:state.events.pop_front()
