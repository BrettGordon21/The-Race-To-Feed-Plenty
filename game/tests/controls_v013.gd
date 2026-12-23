extends SceneTree
var errors=0

func check(ok:bool,description:String):
	if not ok:errors+=1
	print("PASS " if ok else "FAIL ",description)

func _initialize():
	call_deferred("run")

func run():
	var ui=load("res://main.tscn").instantiate()
	root.add_child(ui)
	await process_frame
	await process_frame
	ui.detail_window.hide()
	await process_frame
	var m=ui.map
	var ctrl=m.controls
	for action in ["district","fit","district","regional"]:
		ui.perform_action(action)
		ctrl.tick(m,.15,ui.viewport_container)
		check(m.zoom>16 and m.zoom<44,"intermediate frame "+action)
		ctrl.tick(m,.16,ui.viewport_container)
		check(is_equal_approx(m.zoom,16 if action=="district" else 44) and ctrl.transition.is_empty(),"complete "+action)
	var screen=ui.viewport_container.size*.4
	var routed=InputEventMouseButton.new()
	routed.position=ui.viewport_container.global_position+screen
	routed.button_index=MOUSE_BUTTON_WHEEL_UP
	routed.pressed=true
	root.push_input(routed,true)
	check(is_equal_approx(m.zoom,44*.86),"window routes wheel once")
	routed.position=Vector2(15,15)
	root.push_input(routed,true)
	check(is_equal_approx(m.zoom,44*.86),"outside map leaves camera unchanged")
	var gesture=InputEventPanGesture.new()
	gesture.position=ui.viewport_container.global_position+screen
	gesture.delta=Vector2(3,2)
	var old=m.target
	root.push_input(gesture,true)
	check(m.target!=old,"window routes trackpad pan")
	var key=InputEventKey.new()
	key.keycode=KEY_3
	key.pressed=true
	root.push_input(key,true)
	check(m.street_perspective,"window routes camera shortcut")
	m.fit()
	var anchor=Plane(Vector3.UP,0).intersects_ray(m.camera.project_ray_origin(screen),m.camera.project_ray_normal(screen))
	var pinch=InputEventMagnifyGesture.new()
	pinch.factor=1.4
	pinch.position=screen
	ui.viewport_container.gui_input.emit(pinch)
	check(m.zoom<44 and m.camera.unproject_position(anchor).distance_to(screen)<.2,"pinch anchors at cursor")
	var pan=InputEventPanGesture.new()
	pan.delta=Vector2(2,0)
	var start=m.target
	var zoom=m.zoom
	ui.viewport_container.gui_input.emit(pan)
	check(m.target!=start and m.zoom==zoom,"horizontal two-finger pan")
	var x=m.target-start
	start=m.target
	pan.delta=Vector2(0,2)
	ui.viewport_container.gui_input.emit(pan)
	check(m.target!=start and absf(x.dot(m.target-start))<.001 and m.zoom==zoom,"vertical swipe pans independently")
	var wheel=InputEventMouseButton.new()
	wheel.position=screen
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	wheel.pressed=true
	ui.viewport_container.gui_input.emit(wheel)
	check(is_equal_approx(m.zoom,zoom*.86),"single wheel increment")
	m.pan_by(Vector2(50000,10000))
	check(abs(m.target.x)<=26 and abs(m.target.z)<=26,"bounded pan")
	m.fit()
	Input.action_press("city_north")
	ctrl.tick(m,.03,ui.viewport_container)
	start=m.target
	ctrl.tick(m,.03,ui.viewport_container)
	Input.action_release("city_north")
	check(start!=Vector3.ZERO and start!=m.target,"held movement")
	ctrl.stop()
	check(ctrl.rebind("focus",KEY_S)!="","reject duplicate key")
	check(ctrl.rebind("focus",KEY_P)=="","accept unused key")
	var config=ConfigFile.new()
	ctrl.options.pan=1.5
	ctrl.save_config(config)
	ctrl.bind(ctrl.DEFAULTS)
	ctrl.options.pan=1.0
	ctrl.load_config(config)
	check(ctrl.bindings.focus==[KEY_P] and ctrl.options.pan==1.5,"restore camera preferences")
	ui.set_speed(20)
	ui.perform_action("pause")
	ui.perform_action("pause")
	check(ui.speed==20,"resume prior speed")
	ui.set_speed(0)
	ui.perform_action("street")
	start=m.target
	ui.switch_region(1)
	ui.switch_region(0)
	check(m.target==start and m.street_perspective,"region restores street view")
	ui.toggle_hud()
	check(ui.viewport_container.is_visible_in_tree() and not ui.search.is_visible_in_tree(),"map remains visible without HUD")
	ui.toggle_hud()
	for kind in ["controls","research","goals"]:
		ui.open_detail(kind)
		check(ui.detail_content.get_child_count()>0 and not ui.camera_active(),"modal "+kind)
		ui.detail_window.hide()
	ui.choose_build("res_low")
	var cash=ui.sim.cash
	ui.parcel_preview(Vector2i(1,2))
	check(ui.preview.visible and cash==ui.sim.cash,"non-mutating placement preview")
	ui.mini_map.show()
	await process_frame
	var click=InputEventMouseButton.new()
	click.pressed=true
	click.button_index=MOUSE_BUTTON_LEFT
	click.position=ui.mini_map.size*.51
	ui.mini_map._gui_input(click)
	check(m.target==m.map_position(Vector2i(10,10)),"minimap moves without construction")
	ui.perform_action("rotate_site")
	check(ui.orientation==1,"placement rotation")
	var site=ui.tutorial_parcel()
	if site.x>=0:
		ui.on_parcel(site)
		check(ui.sim.get_tile(0,site).get("orientation",0)==1,"construction retains orientation")
		ui.perform_action("copy_site")
		check(ui.orientation==1 and ui.build_id=="res_low","copy selected project")
	var before=ui.sim.cash
	var route=ui.road_plan(Vector2i(0,0),Vector2i(4,3),1.0)
	check(ui.sim.cash==before and (route.error!="" or route.points.size()>0),"road quote does not spend cash")
	ui.perform_action("performance")
	m.set_quality(2)
	for id in m.Models.MODELS:
		var scene=m.Models.instance(id)
		check(scene.get_child_count()>0 and scene.get_meta("model_id")==id,"imported "+id)
		scene.free()
	var audio=preload("res://scripts/city_audio.gd").new()
	root.add_child(audio)
	audio.update_mix(m,-24,.02)
	check(audio.traffic.stream.data.size()>0 and audio.chime.stream.data.size()>0,"audio buffers")
	audio.queue_free()
	await create_timer(.3).timeout
	print("CONTROLS V013 failures ",errors)
	ui.queue_free()
	await process_frame
	quit(errors)
