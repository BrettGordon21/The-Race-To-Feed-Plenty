extends RefCounted
## Real regional subtreasuries, intra-world trade settlement and balanced migration.
const COHORTS=["children","adults","seniors"]
func ensure(r:Dictionary):
	if not r.has("government"):
		r.government={"cash":0.0,"debt":0.0,"tax_rate":.025+.002*(int(r.id)%3),"funding":1.0,"taxes":0.0,"grants":0.0,"borrowed":0.0,"repaid":0.0,"interest_paid":0.0,"spent":0.0,"repairs":0,"elections":0,"mandates":0,"party":"Development","approval":.75,"last":{},"history":[]}
	if not r.has("relocation"):
		r.relocation={"incoming":0.0,"outgoing":0.0,"deposit_in":0.0,"deposit_out":0.0,"last_in":0.0,"last_out":0.0}
	if not r.has("trade_finance"):
		r.trade_finance={"import_billed":0.0,"export_billed":0.0,"paid":0.0,"received":0.0,"unsettled":0.0,"last_paid":0.0,"last_received":0.0,"receivable":0.0,"import_writeoffs":0.0,"export_writeoffs":0.0}
	if not r.trade_finance.has("import_writeoffs"):
		r.trade_finance.import_writeoffs=float(r.trade_finance.get("unsettled",0));r.trade_finance.unsettled=0.0
		r.trade_finance.export_writeoffs=maxf(0,float(r.trade_finance.export_billed)-float(r.trade_finance.received));r.trade_finance.receivable=0.0
func record_trade(sim,src:int,dst:int,g:String,tonnes:float):
	if not sim.PRICES.has(g) or tonnes<=0:return
	var edge=str(src)+":"+str(dst)
	# Constant-currency invoices based on actual cargo delivered and local quoted basket.
	var quote=clampf(float(sim.regions[src].get("market_price",1)),.75,1.5)
	sim.trade_invoices[edge]=float(sim.trade_invoices.get(edge,0))+tonnes*float(sim.PRICES[g])*quote/1000000
func settle_trade(sim):
	for r in sim.regions:
		ensure(r);r.trade_finance.last_paid=0.0;r.trade_finance.last_received=0.0;r.trade_finance.unsettled=0.0;r.trade_finance.receivable=0.0
	var links=[];var edges=sim.trade_invoices.duplicate()
	for edge in sim.trade_arrears:
		if not edges.has(edge):edges[edge]=0.0
	var new_arrears={}
	for edge in edges:
		var parts=str(edge).split(":");var src=int(parts[0]);var dst=int(parts[1])
		var billed=float(edges[edge]);var a=sim.regions[src];var b=sim.regions[dst]
		var old=sim.trade_arrears.get(edge,{"amount":0.0,"age":0})
		var due=billed+float(old.amount)
		# Cross-border payments move actual commercial deposits and liquid bank reserves.
		var paid=minf(due,minf(float(b.private.business),maxf(0,float(b.private.reserves))))
		if paid>0:
			b.private.business-=paid;b.private.reserves-=paid
			a.private.business+=paid;a.private.reserves+=paid
		var outstanding=due-paid
		var age=int(old.age)+1 if outstanding>.00001 else 0
		# Aged debt is explicitly written off on both sides; no spendable cash appears.
		var writeoff=minf(outstanding,float(old.amount)*.05) if age>=12 else 0.0
		outstanding-=writeoff
		if outstanding>.00001:new_arrears[edge]={"amount":outstanding,"age":age}
		else:writeoff+=outstanding;outstanding=0.0
		b.trade_finance.import_billed+=billed;a.trade_finance.export_billed+=billed
		b.trade_finance.paid+=paid;a.trade_finance.received+=paid
		b.trade_finance.import_writeoffs+=writeoff;a.trade_finance.export_writeoffs+=writeoff
		b.trade_finance.unsettled+=outstanding;a.trade_finance.receivable+=outstanding
		b.trade_finance.last_paid+=paid;a.trade_finance.last_received+=paid
		links.append({"from":src,"to":dst,"billed":billed,"paid":paid,"outstanding":outstanding,"writeoff":writeoff})
	sim.trade_arrears=new_arrears
	sim.trade_snapshot={"day":sim.day,"links":links}
	sim.trade_invoices.clear()
