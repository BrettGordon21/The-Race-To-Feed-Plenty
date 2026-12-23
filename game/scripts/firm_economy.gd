extends RefCounted
## Three independently financed representative competitors per sector (144 enterprises).
const IDS=["food_retail","industrial","utilities","health_education","transport_trade","property_services"]
const LABELS={"food_retail":"Food & retail","industrial":"Manufacturing & materials","utilities":"Utilities & energy","health_education":"Health & education","transport_trade":"Transportation & trade","property_services":"Housing & services"}
const W={"food_retail":.32,"industrial":.14,"utilities":.13,"health_education":.12,"transport_trade":.12,"property_services":.17}
func sum_field(firms:Dictionary,field:String)->float:
	var result=0.0
	for k in IDS:result+=float(firms[k][field])
	return result
func weights(_sim,r:Dictionary)->Dictionary:
	var w=W.duplicate()
	w.transport_trade*=.75+.25*float(r.get("journey",{}).get("coverage",1))
	w.food_retail*=.35+.65*float(r.stats.get("food",1))
	w.utilities*=.4+.6*minf(float(r.stats.get("water",1)),float(r.stats.get("power",1)))
	w.health_education*=.4+.6*float(r.stats.get("health",1))
	return w
func split(firms:Dictionary,field:String,amount:float,w:Dictionary):
	var total=0.0
	for k in IDS:total+=maxf(0,float(w.get(k,0)))
	var left=amount
	for i in range(IDS.size()):
		var k=IDS[i]
		var value=left if i==IDS.size()-1 else amount*maxf(0,float(w.get(k,0)))/maxf(.00001,total)
		firms[k][field]+=value;left-=value
func ensure(r:Dictionary):
	if not r.has("firms") or r.firms.size()!=IDS.size():
		var f={}
		for k in IDS:f[k]={"deposits":0.0,"loans":0.0,"sales":0.0,"wages":0.0,"procurement":0.0,"tax":0.0,"defaults":0.0,"last_profit":0.0,"last_sales":0.0,"last_wages":0.0}
		split(f,"deposits",float(r.private.business),W);split(f,"loans",float(r.private.loans),W)
		r.firms=f
	for k in IDS:
		var f=r.firms[k]
		if not f.has("enterprises"):
			f.enterprises=[]
			for i in range(3):
				var share=[.42,.33,.25][i]
				f.enterprises.append({"id":k+"-"+str(i+1),"deposits":float(f.deposits)*share,"loans":float(f.loans)*share,"quote":.96+.04*i,"quality":.95+.045*i,"share":share,"lifetime_sales":0.0,"lifetime_wages":0.0,"lifetime_tax":0.0,"lifetime_defaults":0.0,"failures":0,"last_sales":0.0,"last_wages":0.0,"last_profit":0.0,"last_contract":0.0,"last_purchase":0.0,"inactive":0})
# Public grants and cross-border settlements can change the sector pool between months.
# Allocate any actual sector balance delta without resetting existing competing businesses.
func sync_sector(f:Dictionary):
	for field in ["deposits","loans"]:
		var total=0.0
		for e in f.enterprises:total+=float(e[field])
		var delta=float(f[field])-total
		if absf(delta)<.0000001:continue
		if delta>=0:
			for e in f.enterprises:e[field]+=delta/3
		elif total>0:
			for e in f.enterprises:e[field]=maxf(0,float(e[field])*float(f[field])/total)
func aggregate(f:Dictionary):
	for field in ["deposits","loans","last_sales","last_wages","last_profit","last_contract","last_purchase"]:
		var total=0.0
		for e in f.enterprises:total+=float(e[field])
		f[field]=total
func withdraw(firms:Dictionary,amount:float)->float:
	var available=sum_field(firms,"deposits")
	var paid=minf(maxf(0,amount),maxf(0,available))
	var left=paid
	for i in range(IDS.size()):
		var f=firms[IDS[i]]
		var n=minf(float(f.deposits),left if i==IDS.size()-1 else paid*float(f.deposits)/maxf(.00001,available))
		f.deposits-=n;left-=n
	return paid-left
var prepared_day=-1
var prepared_market:Dictionary={}
var native_status="Godot competitive market / native not configured"
func scarcity_for(r:Dictionary)->float:
	return clampf((1-float(r.stats.food))*.55+(1-float(r.stats.power))*.2+(1-float(r.stats.get("transport",1)))*.15+(1-float(r.stats.employment))*.1+maxf(0,float(r.get("macro",{}).get("demand",1))-1)*1.5,0,1)
func quote_weights(f:Dictionary,scarcity:float)->Array:
	var total=0.0;var ws=[];var quotes=[]
	for e in f.enterprises:
		var target=clampf(1+.18*scarcity+.12*(float(e.share)-1.0/3.0),.80,1.40)
		var quote=clampf(lerpf(float(e.quote),target,.18),.75,1.5)
		quotes.append(quote)
		var active=.12 if int(e.inactive)>0 else 1.0
		var score=active*float(e.quality)/pow(quote,3)
		ws.append(score);total+=score
	for i in range(3):ws[i]/=maxf(.00001,total)
	return quotes+ws
