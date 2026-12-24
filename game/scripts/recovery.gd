extends RefCounted
const ZONES=["Garden homes","Apartments","High rises","Mixed use","Commercial","Downtown","Workshops","Heavy industry","Agriculture","Logistics","Government","Education","Healthcare","Recreation","Protected land"]
# Each district contains 25 four-by-four blocks. Values below represent the
# resulting capacity of one fully serviced block, in millions of people.
const HOMES=[4,12,32,16,0,6,0,0,0,0,0,0,0,0,0]
const JOBS=[.5,1,2,7,12,16,8,12,2,6,4,5,4,1,0]
const COST=[2200,5500,12800,8400,4300,7800,3500,8000,2400,3600,2800,3200,4100,1300,700]
const POLICIES=["Income insurance","Circular works","Water conservation","Emergency meals","Freight priority","Credit guarantees"]
const PROGRAMS=["Agriculture","Treasury","Housing","Transportation","Industry","Energy","Environment","Healthcare","Education","Emergency management"]

static func policy(r,name:String)->bool:
	return r.get("programs",{}).get(name,false)

static func toggle(r,name:String,enabled:bool):
	if name not in POLICIES:return
	if not r.has("programs"):r.programs={}
	r.programs[name]=enabled

static func develop(sim,r,index:int,kind:int,commit:bool)->String:
	if kind<0 or kind>=ZONES.size() or index<0 or index>=25:return "Invalid block."
	var blocks=r.get("district",{})
	var old=blocks.get(str(index),{})
	if old.get("zone",-1)==kind:return "Already zoned."
	if old.get("ready",0)>sim.day:return "Construction in progress."
	var price=COST[kind]+(18000 if blocks.is_empty() else 0)+(600 if not old.is_empty() else 0)
	var concrete=COST[kind]*5.0
	var steel=COST[kind]*.5
	if sim.cash<price or r.inventory.concrete<concrete or r.inventory.steel<steel:return "Need $%dM, %.0f t concrete and %.0f t steel."%[price,concrete,steel]
	var previous=old.get("zone",14)
	var delta=HOMES[kind]-HOMES[previous]
	if delta<0 and r.stats.housing+delta*1e6<r.pop:return "Replace occupied housing before rezoning."
	if not commit:return "Zone %s • $%dM • %+.0fM homes • %+.1fM jobs • 180 days"%[ZONES[kind],price,delta,JOBS[kind]-JOBS[previous]]
	sim.post("Construction assets","Cash",price,ZONES[kind]+" • district expansion")
	r.inventory.concrete-=concrete
	r.inventory.steel-=steel
	blocks[str(index)]={"zone":kind,"previous":previous,"ready":sim.day+180}
	r.district=blocks
	return "District work funded."

static func capacity(r,day:int)->Dictionary:
	var a={"homes":0.0,"jobs":0.0,"power":0.0,"freight":0.0,"farm":0.0,"care":0.0,"school":0.0,"green":0.0}
	for b in r.get("district",{}).values():
		var k=b.zone if day>=b.ready else b.previous
		a.homes+=HOMES[k]*1e6
		a.jobs+=JOBS[k]*1e6
		a.power+=JOBS[k]*140
		match k:
			9:a.freight+=50000
			8:a.farm+=12000000
			12:a.care+=1e7
			11:a.school+=1e7
			13,14:a.green+=1
	return a

static func plan(sim,step:int,strategy:String):
	if step%30!=1:return
	var st=sim.outlook.civic.state
	var proactive=strategy=="Resilience"
	if st.has("labs") and st.labs.branch<0 and sim.cash>50000:
		for i in [0,3,6,5,7,8,9,1,2,4,10,11]:
			if st.levels[i]>st.labs.levels[i]:
				st.labs.branch=i
				break
	for r in sim.regions:
		if r.pop<1000000:continue
		if r.stats.poverty>.028 or proactive:toggle(r,"Income insurance",true)
		if r.private.credit<.7:toggle(r,"Credit guarantees",true)
		if r.stats.food<.995:toggle(r,"Emergency meals",true)
		if r.stats.get("waste_pressure",0)>.04 or proactive:toggle(r,"Circular works",true)
		if r.aquifer<r.aquifer_capacity*.35 or proactive:toggle(r,"Water conservation",true)
		if r.stats.food<.999 or proactive:toggle(r,"Freight priority",true)
		if st.target>=12e9 and sim.cash>50000 and r.stats.housing<maxf(r.pop*1.08,st.target/8*1.05):
			var blocks=r.get("district",{})
			if blocks.size()<25 and not blocks.values().any(func(b):return b.ready>sim.day):
				for n in range(25):
					if not blocks.has(str(n)):
						develop(sim,r,n,2,true)
						break

