extends RefCounted

# All figures come from the selected region or retained civic history.
# These views never advance the model or consume simulation randomness.
static func newspaper(ui,c):
	var sim=ui.sim
	var st=sim.outlook.civic.state
	var r=sim.regions[ui.region]
	var s=r.stats
	ui.subheading(c,"The Regional Record","Edition %d   •   %s"%( [sim.day,sim.geography[r.id].name] ))
	var title="Essential services reach 99.9% coverage"
	var angle="Inspect local jobs and housing"
	var tab="District"
	if r.hazard!="":
		title=r.hazard+" strikes the region"
		angle="Review environmental conditions"
		tab="Environment"
	elif s.food<.999 or r.get("hunger",0)>.05:
		title="Food desk reports %.1f%% coverage and %.1f%% hunger burden"%[100*s.food,100*r.get("hunger",0)]
		angle="Review reserve and farm options"
		tab="Food"
	elif s.power<.999 or s.water<.999:
		title="Utility gaps persist • %.1f%% power and %.1f%% water"%[100*s.power,100*s.water]
		angle="Review local supplies"
		tab="Environment"
	ui.label(c,title,20,ui.TEXT,true).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui.button(c,angle,func():ui.living_tab=tab;ui.populate_detail())
	ui.rule(c)
	ui.label(c,"WORLD ECONOMY",12,ui.GOLD,true)
	if st.history.size()>=2:
		var latest=st.history[-1]
		var prior=st.history[-2]
		ui.resource_line(c,"Last annual population change",sim.fmt(latest[1]-prior[1]))
		ui.resource_line(c,"Change in treasury","$"+sim.fmt(latest[2]-prior[2])+"M")
		ui.resource_line(c,"Annual food imports",sim.fmt(latest[8])+" t")
	else:
		ui.label(c,"Annual comparisons appear after two year-end observations.",12,ui.MUTED)
	ui.resource_line(c,"Local jobs",sim.fmt(s.get("jobs",0)))
	ui.resource_line(c,"Regional housing capacity",sim.fmt(s.get("housing",0)))
	ui.label(c,"CIVIC DISPATCHES",12,ui.GOLD,true)
	var events=st.events.slice(-8)
	events.reverse()
	for entry in events:ui.resource_line(c,"Day "+str(entry[0]),entry[1])
	for event in sim.log_entries.slice(0,6):
		ui.label(c,"Day %d  •  %s"%[event.day,event.text],12,ui.MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

static func residents(ui,c):
	var sim=ui.sim
	var r=sim.regions[ui.region]
	ui.subheading(c,"Residents","Cohorts, access and daily travel in "+sim.geography[r.id].name)
	for group in r.cohorts:
		ui.resource_line(c,group.capitalize(),sim.fmt(r.cohorts[group]),"%.1f%%"%(100*r.cohorts[group]/maxf(1,r.pop)))
	ui.metric(c,"Preventive care",r.prevention_coverage)
	ui.metric(c,"Pension coverage",r.pension_coverage)
	ui.metric(c,"University access",r.university_access)
	ui.metric(c,"Employment",r.stats.get("employment",0))
	ui.metric(c,"Poverty",r.stats.get("poverty",0))
	var trips=r.get("journey",{})
	ui.resource_line(c,"Average trip","%.1f min"%trips.get("mean_minutes",0))
	ui.resource_line(c,"Traffic delay","%.1f min"%trips.get("traffic_delay_minutes",0))
	for mode in trips.get("modes",{}):ui.resource_line(c,mode.capitalize(),sim.fmt(trips.modes[mode]))
	var modes=ui.row(c)
	for mode in ["Car","Truck","Bus","Pedestrian"]:
		ui.button(modes,"Follow "+mode,func():
			if ui.map.controls.follow(ui.map,mode=="Pedestrian",mode):ui.detail_window.hide()
			else:ui.set_toast("No matching vehicle or pedestrian nearby."))
	ui.button(c,"Review regional routes",func():ui.open_detail("routes"))

static func environment(ui,c):
	var sim=ui.sim
	var r=sim.regions[ui.region]
	ui.subheading(c,"Environmental watch","Active hazard • "+(r.hazard if r.hazard!="" else "None"))
	ui.metric(c,"Groundwater remaining",clampf(r.aquifer/maxf(1,r.aquifer_capacity),0,1))
	ui.metric(c,"Surface water remaining",clampf(r.reserves.freshwater/maxf(1,r.surface_capacity),0,1))
	ui.metric(c,"Soil condition",clampf(r.soil,0,1))
	ui.metric(c,"Air pollution",clampf(r.air,0,1))
	ui.metric(c,"Waste pressure",clampf(r.stats.get("waste_pressure",0),0,1))
	ui.resource_line(c,"Landfill capacity remaining",sim.fmt(r.stats.get("landfill_remaining",0))+" t")
	ui.resource_line(c,"Emergency water cover","%.2f days"%r.stats.get("water_reserve_days",0))
	ui.resource_line(c,"Generation / demand","%.1f / %.1f MW"%[r.stats.get("generation",0),r.stats.get("demand",0)])
	var links=ui.row(c)
	for mode in ["Soil","Flood risk","Food","Traffic"]:
		ui.button(links,mode,func():ui.map.update_overlay(mode);ui.detail_window.hide())
