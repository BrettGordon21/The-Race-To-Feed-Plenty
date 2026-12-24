extends RefCounted
# One 5x5 reservation, with a four-lane spine over a local cross street.
# The center has two distinct graph nodes so a turn requires a slip road.
const R=preload("res://scripts/road_catalog.gd")
const H=preload("res://scripts/highway_geometry.gd")
static func layout():
	var blocks={}
	for x in range(-2,3):
		for y in range(-2,3):
			if absi(x)+absi(y)<=2:blocks[Vector2i(x,y)]=5 if y==0 else 3 if x==0 else 2
	return blocks

static func plan(sim,i,p):
	var plan={"error":"","cost":0.0,"asphalt":0.0,"parts":[]}
	for offset in layout():
		var point=p+offset
		var k=layout()[offset]
		var code=R.PRICE[k]*(1.65 if offset.y==0 else 1.25)
		var problem=sim.placement_error(i,point,"road",1,code)
		if problem!="":
			plan.error="Diamond needs 13 clear land parcels. "+problem
			return plan
		plan.cost+=sim.construction_cost(i,"road",1,code)
		plan.asphalt+=sim.catalog.road.materials.asphalt*code
		plan.parts.append([point,k,code])
	var r=sim.regions[i]
	if plan.cost>sim.cash or plan.asphalt>r.inventory.asphalt:plan.error="Need $%.2fM and %.0f t asphalt."%[plan.cost,plan.asphalt]
	return plan

static func build(sim,i,p,quote):
	var current=plan(sim,i,p)
	if current!=quote or current.error!="":return "Conditions changed. Review the interchange."
	for item in current.parts:
		var result=sim.build(i,item[0],"road",1,item[2],0,item[1])
		if not result.begins_with("Construction queued"):return result
		sim.get_tile(i,item[0]).diamond=sim.key(p)
	sim.changed.emit()
	return "Diamond interchange queued."

static func active(sim,r):
	var members={}
	var centers=[]
	var shapes=layout()
	for key in r.tiles:
		if r.tiles[key].get("diamond","")!=key:continue
		var p=sim.coords(key)
		var ok=true
		for d in shapes:
			var t=r.tiles.get(sim.key(p+d),{})
			if t.get("diamond","")!=key or t.get("id","")!="road" or t.remaining>0 or R.profile(t)!=shapes[d]:
				ok=false
				break
		if not ok:continue
		centers.append(p)
		for d in shapes:members[sim.key(p+d)]=key
	return {"members":members,"centers":centers}

static func link_lanes(v,a,b,src,dst,kind,both):
	var lift=Vector3.UP*.012
	v.register_road(a+lift,b+lift,src,dst,false,kind)
	var edge=v.road_graph[src][-1]
	v.road_vehicle(edge.a,edge.b,false,v.vehicles.size()+1,src,dst)
	if both:
		v.register_road(b+lift,a+lift,dst,src,false,kind)
		edge=v.road_graph[dst][-1]
		v.road_vehicle(edge.a,edge.b,false,v.vehicles.size()+2,dst,src)
	else:edge.ramp=true

static func render(v,p):
	var s=v.sim
	var center=v.map_position(p)+Vector3.UP*.101
	var high=center.y+1.05
	for d in layout():high=maxf(high,v.map_position(p+d).y+.85)
	var steel=Color("98a2a8")
	for axis in [Vector2i.RIGHT,Vector2i.DOWN]:
		var upper=axis.x!=0
		var kind=5 if upper else 3
		var width=R.WIDTH[kind]
		var last=Vector3.ZERO
		var prior=""
		for n in range(-2,3):
			var point=p+axis*n
			var pos=v.map_position(point)+Vector3.UP*.101
			var key=s.key(point)
			if upper and abs(n)<2:pos.y=high
			if n==0 and upper:key+=":upper"
			if absi(n)==2:
				# Separate the merge surface from coplanar ramp asphalt.
				var cap=AssetFoundry.surface_box(v.transport_root,Vector3(width+.014,.066,width+.014),pos+Vector3.UP*.007,"asphalt")
				cap.name="MergeDeck"
				for side_index in [-1,1]:
					var u=Vector3(axis.x,0,axis.y)
					var across=Vector3(-axis.y,0,axis.x)
					var offset=across*side_index*.016+Vector3.UP*.045
					v.route_strip(pos+offset-u*.33,pos+offset+u*.33,.012,.005,H.GOLD)
			if n>-2:
				v.route_strip(last,pos,width,.045,Color.WHITE,"asphalt")
				v.route_strip(last-Vector3.UP*.063,pos-Vector3.UP*.063,width+.032,.086,steel)
				var side=(pos-last).cross(Vector3.UP).normalized()
				for sign_dir in [-1,1]:
					var shoulder=side*sign_dir*(width*.5-.032)
					var edge=shoulder+Vector3.UP*.028
					v.route_strip(last+edge,pos+edge,.012,.005,H.WHITE)
					if upper:
						var rail=shoulder+Vector3.UP*.081
						v.route_strip(last+rail,pos+rail,.025,.088,steel)
					for f in [.1,.35,.6,.85]:
						var mark=side*sign_dir*width*.25+Vector3.UP*.029
						v.route_strip(last.lerp(pos,f)+mark,last.lerp(pos,f+.11)+mark,.014,.006,H.WHITE)
				var median=Vector3.UP*(.055 if upper else .029)
				v.route_strip(last+median,pos+median,.07 if upper else .016,.071 if upper else .006,steel if upper else H.GOLD)
				link_lanes(v,last,pos,prior,key,kind,true)
			if upper and absi(n)==1:
				var height=high-v.map_position(point).y
				for z in [-.32,.32]:
					AssetFoundry.cyl(v.transport_root,.09,height,pos+Vector3(0,-height*.5-.04,z),steel)
			last=pos
			prior=key
	for x in [-1,1]:
		for y in [-1,1]:
			var path=[p+Vector2i(2*x,0),p+Vector2i(x,y),p+Vector2i(0,2*y)]
			if x==y:path.reverse()
			for n in range(2):
				var a=v.map_position(path[n])+Vector3.UP*.101
				var b=v.map_position(path[n+1])+Vector3.UP*.101
				v.route_strip(a,b,.45,.045,Color.WHITE,"asphalt")
				v.route_strip(a-Vector3.UP*.065,b-Vector3.UP*.065,.45,.11,Color("72746b"))
				var side=(b-a).cross(Vector3.UP).normalized()
				for sign_dir in [-1,1]:
					var offset=side*sign_dir*.20+Vector3.UP*.026
					v.route_strip(a+offset,b+offset,.012,.004,H.WHITE)
				var arrow=(a+b)*.5+Vector3.UP*.03-side*.095
				var forward=(b-a).normalized()
				for sign_dir in [-1,1]:v.route_strip(arrow+forward*.07,arrow-forward*.06+side*sign_dir*.05,.021,.005,H.WHITE)
				link_lanes(v,a,b,s.key(path[n]),s.key(path[n+1]),2,false)