func prepare_market(sim):
	prepared_day=sim.day;prepared_market.clear()
	if sim.rust_path.is_empty() or not FileAccess.file_exists(sim.rust_path):return
	# Batch 48 sectors in one optional native invocation. Validate every value
	# against the deterministic reference before any competitive share is applied.
	var args=PackedStringArray(["competition"])
	var keys=[]
	for r in sim.regions:
		ensure(r)
		var scarcity=scarcity_for(r)
		for k in IDS:
			var f=r.firms[k];var key=str(r.id)+":"+k
			keys.append(key);prepared_market[key]=quote_weights(f,scarcity)
			var input=PackedStringArray([str(scarcity)])
			for e in f.enterprises:
				for field in ["quote","quality","share","inactive"]:input.append(str(e[field]))
			args.append(",".join(input))
	var reply=[]
	if OS.execute(sim.rust_path,args,reply,true)!=0 or reply.is_empty():
		native_status="Native competition unavailable; Godot fallback";return
	var lines=str(reply[0]).strip_edges().split("
")
	if lines.size()!=keys.size():native_status="Native competition reply invalid; Godot fallback";return
	var checked={}
	for i in range(keys.size()):
		var values=lines[i].split(",");var row=[]
		if values.size()!=6:return
		for j in range(6):
			if not values[j].is_valid_float():return
			var value=float(values[j])
			if not is_finite(value) or absf(value-float(prepared_market[keys[i]][j]))>1e-10:
				native_status="Native competition mismatch; Godot fallback";return
			row.append(value)
		checked[keys[i]]=row
	prepared_market=checked;native_status="Rust competitive market cross-checked / day "+str(sim.day)
func competitive_weights(f:Dictionary,scarcity:float,row:Array=[])->Array:
	var values=quote_weights(f,scarcity) if row.is_empty() else row
	for i in range(3):
		f.enterprises[i].quote=values[i]
		f.enterprises[i].inactive=maxi(0,int(f.enterprises[i].inactive)-1)
	return values.slice(3,6)
func month(sim,r:Dictionary):
	ensure(r)
	var b=r.private;var firms=r.firms
	var outside=float(b.business)-sum_field(firms,"deposits")
	if outside>0:firms.health_education.deposits+=outside
	elif outside<0:withdraw(firms,-outside)
	for k in IDS:sync_sector(firms[k])
	var pop=float(r.pop)
	var employment=float(r.stats.get("employment",0))
	var w=weights(sim,r);var total=0.0
	for k in IDS:total+=float(w[k])
	var scarcity=scarcity_for(r)
	var cost_index=clampf(float(r.get("market_price",1)),.8,1.5)
	var demand=float(r.get("macro",{}).get("demand",1))
	var desired=pop*30*6*cost_index*demand/1000000
	var sales=minf(float(b.household),desired*float(r.stats.get("food",0)))
	var wage_target=pop*30*5.95*employment*(.97+.03*float(r.get("journey",{}).get("coverage",1)))/1000000
	var wages=0.0;var tax_paid=0.0;var sales_left=sales
	var price=0.0;var active_companies=0
	for k in IDS:
		var f=firms[k]
		for e in f.enterprises:e.last_contract=0.0;e.last_purchase=0.0
	for i in range(IDS.size()):
		var k=IDS[i];var f=firms[k]
		var income=sales_left if i==IDS.size()-1 else sales*float(w[k])/maxf(.00001,total)
		sales_left-=income
		var key=str(r.id)+":"+k
		var shares=competitive_weights(f,scarcity,prepared_market.get(key,[]) if prepared_day==sim.day else [])
		prepared_market.erase(key)
		var vendor=firms[IDS[(i+1)%IDS.size()]].enterprises
		var left=income
		for j in range(3):
			var e=f.enterprises[j]
			var n=left if j==2 else income*float(shares[j]);left-=n
			e.share=shares[j];e.last_sales=n;e.deposits+=n;e.lifetime_sales+=n
			var purchased=minf(float(e.deposits),n*.08)
			var seller=vendor[j]
			e.deposits-=purchased;seller.deposits+=purchased
			e.last_purchase=purchased;seller.last_contract+=purchased
			price+=float(e.quote)*float(shares[j])*float(w[k])/maxf(.00001,total)
			if int(e.inactive)==0:active_companies+=1
	for k in IDS:
		var f=firms[k]
		for e in f.enterprises:
			var payroll=minf(float(e.deposits),wage_target*float(w[k])/maxf(.00001,total)*float(e.share))
			e.deposits-=payroll;e.lifetime_wages+=payroll;e.last_wages=payroll;wages+=payroll
			var profit=float(e.last_sales)+float(e.last_contract)-float(e.last_purchase)-payroll
			e.last_profit=profit
			var levy=minf(maxf(0,profit)*float(sim.business_tax_rate),minf(float(e.deposits),maxf(0,float(b.reserves))))
			if levy>.00001:
				e.deposits-=levy;b.reserves-=levy;e.lifetime_tax+=levy;f.tax+=levy;tax_paid+=levy
				sim.post("Cash","Company profits tax",levy,LABELS[k]+" / "+str(e.id)+" tax")
		aggregate(f)
		f.sales+=f.last_sales;f.wages+=f.last_wages;f.procurement+=f.last_purchase
		f.contract_revenue=float(f.get("contract_revenue",0))+float(f.last_contract)
		f.last_contract_revenue=f.last_contract
	b.household-=sales;b.household+=wages;b.sales+=sales;b.wages+=wages
	var outstanding=sum_field(firms,"loans")
	var max_loan=maxf(0,minf(float(b.equity)*8,float(b.reserves)*3)-outstanding)
	var capacity=pop*800/1000000
	if sim.cache.size()==8 and sim.cache[int(r.id)]!=null:capacity+=float(sim.cache[int(r.id)].cap.bank_capacity)
	var loan=minf(max_loan,maxf(0,minf(capacity,pop*2000/1000000)-outstanding)*.07*clampf(demand,.65,1.06))
	split(firms,"deposits",loan,w);split(firms,"loans",loan,w)
	b.household+=withdraw(firms,loan*.70)
	b.household+=withdraw(firms,maxf(0,sum_field(firms,"deposits")-pop*1500/1000000)*.08)
	for k in IDS:sync_sector(firms[k])
	var interest=0.0;var loss_total=0.0;var bankruptcies=0
	for k in IDS:
		var f=firms[k]
		for e in f.enterprises:
			var buffer=pop*90/1000000*float(w[k])/maxf(.00001,total)*float(e.share)
			var principal=minf(maxf(0,float(e.deposits)-buffer),float(e.loans)*.018)
			e.deposits-=principal;e.loans-=principal
			var fee=minf(float(e.deposits),float(e.loans)*float(sim.interest_rate)/12)
			e.deposits-=fee;interest+=fee
			var loss=minf(float(e.loans),float(e.loans)*(.00015+(1-employment)*.006))
			# Insolvency: write off unavailable credit against actual bank equity.
			if float(e.deposits)<buffer*.03 and float(e.loans)>buffer*2 and int(e.inactive)==0 and float(e.last_profit)<0:
				loss=maxf(loss,minf(float(e.loans),maxf(0,float(b.equity)-loss_total)*.15))
				e.failures+=1;e.inactive=6;bankruptcies+=1
			e.loans-=loss;e.lifetime_defaults+=loss;f.defaults+=loss;loss_total+=loss
		aggregate(f)
	b.equity+=interest;b.equity-=loss_total;b.defaults+=loss_total
	var distribution=minf(interest*.75,maxf(0,float(b.equity)-sum_field(firms,"loans")*.125))
	b.equity-=distribution;b.household+=distribution
	if b.equity<0:b.equity+=withdraw(firms,-float(b.equity))
	for k in IDS:sync_sector(firms[k])
	b.business=sum_field(firms,"deposits");b.loans=sum_field(firms,"loans")
	b.credit=clampf(1-float(b.defaults)/maxf(1,pop*1000/1000000)*.004,.90,1)
	r.market_price=clampf(lerpf(cost_index,price,.20),.75,1.5)
	r.firm_month={"day":sim.day,"sales":sales,"wages":wages,"payroll_coverage":clampf(wages/maxf(.00001,wage_target),0,1),"tax":tax_paid,"credit":loan,"unmet_demand_m":maxf(0,desired-sales),"price":r.market_price,"active_companies":active_companies,"bankruptcies":bankruptcies}
	sim.company_tax_collected+=tax_paid
func invariant(r:Dictionary)->bool:
	if not r.has("firms"):return true
	var f=r.firms;var contracts=0.0;var receipts=0.0
	for k in IDS:
		if not f.has(k):return false
		for field in ["deposits","loans"]:
			if not is_finite(float(f[k][field])) or float(f[k][field])<-.001:return false
			if f[k].has("enterprises"):
				var n=0.0
				for e in f[k].enterprises:
					if not is_finite(float(e[field])) or float(e[field])<-.001:return false
					n+=float(e[field])
				if absf(n-float(f[k][field]))>maxf(.001,absf(n)*1e-8):return false
		contracts+=float(f[k].get("procurement",0));receipts+=float(f[k].get("contract_revenue",0))
	if absf(contracts-receipts)>maxf(.001,contracts*1e-9):return false
	return absf(sum_field(f,"deposits")-float(r.private.business))<=maxf(.001,float(r.private.business)*1e-8) and absf(sum_field(f,"loans")-float(r.private.loans))<=maxf(.001,float(r.private.loans)*1e-8)
func global_invariant(sim)->bool:
	var collected=0.0
	for r in sim.regions:
		for f in r.get("firms",{}).values():collected+=float(f.get("tax",0))
	var tax=float(sim.company_tax_collected)
	return absf(collected-tax)<=maxf(.001,tax*1e-9) and absf(float(sim.accounts.get("Company profits tax",0))+tax)<=maxf(.001,tax*1e-9)
