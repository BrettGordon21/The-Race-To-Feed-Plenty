class_name TrafficLab
extends RefCounted
## Finite representative trips: pedestrians use parcel-edge sidewalks, drivers
## use road-connected parcels, transit uses separate routes between real stops.
const ROAD={"road":true,"bus":true,"freight":true,"port":true,"airport":true,"intermodal_terminal":true}
const RAIL={"metro":true,"freight":true,"intermodal_terminal":true}

var restrictions={}
func allows(sim,k,q,mode):
	if mode not in ["car","bus","truck"]:return true
	for key in [k,q]:
		var kind=restrictions.get(key,0)
		if kind in [15,16] or (kind==14 and mode!="bus"):return false
		if kind in [17,18]:
			var d=sim.coords(q)-sim.coords(k)
			if (d.x+d.y>0)!=(kind==17):return false
	return true

func find_path(sim:Civilization,nodes:Dictionary,src:String,dst:String,mode:String="walk")->Array:
	var queue=[src];var previous={src:""};var head=0
	while head<queue.size():
		var k=queue[head];head+=1
		if k==dst:
			var path=[k]
			while previous[k]!="":
				k=previous[k];path.push_front(k)
			return path
		for q in sim.neighbor_keys.get(k,[]):
			if not nodes.has(q) or previous.has(q) or not allows(sim,k,q,mode):continue
			# A facility or home can be an origin/destination, but a vehicle
			# cannot use an unrelated building as a through-road.
			if q!=dst and mode in ["car","bus","truck"] and not ROAD.has(nodes[q]):continue
			if q!=dst and mode=="metro" and not RAIL.has(nodes[q]):continue
			# No direct car passage between adjacent buildings unless at least
			# one of the two parcels is actual road-capable infrastructure.
			if mode in ["car","bus","truck"] and not (ROAD.has(nodes[k]) or ROAD.has(nodes[q])):continue
			if mode=="metro" and not (RAIL.has(nodes[k]) and RAIL.has(nodes[q])):continue
			previous[q]=k;queue.append(q)
	return []

# A bounded BFS finds all nearby stops in one pass, rather than performing
# a full graph search for every station and every representative agent.
func nearby_stops(sim:Civilization,nodes:Dictionary,source:String,mode:String)->Array:
	var queue=[source];var prev={source:""};var depth={source:0};var head=0;var result=[]
	while head<queue.size() and result.size()<5:
		var k=queue[head];head+=1
		if nodes[k]==mode:
			var path=[k];var back=k
			while prev[back]!="":
				back=prev[back];path.push_front(back)
			result.append(path)
		if depth[k]>=6:continue
		for q in sim.neighbor_keys.get(k,[]):
			if not nodes.has(q) or prev.has(q):continue
			prev[q]=k;depth[q]=depth[k]+1;queue.append(q)
	return result

func multi_trip(sim:Civilization,nodes:Dictionary,src:String,dst:String,_hubs:Array,mode:String)->Dictionary:
	var first_stops=nearby_stops(sim,nodes,src,mode)
	var last_stops=nearby_stops(sim,nodes,dst,mode)
	for path in last_stops:path.reverse()
	var best=[];var labels=[];var best_len=10000
	for a in first_stops:
		for b in last_stops:
			if a[-1]==b[0]:continue
			var middle=find_path(sim,nodes,a[-1],b[0],mode)
			if middle.size()<2:continue
			var length=a.size()+middle.size()+b.size()-2
			if length>=best_len:continue
			best_len=length;best=a+middle.slice(1)+b.slice(1)
			labels=[]
			for n in range(a.size()-1):labels.append("walk")
			for n in range(middle.size()-1):labels.append(mode)
			for n in range(b.size()-1):labels.append("walk")
	return {"path":best,"edge_modes":labels}

func slots(sim,r,x:String,y:String,mode:String)->int:
	if mode=="walk":return 10
	if mode=="metro":return 7
	var limit=INF
	for key in [x,y]:
		var tile=r.tiles[key]
		if tile.id!="road":continue
		var kind=sim.Roads.profile(tile)
		var factor=sim.Roads.FREIGHT[kind] if mode=="truck" else sim.Roads.TRIPS[kind]
		limit=minf(limit,factor*tile.condition*tile.level)
	return 5 if is_inf(limit) else maxi(2,roundi(5*limit))

