extends RefCounted
const TRIALS=["continuation","fresh","independence","food_ban","trade_ban","renewable","water","climate","hazards","depression","debt","growth12","growth15","containment","aging","closed","logistics","combined"]

static func configure(sim,name:String):
	var st=sim.outlook.civic.state
	st.stress=name
	st.start=sim.day
	st.security.closed=name=="closed"
	if name in ["growth12","growth15"]:st.target=12e9 if name=="growth12" else 15e9
	if name=="independence":st.security.reserve_days=180
	if name=="logistics":
		for i in range(8):
			sim.outlook.schedule(sim,i,(i+2)%8,"goods",250,true)
		st.focus=5
	if name=="combined":sim.rng.seed=150031
	if name=="debt":
		sim.interest_rate=.16
		sim.borrow(sim.stats.pop*.025)
	if name=="aging":
		for r in sim.regions:
			var retirees=.3*r.cohorts.adults
			r.cohorts.adults-=retirees
			r.cohorts.seniors+=retirees

static func shock(sim,stress:String):
	var elapsed=sim.day-sim.outlook.civic.state.start
	if stress=="climate" and elapsed%60==1:
		var i=int(elapsed/60)%8
		sim.disaster(i,"Drought")
		sim.disaster((i+3)%8,"Heat wave")
	if stress=="hazards" and elapsed%30==1:
		sim.disaster(int(elapsed/30)%8,"Blackout")
	if stress=="combined" and elapsed%45==1:
		for n in range(3):sim.disaster(sim.rng.randi_range(0,7),"random")
	if stress=="debt" and elapsed%365==1:
		var amount=maxf(0,sim.cash*.15)
		sim.post("Debt crisis losses","Cash",amount,"Sovereign refinancing shock")
	if stress=="containment" and elapsed%30==1 and sim.cash>=10000:
		if sim.outlook.civic.state.repository-sim.outlook.civic.state.sealed<50000000:sim.outlook.civic.commission(sim)
	if stress=="depression" and elapsed%30==0:
		for r in sim.regions:r.macro.demand=minf(.55,r.macro.demand)
