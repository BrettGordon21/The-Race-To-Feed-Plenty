extends RefCounted
const R=preload("res://scripts/recovery.gd")
const O=preload("res://scripts/objectives.gd")
const COLORS=["76ae83","539264","2b7456","986f9d","4e9bb3","486ba9","d79257","b96042","bbac61","a1907f","849aa5","68adb1","c4798c","70ad59","38674b"]

static func show(ui,c,tab):
	var s=ui.sim
	var st=s.outlook.civic.state
	var r=s.regions[ui.region]
	match tab:
		"Goals":
			ui.subheading(c,"Victory monitor","One day can miss several requirements.")
			var a=st.get("review",{})
			if a.is_empty():
				ui.label(c,"Advance one day to start recording.",14,ui.MUTED)
				return
			ui.resource_line(c,"Qualifying days","%d / %d"%[a.days-a.missed,a.days])
			ui.resource_line(c,"Current / best new streak","%d / %d days"%[a.streak,a.best])
			ui.resource_line(c,"Streak inherited on entry",str(a.inherited))
			ui.resource_line(c,"Longest interruption",str(a.worst_outage)+" days")
			ui.resource_line(c,"Last recovery","Day "+str(a.last_recovery) if a.last_recovery>=0 else "None recorded")
			for n in range(O.RULES.size()):
				var key=O.RULES[n]
				var rule=["≥ 8B","≥ 99.9%","≥ 99.9%","≥ 99.9%","< 3%","< 10%"][n]
				ui.resource_line(c,("▼ " if n in a.current else "✓ ")+key.capitalize()+"  "+rule,str(a.counts[n])+" missed days")
			for tag in a.regions:
				var data=tag.split("/")
				ui.resource_line(c,s.geography[int(data[0])].name,data[1].capitalize()+" • "+str(a.regions[tag])+" days")
			if not s.scenario_data.is_empty():
				ui.resource_line(c,s.scenario_data.name,s.scenario_result if s.scenario_result!="" else s.scenario_data.get("mode","deadline").capitalize()+" by day "+str(s.scenario_until))
		"Recovery":
			ui.subheading(c,"Regional response","Select a measure to enable or suspend it. Autoplay may reactivate policies during shortages.")
			var notes=["Fund up to $4 per resident in poverty daily.","Sort waste into usable materials at $95/t.","Cut domestic demand 10% for $0.10 per resident daily.","Mill local grain at $75/t during shortages.","Serve food orders first on the shared network.","Cover loan risk for $0.25 per resident daily when credit is low."]
			for i in range(R.POLICIES.size()):
				var name=R.POLICIES[i]
				ui.button(c,("✓  " if R.policy(r,name) else "+  ")+name,func():R.toggle(r,name,not R.policy(r,name));ui.populate_detail())
				ui.label(c,notes[i],12,ui.MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			ui.resource_line(c,"Wage replacement","$"+s.fmt(r.get("relief",0))+"M")
			ui.resource_line(c,"Reprocessed waste",s.fmt(r.get("circular_mass",0))+" t")
			ui.resource_line(c,"Emergency meal production",s.fmt(r.get("meals",0))+" t")
			var net=r.get("net_water",0)
			var stock=r.aquifer+r.reserves.freshwater
			ui.resource_line(c,"Freshwater • last 30 days",s.fmt(net))
			ui.resource_line(c,"Projected depletion","%.1f years"%(stock/-net*30/365) if net<0 else "No decline measured")
			ui.label(c,"Projection assumes the last 30 days continue. Seasonal changes can reverse the trend.",12,ui.MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			ui.button(c,"Review treasury and spending",func():ui.open_detail("ledger"))
		"Zones":district(ui,c,r)
		"Families":
			ui.subheading(c,"Household sample","Illustrative local households drawn from regional indicators. Updated every 30 days. The sample does not add residents to the census.")
			for f in r.get("families",[]):
				var surname=["Lin","Silva","Khan","Reed","Patel","Vega","Ali","Kim","Rossi","Ellis","Chen","Marin"][f.id%100]
				var role="Retired" if f.age>=67 else "Employed" if f.employed else "Seeking work"
				ui.label(c,"%s family  ·  %s  ·  age %d"%[surname,role,f.age],15,ui.ACCENT,true)
				ui.resource_line(c,"Monthly income / rent","$%.0f / $%.0f"%[f.pay,f.rent])
				ui.resource_line(c,"Savings • average trip","$%s  •  %.0f min"%[s.fmt(f.savings),f.travel])
				ui.resource_line(c,"Change across %d observations"%f.history.size(),"$"+s.fmt(f.history[-1][1]-f.history[0][1]))
				ui.rule(c)
			if not r.has("families"):ui.label(c,"First survey at month end.",14,ui.MUTED)
		"Lines":services(ui,c,r)
		"Labs":
			ui.subheading(c,"Field research","Fund a second track at $8M per day. Each stage requires the matching applied level. Changing branches resets partial work.")
			if not st.has("labs"):
				ui.label(c,"Advance one day to initialize research.",14,ui.MUTED)
				return
			var lab=st.labs
			var effects=["Farm yield +1%","Transit losses −5% of base","Facility power demand −0.5%","Water need −0.5%","Fill capacity +2.5%","Road trips +1%","Isolation +500 t/day","Medical capacity +1%","Education +1%","Build time −1%","Study rate +2.5%","Farm yield +0.5%"]
			for i in range(12):
				var n=lab.levels[i]
				ui.resource_line(c,R.LABS[i]+"  %d/10"%n,effects[i])
				if n==10:continue
				var active=lab.branch==i
				ui.button(c,("Pause • " if active else "Fund • ")+R.METHODS[n]+"  %d / %d days"%[lab.days if active else 0,180*(n+1)],func():
					if not active and lab.get("previous",-1)!=i:lab.days=0
					lab.previous=i
					lab.branch=-1 if active else i
					ui.populate_detail()).disabled=not active and st.levels[i]<=n

static func district(ui,c,r):
	var s=ui.sim
	ui.subheading(c,"Adjacent district","20 × 20 parcels grouped into 25 blocks. First block includes $18,000M for connections. Work takes 180 days.")
	var select=OptionButton.new()
	c.add_child(select)
	for i in range(R.ZONES.size()):
		select.add_item("%s   •   $%dM   •   %.1fM homes   •   %.1fM jobs"%[R.ZONES[i],R.COST[i],R.HOMES[i],R.JOBS[i]])
	select.select(ui.zone_choice)
	select.item_selected.connect(func(i):ui.zone_choice=i;ui.populate_detail())
	var grid=GridContainer.new()
	grid.columns=5
	c.add_child(grid)
	var blocks=r.get("district",{})
	if not blocks.is_empty():
		ui.button(c,"View district in 3D",func():
			ui.map.refresh_sites()
			ui.map.controls.stop()
			ui.map.target=ui.map.Annex.CENTER
			ui.map.zoom=46
			ui.map.pitch=1.02
			ui.map.position_camera()
			ui.detail_window.hide())
	for n in range(25):
		var block=blocks.get(str(n),{})
		var kind=block.get("zone",-1)
		var caption="+" if kind<0 else R.ZONES[kind]
		if block.get("ready",0)>s.day:caption="%d d"%(block.ready-s.day)
		var tile=ui.button(grid,caption,func():confirm_zone(ui,r,n,ui.zone_choice))
		tile.custom_minimum_size=Vector2(100,51)
		tile.clip_text=true
		if n==ui.zone_highlight:tile.text="▶ "+caption
		tile.tooltip_text=R.develop(s,r,n,ui.zone_choice,false)
		if kind>=0:tile.self_modulate=Color(COLORS[kind]).lightened(.33)
	var a=R.capacity(r,s.day)
	ui.resource_line(c,"Occupied blocks","%d / 25"%blocks.size())
	ui.resource_line(c,"Commissioned housing / jobs",s.fmt(a.homes)+" / "+s.fmt(a.jobs))
	ui.resource_line(c,"Additional power","%.1f MW"%a.power)

static func confirm_zone(ui,r,n,k):
	var s=ui.sim
	var quote=R.develop(s,r,n,k,false)
	if not quote.begins_with("Zone "):ui.set_toast(quote);return
	var dialog=ConfirmationDialog.new()
	ui.detail_window.add_child(dialog)
	dialog.title="Review block %d"%(n+1)
	dialog.dialog_text=quote+"\n%.0f t concrete  •  %.0f t steel"%[R.COST[k]*5,R.COST[k]*.5]
	dialog.confirmed.connect(func():
		if is_same(s.regions[ui.region],r) and R.develop(s,r,n,k,false)==quote:
			ui.set_toast(R.develop(s,r,n,k,true))
			ui.update_all(true)
		else:ui.set_toast("Conditions changed. Review again.")
		dialog.queue_free()
		ui.populate_detail())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

static func services(ui,c,r):
	ui.subheading(c,"Scheduled services","Select two operating terminals. Fleet setup costs $120M. Each mode supports one regional schedule. More frequent departures increase regional capacity and operating expense.")
	var modes=["bus","metro","rail","ship","air"]
	var types=[["bus","intermodal_terminal"],["metro"],["metro","intermodal_terminal"],["port"],["airport","intermodal_terminal"]]
	for i in range(modes.size()):
		var mode=modes[i]
		var choices=[]
		for key in r.tiles:
			var t=r.tiles[key]
			if t.id in types[i] and t.remaining==0:choices.append(key)
		var line=r.get("lines",{}).get(mode,{})
		ui.resource_line(c,mode.capitalize(),"%d terminals"%choices.size() if line.is_empty() else "%s → %s • %d min • %s"%[line.a,line.b,line.minutes,"Active" if line.active else "Suspended"])
		if not line.is_empty():ui.button(c,"End service",func():r.lines.erase(mode);ui.populate_detail())
		if choices.size()<2:continue
		var tools=ui.row(c)
		var a=OptionButton.new();var b=OptionButton.new();var freq=OptionButton.new()
		for menu in [a,b,freq]:tools.add_child(menu)
		for key in choices:a.add_item(key);b.add_item(key)
		b.select(1)
		for minutes in [10,20,30,60]:freq.add_item("%d min • $%.2fM/day"%[minutes,6.0/minutes],minutes)
		ui.button(tools,"Fund $120M",func():
			ui.set_toast(R.service(ui.sim,r,mode,ui.sim.coords(choices[a.selected]),ui.sim.coords(choices[b.selected]),freq.get_selected_id()))
			ui.populate_detail())