func government_month(sim,r:Dictionary):
	ensure(r)
	var g=r.government;var b=r.private;var opening=float(g.cash)
	var tax=minf(float(r.get("firm_month",{}).get("wages",0))*clampf(float(g.tax_rate),0,.08),minf(float(b.household),maxf(0,float(b.reserves))))
	b.household-=tax;b.reserves-=tax;g.cash+=tax;g.taxes+=tax
	var target=float(r.pop)*1.5/1000000
	var grant=0.0;var loan=0.0;var repayment=0.0;var interest=0.0;var operating=0.0;var capital=0.0
	# Federation equalization grants are paid from central cash, never created by the region.
	if float(g.cash)<target and sim.cash>1000:
		grant=minf(target-float(g.cash),minf(target*.4,maxf(0,sim.cash-1000)))
		if grant>.00001:sim.post("Regional equalization grants","Cash",grant,"Regional equalization "+str(r.id));g.cash+=grant;g.grants+=grant
		else:grant=0.0
	var need=maxf(0,target*float(g.funding)-float(g.cash))
	if need>.00001 and sim.cash>1000:
		loan=minf(need,minf(maxf(0,target*6-float(g.debt)),maxf(0,sim.cash-1000)))
		if loan>.00001:sim.post("Regional loan receivable","Cash",loan,"Regional advance "+str(r.id));g.cash+=loan;g.debt+=loan;g.borrowed+=loan
		else:loan=0.0
	if float(g.debt)>0 and float(g.cash)>target:
		interest=minf(float(g.cash)-target,float(g.debt)*float(sim.interest_rate)/12)
		if interest>.00001:sim.post("Cash","Regional loan interest",interest,"Regional interest "+str(r.id));g.cash-=interest;g.interest_paid+=interest
		else:interest=0.0
		repayment=minf(float(g.debt),maxf(0,float(g.cash)-target)*.35)
		if repayment>.00001:sim.post("Cash","Regional loan receivable",repayment,"Regional principal "+str(r.id));g.cash-=repayment;g.debt-=repayment;g.repaid+=repayment
		else:repayment=0.0
	# Actual local income support and paid community services return funds to the regional bank.
	var budget=minf(float(g.cash),maxf(target,tax*.95)*clampf(float(g.funding),0,1)+maxf(0,float(g.cash)-target*3)*.08)
	operating=budget*.85
	g.cash-=operating;g.spent+=operating
	var household=operating*.65;var services=operating-household
	b.household+=household;b.reserves+=operating
	b.business+=services
	var f=r.firms.health_education;f.deposits+=services;sim.firm_economy.sync_sector(f)
	# A budget pays for an actual regional repair, via a named construction contractor.
	var funding=minf(float(g.cash),budget*.15)
	if funding>1:
		var damaged={}
		for t in r.tiles.values():
			if int(t.remaining)<=0 and float(t.condition)<.90 and (damaged.is_empty() or float(t.condition)<float(damaged.condition)):damaged=t
		if not damaged.is_empty():
			var definition=sim.catalog[damaged.id]
			var full=float(definition.cost)*float(damaged.level)*.35
			capital=minf(funding,maxf(0,1-float(damaged.condition))*full)
			if capital>.00001 and full>0:
				damaged.condition=minf(1,float(damaged.condition)+capital/full)
				g.cash-=capital;g.spent+=capital;g.repairs+=1
				b.reserves+=capital;b.business+=capital
				var contractor=r.firms.property_services;contractor.deposits+=capital;sim.firm_economy.sync_sector(contractor)
				sim.cache[int(r.id)]=null
	g.last={"day":sim.day,"opening":opening,"tax":tax,"grant":grant,"borrow":loan,"principal":repayment,"interest":interest,"operating":operating,"capital":capital,"closing":g.cash,"error":float(g.cash)-opening-tax-grant-loan+repayment+interest+operating+capital}
	g.history.append(g.last)
	if g.history.size()>12:g.history.pop_front()