static func circular(sim,r,power:float,water:float):
	if not policy(r,"Circular works"):return
	var budget=minf(r.pop*.00065*power*water,maxf(0,sim.cash-500)*1e6/95)
	var mass=0.0
	for g in ["e_waste","tailings","solid_waste","biowaste","residue"]:
		var used=minf(r.inventory[g],budget)
		if used<=0:continue
		var product="steel" if g=="e_waste" else "fertilizer" if g=="biowaste" else "concrete" if g=="tailings" else "aggregate"
		r.inventory[g]-=used
		r.inventory[product]+=used*.65
		r.inventory.rubble+=used*.35
		budget-=used
		mass+=used
	if mass>0:
		sim.post("Waste expense","Cash",mass*95/1e6,"Circular works • sorting and reprocessing")
		r.circular_mass=r.get("circular_mass",0)+mass

static func relief(sim,r,poverty:float,access:float)->float:
	if not policy(r,"Income insurance") or poverty<=.025:return poverty
	var cost=minf(maxf(0,sim.cash-100),r.pop*poverty*4/1e6)
	if cost<=.00001:return poverty
	sim.post("Income insurance","Cash",cost,"Temporary wage replacement")
	r.private.reserves+=cost
	r.private.household+=cost
	r.relief=r.get("relief",0)+cost
	return maxf(.02,poverty-cost*1e6/maxf(1,r.pop)*.12*access)

static func households(sim,r):
	if not r.has("families"):
		r.families=[]
		for n in range(12):
			r.families.append({"id":r.id*100+n,"born":sim.day-365*(19+(n*7+r.id)%53),"savings":1500+n*500,"moves":0,"history":[]})
	for f in r.families:
		var age=int((sim.day-f.born)/365)
		var job=(f.id*19+int(sim.day/365))%100<100*r.stats.employment and age<67
		if age>=90:
			f.born=sim.day-18*365
			f.moves+=1
			age=18
			job=false
		var pay=(1800+75*(f.id%12))*r.wealth if job else 850*r.pension_coverage if age>=67 else 0
		var rent=620*r.land_index
		f.savings+=pay-rent-380*r.stats.price
		f.age=age;f.pay=pay;f.rent=rent;f.employed=job
		f.travel=r.get("journey",{}).get("mean_minutes",0)
		f.history.append([sim.day,roundi(f.savings),roundi(r.stats.calories)])
		if f.history.size()>12:f.history.pop_front()

static func service(sim,r,mode:String,a:Vector2i,b:Vector2i,interval:int)->String:
	if mode not in ["bus","metro","rail","ship","air"] or interval not in [10,20,30,60]:return "Invalid schedule."
	if a==b:return "Select two different stops."
	var allowed={"bus":["bus","intermodal_terminal"],"metro":["metro"],"rail":["metro","intermodal_terminal"],"ship":["port"],"air":["airport","intermodal_terminal"]}
	for point in [a,b]:
		var stop=sim.get_tile(r.id,point)
		if not stop.get("id","") in allowed[mode] or stop.remaining>0:return "Choose two operating "+mode+" terminals."
	if sim.cash<120:return "Need $120M."
	if not r.has("lines"):r.lines={}
	sim.post("Construction assets","Cash",120,"Scheduled "+mode+" fleet")
	r.lines[mode]={"a":sim.key(a),"b":sim.key(b),"minutes":interval,"active":true,"allowed":allowed[mode]}
	return "Scheduled "+mode+" every %d minutes."%interval

static func operate(sim,r):
	for mode in r.get("lines",{}):
		var line=r.lines[mode]
		var cost=6.0/line.minutes
		line.active=sim.cash>=cost
		for key in [line.a,line.b]:
			var t=r.tiles.get(key,{})
			if t.get("id","") not in line.allowed or t.remaining>0:line.active=false
		if line.active:sim.post("Transit operations","Cash",cost,"Scheduled "+mode)

const LABS=["Crop resilience","Cold chain","Generation","Hydrology","Materials","Transit","Reclamation","Medicine","Teaching","Engineering","Computation","Orbital systems"]
const METHODS=["Survey","Sensor network","Field trial","Prototype","Process control","Automation","Resilience trial","Regional rollout","Integration","Certification"]
static func research(sim,st):
	if not st.has("labs"):st.labs={"levels":[0,0,0,0,0,0,0,0,0,0,0,0],"days":0,"branch":-1}
	var lab=st.labs
	var i=lab.branch
	if i<0 or lab.levels[i]>=10 or st.levels[i]<=lab.levels[i] or sim.cash<8:return
	sim.post("Research expense","Cash",8,"Field research • "+LABS[i])
	lab.days+=1
	if lab.days>=180*(lab.levels[i]+1):
		sim.outlook.civic.journal(sim.day,LABS[i]+" • "+METHODS[lab.levels[i]])
		lab.levels[i]+=1
		lab.days=0
		if lab.levels[i]==10:lab.branch=-1
