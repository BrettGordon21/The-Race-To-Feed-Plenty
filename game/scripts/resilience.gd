extends RefCounted
## Bounded local business cycles and countercyclical stabilization. No injected cash.
func ensure(r:Dictionary):
	if not r.has("macro"):
		r.macro={"demand":1.0,"hiring":1.0,"cycle":0.0,"phase":"Expansion","recession_months":0,"recession_entries":0,"recoveries":0,"benefits":0.0,"bank_support":0.0,"last_benefit":0.0,"last_support":0.0,"last_growth":0.0,"real_sales":0.0,"prior_real_sales":0.0,"history":[]}
	if not r.has("civil_supply"):
		r.civil_supply={"capacity":{"goods":0.0,"medicine":0.0},"stock":{"goods":0.0,"medicine":0.0},"purchased":{"goods":0.0,"medicine":0.0},"used":{"goods":0.0,"medicine":0.0},"expired":{"goods":0.0,"medicine":0.0},"pending":{},"days":0,"construction_cost":0.0,"purchase_cost":0.0}
	if not r.civil_supply.has("local_produced"):r.civil_supply.local_produced=0.0
	if not r.civil_supply.has("local_received"):r.civil_supply.local_received={"goods":0.0,"medicine":0.0}
	if not r.has("agro_harvest"):
		r.agro_harvest={"staple":0.0,"produce":0.0,"protein":0.0,"food_oil":0.0}
func month(sim,r:Dictionary):
	ensure(r)
	var m=r.macro;var b=r.private
	# Offset regional business cycles, supply shocks, and stressed bank capital feed demand.
	var cycle=sin(float(sim.day)*TAU/(365.0*9.0)+int(r.id)*.71)*.035+sin(float(sim.day)*TAU/(365.0*3.4)+int(r.id)*1.11)*.012
	var capital=float(b.equity)/maxf(1,float(b.loans))
	var liquidity=float(b.reserves)/maxf(1,float(b.household)+float(b.business))
	var bank_stress=clampf((.10-capital)*1.6+( .20-liquidity)*.35,0,.18)
	var disruption=(1-float(r.stats.food))*.12+(1-float(r.stats.power))*.08
	var target=clampf(1+cycle-bank_stress-disruption,.65,1.06)
	m.cycle=cycle;m.demand=lerpf(float(m.demand),target,.22)
	# Labor contracts respond less than consumption: a recession is not instant mass dismissal.
	m.hiring=lerpf(float(m.hiring),clampf(1-minf(.12,maxf(0,1-float(m.demand))*.20),.88,1),.32)
	var old=str(m.phase)
	if float(m.demand)<.985:
		m.phase="Recession";m.recession_months+=1
		if old!="Recession":m.recession_entries+=1
	elif old=="Recession" or (float(m.demand)<1 and old=="Recovery"):
		m.phase="Recovery"
		if old=="Recession":m.recoveries+=1
	else:m.phase="Expansion"
func stabilize(sim,r:Dictionary):
	var m=r.macro;var b=r.private;var pop=float(r.pop)
	m.last_benefit=0.0;m.last_support=0.0
	var distress=maxf(0,1-float(m.hiring))
	# Paid unemployment insurance adds actual household deposits/reserves.
	if sim.social_safety_net and distress>.0001 and sim.cash>1000:
		var benefit=minf(maxf(0,sim.cash-1000),pop*distress*30*3/1000000)
		if benefit>.00001:
			sim.post("Unemployment insurance","Cash",benefit,"Countercyclical household support")
			b.household+=benefit;b.reserves+=benefit;m.benefits+=benefit;m.last_benefit=benefit
	# Limited recapitalization only if bank capital is materially deficient. Real public expense.
	var gap=maxf(0,float(b.loans)*.10-float(b.equity))
	var support=minf(gap,minf(pop*3/1000000,maxf(0,sim.cash-1000)))
	if support>.00001:
		sim.post("Bank stabilization expense","Cash",support,"Conditional bank capital support")
		b.reserves+=support;b.equity+=support;m.bank_support+=support;m.last_support=support
	m.prior_real_sales=m.real_sales
	m.real_sales=float(r.get("firm_month",{}).get("sales",0))/maxf(.01,float(r.get("market_price",1)))
	m.last_growth=float(m.real_sales)/maxf(.01,float(m.prior_real_sales))-1 if float(m.prior_real_sales)>0 else 0.0
	m.history.append({"day":sim.day,"phase":m.phase,"demand":m.demand,"hiring":m.hiring,"real_sales":m.real_sales,"growth":m.last_growth,"benefit":m.last_benefit,"bank_support":m.last_support})
	if m.history.size()>36:m.history.pop_front()

