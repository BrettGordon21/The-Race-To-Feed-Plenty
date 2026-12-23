extends RefCounted
## Authoritative public double-entry balances in [whole millions, remaining cents].
## Two integer limbs avoid int64 overflow: one million dollars = 100,000,000¢.
## Amounts are rounded once on entry; floating-point model prices are estimates.
const BASE:int=100000000
var balances:Dictionary={}
var postings:int=0
var baseline:Dictionary={}
var opening_day:int=0
var opening_adjustment:Array=[0,0]
func pair(amount:float)->Array:
	var whole=floori(amount)
	var minor=roundi((amount-float(whole))*BASE)
	if minor>=BASE:whole+=1;minor-=BASE
	return [whole,minor]
func value(a:Array)->float:
	return float(a[0])+float(a[1])/BASE
func valid_pair(a)->bool:
	return a is Array and a.size()==2 and is_finite(float(a[0])) and is_finite(float(a[1])) and float(a[0])==float(int(a[0])) and float(a[1])==float(int(a[1])) and int(a[1])>=0 and int(a[1])<BASE and absf(float(a[0]))<9007199254740992.0
func signed_add(a:Array,whole:int,minor:int):
	var lo=int(a[1])+minor
	var hi=int(a[0])+whole
	if lo>=BASE:lo-=BASE;hi+=1
	elif lo<0:lo+=BASE;hi-=1
	a[0]=hi;a[1]=lo
func add(account:String,whole:int,minor:int):
	if not balances.has(account):balances[account]=[0,0]
	signed_add(balances[account],whole,minor)
func residual()->Array:
	var total=[0,0]
	for a in balances.values():signed_add(total,int(a[0]),int(a[1]))
	return total
func initialize(legacy:Dictionary,day:int):
	balances={};postings=0;opening_day=day;opening_adjustment=[0,0]
	for k in legacy:balances[k]=pair(float(legacy[k]))
	var total=residual()
	# An explicitly named, noncash opening correction preserves every legacy balance.
	if total!=[0,0]:
		add("Legacy opening reconciliation",-int(total[0]),-int(total[1]))
		opening_adjustment=balances["Legacy opening reconciliation"].duplicate()
	baseline=balances.duplicate(true)
func post(debit:String,credit:String,amount:float)->Array:
	var a=pair(amount)
	add(debit,int(a[0]),int(a[1]));add(credit,-int(a[0]),-int(a[1]))
	postings+=1
	return a
func projection()->Dictionary:
	var result={}
	for k in balances:result[k]=value(balances[k])
	return result
func audit(accounts:Dictionary,cash:float)->bool:
	if not balances.has("Cash") or balances.size()!=accounts.size():return false
	for k in balances:
		if not valid_pair(balances[k]) or not accounts.has(k) or float(accounts[k])!=value(balances[k]):return false
	return residual()==[0,0] and cash==value(balances.Cash)
func snapshot()->Dictionary:
	return {"format":"million-and-cent/v1","balances":balances,"postings":postings,"baseline":baseline,"opening_day":opening_day,"opening_adjustment":opening_adjustment}
func restore(saved:Dictionary)->bool:
	if saved.get("format","")!="million-and-cent/v1" or not saved.get("balances",{}) is Dictionary:return false
	balances={}
	for k in saved.balances:
		var a=saved.balances[k]
		if not valid_pair(a):return false
		balances[k]=[int(a[0]),int(a[1])]
	postings=int(saved.get("postings",0));opening_day=int(saved.get("opening_day",0))
	baseline=saved.get("baseline",balances.duplicate(true))
	if not baseline is Dictionary or postings<0 or opening_day<0:return false
	var opening_residual=[0,0]
	for k in baseline:
		if not valid_pair(baseline[k]):return false
		baseline[k]=[int(baseline[k][0]),int(baseline[k][1])]
		signed_add(opening_residual,int(baseline[k][0]),int(baseline[k][1]))
	if opening_residual!=[0,0]:return false
	opening_adjustment=saved.get("opening_adjustment",[0,0])
	return valid_pair(opening_adjustment) and residual()==[0,0] and balances.has("Cash")
func cents_text(a:Array)->String:
	var hi=int(a[0]);var lo=int(a[1])
	if hi<0:
		if lo==0:return "-"+str(-hi)+"00000000"
		hi=-hi-1;lo=BASE-lo
		return "-"+(str(hi) if hi>0 else "")+("%08d"%lo if hi>0 else str(lo))
	return str(hi)+("%08d"%lo) if hi>0 else str(lo)

func statement(day:int)->Dictionary:
	var income=[0,0];var spending=[0,0];var financing=[0,0];var cash_change=[0,0]
	var lines={};var exact_lines={}
	for k in balances:
		var delta=balances[k].duplicate();var old=baseline.get(k,[0,0])
		signed_add(delta,-int(old[0]),-int(old[1]))
		if delta==[0,0]:continue
		if k=="Cash":cash_change=delta;continue
		lines[k]=value(delta);exact_lines[k]=delta
		if k in ["Public debt","Reserve deposits","Opening equity","Regional loan receivable","Legacy opening reconciliation"]:signed_add(financing,-int(delta[0]),-int(delta[1]))
		elif int(delta[0])<0:signed_add(income,-int(delta[0]),-int(delta[1]))
		else:signed_add(spending,int(delta[0]),int(delta[1]))
	var error=cash_change.duplicate()
	signed_add(error,-int(income[0]),-int(income[1]));signed_add(error,int(spending[0]),int(spending[1]));signed_add(error,-int(financing[0]),-int(financing[1]))
	baseline=balances.duplicate(true)
	return {"day":day,"revenue":value(income),"expenditure":value(spending),"financing":value(financing),"surplus":value(income)-value(spending),"cash_change":value(cash_change),"balance_error":value(error),"lines":lines,"fixed":{"revenue":income,"expenditure":spending,"financing":financing,"cash_change":cash_change,"residual":error,"lines":exact_lines}}