# Platforms alter actual regional wage taxes and spending. Term fatigue and issue
# priorities are local rather than a single national approval threshold.
const PLATFORMS={"Development":{"tax":.024,"funding":.97,"reserve":92,"agro":2},"Services":{"tax":.034,"funding":1.0,"reserve":94,"agro":2},"Resilience":{"tax":.029,"funding":.99,"reserve":100,"agro":3}}
func election(sim,r:Dictionary):
	ensure(r)
	var g=r.government;var s=r.stats
	g.approval=clampf(.15+.20*float(s.food)+.15*float(s.water)+.15*float(s.power)+.15*float(s.health)+.10*float(s.employment)+.10*minf(1,float(s.housing)/maxf(1,float(r.pop)))-float(g.tax_rate)*2-float(s.poverty)*2,0,1)
	var incumbent=str(g.party)
	var terms=int(g.get("consecutive_terms",0))
	var weights={}
	var service_need=1-minf(float(s.health),float(s.get("education",1)))
	var stress=clampf(1-float(r.macro.demand),0,1)
	var food_risk=clampf(1-sim.reserve_days(r)/90.0,0,1)
	var total=0.0
	for index in range(3):
		var party:String=PLATFORMS.keys()[index]
		var preference=.54+.09*sin(float(sim.day)*TAU/(365.0*31)+int(r.id)*.92+index*2.1)
		if party=="Development":preference+=.15*(1-float(g.tax_rate)/.08)+stress*.15
		elif party=="Services":preference+=.08+service_need*.35+float(s.poverty)*.30
		else:preference+=.08+food_risk*.15+stress*.45+(.05 if int(r.hazard_days)>0 else 0.0)
		if party==incumbent:preference+=.25*(float(g.approval)-.5)-minf(.23,terms*.045)
		var score=exp(preference*4.0);weights[party]=score;total+=score
	var winner=incumbent;var highest=-1.0
	for party in weights:
		weights[party]=float(weights[party])/total
		if float(weights[party])>highest:highest=weights[party];winner=party
	g.elections+=1;g.consecutive_terms=terms+1 if winner==incumbent else 1
	if winner==incumbent:g.mandates+=1
	else:g.turnovers=int(g.get("turnovers",0))+1
	g.party=winner
	g.tax_rate=PLATFORMS[winner].tax;g.funding=PLATFORMS[winner].funding
	g.reserve_target=PLATFORMS[winner].reserve;g.agro_goal=PLATFORMS[winner].agro
	g.last_election={"day":sim.day,"approval":g.approval,"turnout":clampf(.50+.22*float(g.approval)+.08*(1-highest),.3,.85),"party":g.party,"shares":weights,"incumbent":incumbent,"turnover":winner!=incumbent}
	if not g.has("election_history"):g.election_history=[]
	g.election_history.append(g.last_election)
	if g.election_history.size()>32:g.election_history.pop_front()
# Migration uses a subset of genuinely served interregional journeys, not new teleport capacity.
func migrate(sim):
	for r in sim.regions:
		ensure(r);r.relocation.last_in=0.0;r.relocation.last_out=0.0
	var snapshot=sim.transport_snapshot
	if snapshot.is_empty():return
	var before=0.0;var money_before=0.0;var cohort_before=[0.0,0.0,0.0]
	for r in sim.regions:
		before+=float(r.pop);money_before+=float(r.private.household)
		for k in range(3):cohort_before[k]+=float(r.cohorts[COHORTS[k]])
	var links=[]
	for link in snapshot.links:
		var a=sim.regions[int(link.from)];var b=sim.regions[int(link.to)]
		var pop=float(a.pop);var dst_pop=float(b.pop)
		if pop<100 or minf(float(b.stats.food),minf(float(b.stats.water),float(b.stats.power)))<.999:continue
		var spare=maxf(0,float(b.stats.housing)*.94-dst_pop)
		if spare<=0:continue
		var pressure=maxf(0,pop-float(a.stats.housing)*.98)
		if a.hazard_days>0:pressure+=pop*.004
		pressure+=pop*float(a.get("hunger",0))*.01
		var jobs_advantage=maxf(0,float(b.stats.employment)-float(a.stats.employment))
		pressure+=pop*jobs_advantage*.001
		var moved=minf(pressure*.12,minf(spare,minf(float(link.passengers)*30*.025,maxf(0,pop*.001-float(a.relocation.last_out)))))
		if moved<=.01:continue
		# Bank-held household savings follow residents; reserves transfer with them.
		var deposits=minf(float(a.private.household)*moved/pop,maxf(0,float(a.private.reserves)))
		a.private.household-=deposits;a.private.reserves-=deposits;b.private.household+=deposits;b.private.reserves+=deposits
		for key in COHORTS:
			var people=float(a.cohorts[key])*moved/pop
			a.cohorts[key]-=people;b.cohorts[key]+=people
		a.pop-=moved;b.pop+=moved
		a.relocation.outgoing+=moved;b.relocation.incoming+=moved;a.relocation.last_out+=moved;b.relocation.last_in+=moved
		a.relocation.deposit_out+=deposits;b.relocation.deposit_in+=deposits
		links.append({"from":a.id,"to":b.id,"people":moved,"mode":link.mode,"deposits":deposits})
	var after=0.0;var money_after=0.0;var cohort_after=[0.0,0.0,0.0]
	for r in sim.regions:
		after+=float(r.pop);money_after+=float(r.private.household)
		for k in range(3):cohort_after[k]+=float(r.cohorts[COHORTS[k]])
		r.children_share=float(r.cohorts.children)/maxf(1,float(r.pop));r.senior_share=float(r.cohorts.seniors)/maxf(1,float(r.pop))
	sim.migration_snapshot={"day":sim.day,"links":links,"population_error":after-before,"deposit_error":money_after-money_before,"cohort_errors":[cohort_after[0]-cohort_before[0],cohort_after[1]-cohort_before[1],cohort_after[2]-cohort_before[2]]}
