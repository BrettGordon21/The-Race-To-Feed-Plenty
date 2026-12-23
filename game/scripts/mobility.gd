class_name MobilityPlanner
extends RefCounted
## Macro-scale daily origin-to-hub assignment. One cell is a regional district;
## this is an access/capacity diagnostic, not a simulated individual vehicle journey.
const W=20
func distances(sim:Civilization,i:int,origin:Vector2i)->PackedInt32Array:
	var dist=PackedInt32Array()
	dist.resize(W*W);dist.fill(-1)
	var queue:Array[Vector2i]=[origin]
	dist[origin.y*W+origin.x]=0
	var cursor=0
	while cursor<queue.size():
		var p=queue[cursor];cursor+=1
		for delta in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
			var q=p+delta
			if q.x<0 or q.x>=W or q.y<0 or q.y>=W:continue
			var index=q.y*W+q.x
			if dist[index]>=0 or sim.terrain(i,q)!="land":continue
			dist[index]=dist[p.y*W+p.x]+1
			queue.append(q)
	return dist

func analyze(sim:Civilization,i:int)->Dictionary:
	var r=sim.regions[i]
	var hubs=[]
	var homes=[]
	var home_total=0.0
	for k in r.tiles:
		var t=r.tiles[k]
		if t.remaining>0 and not t.get("upgrade_pending",false):continue
		var d=sim.catalog[t.id]
		var p=sim.coords(k)
		var housing=float(d.get("housing",0))*t.level*t.condition
		if housing>0:
			homes.append({"p":p,"housing":housing});home_total+=housing
		var trips=float(d.get("passengers",0))*t.level*t.condition*float(r.stats.power)
		if t.id=="road":trips=400000*t.level*t.condition
		if trips>0:
			hubs.append({"p":p,"id":t.id,"capacity":trips,"remaining":trips,"dist":distances(sim,i,p),"served":0.0})
	var demand=float(r.pop)*.75
	var served=0.0
	var total_distance=0.0
	var modes={"metro":0.0,"bus":0.0,"road":0.0,"airport":0.0}
	var no_access=0.0
	for home in homes:
		var pending=demand*home.housing/maxf(1,home_total)
		var idx=home.p.y*W+home.p.x
		var options=[]
		for hub in hubs:
			var d=hub.dist[idx]
			if d<0 or d>8:continue
			options.append({"hub":hub,"distance":d})
		options.sort_custom(func(a,b):return a.distance<b.distance)
		if options.is_empty():no_access+=pending
		for option in options:
			if pending<=0:break
			var hub=option.hub
			var n=minf(pending,float(hub.remaining))
			hub.remaining-=n
			hub.served+=n
			pending-=n;served+=n;total_distance+=n*option.distance
			modes[hub.id]=float(modes.get(hub.id,0))+n
	return {"demand":demand,"served":served,"unserved":maxf(0,demand-served),"no_access":no_access,"mean_district_distance":total_distance/maxf(1,served),"hubs":hubs,"modes":modes}
