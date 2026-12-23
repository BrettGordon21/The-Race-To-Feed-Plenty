class_name UtilityNetwork
extends RefCounted
const LINKS=[[0,1],[0,6],[1,2],[1,4],[2,3],[3,4],[3,5],[4,5],[4,7],[5,6],[6,7]]
var routes:Array=[]
func _init():
	for i in range(8):
		for j in range(8):
			routes.append(find_route(i,j))
func find_route(src:int,dst:int)->Array:
	if src==dst:return [src]
	var seen={src:true}
	var queue=[[src]]
	while not queue.is_empty():
		var path=queue.pop_front()
		var last=path[-1]
		for e in LINKS:
			var next=-1
			if e[0]==last:next=e[1]
			elif e[1]==last:next=e[0]
			if next<0 or seen.has(next):continue
			var added=path.duplicate();added.append(next);seen[next]=true
			if next==dst:return added
			queue.append(added)
	return []
func route(src:int,dst:int)->Array:
	return routes[src*8+dst]
func feasible_route(src:int,dst:int,cap:Array)->Array:
	var direct=route(src,dst)
	var allowed=true
	for n in direct:
		if cap[n]<=.000001:allowed=false;break
	if allowed:return direct
	var seen={src:true}
	var queue=[[src]]
	while not queue.is_empty():
		var path=queue.pop_front()
		var last=path[-1]
		for e in LINKS:
			var next=-1
			if e[0]==last:next=e[1]
			elif e[1]==last:next=e[0]
			if next<0 or seen.has(next) or cap[next]<=.000001:continue
			var added=path.duplicate();added.append(next);seen[next]=true
			if next==dst:return added
			queue.append(added)
	return []
func share(states:Array,supply_key:String,need_key:String,cap_key:String,loss_per_hop:float,reserve_key:String="",rotation:int=0)->Dictionary:
	var sent=0.0
	var received=0.0
	var cap=[]
	for v in states:cap.append(float(v.get(cap_key,0)))
	# Essential daily flow first; reserve filling shares the same residual route capacity.
	for phase in range(1 if reserve_key=="" else 2):
		for offset in range(states.size()):
			var dst=(offset+rotation)%states.size()
			var desired=float(states[dst][need_key])+(float(states[dst].get(reserve_key,0)) if phase==1 else 0.0)
			var missing=maxf(0,desired-float(states[dst][supply_key]))
			if missing<.000001:continue
			for src in range(states.size()):
				if src==dst or missing<.000001:continue
				var own=float(states[src][need_key])+(float(states[src].get(reserve_key,0)) if phase==1 else 0.0)
				var excess=maxf(0,float(states[src][supply_key])-own)
				if excess<.000001:continue
				# Try all available routes via residual capacity; never invent supply.
				for attempt in range(3):
					var path=feasible_route(src,dst,cap)
					if path.is_empty():break
					var limit=excess
					for idx in path:limit=minf(limit,cap[idx])
					var efficiency=pow(1-loss_per_hop,path.size()-1)
					var shipped=minf(limit,missing/maxf(.001,efficiency))
					if shipped<=0:break
					for idx in path:cap[idx]-=shipped
					var delivered=shipped*efficiency
					states[src][supply_key]-=shipped
					states[dst][supply_key]+=delivered
					missing-=delivered;excess-=shipped
					sent+=shipped;received+=delivered
					if missing<=.000001 or excess<=.000001:break
	return {"sent":sent,"received":received,"loss":sent-received}
