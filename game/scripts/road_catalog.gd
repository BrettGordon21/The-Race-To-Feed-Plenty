extends RefCounted
# Index zero preserves the profile of legacy roads. Multipliers scale both
# material quotes and civil works. Widths are in local map units.
const NAMES=["Two-lane street","Gravel track","Residential lane","Four-lane arterial","Tree-lined boulevard","Divided highway • 4","Expressway • 6","Motorway • 8","Freight corridor","Farm track","Collector • 4","Commercial avenue","Rural highway","Express • 8","Bus lanes","Cycleway","Pedestrian mall","One-way east / south","One-way west / north"]
const WIDTH=[.48,.40,.44,.84,.98,1.02,1.38,1.74,.64,.39,.78,.9,.62,1.88,.5,.34,.58,.43,.43]
const LANES=[2,2,2,4,4,4,6,8,2,2,4,4,2,8,2,2,2,2,2]
const PRICE=[1.0,.55,.85,1.85,2.2,2.6,3.8,5.0,1.65,.38,1.45,1.95,1.3,5.7,1.4,.42,.65,.94,.94]
const FREIGHT=[1.0,.38,.55,1.8,1.5,2.35,3.25,4.4,3.0,.3,1.38,1.6,1.35,4.75,0,0,0,1.05,1.05]
const TRIPS=[1.0,.48,.72,1.95,1.75,2.5,3.6,4.8,.65,.32,1.65,1.9,1.28,5.1,0,0,0,1.12,1.12]
const SPEED=[1.0,.62,.78,1.1,.98,1.32,1.42,1.52,1.07,.48,.96,.88,1.25,1.65,1.0,.35,.18,1.08,1.08]
static func profile(tile:Dictionary)->int:
	return clampi(int(tile.get("road_class",0)),0,NAMES.size()-1)

static func rebuild(sim,i:int,p:Vector2i,kind:int,commit:bool)->String:
	var t=sim.get_tile(i,p)
	if t.get("id","")!="road" or t.remaining>0 or t.get("renewal_days",0)>0:return "Select a finished road."
	if profile(t)==kind:return "Already built."
	var r=sim.regions[i]
	var factor=maxf(.35*PRICE[kind],PRICE[kind]-.5*PRICE[profile(t)])*t.level
	var price=sim.construction_cost(i,"road",1,factor)
	var tonnes=sim.catalog.road.materials.asphalt*factor
	if sim.cash<price or r.inventory.asphalt<tonnes:return "Need $%.2fM and %.0f t of asphalt."%[price,tonnes]
	if not commit:return "Rebuild as %s for $%.2fM and %.0f t asphalt?"%[NAMES[kind],price,tonnes]
	sim.post("Construction assets","Cash",price,"Rebuild "+NAMES[kind])
	r.inventory.asphalt-=tonnes
	t.road_class=kind
	sim.freight_cache.clear()
	if sim.cache.size()==8:sim.cache[i]=null
	sim.changed.emit()
	return "Rebuilt • "+NAMES[kind]
