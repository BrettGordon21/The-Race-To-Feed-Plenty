extends RefCounted

const LEVELS=[1,5,10,50,100,500,1000,2000,4000,6000,8000]
const TITLES=["Founders","Regional builders","Industrial pioneers","Integrated economy","Major civilization","Trading partners","Global civilization","Infrastructure stewards","Planetary planners","Sustainability leaders","Eight billion"]
# Cosmetic unlocks are tied to the world's population record, never to its budget.
const COLORS=["e7c379","93c8bc","e18c61","79a6d2","d99793","f3ce64","7bcfa8","7da8cc","89b763","a9c4d8","efb742"]
var tier=0
var samples=[]
var contracts=[]
var deliveries=[]
var transit=[]
var civic=preload("res://scripts/civilization.gd").new()

func restore(data:Dictionary,population:float):
	transit=data.get("transit",[])
	civic.state.merge(data.get("civic",{}),true)
	tier=clampi(int(data.get("tier",0)),0,LEVELS.size())
	samples=data.get("samples",[]).slice(-31)
	contracts=data.get("contracts",[])
	deliveries=data.get("deliveries",[])
	unlock(population)

func snapshot()->Dictionary:
	return {"transit":transit,"civic":civic.state,"tier":tier,"samples":samples,"contracts":contracts,"deliveries":deliveries}

func unlock(population:float)->bool:
	var previous=tier
	while tier<LEVELS.size() and population>=LEVELS[tier]*1000000:tier+=1
	return tier>previous

func observe(sim):
	if unlock(sim.stats.pop):sim.notice("Milestone • "+TITLES[tier-1]+" • new district colors unlocked.")
	var water=[]
	var food=[]
	for r in sim.regions:
		water.append(float(r.stats.get("water_reserve_days",0)))
		food.append(float(r.stats.get("food_days",0)))
	samples.append({"day":sim.day,"population":sim.stats.pop,"cash":sim.cash,"food":food,"water":water})
	if samples.size()>31:samples.pop_front()

func forecast(key:String,index:int=-1)->Dictionary:
	if samples.size()<2:return {}
	var a=samples.front()
	var b=samples.back()
	var span=b.day-a.day
	if span<=0:return {}
	var start=a[key] if index<0 else a[key][index]
	var current=b[key] if index<0 else b[key][index]
	var change=(float(current)-float(start))/span
	return {"span":span,"daily":change,"projected":current+30*change,
		"empty_in":ceilf(current/-change) if change<0 and current>0 else -1.0}

func schedule(sim,src:int,dst:int,good:String,tonnes:float,timed:bool=false,managed:bool=false)->String:
	if src==dst or src<0 or dst<0 or maxi(src,dst)>=sim.regions.size():return "Choose distinct regions."
	if good=="water" or not good in sim.GOODS or not is_finite(tonnes) or tonnes<=0:return "Invalid freight order."
	for order in contracts:
		if order.src==src and order.dst==dst and order.good==good:return "This route already exists. Cancel it to change the quantity."
	if contracts.size()>=24:return "Maximum 24 scheduled routes."
	contracts.append({"managed":managed,"timed":timed,"src":src,"dst":dst,"good":good,"requested":tonnes,"delivered":0.0,"total":0.0})
	return "Scheduled daily shipments from tomorrow."

func dispatch(sim):
	deliveries.clear()
	for load_item in transit.duplicate():
		if load_item.due>sim.day:continue
		var stock=sim.regions[load_item.dst].inventory
		var loss=load_item.tonnes*.01*(load_item.due-load_item.day)*(1-.1*civic.level(1))*(1-.05*civic.bonus(1)) if load_item.good in ["produce","protein"] else 0.0
		stock[load_item.good]+=load_item.tonnes-loss
		stock.biowaste+=loss
		civic.state.spoiled+=loss
		transit.erase(load_item)
	var ordered=contracts
	if sim.regions.any(func(r):return sim.Recovery.policy(r,"Freight priority")):
		ordered=contracts.duplicate()
		ordered.sort_custom(func(a,b):return sim.RESERVE_RATES.has(a.good) and not sim.RESERVE_RATES.has(b.good))
	for order in ordered:
		var r=sim.regions[order.src]
		var old=r.inventory[order.good]
		# Household use and strategic stocks take priority over new daily orders.
		var floor_stock=maxf(float(r.get("protected",{}).get(order.good,0)),float(r.pop)*float(sim.RESERVE_RATES.get(order.good,0))*(.35 if order.good in ["produce","protein"] else 2))
		var quantity=minf(order.requested,maxf(0,old-floor_stock))
		if order.get("managed",false) and not sim.RESERVE_RATES.has(order.good):
			quantity=minf(quantity,minf(maxf(0,old-100000),maxf(0,100000-sim.regions[order.dst].inventory[order.good])))
		order.delivered=0.0
		if quantity>0:
			sim.transfer(order.src,order.dst,order.good,quantity)
			order.delivered=old-r.inventory[order.good]
			order.total+=order.delivered
		if order.delivered<order.requested:civic.state.delayed+=1
		if order.delivered>0 and order.get("timed",false):
			civic.state.security.shipments+=1
			civic.state.security.shipped+=order.delivered
			sim.regions[order.dst].inventory[order.good]-=order.delivered
			var days=maxi(1,sim.network.route(order.src,order.dst).size()-1)
			transit.append({"number":civic.state.security.shipments,"day":sim.day,"due":sim.day+days,"src":order.src,"dst":order.dst,"good":order.good,"tonnes":order.delivered})
		if order.delivered>0:
			deliveries.append({"src":order.src,"dst":order.dst,"good":order.good,"tonnes":order.delivered,"day":sim.day})

func throughput(index:int)->float:
	var amount=0.0
	for shipment in deliveries:
		if index in [shipment.src,shipment.dst]:amount+=shipment.tonnes
	return amount
