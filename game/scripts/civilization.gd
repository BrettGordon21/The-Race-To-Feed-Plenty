extends RefCounted

const BRANCHES=["Farming","Preservation","Energy","Water","Manufacturing","Transport","Recovery","Health","Education","Construction","Computing","Orbital research"]
const PROJECTS=[
	"Drip irrigation|Soil sensors|Precision planting|Robotic harvest|Vertical farms",
	"Cold storage|Smart packaging|Flash freezing|Fermentation|Controlled atmospheres",
	"Smart meters|Efficient turbines|Solar tracking|Thermal batteries|Fusion materials",
	"Leak detection|Greywater|Membrane filters|Desalination|Closed loops",
	"Machine tools|Process sensors|Robotics|Additive manufacturing|Adaptive factories",
	"Route planning|Rail signalling|Smart ports|Electric freight|Autonomous fleets",
	"Waste sorting|Leachate capture|Vitrification|Deep repositories|Remote inspections",
	"Vaccination access|Mobile clinics|Preventive care|Telemedicine|Early diagnosis",
	"Library networks|Digital classes|Trade schools|Research grants|Open science",
	"Prefabrication|Modular floors|Recycled steel|Site robots|Printed structures",
	"Data centres|Distributed control|Sensor fusion|Predictive logistics|Industrial AI",
	"Remote sensing|Weather satellites|Soil mapping|Crop surveys|Orbital observatories"]
var state={"levels":[0,0,0,0,0,0,0,0,0,0,0,0],"focus":-1,"progress":0,"repository":0.0,"sealed":0.0,"target":0.0,"history":[],"pledge":"","results":[],"stress":"","start":0,"imports":0.0,"food_days":0,"reserve":0.0,"delayed":0,"spoiled":0.0}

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
	state.results.append([sim.day,state.pledge,met])
	if state.results.size()>64:state.results.pop_front()
	return .04 if met else -.12

func tick(sim):
	var i=int(state.focus)
	if i>=0 and level(i)<5 and sim.cash>=10:
		sim.post("Research expense","Cash",10,"Applied research "+BRANCHES[i])
		state.progress+=1+.1*level(8)+.05*level(10)
		if state.progress>=365*(level(i)+1):
			state.levels[i]+=1
			state.progress=0
			sim.notice(BRANCHES[i]+" • research completed")
			if level(i)==5:state.focus=-1
	if state.repository>state.sealed and sim.hazardous_stored>0:
		var tonnes=minf(minf(state.repository-state.sealed,sim.hazardous_stored),minf(10000+2000*level(6),maxf(0,sim.cash)*10000))
		if tonnes>=1:
			sim.post("Waste expense","Cash",tonnes*.0001,"Permanent isolation")
			sim.hazardous_stored-=tonnes
			state.sealed+=tonnes
	state.imports+=sim.external_food_today
	if sim.stats.food<.999:state.food_days+=1
	if sim.day%365==0:
		state.history.append([sim.day,sim.stats.pop,sim.cash,sim.stats.food,sim.stats.power,sim.stats.water,sim.stats.poverty,sim.hazardous_stored,state.imports])
		if state.history.size()>2000:state.history.pop_front()
		state.imports=0.0

func quality(r)->float:
	var s=r.stats
	return .15*s.food+.15*minf(1,s.housing/maxf(1,r.pop))+.15*s.employment+.1*s.health+.1*float(s.get("education",0))+.1*s.power+.1*(1-clampf(r.air,0,1))+.05*s.water+.05*s.sanitation+.05*(1-s.poverty)
