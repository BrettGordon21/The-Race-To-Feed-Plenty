extends SceneTree
# Keep two recoverable matched checkpoints. A process interruption during a
# rename cannot invalidate both the previous and current generations.
func matched_pair(report_path:String,save_path:String)->bool:
	if not FileAccess.file_exists(report_path) or not FileAccess.file_exists(save_path):return false
	var report=JSON.parse_string(FileAccess.get_file_as_string(report_path))
	var snapshot=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	return report is Dictionary and snapshot is Dictionary and int(report.get("end_day",-1))==int(snapshot.get("day",-2)) and int(report.get("extended_goal_days",-1))==int(snapshot.get("extended_goal_days",-2))

func checkpoint(out:String,sim:Civilization,director:AutoDirector)->bool:
	var report=out+".checkpoint.json";var save=out+".checkpoint.save.json"
	var next_report=out+".next.json";var next_save=out+".next.save.json"
	var f=FileAccess.open(next_report,FileAccess.WRITE)
	if f==null:return false
	f.store_string(JSON.stringify(director.report()));f.close()
	sim.save_path=next_save;sim.save_game()
	if not matched_pair(next_report,next_save):return false
	if matched_pair(report,save):
		DirAccess.copy_absolute(report,out+".previous.json")
		DirAccess.copy_absolute(save,out+".previous.save.json")
	if DirAccess.rename_absolute(next_save,save)!=OK:return false
	if DirAccess.rename_absolute(next_report,report)!=OK:return false
	return matched_pair(report,save)

func _initialize():
	var sim=Civilization.new()
	var out=OS.get_environment("AUTOPLAY_OUTPUT")
	var duration=int(OS.get_environment("AUTOPLAY_DAYS")) if not OS.get_environment("AUTOPLAY_DAYS").is_empty() else 365*500
	var source=OS.get_environment("AUTOPLAY_START")
	if not source.is_empty():
		if source.ends_with(".checkpoint.save.json"):
			var prefix=source.trim_suffix(".checkpoint.save.json")
			if not matched_pair(prefix+".checkpoint.json",source):
				if matched_pair(prefix+".previous.json",prefix+".previous.save.json"):source=prefix+".previous.save.json"
				else:push_error("No matched resume checkpoint; preserve your test files.");quit(2);return
			# Archive the previous run before beginning a new report so daily minima survive restarts.
			var original_report=source.trim_suffix(".save.json")+".json"
			var archive_report=JSON.parse_string(FileAccess.get_file_as_string(original_report))
			var archived=prefix+".segment_"+str(int(archive_report.end_day))
			if DirAccess.copy_absolute(original_report,archived+".json")!=OK or DirAccess.copy_absolute(source,archived+".save.json")!=OK:
				push_error("Could not archive matched resume segment.");quit(2);return
		sim.save_path=source
		if not sim.load_game().begins_with("Local"):
			push_error("Start snapshot cannot be loaded.");quit(2);return
	var eternal=OS.get_environment("V016_ETERNAL")=="1"
	if eternal:
		if not sim.start_scenario("resilience_39").begins_with("Scenario started"):quit(5);return
		print("ETERNAL ",sim.scenario_started," ",sim.scenario_until)
	var target=OS.get_environment("AUTOPLAY_TARGET_DAY")
	if not target.is_empty():duration=int(target)-sim.day
	if duration<=0:
		print("Requested final day already reached: ",sim.day)
		quit();return
	if out.is_empty():out=ProjectSettings.globalize_path("user://race_long_test")
	var director=AutoDirector.new(sim)
	director.strategy=OS.get_environment("AUTOPLAY_STRATEGY") if not OS.get_environment("AUTOPLAY_STRATEGY").is_empty() else "Balanced"
	director.start(source.is_empty() and not eternal,duration)
	director.max_samples=128
	if OS.has_environment("V016_SEED"):sim.rng.seed=int(OS.get_environment("V016_SEED"))
	var trial=OS.get_environment("V015_TRIAL")
	if trial!="":
		if not trial in sim.Trials.TRIALS:quit(4);return
		sim.Trials.configure(sim,trial)
		director.max_samples=128
		print("CONDITION ",trial)
	var mode=OS.get_environment("V014_STRESS")
	if mode!="":
		sim.outlook.civic.state.stress=mode
		if mode=="growth":sim.outlook.civic.state.target=10000000000.0
		print("CONDITION ",mode)
	if OS.get_environment("AUTOPLAY_ELECTIONS")=="1":sim.elections_enabled=true
	var start=sim.day
	print("ACTUAL ENGINE START day=",start," target=",start+duration," daily steps=",duration)
	var tick=Time.get_ticks_msec()
	var checkpoint_days=365*clampi(int(OS.get_environment("AUTOPLAY_CHECKPOINT_YEARS")) if not OS.get_environment("AUTOPLAY_CHECKPOINT_YEARS").is_empty() else 1,1,10)
	for i in range(duration):
		director.before_day()
		sim.simulate_day()
		director.after_day()
		if (i+1)%365==0 or i==duration-1:
			print("YEAR ",float(i+1)/365," DAY ",sim.day," POP ",sim.stats.pop," FOOD ",sim.stats.food," WATER ",sim.stats.water," POWER ",sim.stats.power," WASTE ",sim.stats.waste_pressure," URANIUM ",sim.market_reserves.uranium," GOAL ",sim.goal_days," EXTENDED ",sim.extended_goal_days," RESEARCH ",sim.research," REFITS ",director.retrofits," FLAGS ",director.issues)
		if (i+1)%checkpoint_days==0 or i==duration-1:
			if not checkpoint(out,sim,director):
				push_error("Checkpoint write failed.");quit(3);return
			var meta=FileAccess.open(out+".progress.json",FileAccess.WRITE)
			if meta:meta.store_string(JSON.stringify({"start_day":start,"end_day":sim.day,"target_day":start+duration,"completed_days":sim.day-start,"extended_goal_days":sim.extended_goal_days,"population":sim.stats.pop,"food":sim.stats.food,"water":sim.stats.water,"power":sim.stats.power,"waste_pressure":sim.stats.waste_pressure,"complete":sim.day>=start+duration}))
	director.running=false;director.sample()
	var f=FileAccess.open(out,FileAccess.WRITE)
	if f:f.store_string(JSON.stringify(director.report(),"  "))
	sim.save_path=out+".save.json";sim.save_game()
	print("FINAL ",sim.day-start," days; elapsed ms ",Time.get_ticks_msec()-tick," longest legacy ",sim.longest_goal_days," longest extended ",sim.longest_extended)
	quit(0 if director.issues.is_empty() else 1)