func invariant(sim)->bool:
	var local_debt=0.0;var grants=0.0;var billed_in=0.0;var billed_out=0.0;var paid=0.0;var received=0.0;var incoming=0.0;var outgoing=0.0;var money_in=0.0;var money_out=0.0;var owed=0.0;var claimed=0.0;var write_in=0.0;var write_out=0.0
	for r in sim.regions:
		if not r.has("government"):continue
		var g=r.government
		if not is_finite(float(g.cash)) or float(g.cash)<-.001 or float(g.debt)<-.001:return false
		var expected=float(g.taxes)+float(g.grants)+float(g.borrowed)-float(g.repaid)-float(g.interest_paid)-float(g.spent)
		if absf(expected-float(g.cash))>maxf(.01,maxf(absf(expected),float(g.spent))*1e-8):return false
		if absf(float(g.borrowed)-float(g.repaid)-float(g.debt))>maxf(.01,float(g.borrowed)*1e-8):return false
		if not g.last.is_empty() and absf(float(g.last.error))>.01:return false
		local_debt+=float(g.debt);grants+=float(g.grants)
		var t=r.trade_finance;billed_in+=float(t.import_billed);billed_out+=float(t.export_billed);paid+=float(t.paid);received+=float(t.received)
		if absf(float(t.import_billed)-float(t.paid)-float(t.unsettled)-float(t.get("import_writeoffs",0)))>maxf(.01,float(t.import_billed)*1e-8):return false
		if absf(float(t.export_billed)-float(t.received)-float(t.get("receivable",0))-float(t.get("export_writeoffs",0)))>maxf(.01,float(t.export_billed)*1e-8):return false
		owed+=float(t.unsettled);claimed+=float(t.get("receivable",0));write_in+=float(t.get("import_writeoffs",0));write_out+=float(t.get("export_writeoffs",0))
		var m=r.relocation;incoming+=float(m.incoming);outgoing+=float(m.outgoing);money_in+=float(m.deposit_in);money_out+=float(m.deposit_out)
	if absf(local_debt-float(sim.accounts.get("Regional loan receivable",0)))>maxf(.01,local_debt*1e-8):return false
	if absf(grants-float(sim.accounts.get("Regional equalization grants",0)))>maxf(.01,grants*1e-8):return false
	if absf(billed_in-billed_out)>maxf(.01,billed_in*1e-8) or absf(paid-received)>maxf(.01,paid*1e-8):return false
	if absf(owed-claimed)>maxf(.01,owed*1e-8) or absf(write_in-write_out)>maxf(.01,write_in*1e-8):return false
	var arrears=0.0
	for row in sim.trade_arrears.values():arrears+=float(row.amount)
	if absf(arrears-owed)>maxf(.01,owed*1e-8):return false
	if absf(incoming-outgoing)>maxf(.01,incoming*1e-8) or absf(money_in-money_out)>maxf(.01,money_in*1e-8):return false
	if not sim.migration_snapshot.is_empty():
		var m=sim.migration_snapshot
		if absf(float(m.population_error))>.001 or absf(float(m.deposit_error))>.001:return false
		for v in m.cohort_errors:
			if absf(float(v))>.001:return false
	return true