func solve(sim:Civilization,index:int,count:int=180,closures:Array=[])->Dictionary:
	var region=sim.regions[index]
	restrictions.clear()
	var homes=[];var jobs=[];var industry=[];var hubs=[];var nodes={}
	for k in region.tiles:
		if k in closures:continue
		var t=region.tiles[k]
		if t.remaining>0 and not t.get("upgrade_pending",false):continue
		var d=sim.catalog[t.id]
		nodes[k]=t.id
		if t.id=="road":restrictions[k]=sim.Roads.profile(t)
		if d.get("housing",0)>0:homes.append(k)
		if d.jobs>1000 and d.get("housing",0)==0:jobs.append(k)
		if d.category in ["Food","Manufacturing","Extraction","Recovery"]:industry.append(k)
		if t.id in ["freight","port","metro","bus","airport","intermodal_terminal"]:hubs.append(k)
	var agents=[];var queues={};var arrivals=0;var total_steps=0;var waits=0
	var signal_waits=0;var schedule_waits=0;var switches=0;var signals={}
	var modes={}
	for m in ["walk","car","bus","metro","truck"]:modes[m]={"requested":0,"arrived":0,"waits":0,"blocked":0}
	if homes.is_empty() or jobs.is_empty():return {"agents":[],"arrivals":0,"blocked":count,"edges":{},"mean_ticks":0,"modes":modes,"wait_ticks":0}
	for n in range(count):
		var mode=["walk","car","bus","metro","truck"][n%5]
		var start=homes[n%homes.size()]
		var end=jobs[(n*13+7)%jobs.size()]
		if mode=="truck" and not industry.is_empty() and not hubs.is_empty():
			start=industry[n%industry.size()];end=hubs[(n*3+1)%hubs.size()]
		modes[mode].requested+=1
		var path=[];var segments=[]
		if mode in ["bus","metro"]:
			var trip=multi_trip(sim,nodes,start,end,hubs,mode)
			path=trip.path;segments=trip.edge_modes
		else:
			path=find_path(sim,nodes,start,end,mode)
			for j in range(maxi(0,path.size()-1)):segments.append(mode)
		if path.is_empty():modes[mode].blocked+=1;continue
		agents.append({"id":n,"path":path,"edge_modes":segments,"position":0,"wait":0,"arrived":false,"mode":mode})
	for tick in range(100):
		var used={};var demand={}
		# Observe queued road vehicles at actual junctions. Change the green axis
		# only after a minimum phase, alternating ties to prevent starvation.
		for a in agents:
			if a.arrived or a.position>=a.path.size()-1:continue
			var leg=a.edge_modes[a.position];var x=a.path[a.position];var y=a.path[a.position+1]
			if leg not in ["car","bus","truck"] or not ROAD.has(nodes[x]):continue
			var roads=0
			for q in sim.neighbor_keys.get(x,[]):
				if ROAD.has(nodes.get(q,"")):roads+=1
			if roads<3:continue
			if not demand.has(x):demand[x]=[0,0]
			var axis=0 if sim.coords(x).x!=sim.coords(y).x else 1
			demand[x][axis]+=1+mini(8,int(a.wait))
		for x in demand:
			if not signals.has(x):signals[x]={"axis":tick%2,"since":tick}
			var sig=signals[x];var other=1-int(sig.axis)
			if tick-int(sig.since)>=2 and (demand[x][other]>demand[x][sig.axis] or (tick-int(sig.since)>=6 and demand[x][other]>0)):
				sig.axis=other;sig.since=tick;switches+=1
		for a in agents:
			if a.arrived:continue
			var path=a.path
			if a.position>=path.size()-1:
				a.arrived=true;arrivals+=1;total_steps+=tick;modes[a.mode].arrived+=1;continue
			var x=path[a.position];var y=path[a.position+1]
			var leg=a.edge_modes[a.position]
			var boarding=leg in ["bus","metro"] and (a.position==0 or a.edge_modes[a.position-1]=="walk")
			var timetable=region.get("lines",{}).get(leg,{})
			var interval=maxi(1,roundi(timetable.minutes/10.0)) if timetable.get("active",false) else 4 if leg=="bus" else 3
			if boarding and tick%interval!=0:
				a.wait+=1;waits+=1;schedule_waits+=1;modes[a.mode].waits+=1;continue
			if signals.has(x) and leg in ["car","bus","truck"]:
				var axis=0 if sim.coords(x).x!=sim.coords(y).x else 1
				if axis!=int(signals[x].axis):
					a.wait+=1;waits+=1;signal_waits+=1;modes[a.mode].waits+=1;continue
			# Directional capacity uses the narrower approach. Buses and trucks use two slots.
			# Pedestrian and rail paths have independent finite queues.
			var corridor=x+">"+y+(":rail" if leg=="metro" else ":walk" if leg=="walk" else ":road")
			var capacity=slots(sim,region,x,y,leg)
			var units=2 if leg in ["truck","bus"] else 1
			if int(used.get(corridor,0))+units>capacity:
				a.wait+=1;waits+=1;modes[a.mode].waits+=1;continue
			used[corridor]=int(used.get(corridor,0))+units;queues[corridor]=int(queues.get(corridor,0))+units;a.position+=1
	for a in agents:
		if not a.arrived:modes[a.mode].blocked+=1
	return {"agents":agents,"arrivals":arrivals,"blocked":count-arrivals,"edges":queues,"mean_ticks":float(total_steps)/maxi(1,arrivals),"modes":modes,"wait_ticks":waits,"signal_wait_ticks":signal_waits,"schedule_wait_ticks":schedule_waits,"signal_switches":switches}
