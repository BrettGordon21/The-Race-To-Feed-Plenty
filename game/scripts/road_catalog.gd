extends RefCounted
# Index zero preserves the profile of legacy roads. Multipliers scale both
# material quotes and civil works. Widths are in local map units.
const NAMES=["Two-lane street","Gravel track","Residential lane","Four-lane arterial","Tree-lined boulevard","Divided highway • 4","Expressway • 6","Motorway • 8","Freight corridor"]
const WIDTH=[.48,.40,.44,.84,.98,1.02,1.38,1.74,.64]
const LANES=[2,2,2,4,4,4,6,8,2]
const PRICE=[1.0,.55,.85,1.85,2.2,2.6,3.8,5.0,1.65]
const FREIGHT=[1.0,.38,.55,1.8,1.5,2.35,3.25,4.4,3.0]
const TRIPS=[1.0,.48,.72,1.95,1.75,2.5,3.6,4.8,.65]
const SPEED=[1.0,.62,.78,1.1,.98,1.32,1.42,1.52,1.07]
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
