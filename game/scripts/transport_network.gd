extends RefCounted
## Monthly representative daily passenger flows. No cargo tonnes are reclassified as passengers.
## Every allocation consumes finite infrastructure capacity; passenger queues aren't freight.
const MODES=["walk","car","bus","metro","rail","air","ship"]
const MINUTES={"walk":19.0,"car":29.0,"bus":36.0,"metro":31.0,"rail":110.0,"air":155.0,"ship":190.0}

func cap_for(sim,r:Dictionary)->Dictionary:
	var cap={"walk":0.0,"car":0.0,"bus":0.0,"metro":0.0,"rail":0.0,"air":0.0,"ship":0.0}
	var i=int(r.id)
	var power=float(r.stats.get("power",0))
	var access=clampf(float(r.get("mobility_access",0)),0,1)
	var pop=float(r.pop)
	# Dedicated terminal passenger capacities (persons/day), separate from cargo.
	if sim.cache.size()==8 and sim.cache[i]!=null:
		for t in sim.cache[i].sites:
			var d=sim.catalog[t.id]
			var effective=float(t.effective)
			match str(t.id):
				"road":
					cap.car+=float(sim.cache[i].get("road_trips",400000*effective))
				"bus":
					cap.bus+=float(d.passengers)*minf(effective,float(t.activity)*float(t.level))
				"metro":
					var available=float(d.passengers)*effective*power
					cap.metro+=available*.96
					cap.rail+=available*.04
				"airport":
					cap.air+=float(d.passengers)*minf(effective,float(t.activity)*float(t.level))
				"port":
					cap.ship+=150000*effective*power
				"intermodal_terminal":
					# Rail/road access remains operable even if aviation fuel is absent.
					cap.car+=350000*effective
					cap.rail+=250000*effective*power
					var fueled=minf(effective,float(t.activity)*float(t.level))
					cap.air+=400000*fueled
					cap.bus+=350000*fueled
	# Dense developed districts contain their own local pedestrian connections;
	# the housing/access proxy is a bounded aggregate sidewalk carrying capacity.
	for mode in r.get("lines",{}):
		var line=r.lines[mode]
		if line.active:cap[mode]*=1.0+3.0/line.minutes
	cap.walk=minf(pop*.15,float(r.stats.housing)*.12*access+cap.car*.40)
	cap.car*=access
	cap.bus*=access
	cap.metro*=access
	cap.rail*=access
	return cap

# Scheduled service units are representative departures across facilities, not a single
# runway/train track. Rounding downward reserves capacity for boarding/turnaround.
const SEATS={"bus":72.0,"metro":1200.0,"rail":680.0,"air":168.0,"ship":420.0}
const OPERATING_HOURS={"bus":20.0,"metro":20.0,"rail":18.0,"air":18.0,"ship":16.0}
func scheduled_caps(cap:Dictionary)->Dictionary:
	for mode in SEATS:
		var seats=float(SEATS[mode])
		if float(cap[mode])>=seats:cap[mode]=floorf(float(cap[mode])/seats)*seats
	return cap
func timetable(row:Dictionary)->Dictionary:
	var schedule={}
	for mode in SEATS:
		var seats=float(SEATS[mode]);var capacity=float(row.capacity[mode]);var boarded=float(row.modes[mode]);var arrivals=float(row.arrivals[mode])
		var departures=ceili(boarded/seats);var inbound=ceili(arrivals/seats)
		var slots=ceili(capacity/seats)
		var utilization=clampf((boarded+arrivals)/maxf(1,capacity),0,1)
		var dwell=3.0 if mode in ["bus","metro"] else 14.0 if mode=="rail" else 38.0 if mode=="air" else 28.0
		schedule[mode]={"seats_per_service":seats,"capacity_slots":slots,"departures":departures,"arrival_services":inbound,"operating_hours":OPERATING_HOURS[mode],"load_factor":boarded/maxf(1,departures*seats),"terminal_utilization":utilization,"queue_minutes":dwell*(.25+.75*utilization*utilization) if boarded>0 else 0.0}
	return schedule

# Optional native batch. A malformed/nonfinite/mismatched reply cannot alter
# the state; the deterministic Godot reference always remains available.
func local_passengers(demand:float,cap:Dictionary)->Array:
	var pending=demand
	var walk=minf(pending,minf(float(cap.walk),demand*.12));pending-=walk
	var bus=minf(pending,minf(demand*.18,minf(float(cap.bus),float(cap.car)*8)));pending-=bus
	var road=float(cap.car)-bus/8
	var car=minf(pending,minf(demand*.08,road*.35));pending-=car;road-=car
	var metro=minf(pending,float(cap.metro));pending-=metro
	var extra=minf(pending,road);car+=extra;pending-=extra;road-=extra
	return [walk,metro,bus,car,demand-pending,road]