# A separate region-scale contracted warehouse wing requires paid concrete, steel,
# capital and 180 days of construction, then actual finite-quota deliveries.
const CIVIL_RATES={"goods":.00019,"medicine":.000005}
func plan_supplies(sim,r:Dictionary)->bool:
	ensure(r)
	var w=r.civil_supply
	if int(w.days)>0 or float(r.pop)<100000000 or sim.reserve_days(r)<30:return false
	var target={};var increase=0.0
	for g in CIVIL_RATES:
		target[g]=maxf(float(w.capacity[g]),float(r.pop)*float(CIVIL_RATES[g])*30.0*1.08)
		increase+=float(target[g])-float(w.capacity[g])
	if increase<maxf(10000,(float(w.capacity.goods)+float(w.capacity.medicine))*.10):return false
	var materials={"concrete":increase*.05,"steel":increase*.012}
	var cost=increase*140/1000000
	if sim.cash<cost+1000:return false
	for g in materials:sim.fetch(r,g,materials[g])
	for g in materials:
		if float(r.inventory[g])<float(materials[g]):return false
	for g in materials:r.inventory[g]-=float(materials[g])
	sim.post("Civil supply warehouse assets","Cash",cost,"Paid civil supply contract / region "+str(r.id))
	w.pending=target;w.days=180;w.construction_cost+=cost
	return true
func tick_supplies(r:Dictionary):
	var w=r.civil_supply
	if int(w.days)>0:
		w.days-=1
		if int(w.days)==0:w.capacity=w.pending;w.pending={}
	for g in CIVIL_RATES:
		var loss=float(w.stock[g])*(.000015 if g=="goods" else .00010)
		w.stock[g]-=loss;w.expired[g]+=loss
		r.inventory["solid_waste" if g=="goods" else "hazardous_waste"]+=loss
func release(r:Dictionary,g:String,missing:float)->float:
	if not CIVIL_RATES.has(g) or missing<=.001:return 0.0
	var w=r.civil_supply;var n=minf(missing,float(w.stock[g]))
	w.stock[g]-=n;w.used[g]+=n;r.inventory[g]+=n
	return n
func replenish(sim):
	for offset in range(8):
		var r=sim.regions[(sim.day+offset)%8];var w=r.civil_supply
		if float(r.stats.food)<.999:continue
		for g in CIVIL_RATES:
			var daily=float(r.pop)*float(CIVIL_RATES[g]);var goal=minf(float(w.capacity[g]),daily*30)
			var unit_price=float(sim.PRICES[g])+8.0
			var n=minf(maxf(0,goal-float(w.stock[g])),minf(daily*.15,minf(float(r.trade_left),maxf(0,sim.cash-100)*1000000/unit_price)))
			if n<=.001:continue
			var local=minf(n,maxf(0,float(r.inventory[g])-daily*.5))
			if local>.001:
				var handling=local*8/1000000
				r.inventory[g]-=local;w.stock[g]+=local;w.purchased[g]+=local;w.local_received[g]+=local
				w.purchase_cost+=handling;r.trade_left-=local;n-=local
				sim.post("Civil supply inventory","Cash",handling,"Local civil supply preservation / "+g)
			if not sim.import_policy or sim.market_day!=sim.day or n<=.001:continue
			var bought=sim.market_take(g,n)
			if bought<=0:continue
			var cost=bought*unit_price/1000000
			w.stock[g]+=bought;w.purchased[g]+=bought;w.purchase_cost+=cost;r.trade_left-=bought;r.imports+=bought
			sim.post("Civil supply inventory","Cash",cost,"Civil supply reserve purchase / "+g)
func invariant(r:Dictionary)->bool:
	var w=r.civil_supply
	for g in CIVIL_RATES:
		var p=float(w.purchased[g]);var held=float(w.stock[g])
		if not is_finite(held) or held<-.001 or held>float(w.capacity[g])+.001:return false
		if absf(p-held-float(w.used[g])-float(w.expired[g]))>maxf(.01,p*1e-9):return false
	return true
