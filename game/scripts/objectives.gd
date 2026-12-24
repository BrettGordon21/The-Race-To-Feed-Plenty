extends RefCounted
const RULES=["population","food","water","power","poverty","waste"]
static func reset(sim):
	sim.outlook.civic.state.review={"from":sim.day,"inherited":sim.extended_goal_days,"days":0,"missed":0,"first":-1,"streak":0,"best":0,"outage":0,"worst_outage":0,"last_recovery":-1,"counts":[0,0,0,0,0,0],"current":[],"regions":{}}

static func reasons(s:Dictionary)->Array:
	var result=[]
	if roundi(s.pop)<8000000000:result.append(0)
	if s.food<.999:result.append(1)
	if s.water<.999:result.append(2)
	if s.power<.999:result.append(3)
	if s.poverty>=.03:result.append(4)
	if s.get("waste_pressure",1)>=.1:result.append(5)
	return result

static func observe(sim)->Array:
	var st=sim.outlook.civic.state
	if not st.has("review"):
		reset(sim)
		st.review.from=sim.day-1
	var a=st.review
	var bad=reasons(sim.stats)
	a.current=bad
	a.days+=1
	if bad.is_empty():
		if a.first<0:a.first=sim.day
		if a.outage>0:a.last_recovery=sim.day
		a.outage=0
		a.streak+=1
		a.best=maxi(a.best,a.streak)
	else:
		a.streak=0
		a.missed+=1
		a.outage+=1
		a.worst_outage=maxi(a.outage,a.worst_outage)
		for n in bad:
			a.counts[n]+=1
			if n==0:continue
			var key=RULES[n]
			for r in sim.regions:
				var value=r.stats.get("waste_pressure" if n==5 else key,0)
				if (value<.999 if n<4 else value>=(.03 if n==4 else .1)):
					var tag=str(r.id)+"/"+key
					a.regions[tag]=a.regions.get(tag,0)+1
	return bad

static func campaign(sim):
	var c=sim.scenario_data
	if c.is_empty() or sim.scenario_result!="" or sim.day>sim.scenario_until:return
	var value=sim.scenario_value()
	if c.goal=="pop":value=roundi(value)
	var ok=value<=c.threshold if c.goal in ["green","waste"] else value>=c.threshold
	var mode=c.get("mode","deadline")
	if mode=="average":
		c.sum=c.get("sum",0.0)+value
		c.samples=c.get("samples",0)+1
		ok=c.sum/c.samples>=c.threshold
	if mode=="hold":
		c.streak=c.get("streak",0)+1 if ok else 0
		ok=c.streak>=c.hold_days
	if sim.day==sim.scenario_until or (mode=="reach" and ok):
		sim.scenario_result="SUCCESS" if ok else "OBJECTIVE MISSED"
		c.resolved=sim.day
		sim.notice(sim.scenario_result+" — "+c.name)