func native_batch(sim,rows:Array,caps:Array,reference:Array)->Array:
	if sim.rust_path.is_empty() or not FileAccess.file_exists(sim.rust_path):return reference
	var args=PackedStringArray(["transport"])
	for i in range(rows.size()):
		args.append(",".join(PackedStringArray([str(rows[i].local_requested),str(caps[i].walk),str(caps[i].metro),str(caps[i].bus),str(caps[i].car)])))
	var out=[]
	if OS.execute(sim.rust_path,args,out,true)!=0 or out.is_empty():
		sim.transport_native_status="Native transport unavailable; Godot fallback"
		return reference
	var lines=str(out[0]).strip_edges().split("\n")
	if lines.size()!=reference.size():
		sim.transport_native_status="Native transport reply invalid; Godot fallback"
		return reference
	var result=[]
	for i in range(lines.size()):
		var fields=lines[i].strip_edges().split(",");var row=[]
		if fields.size()!=6:return reference
		for j in range(6):
			if not fields[j].is_valid_float():return reference
			var value=float(fields[j]);var expected=float(reference[i][j])
			if not is_finite(value) or value<0 or absf(value-expected)>maxf(.00001,absf(expected)*1e-10):
				sim.transport_native_status="Native transport mismatch; Godot fallback"
				return reference
			row.append(value)
		result.append(row)
	sim.transport_native_status="Rust passenger allocation cross-checked on day "+str(sim.day)
	return result

func solve(sim):
	var remaining=[];var caps=[];var rows=[]
	for r in sim.regions:
		var cap=scheduled_caps(cap_for(sim,r))
		caps.append(cap.duplicate())
		remaining.append(cap)
		var flows={};var accepted={}
		for m in MODES:flows[m]=0.0;accepted[m]=0.0
		rows.append({"local_requested":float(r.pop)*.75,"local_served":0.0,"external_requested":float(r.pop)*.003,"external_served":0.0,"external_arrivals":0.0,"modes":flows,"arrivals":accepted,"route_minutes":0.0,"travel_cost_m":0.0,"mean_minutes":0.0})
	# Walking and transit first, then shared road space. Eight bus passengers use
	# one modeled road slot; commercial freight has its own established capacity.
	var allocations=[]
	for i in range(8):allocations.append(local_passengers(float(rows[i].local_requested),caps[i]))
	allocations=native_batch(sim,rows,caps,allocations)
	for i in range(8):
		var row=rows[i];var cap=remaining[i];var result=allocations[i]
		row.modes.walk=result[0];cap.walk-=result[0]
		row.modes.metro=result[1];cap.metro-=result[1]
		row.modes.bus=result[2];cap.bus-=result[2]
		row.modes.car=result[3];cap.car=result[5]
		row.local_served=result[4]
	# Model interregional OD demand; each departure uses origin and arrival capacity.
	# Rotate origin priority once per month so small regions do not always wait last.
	var links=[]
	for offset in range(8):
		var i=(int(sim.day/30)+offset)%8
		var origin=sim.regions[i]
		var dest_total=0.0
		for j in range(8):
			if i!=j:dest_total+=float(sim.regions[j].pop)
		for j in range(8):
			if i==j:continue
			var destination=sim.regions[j]
			var requested=float(rows[i].external_requested)*float(destination.pop)/maxf(1,dest_total)
			var pending=requested;var route=sim.network.route(i,j)
			var coastal=float(sim.geography[i].coastal)>=.6 and float(sim.geography[j].coastal)>=.6
			var modes=["ship","rail","air"] if coastal else (["rail","air"] if route.size()<=3 else ["air","rail"])
			for m in modes:
				if pending<=.00001:break
				if m=="rail" and (route.is_empty() or route.size()>4):continue
				if m=="ship" and (float(sim.geography[i].coastal)<.6 or float(sim.geography[j].coastal)<.6):continue
				var moved=minf(pending,minf(float(remaining[i][m]),float(remaining[j][m])))
				if m=="rail":
					for n in route:moved=minf(moved,float(remaining[n][m]))
				if moved<=0:continue
				if m=="rail":
					for n in route:remaining[n][m]-=moved
				else:remaining[i][m]-=moved;remaining[j][m]-=moved
				rows[i].modes[m]+=moved;rows[i].external_served+=moved
				rows[j].arrivals[m]+=moved;rows[j].external_arrivals+=moved
				pending-=moved
				links.append({"from":i,"to":j,"mode":m,"passengers":moved,"district_hops":maxi(1,route.size()-1)})
	for i in range(8):
		var row=rows[i]
		var total=float(row.local_served)+float(row.external_served)
		row.capacity=caps[i]
		var schedule=timetable(row)
		row.schedule=schedule
		var road_used=float(row.modes.car)+float(row.modes.bus)/8
		var road_load=clampf(road_used/maxf(1,float(caps[i].car)),0,1)
		row.road_utilization=road_load
		row.traffic_delay_minutes=29*.65*pow(road_load,4)
		row.signal_policy="Demand-responsive phases"
		for m in MODES:
			var trips=float(row.modes[m])
			var utilization=clampf((trips+float(row.arrivals[m]))/maxf(1,float(caps[i][m])),0,1)
			var time=float(MINUTES[m])*(1+.55*pow(utilization,3))
			if m in ["car","bus"]:time+=float(row.traffic_delay_minutes)
			if schedule.has(m):time+=float(schedule[m].queue_minutes)
			row.route_minutes+=trips*time
			# Relative illustrative travel costs per journey; firm purchases are
			# paid only through the ordinary household-to-business market below.
			row.travel_cost_m+=trips*({"walk":0.0,"car":3.5,"bus":1.25,"metro":1.6,"rail":15.0,"air":60.0,"ship":21.0}[m])/1000000
		row.mean_minutes=row.route_minutes/maxf(1,total)
		row.blocked=maxf(0,row.local_requested+row.external_requested-total)
		row.coverage=clampf(row.local_served/maxf(1,row.local_requested),0,1)
		row.capacity=caps[i];row.remaining=remaining[i];row.day=sim.day
		# Daily cargo statistics are kept separate, not counted as passenger traffic.
		row.cargo_imports=float(sim.regions[i].imports)
		row.cargo_exports=float(sim.regions[i].exports)
		sim.regions[i].journey=row
	return {"day":sim.day,"links":links,"requested":rows.reduce(func(a,b):return a+b.local_requested+b.external_requested,0.0),"served":rows.reduce(func(a,b):return a+b.local_served+b.external_served,0.0),"rows":rows}

func invariant(r:Dictionary)->bool:
	if not r.has("journey") or r.journey.is_empty():return true
	var q=r.journey
	var total=float(q.local_served)+float(q.external_served)
	var modes=0.0
	for m in MODES:
		modes+=float(q.modes[m])
		if not is_finite(float(q.modes[m])) or float(q.modes[m])<-.001 or float(q.modes[m])>float(q.capacity[m])+.001:return false
		if float(q.remaining[m])<-.001 or not is_finite(float(q.remaining[m])):return false
		if q.get("schedule",{}).has(m):
			var sc=q.schedule[m]
			if float(q.modes[m])>float(sc.departures)*float(sc.seats_per_service)+.001:return false
			if int(sc.departures)>int(sc.capacity_slots) or int(sc.arrival_services)>int(sc.capacity_slots):return false
	return absf(total-modes)<=maxf(.001,total*1e-9) and absf(float(q.local_requested)+float(q.external_requested)-total-float(q.blocked))<=maxf(.001,total*1e-9)

func world_invariant(sim)->bool:
	var snapshot=sim.transport_snapshot
	if snapshot.is_empty():return true
	if snapshot.rows.size()!=8:return false
	var used=[];var departing=[];var arriving=[];var departed_modes=[];var arrived_modes=[]
	for i in range(8):
		used.append({"rail":0.0,"air":0.0,"ship":0.0})
		departing.append(0.0);arriving.append(0.0)
		departed_modes.append({"rail":0.0,"air":0.0,"ship":0.0});arrived_modes.append({"rail":0.0,"air":0.0,"ship":0.0})
	for link in snapshot.links:
		var i=int(link.from);var j=int(link.to);var mode=str(link.mode);var n=float(link.passengers)
		if i==j or i<0 or i>7 or j<0 or j>7 or mode not in ["rail","air","ship"] or not is_finite(n) or n<0:return false
		departing[i]+=n;arriving[j]+=n
		departed_modes[i][mode]+=n;arrived_modes[j][mode]+=n
		var route=sim.network.route(i,j) if mode=="rail" else [i,j]
		if route.is_empty():return false
		for k in route:used[k][mode]+=n
	for i in range(8):
		var row=snapshot.rows[i]
		if absf(departing[i]-float(row.external_served))>maxf(.001,departing[i]*1e-9):return false
		if absf(arriving[i]-float(row.external_arrivals))>maxf(.001,arriving[i]*1e-9):return false
		for mode in ["rail","air","ship"]:
			if absf(float(row.modes[mode])-float(departed_modes[i][mode]))>maxf(.001,float(departed_modes[i][mode])*1e-9):return false
			if absf(float(row.arrivals[mode])-float(arrived_modes[i][mode]))>maxf(.001,float(arrived_modes[i][mode])*1e-9):return false
			if absf(float(row.capacity[mode])-float(row.remaining[mode])-float(used[i][mode]))>maxf(.001,float(used[i][mode])*1e-9):return false
		if float(row.modes.car)+float(row.modes.bus)/8>float(row.capacity.car)+.001:return false
	return true
