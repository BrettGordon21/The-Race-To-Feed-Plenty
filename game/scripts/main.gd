extends Node3D
const BG=Color("102328")
const PANEL=Color("172e33")
const INSET=Color("1c383d")
const TEXT=Color("edf4ee")
const MUTED=Color("a1bab7")
const ACCENT=Color("8cd4af")
const GOLD=Color("e7c379")
const BAD=Color("e6967e")
var sim:Civilization
var director:AutoDirector
var auto_summary:RichTextLabel
var auto_button:Button
var bulk_update=false
var auto_days:SpinBox
var auto_victory=false
var menu_open=false
var ambience:AudioStreamPlayer
var tutorial_step=-1
var tutorial_label:Label
var tutorial_start_sites=0
var tutorial_start_day=0
var resume_speed=1
var performance:Label
var alert_button:Button
var camera_levels:OptionButton
var search:LineEdit
var hud_path=[]
var hidden_widgets=[]
var hud_hidden=false
var mini_map
var projects=preload("res://scripts/city_projects.gd").new()
var city_audio
var favorites=[]
var recent=[]
var orientation=0
var preview:MeshInstance3D
var map:RegionalMap
var region=0
var selected=Vector2i(-1,-1)
var diamond_button:Button
var road_selector:OptionButton
var road_kind=0
var build_id=""
var category="Housing"
var speed=0
var elapsed=0.0
var root:Control
var viewport_container:SubViewportContainer
var map_view:SubViewport
var build_list:VBoxContainer
var build_detail:RichTextLabel
var inspector:RichTextLabel
var overview:VBoxContainer
var region_buttons:Array=[]
var category_buttons:Dictionary={}
var header_stats:Dictionary={}
var map_title:Label
var map_status:Label
var time_label:Label
var progress_label:Label
var toast:Label
var status:Label
var build_mode_label:Label
var speed_buttons:Dictionary={}
var level_control:OptionButton
var code_control:OptionButton
var detail_window:Window
var detail_content:VBoxContainer
var detail_type=""
const DistrictReport=preload("res://scripts/district_report.gd")
var zone_choice=0
var zone_highlight=-1
var living_tab="District"
var day_profile=[0,0,0,0]
var detail_text:RichTextLabel
var commodity:OptionButton
var amount_edit:SpinBox
var other_region:OptionButton
var disaster_select:OptionButton
var ticker:Label
var day_count_since_refresh=0
var last_fast_refresh_ms=0
var fast_visual_dirty=false
var starter_help=true
var ui_theme:Theme
var preference_path="user://display_preferences.cfg"
var diagnostic_path="user://beta_diagnostics.json"
var traffic_db=-25.0
var alert_db=-18.0
var ui_db=-24.0
var ambient_volume:float=-24.0
var music_volume:float=-32.0
var test_mode=false
var font_normal=preload("res://assets/Inter_400Regular.ttf")
var font_bold=preload("res://assets/Inter_700Bold.ttf")

func _ready():
	sim=Civilization.new()
	if "--preview-profile" in OS.get_cmdline_user_args():
		sim.save_path="user://v016_preview.json"
		preference_path="user://v016_preview.cfg"
		diagnostic_path="user://v016_preview_diagnostics.json"
	director=AutoDirector.new(sim)
	make_theme()
	test_mode=Array(OS.get_cmdline_user_args()).any(func(a):return str(a).ends_with("smoke-test"))
	if not test_mode:
		ambience=AudioStreamPlayer.new()
		ambience.stream=preload("res://assets/ambient_wind.wav")
		ambience.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		ambience.stream.loop_end=264600
		ambience.volume_db=-24
		add_child(ambience)
		ambience.play()
		city_audio=preload("res://scripts/city_audio.gd").new()
		add_child(city_audio)
	create_ui()
	if not test_mode:load_preferences()
	update_all(true)
	sim.changed.connect(on_model_changed)
	set_toast("Welcome, Director. Select a parcel or choose a construction type. Time is paused.")
	if "--smoke-test" in OS.get_cmdline_user_args():
		call_deferred("smoke_test")
	elif "--benchmark-smoke-test" in OS.get_cmdline_user_args() or "--extended-smoke-test" in OS.get_cmdline_user_args() or "--long-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v010-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v011-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v016-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--eternal-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v015-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v014-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v013-checkpoint-smoke-test" in OS.get_cmdline_user_args() or "--v012-checkpoint-smoke-test" in OS.get_cmdline_user_args():
		call_deferred("benchmark_smoke_test")
	else: call_deferred("open_detail","menu")

func make_style(color:Color,border_color:Color=Color.TRANSPARENT,radius:int=8,pad:int=10)->StyleBoxFlat:
	var s=StyleBoxFlat.new()
	s.bg_color=color
	s.border_color=border_color
	s.set_border_width_all(1 if border_color.a>0 else 0)
	s.set_corner_radius_all(radius)
	s.content_margin_left=pad
	s.content_margin_right=pad
	s.content_margin_top=pad*.60
	s.content_margin_bottom=pad*.60
	return s

func make_theme():
	ui_theme=Theme.new()
	ui_theme.default_font=font_normal
	ui_theme.default_font_size=14
	for k in ["Label","Button","OptionButton","CheckButton","CheckBox","LineEdit","SpinBox","RichTextLabel"]:
		ui_theme.set_color("font_color",k,TEXT)
	ui_theme.set_color("font_pressed_color","Button",BG)
	ui_theme.set_color("font_hover_color","Button",TEXT)
	ui_theme.set_color("font_disabled_color","Button",Color("71888a"))
	ui_theme.set_stylebox("normal","Button",make_style(INSET,Color("2b474b"),6,9))
	ui_theme.set_stylebox("hover","Button",make_style(Color("2b4d50"),ACCENT,6,9))
	ui_theme.set_stylebox("pressed","Button",make_style(ACCENT,ACCENT,6,9))
	ui_theme.set_stylebox("disabled","Button",make_style(Color("253437"),Color("314247"),6,9))
	ui_theme.set_stylebox("focus","Button",make_style(Color.TRANSPARENT,GOLD,6,8))
	ui_theme.set_stylebox("panel","PanelContainer",make_style(PANEL,Color("28484a"),10,12))
	ui_theme.set_stylebox("panel","PopupPanel",make_style(PANEL,Color("3a595a"),9,10))
	ui_theme.set_stylebox("panel","TabContainer",make_style(PANEL))
	ui_theme.set_stylebox("background","ProgressBar",make_style(BG,Color.TRANSPARENT,6,0))
	ui_theme.set_stylebox("fill","ProgressBar",make_style(ACCENT,Color.TRANSPARENT,6,0))
	ui_theme.set_color("font_color","PopupMenu",TEXT)
	ui_theme.set_stylebox("panel","PopupMenu",make_style(PANEL,Color("355757"),8,6))
	ui_theme.set_stylebox("normal","LineEdit",make_style(INSET,Color("355757"),6,8))
	ui_theme.set_stylebox("normal","OptionButton",make_style(INSET,Color("355757"),6,8))
	ui_theme.set_stylebox("hover","OptionButton",make_style(Color("2c4c50"),ACCENT,6,8))
	ui_theme.set_stylebox("pressed","OptionButton",make_style(INSET,ACCENT,6,8))
	ui_theme.set_stylebox("grabber","VScrollBar",make_style(Color("476e6b"),Color.TRANSPARENT,5,1))
	ui_theme.set_stylebox("scroll","VScrollBar",make_style(Color("203a3d"),Color.TRANSPARENT,5,1))

func label(parent:Node,value:String,size:int=14,color:Color=TEXT,bold:bool=false)->Label:
	var l=Label.new()
	l.text=value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	if bold: l.add_theme_font_override("font",font_bold)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func button(parent:Node,value:String,call:Callable,toggle:bool=false)->Button:
	var b=Button.new()
	b.text=value
	b.toggle_mode=toggle
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(call)
	parent.add_child(b)
	return b

func column(parent:Node,separation:int=7)->VBoxContainer:
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",separation)
	parent.add_child(v)
	return v

func row(parent:Node,separation:int=7)->HBoxContainer:
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",separation)
	parent.add_child(h)
	return h

func panel(parent:Node,width:float=0)->VBoxContainer:
	var p=PanelContainer.new()
	if width>0: p.custom_minimum_size.x=width
	parent.add_child(p)
	return column(p,7)

func spacer(parent:Node):
	var s=Control.new()
	s.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(s)

func rule(parent:Node):
	var sep=HSeparator.new()
	sep.modulate=Color("35575b")
	parent.add_child(sep)

func rich(parent:Node,fit:bool=true)->RichTextLabel:
	var r=RichTextLabel.new()
	r.bbcode_enabled=true
	r.fit_content=fit
	r.scroll_active=not fit
	r.add_theme_color_override("default_color",TEXT)
	r.add_theme_font_size_override("normal_font_size",13)
	r.add_theme_font_size_override("bold_font_size",13)
	r.add_theme_font_override("normal_font",font_normal)
	r.add_theme_font_override("bold_font",font_bold)
	parent.add_child(r)
	return r

func create_ui():
	var canvas=CanvasLayer.new()
	add_child(canvas)
	root=Control.new()
	root.theme=ui_theme
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root)
	var bg=ColorRect.new()
	bg.color=BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var margin=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for n in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+n,14)
	root.add_child(margin)
	var layout=column(margin,10)
	var titlebar=row(layout,12)
	var names=column(titlebar,1)
	label(names,"THE RACE TO FEED THE WORLD",24,TEXT,true)
	label(names,"INFINITE SPACE TECHNOLOGIES   /   v0.16.0",10,ACCENT,true)
	spacer(titlebar)
	time_label=label(titlebar,"DAY 001",15,GOLD,true)
	for kv in [[0,"Pause"],[1,"1×"],[4,"4×"],[20,"20×"]]:
		var speed_value=int(kv[0])
		speed_buttons[speed_value]=button(titlebar,kv[1],func(): set_speed(speed_value),true)
	button(titlebar,"+1 day",func(): advance(1))
	button(titlebar,"Menu",func(): set_speed(0);open_detail("menu"))
	auto_button=button(titlebar,"Auto Test",func(): open_detail("autoplay"))
	button(titlebar,"Save",func(): set_toast(PlayerSave.write(sim)))
	button(titlebar,"Load",confirm_load)
	var metrics=row(layout,7)
	for pair in [["Population","pop"],["Treasury","cash"],["Food security","food"],["Water access","water"],["Power access","power"],["Poverty","poverty"]]:
		var metric=panel(metrics)
		metric.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label(metric,pair[0].to_upper(),11,MUTED,true)
		header_stats[pair[1]]=label(metric,"—",23,ACCENT,true)
		var target_panel={"pop":"goals","cash":"ledger","food":"resources","water":"resources","power":"grid","poverty":"civilization"}[pair[1]]
		var card=metric.get_parent()
		card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		card.tooltip_text="Open "+target_panel.capitalize()
		card.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:open_detail(target_panel))
	progress_label=label(layout,"",12,MUTED)
	tutorial_label=label(layout,"",13,GOLD,true)
	tutorial_label.visible=false
	var content=row(layout,9)
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	# Left construction catalog
	var left=panel(content,252)
	label(left,"CONSTRUCTION",15,TEXT,true)
	search=LineEdit.new()
	search.placeholder_text="Search all projects"
	search.clear_button_enabled=true
	search.text_changed.connect(func(_t):refresh_catalog())
	search.text_submitted.connect(func(_t):search.release_focus())
	left.add_child(search)
	var cats=GridContainer.new()
	cats.columns=2
	cats.add_theme_constant_override("h_separation",5)
	cats.add_theme_constant_override("v_separation",4)
	left.add_child(cats)
	for c in ["Housing","Food","Extraction","Manufacturing","Power","Water","Transport","Recovery","Services"]:
		var cat=c
		var b=button(cats,c,func(): choose_category(cat),true)
		b.add_theme_font_size_override("font_size",12)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		category_buttons[c]=b
	button(cats,"Saved / recent",func():choose_category("Saved"))
	var scroll=ScrollContainer.new()
	scroll.custom_minimum_size.y=145
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	build_list=column(scroll,4)
	build_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rule(left)
	build_detail=rich(left)
	build_detail.custom_minimum_size.y=92
	var scales=row(left,5)
	label(scales,"Scale",11,MUTED)
	level_control=OptionButton.new()
	for i in range(1,11): level_control.add_item(str(i)+"×",i)
	level_control.item_selected.connect(func(_i): refresh_build_detail())
	scales.add_child(level_control)
	label(scales,"Code",11,MUTED)
	code_control=OptionButton.new()
	code_control.add_item("Standard")
	code_control.add_item("Enhanced")
	code_control.add_item("Economy")
	code_control.item_selected.connect(func(_i): refresh_build_detail())
	scales.add_child(code_control)
	road_selector=OptionButton.new()
	for kind in range(sim.Roads.NAMES.size()):
		road_selector.add_item(sim.Roads.NAMES[kind])
	road_selector.item_selected.connect(func(kind):
		road_kind=kind
		refresh_build_detail())
	left.add_child(road_selector)
	road_selector.hide()
	diamond_button=button(left,"Diamond interchange",confirm_diamond)
	diamond_button.hide()
	var project_tools=row(left,4)
	button(project_tools,"Inspect",func():choose_category(category))
	button(project_tools,"Move",begin_move)
	button(project_tools,"Undo",undo_build)
	# Map workspace
	var central=PanelContainer.new()
	central.add_theme_stylebox_override("panel",make_style(Color("203d41"),Color("36575b"),10,6))
	central.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_child(central)
	var middle=column(central,4)
	var mapbar=row(middle,6)
	var maphead=column(mapbar,1)
	map_title=label(maphead,"Harbor Crown",19,TEXT,true)
	map_status=label(maphead,"METROPOLITAN COAST",10,ACCENT,true)
	spacer(mapbar)
	var overlay_box=OptionButton.new()
	for o in ["Terrain","Land value","Condition","Water","Power","Air quality","Housing","Traffic","Food","Employment","Healthcare","Education","Soil","Flood risk"]: overlay_box.add_item(o)
	overlay_box.item_selected.connect(func(i): map.update_overlay(overlay_box.get_item_text(i)))
	mapbar.add_child(overlay_box)
	button(mapbar,"Rotate",func(): map.rotate_map())
	button(mapbar,"Fit",func(): perform_action("fit"))
	viewport_container=SubViewportContainer.new()
	viewport_container.stretch=true
	viewport_container.size_flags_vertical=Control.SIZE_EXPAND_FILL
	viewport_container.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	viewport_container.custom_minimum_size=Vector2(380,280)
	viewport_container.mouse_default_cursor_shape=Control.CURSOR_CROSS
	middle.add_child(viewport_container)
	map_view=SubViewport.new()
	map_view.handle_input_locally=false
	map_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	map_view.own_world_3d=true
	map_view.msaa_3d=Viewport.MSAA_2X
	viewport_container.add_child(map_view)
	map=RegionalMap.new()
	map_view.add_child(map)
	map.setup(sim)
	viewport_container.gui_input.connect(map_input)
	map.parcel_clicked.connect(on_parcel)
	map.block_selected.connect(func(number):
		zone_highlight=number
		living_tab="Zones"
		open_detail("living"))
	preview=AssetFoundry.box(map,Vector3(1.89,.22,1.89),Vector3.ZERO,Color.WHITE)
	preview.material_override=StandardMaterial3D.new()
	preview.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	var pointer=AssetFoundry.box(preview,Vector3(.5,.04,.16),Vector3(0,.13,-.77),GOLD)
	pointer.name="Front"
	preview.visible=false
	map.parcel_hovered.connect(parcel_preview)
	viewport_container.mouse_exited.connect(func():preview.hide())
	hud_path=[viewport_container,central,content]
	alert_button=button(mapbar,"Goals",func():open_detail("goals"))
	performance=label(root,"",12,ACCENT,true)
	performance.add_theme_stylebox_override("normal",make_style(Color("102328ef"),ACCENT,4,6))
	performance.mouse_filter=Control.MOUSE_FILTER_IGNORE
	performance.hide()
	var mapfoot=row(middle,5)
	mini_map=preload("res://scripts/district_map.gd").new()
	mini_map.world=map
	root.add_child(mini_map)
	mini_map.size=Vector2(132,132)
	mini_map.hide()
	button(mapfoot,"Map",func():mini_map.visible=not mini_map.visible)
	button(mapfoot,"Build",func():left.get_parent().visible=not left.get_parent().visible)
	button(mapfoot,"Info",func():right_panel_toggle())
	button(mapfoot,"−",func():map.change_zoom(1.21))
	button(mapfoot,"+",func():map.change_zoom(.82))
	var levels=OptionButton.new()
	camera_levels=levels
	for n in ["Regional","District","Street"]:levels.add_item(n)
	levels.item_selected.connect(func(i):map.controls.preset(map,i))
	mapfoot.add_child(levels)
	build_mode_label=label(mapfoot,"INSPECT MODE",12,GOLD,true)
	spacer(mapfoot)
	status=label(mapfoot,"Swipe • Pinch",11,MUTED)
	# Right management
	var right=panel(content,300)
	label(right,"REGIONAL COMMAND",15,TEXT,true)
	var overview_scroll=ScrollContainer.new()
	overview_scroll.custom_minimum_size.y=190
	overview_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	overview_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(overview_scroll)
	overview=column(overview_scroll,5)
	overview.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	rule(right)
	label(right,"PARCEL INSPECTOR",12,MUTED,true)
	inspector=rich(right)
	inspector.custom_minimum_size.y=107
	var siteactions=row(right,5)
	button(siteactions,"Upgrade",confirm_upgrade)
	button(siteactions,"Repair",func(): set_toast(sim.repair(region,selected)))
	button(siteactions,"Renew",func(): set_toast(sim.renew_site(region,selected)))
	button(siteactions,"Demolish",func(): confirm_demolish())
	button(siteactions,"Refit",func():open_refit())
	var tools_grid=GridContainer.new()
	tools_grid.columns=2
	tools_grid.add_theme_constant_override("h_separation",5)
	tools_grid.add_theme_constant_override("v_separation",5)
	right.add_child(tools_grid)
	for pair in [["Resources","resources"],["Trade & stock","trade"],["Ledger","ledger"],["Policy","policy"],["Disasters","disasters"],["Mobility","mobility"],["Civilization","civilization"],["Power grid","grid"],["Guide","guide"],["Settings","settings"]]:
		var type=pair[1]
		var b=button(tools_grid,pair[0],func(): open_detail(type))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	# Region selector
	var regionsbar=panel(layout)
	var regionhead=row(regionsbar)
	label(regionhead,"WORLD REGIONS",12,ACCENT,true)
	spacer(regionhead)
	ticker=label(regionhead,"",11,MUTED)
	ticker.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	ticker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var regionrow=row(regionsbar,6)
	for g in sim.geography:
		var idx=int(g.id)
		var b=button(regionrow,"%02d  %s"%[idx+1,g.name],func(): switch_region(idx),true)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",12)
		b.tooltip_text=g.subtitle
		region_buttons.append(b)
	toast=label(layout,"",13,GOLD)
	toast.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	refresh_catalog()
	set_speed(0)

func clear_children(node:Node):
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()

func choose_category(c:String):
	projects.moving=Vector2i(-1,-1)
	category=c
	search.clear()
	build_id=""
	refresh_catalog()
	refresh_build_detail()
	update_map_labels()

func refresh_catalog():
	clear_children(build_list)
	for c in category_buttons: category_buttons[c].set_pressed_no_signal(c==category)
	var projects=sim.definitions
	if category=="Saved" and search.text=="":
		projects=[]
		for id in favorites+recent:
			if sim.catalog.has(id) and not projects.has(sim.catalog[id]):projects.append(sim.catalog[id])
		if projects.is_empty():label(build_list,"Use + to save a project.",12,MUTED)
	for d in projects:
		if search.text.strip_edges()!="":
			if not d.name.to_lower().contains(search.text.strip_edges().to_lower()):continue
		elif category!="Saved" and d.category!=category:continue
		var id=d.id
		var project_row=row(build_list,2)
		var pin=button(project_row,"−" if id in favorites else "+",func():
			if id in favorites:favorites.erase(id)
			else:favorites.append(id)
			save_preferences()
			refresh_catalog())
		pin.tooltip_text="Toggle saved project"
		var b=button(project_row,"%s  ·  $%sM"%[d.name,str(int(d.cost))],func(): choose_build(id),true)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",12)
		b.set_pressed_no_signal(build_id==id)
		b.tooltip_text=d.desc
	refresh_build_detail()

func choose_build(id:String):
	projects.moving=Vector2i(-1,-1)
	search.release_focus()
	build_id=id
	orientation=0
	if tutorial_step==0 and sim.catalog[id].category=="Housing":
		tutorial_step=1
		var suggestion=tutorial_parcel()
		if suggestion.x>=0:
			map.select(suggestion);selected=suggestion;map.camera_level(1)
		update_tutorial()
	refresh_catalog()
	update_map_labels()
	set_toast("Build mode: %s. Click a valid, vacant parcel."%sim.catalog[id].name)

func code_factor()->float:
	return [1.0,1.2,.82][code_control.selected]*(sim.Roads.PRICE[road_kind] if build_id=="road" else 1.0)

func refresh_build_detail():
	road_selector.visible=build_id=="road"
	diamond_button.visible=road_selector.visible
	if build_id=="road":level_control.select(0)
	if build_id=="":
		build_detail.text="[color=#a1bab7]Inspect mode. Choose a project above to see its costs and requirements.[/color]"
		return
	var d=sim.catalog[build_id]
	var level=mini(level_control.get_selected_id(),sim.maximum_scale(build_id))
	level_control.select(level-1)
	var facts="[b]%s[/b]  •  [color=#e7c379]$%.0fM[/color]\n%s\n%d days · %s jobs"%[d.name,sim.construction_cost(region,build_id,level,code_factor()),d.desc,maxi(1,int(d.days*sqrt(level)*(1-.05*sim.outlook.civic.level(9)-.01*sim.outlook.civic.bonus(9)))),sim.fmt(d.jobs*level)]
	var materials=[]
	for g in d.materials: materials.append("%s %st"%[g,sim.fmt(d.materials[g]*level*code_factor())])
	facts+="\nPower %.1f  ·  Water %.1f  ·  Base demand"%[d.power*level,d.water*level]
	facts+="\n[color=#a1bab7]Build: "+", ".join(materials)+"[/color]"
	if build_id=="road":
		facts+="\n%d lanes • %.2f× trips • %.2f× freight\nClick a road to rebuild. Drag to extend."%[sim.Roads.LANES[road_kind],sim.Roads.TRIPS[road_kind],sim.Roads.FREIGHT[road_kind]]
	build_detail.text=facts

func update_map_labels():
	preview.hide()
	map.set_build_mode(build_id!="" or projects.moving.x>=0)
	map_title.text=sim.geography[region].name
	map_status.text=sim.geography[region].subtitle.to_upper()
	build_mode_label.text="INSPECT MODE" if build_id=="" else "BUILD: "+sim.catalog[build_id].name.to_upper()
	if projects.moving.x>=0:build_mode_label.text="CHOOSE DESTINATION"
	for i in range(8): region_buttons[i].set_pressed_no_signal(i==region)

func on_parcel(p:Vector2i):
	if projects.moving.x>=0:
		confirm_move(p)
		return
	var road_start=selected
	selected=p
	if build_id!="":
		if build_id=="road" and road_start.x>=0 and sim.get_tile(region,road_start).get("id","")=="road" and Input.is_key_pressed(KEY_SHIFT):
			confirm_road(road_start,p)
			return
		if build_id=="road" and sim.get_tile(region,p).get("id","")=="road":
			confirm_rebuild(region,p,road_kind)
			return
		var order=projects.begin(sim,region)
		var result=sim.build(region,p,build_id,level_control.get_selected_id(),code_factor(),orientation,road_kind if build_id=="road" else 0)
		if result.begins_with("Construction queued"):
			projects.record(sim,order,p)
			if is_instance_valid(city_audio):city_audio.chime.play()
			if not test_mode:
				recent.erase(build_id)
				recent.push_front(build_id)
				recent.resize(mini(8,recent.size()))
				save_preferences()
		set_toast(result)
		if tutorial_step==1 and result.begins_with("Construction queued"):tutorial_step=2;tutorial_start_day=sim.day;update_tutorial()
		map.select(p)
	else: update_inspector()

func update_inspector():
	if selected.x<0:
		inspector.text="[color=#a1bab7]Select a parcel on the map to inspect a site, land, or terrain.[/color]"
		return
	var t=sim.get_tile(region,selected)
	if t.is_empty():
		inspector.text="[b]Parcel %02d / %02d[/b]\n%s · land value index %.2f\n%s"%[selected.x+1,selected.y+1,sim.terrain(region,selected).capitalize(),sim.regions[region].land_index,"Water access / shore parcel" if sim.shore(region,selected) else "Vacant regional land"]
		return
	var d=sim.catalog[t.id]
	var op=("Operating · expansion in %d days"%int(t.remaining) if t.get("upgrade_pending",false) else "Under construction · %d days"%int(t.remaining)) if t.remaining>0 else "Operational · %.0f%% condition"%(100*t.condition)
	if t.remaining>0:
		var progress=1.0-float(t.remaining)/maxf(1,float(t.get("duration",t.remaining)))
		var stage="Foundation" if progress<.20 else "Structure" if progress<.55 else "Systems" if progress<.85 else "Inspection"
		op=stage+" · "+str(int(t.remaining))+" days remaining"
		if t.has("refit_to"):op="Refit to "+sim.catalog[t.refit_to].name+" · "+str(int(t.remaining))+" days"
	inspector.text="[b]%s[/b]  ×%d\n%s\nCondition [color=#8cd4af]%.1f%%[/color] · code %.0f%%\nJobs %s  ·  age %d days\n%s"%[d.name,int(t.level),op,t.condition*100,t.code*100,sim.fmt(d.jobs*t.level),int(t.age),d.desc]

	if t.id=="road":
		var kind=sim.Roads.profile(t)
		inspector.text="[b]"+sim.Roads.NAMES[kind]+"[/b]\n"+op+"\n%d lanes • %.2f× trips • %.2f× freight\nSelect Road and click this parcel to change its profile."%[sim.Roads.LANES[kind],sim.Roads.TRIPS[kind],sim.Roads.FREIGHT[kind]]

func metric(parent:Node,name:String,value:float):
	var h=row(parent,8)
	label(h,name,12,MUTED)
	spacer(h)
	label(h,"%.1f%%"%(value*100),13,ACCENT if value>=.8 else GOLD if value>=.5 else BAD,true)
	var bar=ProgressBar.new()
	bar.show_percentage=false
	bar.max_value=1
	bar.value=clampf(value,0,1)
	bar.custom_minimum_size.y=5
	var filled=make_style(ACCENT if value>=.8 else GOLD if value>=.5 else BAD,Color.TRANSPARENT,4,0)
	bar.add_theme_stylebox_override("fill",filled)
	parent.add_child(bar)

func update_overview():
	clear_children(overview)
	var r=sim.regions[region]
	var st=r.stats
	var geo=sim.geography[region]
	var h=row(overview)
	label(h,sim.fmt(r.pop)+" people",21,TEXT,true)
	spacer(h)
	label(h,"LAND %.2f"%r.land_index,11,GOLD,true)
	label(overview,"%s housing  ·  %s jobs"%[sim.fmt(st.housing),sim.fmt(st.jobs)],12,MUTED)
	if r.hazard!="": label(overview,"! "+r.hazard+" · "+str(int(r.hazard_days))+" days",13,BAD,true)
	for pair in [["Balanced food","food"],["Potable water","water"],["Grid supply","power"],["Employment","employment"],["Healthcare","health"],["Sanitation","sanitation"],["Transport","transport"]]:
		metric(overview,pair[0],st.get(pair[1],0))
	rule(overview)
	label(overview,"Generation %s / %s MW • peak %s"%[sim.fmt(st.generation),sim.fmt(st.demand),sim.fmt(st.get("peak_mw",st.demand))],12,MUTED)
	var dispatch:Dictionary=r.get("power_dispatch",{})
	if not dispatch.is_empty():
		var mix:Dictionary=dispatch.mix_mw
		var ranked=mix.keys()
		ranked.sort_custom(func(a,b):return float(mix[a])>float(mix[b]))
		var mix_labels=[]
		for id in ranked:
			if float(mix[id])<=.001:continue
			mix_labels.append("%s %s%%"%[sim.catalog[id].name,str(roundi(100*float(mix[id])/maxf(1,float(dispatch.generation_mw))))])
			if mix_labels.size()==3:break
		label(overview,"Dispatch: "+" · ".join(mix_labels),11,MUTED)
		label(overview,"Direct grid delivery %s MWh · intraday battery %s MWh"%[sim.fmt(dispatch.direct_mwh),sim.fmt(dispatch.battery_mwh)],11,MUTED)
		label(overview,"Charge loss %s MWh · curtailed %s MWh"%[sim.fmt(dispatch.charge_loss_mwh),sim.fmt(float(dispatch.curtailed_mwh)+float(dispatch.grid_rejected_generation_mwh))],11,MUTED)
	label(overview,"Water: %s m³/day new · %s reused"%[sim.fmt(st.get("water_supply",0)),sim.fmt(st.get("water_reuse",0))],11,MUTED)
	label(overview,"Stored water %.1f days · battery %s MWh"%[st.get("water_reserve_days",0),sim.fmt(st.get("battery_mwh",0))],11,MUTED)
	label(overview,"Residual landfill capacity %s t · waste pressure %.1f%%"%[sim.fmt(st.get("landfill_remaining",0)),st.get("waste_pressure",0)*100],11,MUTED)
	if st.get("waste_pressure",0)>.5:
		var warning=label(overview,"Waste backlog: transfer to spare recovery capacity.",11,BAD)
		warning.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(overview,"Interties: %s MW · %s m³/day"%[sim.fmt(st.get("intertie",0)),sim.fmt(st.get("pipe",0))],11,MUTED)
	label(overview,"Freight %s t/day  ·  stock food %.1f days"%[sim.fmt(st.freight),st.food_days],11,MUTED)
	var network=sim.network_info(r)
	label(overview,"Transport links %d · separate networks %d"%[network.links,network.components],11,MUTED)
	label(overview,"Poverty %.1f%%  ·  skills %.0f%%  ·  unrest %.0f%%"%[st.poverty*100,r.skills*100,r.unrest*100],11,MUTED)
	label(overview,"Air pollution %.0f%%  ·  heat %.0f%%"%( [r.air*100,r.heat*100] ),11,MUTED)
	label(overview,"Soil %.0f%%  ·  fertility %.0f%%"%[r.soil*100,geo.fertility*100],11,MUTED)
	label(overview,"Wage index $%.0f/day · housing affordability %.0f%%"%[st.get("wage",0),st.get("affordability",0)*100],11,MUTED)
	label(overview,"Children %.0f%% · seniors %.0f%%"%[st.get("children",.21)*100,st.get("seniors",.16)*100],11,MUTED)

func set_toast(message:String):
	toast.text=message

func set_speed(value:int):
	if value>0:resume_speed=value
	if not director.running and resume_speed==1000:resume_speed=1
	if speed==1000 and value!=1000 and fast_visual_dirty and not bulk_update:
		fast_visual_dirty=false
		update_all(true)
	speed=value
	elapsed=0.0
	for i in speed_buttons: speed_buttons[i].set_pressed_no_signal(i==value)

func switch_region(index:int):
	drag_origin=Vector2i(-1,-1)
	projects.moving=Vector2i(-1,-1)
	map.controls.views[region]=map.controls.snapshot(map)
	map.controls.stop()
	map.dragging=false
	preview.hide()
	region=index
	if tutorial_step==3 and index!=0:tutorial_step=4;update_tutorial()
	selected=Vector2i(-1,-1)
	map.show_region(index)
	if map.controls.views.has(index):map.controls.restore(map,map.controls.views[index])
	else:
		map.yaw=.78
		map.fit()
	camera_levels.select(2 if map.street_perspective else 1 if map.zoom<30 else 0)
	refresh_build_detail()
	update_all(false)

func update_all(redraw:bool):
	sim.recompute_global()
	var st=sim.stats
	header_stats.pop.text=sim.fmt(st.pop)+" / 8B"
	header_stats.cash.text="$"+sim.fmt(sim.cash*1000000)
	header_stats.cash.add_theme_color_override("font_color",ACCENT if sim.cash>=0 else BAD)
	for k in ["food","water","power","poverty"]:
		header_stats[k].text="%.1f%%"%(st[k]*100)
		var passing=st[k]<.03 if k=="poverty" else st[k]>=.999
		header_stats[k].add_theme_color_override("font_color",ACCENT if passing else BAD)
	var alerts=sim.regions.filter(func(r):return minf(r.stats.food,minf(r.stats.water,r.stats.power))<.999)
	alert_button.text="Goals" if alerts.is_empty() else "Goals • %d!"%alerts.size()
	alert_button.tooltip_text="Regions below supply targets: %d"%alerts.size()
	time_label.text="YEAR %02d  •  DAY %03d"%[1+int(sim.day/365),1+sim.day%365]
	progress_label.text="WORLD OBJECTIVE     %s residents of 8 billion   |   %.4f%% reached   |   Sustainable target days: %d / 36,500"%[sim.fmt(st.pop),st.pop/Civilization.TARGET*100,sim.goal_days]
	if sim.goal_days>=36500:progress_label.text="MISSION COMPLETE  •  "+sim.fmt(st.pop)+" residents  •  100 continuous qualifying years"
	elif sim.longest_goal_days>=36500:progress_label.text+="  •  Victory achieved previously"
	if not sim.log_entries.is_empty(): ticker.text=sim.log_entries[0].text
	update_map_labels()
	update_overview()
	update_inspector()
	if redraw:
		map.refresh_sites()
		mini_map.queue_redraw()
	else: map.update_overlay(map.overlay)

func on_model_changed():
	if is_instance_valid(map) and not bulk_update: update_all(true)

func advance(days:int,refresh_visual:bool=true):
	bulk_update=true
	for x in range(days):
		var was_running=director.running
		var start=Time.get_ticks_usec()
		director.before_day()
		var planned=Time.get_ticks_usec()
		sim.simulate_day()
		var advanced=Time.get_ticks_usec()
		director.after_day()
		day_profile[0]+=planned-start
		day_profile[1]+=advanced-planned
		day_profile[2]+=Time.get_ticks_usec()-advanced
		day_profile[3]+=1
		if was_running and not director.running:
			set_speed(0)
			break
	bulk_update=false
	if not refresh_visual and director.running:
		fast_visual_dirty=true
		return
	fast_visual_dirty=false
	update_all(true)
	if is_instance_valid(detail_window) and detail_window.visible and detail_type in ["resources","ledger","grid","goals"]: populate_detail()
	if director.running:
		set_toast("AUTOPLAY • %d sites queued • Day %d / %d • %d constraints"%[director.constructed,sim.day,director.end_day,director.blocked])
	else:
		set_toast("Advanced to day %d. All eight regions simulated."%sim.day)
	if tutorial_step==2 and sim.day>=tutorial_start_day+1:tutorial_step=3;update_tutorial()
	auto_button.text="Auto ON" if director.running else "Auto Test"
	if is_instance_valid(detail_window) and detail_window.visible and detail_type=="autoplay" and is_instance_valid(auto_summary):
		auto_summary.text=director.summary()

func _process(delta:float):
	if is_instance_valid(city_audio):
		city_audio.traffic_db=traffic_db
		city_audio.alert_db=alert_db
		city_audio.ui_db=ui_db
		city_audio.update_mix(map,ambient_volume,delta)
	if is_instance_valid(performance) and performance.visible:
		performance.global_position=viewport_container.global_position+Vector2(8,148 if mini_map.visible else 8)
		performance.text="%d FPS • %d draws • %d active actors"%[Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),map.vehicles.size()]
	if is_instance_valid(mini_map) and mini_map.visible:
		mini_map.global_position=viewport_container.global_position+Vector2(8,8)
	if camera_active():
		map.controls.tick(map,minf(delta,.08),viewport_container)
		if (build_id!="" or projects.moving.x>=0) and viewport_container.get_global_rect().has_point(get_viewport().get_mouse_position()) and not mini_map.visible:
			parcel_preview(map.pick(viewport_container.get_local_mouse_position()))
	elif is_instance_valid(map):
		map.dragging=false
		map.controls.velocity=Vector2.ZERO
	if speed==1000 and director.running:
		# All daily steps still run, but 3D geometry and panels refresh at a lower frequency.
		# Smaller batches keep Pause and ordinary input responsive.
		var now=Time.get_ticks_msec()
		var refresh=now-last_fast_refresh_ms>=500
		advance(12,refresh)
		if refresh:last_fast_refresh_ms=now
		return
	if speed>0 and is_instance_valid(sim):
		elapsed+=delta*speed
		if elapsed>=maxf(1.0,speed*.20):
			var count=mini(10,int(elapsed))
			elapsed-=count
			advance(count)

func camera_active()->bool:
	if not is_instance_valid(map) or not get_window().has_focus():return false
	if is_instance_valid(detail_window) and detail_window.visible:return false
	if get_viewport().gui_get_focus_owner() is LineEdit:return false
	for child in root.get_children():
		if child is Window and child.visible:return false
	return true

func _input(event:InputEvent):
	if not event is InputEventKey or not event.pressed:return
	if get_viewport().gui_get_focus_owner() is LineEdit:
		if event.keycode==KEY_ESCAPE:
			get_viewport().gui_release_focus()
			get_viewport().set_input_as_handled()
		return
	if not camera_active():return
	if event.is_command_or_control_pressed():
		match event.keycode:
			KEY_S:
				if not event.echo:set_toast(PlayerSave.write(sim))
			KEY_Z:
				if event.shift_pressed and not event.echo and not director.running:set_toast(projects.redo(sim,region))
				elif not event.echo:undo_build()
			KEY_V:
				if not event.echo:confirm_batch(blueprint,selected)
			KEY_F:perform_action("build")
			KEY_O:
				if not event.echo:open_detail("menu")
			_:
				if event.keycode<KEY_1 or event.keycode>KEY_9:return
				map.controls.bookmarks[event.keycode]=[region,map.controls.snapshot(map)]
				set_toast("Saved view "+event.as_text_keycode())
	elif event.alt_pressed and event.keycode>=KEY_1 and event.keycode<=KEY_9:
		var mark=map.controls.bookmarks.get(event.keycode)
		if mark!=null:
			switch_region(mark[0])
			map.controls.restore(map,mark[1])
	elif event.alt_pressed:return
	elif event.keycode>=KEY_4 and event.keycode<=KEY_9:
		var saved=map.controls.bookmarks.get(event.keycode)
		if saved==null:set_toast("Use Ctrl or Command with this number to store a view.")
		elif not event.echo:
			if region!=saved[0]:switch_region(saved[0])
			map.controls.restore(map,saved[1])
	elif event.keycode==KEY_ESCAPE:
		if not event.echo:
			if build_id!="" or projects.moving.x>=0:choose_category(category)
			elif hud_hidden:toggle_hud()
			else:open_detail("settings")
	else:
		var action=""
		for name in map.controls.bindings:
			if event.is_action("city_"+name):
				action=name
				break
		if action=="":return
		if not event.echo:perform_action(action,event.shift_pressed)
	get_viewport().set_input_as_handled()

func perform_action(action:String,shift:bool=false):
	match action:
		"zones":living_tab="Zones";open_detail("living")
		"pause":set_speed(0 if speed>0 else resume_speed)
		"save":set_toast(PlayerSave.write(sim))
		"load":confirm_load()
		"zoom_in":map.change_zoom(.82)
		"zoom_out":map.change_zoom(1.0/.82)
		"rotate":map.rotate_map()
		"regional","district","street","fit":
			var index=["regional","district","street"].find(action)
			camera_levels.select(maxi(0,index))
			map.controls.preset(map,index)
		"focus":
			if selected.x>=0:perform_action("district")
			else:set_toast("Select a parcel to focus.")
		"next_region":switch_region(posmod(region+(-1 if shift else 1),sim.regions.size()))
		"inspect":
			choose_category(category)
			inspector.get_parent().get_parent().show()
		"build":
			if hud_hidden:toggle_hud()
			search.get_parent().get_parent().show()
			search.grab_focus()
			search.select_all()
		"demolish":confirm_demolish()
		"move_site":begin_move()
		"copy_site":
			if selected.x<0:return
			var t=sim.get_tile(region,selected)
			if t.is_empty():return
			choose_category(sim.catalog[t.id].category)
			level_control.select(clampi(int(t.level)-1,0,9))
			choose_build(t.id)
			if t.id=="road":
				road_kind=sim.Roads.profile(t)
				road_selector.select(road_kind)
				refresh_build_detail()
			orientation=t.get("orientation",0)
		"rotate_site":
			if build_id!="" and build_id!="road":
				orientation=(orientation+1)%4
				set_toast("Placement rotation: %d°"%(orientation*90))
				preview.rotation.y=orientation*PI/2
		"resources","mobility","ledger","goals","living","guide","policy","grid","civilization":open_detail(action)
		"research":open_detail("research")
		"hide_ui":toggle_hud()
		"performance":performance.visible=not performance.visible
		"tilt_up","tilt_down":
			map.controls.stop()
			map.pitch=clampf(map.pitch+(.08 if action=="tilt_up" else -.08),.26,1.48)
			map.position_camera()
		"follow":
			if is_instance_valid(map.controls.following):map.controls.stop()
			elif not map.controls.follow(map,shift):set_toast("No moving actors in this region.")

func toggle_hud():
	performance.hide()
	mini_map.hide()
	hud_hidden=not hud_hidden
	if hud_hidden:
		hidden_widgets.clear()
		for parent in hud_path:
			for child in parent.get_parent().get_children():
				if child!=parent and child.visible:
					hidden_widgets.append(child)
					child.hide()
	else:
		for node in hidden_widgets:node.show()
		hidden_widgets.clear()

func confirm_load():
	var dialog=ConfirmationDialog.new()
	dialog.title="Load saved game?"
	dialog.dialog_text="Unsaved progress in this world will be lost."
	dialog.confirmed.connect(func():
		director.running=false
		set_speed(0)
		set_toast(PlayerSave.load_current(sim))
		switch_region(region)
		update_all(true)
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	root.add_child(dialog)
	dialog.popup_centered()

func controls_panel():
	subheading(detail_content,"Camera & keyboard","Swipe to pan · pinch or wheel to zoom · Shift + drag with right button to orbit. Hold Shift to move faster. Ctrl / Cmd + 4–9 saves a session view. Press its number to return.")
	var c=detail_scroll()
	var controls=map.controls
	for key in controls.options:
		if key in controls.SPEEDS:
			var line=row(c)
			label(line,key.capitalize()+" sensitivity",13,TEXT)
			var slider=HSlider.new()
			slider.min_value=.25
			slider.max_value=3
			slider.step=.05
			slider.value=controls.options[key]
			slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			slider.value_changed.connect(func(v):controls.options[key]=v;save_preferences())
			line.add_child(slider)
		else:
			var toggle=CheckButton.new()
			toggle.text=key.capitalize()
			toggle.button_pressed=controls.options[key]
			toggle.toggled.connect(func(v):controls.options[key]=v;save_preferences())
			c.add_child(toggle)
	button(c,"Restore default keys",func():controls.bind(controls.DEFAULTS);save_preferences();populate_detail())
	for key in controls.DEFAULTS:
		var keys=PackedStringArray()
		for code in controls.bindings[key]:keys.append(OS.get_keycode_string(code))
		var line=row(c)
		label(line,key.capitalize(),13,TEXT)
		spacer(line)
		button(line," / ".join(keys),func():capture_binding(key))

func capture_binding(action:String):
	var dialog=AcceptDialog.new()
	dialog.title="Change "+action.capitalize()
	dialog.dialog_text="Press a single key. Escape cancels."
	dialog.get_ok_button().text="Cancel"
	detail_window.add_child(dialog)
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.window_input.connect(func(event):
		if event is InputEventKey and event.pressed and not event.echo and event.keycode!=KEY_ESCAPE:
			if event.alt_pressed or event.is_command_or_control_pressed() or event.shift_pressed:return
			var reason=map.controls.rebind(action,event.keycode)
			if reason!="":dialog.dialog_text=reason+". Try another key."
			else:
				save_preferences()
				dialog.queue_free()
				populate_detail())
	dialog.popup_centered(Vector2i(380,130))

func open_refit():
	if selected.x<0:return
	var t=sim.get_tile(region,selected)
	if t.is_empty():return
	var allowed={"nuclear":["closed_cycle"],"recycle":["circular_sort","ash_recovery"],"gasplant":["geothermal"],"coalplant":["geothermal"],"landfill":["repository","secure_repository"],"repository":["secure_repository"],"solar":["hybrid_renewables"],"wind":["hybrid_renewables"],"geothermal":["deep_geothermal"],"closed_cycle":["deep_geothermal"],"waste_energy":["mineral_recovery"],"ash_recovery":["mineral_recovery"],"freight":["intermodal_terminal"],"cold":["emergency_depot"],"market":["agro_cooperative","circular_goods"]}
	if not allowed.has(t.id):set_toast("This infrastructure has no compatible retrofit.");return
	var dlg=AcceptDialog.new()
	dlg.title="Retrofit infrastructure"
	var v=VBoxContainer.new();dlg.add_child(v)
	label(v,"Paid retrofit retains old capacity until commissioning.",13,MUTED)
	for dest in allowed[t.id]:
		var id=dest
		button(v,sim.catalog[id].name,func():set_toast(sim.refit(region,selected,id));dlg.queue_free())
	root.add_child(dlg);dlg.popup_centered(Vector2i(440,200))

func funding_slider(c:Control,title_text:String,initial:float,callback:Callable):
	var name=label(c,title_text+" · %.0f%%"%(initial*100),13,MUTED)
	var amount=HSlider.new();amount.min_value=0;amount.max_value=1;amount.step=.05;amount.value=initial
	amount.value_changed.connect(func(v):callback.call(v);name.text=title_text+" · %.0f%%"%(v*100))
	c.add_child(amount)

func civilization_panel():
	var index=sim.sustainability()
	subheading(detail_content,"Civilization sustainability","Score is a game metric, not a real-world engineering certification.")
	var c=detail_scroll()
	label(c,"%.1f / 100  ·  %d consecutive low-waste qualifying days"%[index.score,index.extended_days],22,ACCENT,true)
	for k in index.metrics:metric(c,k.capitalize(),float(index.metrics[k]))
	rule(c)
	label(c,"ECONOMY AND CENTRAL RESERVE",12,GOLD,true)
	resource_line(c,"Annual GDP (model)","$"+sim.fmt(sim.gdp_annual)+"M")
	resource_line(c,"Annual inflation (index)","%.2f%%"%(100*sim.inflation))
	resource_line(c,"Nominal price-history index","%.2f"%sim.price_index,"Capped historical index; game costs use constant model dollars")
	resource_line(c,"Bank / central reserve","$"+sim.fmt(sim.banking_reserve)+"M")
	resource_line(c,"Government approval","%.1f%%"%(100*sim.policy_approval))
	var elections=CheckButton.new();elections.text="Optional elections every four years";elections.button_pressed=sim.elections_enabled;elections.toggled.connect(func(v):sim.elections_enabled=v);c.add_child(elections)
	resource_line(c,"Mandates renewed",str(sim.elections_won),"of "+str(sim.elections_held))
	if sim.elections_held>0:resource_line(c,"Last election participation","%.1f%%"%(100*sim.last_turnout))
	if not sim.election_history.is_empty():
		label(c,"RECENT ELECTIONS",11,GOLD,true)
		for i in range(sim.election_history.size()-1,maxi(-1,sim.election_history.size()-7),-1):
			var e=sim.election_history[i]
			resource_line(c,"D%d · %s"%[int(e.day),"Mandate renewed" if e.mandate else "Confidence lost"],"%.1f%% approval"%(100*float(e.approval)),"%.1f%% turnout"%(100*float(e.turnout)))

	rule(c)
	label(c,"PEOPLE, EDUCATION & RETIREMENT",12,GOLD,true)
	var people=sim.regions[region]
	var cohort:Dictionary=people.cohorts
	resource_line(c,"Children / under 18",sim.fmt(cohort.children))
	resource_line(c,"Working-age population",sim.fmt(cohort.adults))
	resource_line(c,"Retirement-age cohort",sim.fmt(cohort.seniors))
	resource_line(c,"Modeled labor participation","%.1f%%"%(100*sim.workforce_fraction(people)))
	var retire_title=label(c,"Retirement age: %d years"%sim.retirement_age,13,MUTED)
	var retirement=HSlider.new();retirement.min_value=60;retirement.max_value=70;retirement.step=1;retirement.value=sim.retirement_age
	retirement.value_changed.connect(func(v):sim.retirement_age=int(v);retire_title.text="Retirement age: %d years"%sim.retirement_age)
	c.add_child(retirement)
	var pension=CheckButton.new();pension.text="Fund monthly retirement benefits";pension.button_pressed=sim.pensions_enabled;pension.toggled.connect(func(v):sim.pensions_enabled=v);c.add_child(pension)
	funding_slider(c,"Retirement benefit budget",sim.pension_funding,func(v):sim.pension_funding=v)
	metric(c,"Retirement benefit coverage",float(people.pension_coverage))
	var grants=CheckButton.new();grants.text="Fund university teaching and grants";grants.button_pressed=sim.education_grants;grants.toggled.connect(func(v):sim.education_grants=v);c.add_child(grants)
	funding_slider(c,"Higher education budget",sim.education_funding,func(v):sim.education_funding=v)
	metric(c,"Modeled higher education access",float(people.university_access))
	resource_line(c,"Graduates since tracking",sim.fmt(people.graduates))
	var health=CheckButton.new();health.text="Fund preventive healthcare";health.button_pressed=sim.preventive_health;health.toggled.connect(func(v):sim.preventive_health=v);c.add_child(health)
	funding_slider(c,"Preventive healthcare budget",sim.prevention_funding,func(v):sim.prevention_funding=v)
	metric(c,"Preventive health coverage",float(people.prevention_coverage))
	resource_line(c,"Pensions paid","$"+sim.fmt(sim.pension_cost_m)+"M")
	resource_line(c,"University grants paid","$"+sim.fmt(sim.university_cost_m)+"M")
	resource_line(c,"Preventive care paid","$"+sim.fmt(sim.prevention_cost_m)+"M")
	rule(c)
	label(c,"Migration admission rate (target "+sim.fmt(sim.migration_target)+")",12,GOLD,true)
	var migration=HSlider.new();migration.min_value=0;migration.max_value=1;migration.step=.05;migration.value=sim.migration_policy;migration.value_changed.connect(func(v):sim.migration_policy=v);c.add_child(migration)
	var bank=row(c)
	button(bank,"Deposit $5B",func():set_toast(sim.reserve_deposit(5000));populate_detail())
	button(bank,"Withdraw $5B",func():set_toast(sim.reserve_withdraw(5000));populate_detail())
	var rate=HSlider.new();rate.min_value=.01;rate.max_value=.15;rate.step=.005;rate.value=sim.interest_rate
	label(c,"Public borrowing rate %.1f%% (affects actual interest)"%(sim.interest_rate*100),13,MUTED)
	rate.value_changed.connect(func(v):sim.interest_rate=v)
	c.add_child(rate)
	rule(c)
	label(c,"PRIVATE BANKING / SELECTED REGION",12,GOLD,true)
	var selected_region=sim.regions[region]
	var b=selected_region.private
	resource_line(c,"Household deposits","$"+sim.fmt(b.household)+"M")
	resource_line(c,"Business deposits","$"+sim.fmt(b.business)+"M")
	resource_line(c,"Commercial loans outstanding","$"+sim.fmt(b.loans)+"M")
	resource_line(c,"Bank liquid reserves","$"+sim.fmt(b.reserves)+"M")
	resource_line(c,"Bank equity","$"+sim.fmt(b.equity)+"M")
	resource_line(c,"Lifetime loan defaults","$"+sim.fmt(b.defaults)+"M")
	resource_line(c,"External financial losses","$"+sim.fmt(b.get("wholesale_loss",0))+"M")
	resource_line(c,"Cumulative private wages","$"+sim.fmt(b.wages)+"M")
	resource_line(c,"Cumulative private sales","$"+sim.fmt(b.sales)+"M")
	rule(c)
	label(c,"REGIONAL GOVERNMENT & INTERNAL MIGRATION",12,GOLD,true)
	sim.regional_systems.ensure(selected_region)
	var gov=selected_region.government
	resource_line(c,"Regional treasury / debt","$"+sim.fmt(gov.cash)+"M / $"+sim.fmt(gov.debt)+"M")
	resource_line(c,"Regional administration",str(gov.party),str(gov.elections)+" elections; "+str(gov.mandates)+" renewed")
	metric(c,"Regional voter approval",float(gov.approval))
	resource_line(c,"Changes of administration",str(int(gov.get("turnovers",0))))
	for party in gov.get("last_election",{}).get("shares",{}):metric(c,party+" vote share",float(gov.last_election.shares[party]))
	resource_line(c,"Enacted local wage tax / services funding","%.2f%% / %.0f%%"%[float(gov.tax_rate)*100,float(gov.funding)*100])
	resource_line(c,"Enacted food reserve / farm policy",str(int(gov.get("reserve_target",92)))+" days / "+str(int(gov.get("agro_goal",2)))+" cooperatives")
	label(c,"Elections enact the winning platform every four years.",11,MUTED)
	var lt=label(c,"Local wage tax: %.1f%%"%(100*float(gov.tax_rate)),13,TEXT,true)
	var ls=HSlider.new();ls.min_value=0;ls.max_value=.08;ls.step=.005;ls.value=gov.tax_rate
	ls.value_changed.connect(func(v):gov.tax_rate=v;lt.text="Local wage tax: %.1f%%"%(100*v));c.add_child(ls)
	funding_slider(c,"Regional operating/repair budget",float(gov.funding),func(v):gov.funding=v)
	if not gov.last.is_empty():
		resource_line(c,"Last month tax / equalization grant","$"+sim.fmt(gov.last.tax)+"M / $"+sim.fmt(gov.last.grant)+"M")
		resource_line(c,"Regional borrowing / principal","$"+sim.fmt(gov.last.borrow)+"M / $"+sim.fmt(gov.last.principal)+"M")
		resource_line(c,"Actual local services / infrastructure repairs","$"+sim.fmt(gov.last.operating)+"M / $"+sim.fmt(gov.last.capital)+"M")
		resource_line(c,"Budget reconciliation error","%.8f M"%float(gov.last.error))
	if not gov.history.is_empty():
		var monthly=[]
		for statement in gov.history:
			monthly.append({"day":statement.day,"revenue":float(statement.tax)+float(statement.grant),"expenditure":float(statement.operating)+float(statement.capital)+float(statement.interest)})
		var regional_chart=preload("res://scripts/budget_chart.gd").new()
		c.add_child(regional_chart);regional_chart.setup(monthly,font_normal)
		label(c,"Regional budget • last 12 months; loans/principal excluded from operating bars",11,MUTED)
	resource_line(c,"Cumulative infrastructure repairs",str(gov.repairs))
	var move=selected_region.relocation
	resource_line(c,"Housing utilization","%.2f%%"%(100*selected_region.pop/maxf(1,float(selected_region.stats.housing))))
	resource_line(c,"Last month internal arrivals / departures",sim.fmt(move.last_in)+" / "+sim.fmt(move.last_out))
	resource_line(c,"Lifetime internal arrivals / departures",sim.fmt(move.incoming)+" / "+sim.fmt(move.outgoing))
	var tr=selected_region.trade_finance
	resource_line(c,"Last month interregional trade paid / received","$"+sim.fmt(tr.last_paid)+"M / $"+sim.fmt(tr.last_received)+"M")
	resource_line(c,"Outstanding private trade invoices","$"+sim.fmt(tr.unsettled)+"M","physical cargo accounted separately")
	resource_line(c,"Receivables / aged write-offs","$"+sim.fmt(tr.get("receivable",0))+"M / $"+sim.fmt(tr.get("import_writeoffs",0))+"M")

	rule(c)
	label(c,"COMPETING BUSINESSES / SELECTED REGION",12,GOLD,true)
	label(c,sim.firm_economy.native_status,11,MUTED)
	resource_line(c,"Regional real basket price index","%.4f"%float(selected_region.get("market_price",1)))
	var macro=selected_region.macro
	resource_line(c,"Business cycle",str(macro.phase),"%d recession months / %d recoveries"%[int(macro.recession_months),int(macro.recoveries)])
	resource_line(c,"Real sales change (month)","%.2f%%"%(float(macro.last_growth)*100))
	resource_line(c,"Unemployment insurance / bank support","$"+sim.fmt(macro.benefits)+"M / $"+sim.fmt(macro.bank_support)+"M")
	resource_line(c,"Unmet private market demand","$"+sim.fmt(selected_region.get("firm_month",{}).get("unmet_demand_m",0))+"M")
	var company_rate=label(c,"Company operating profit tax: %.0f%%"%(sim.business_tax_rate*100),13,TEXT,true)
	var company_slider=HSlider.new();company_slider.min_value=0;company_slider.max_value=.35;company_slider.step=.01;company_slider.value=sim.business_tax_rate
	company_slider.value_changed.connect(func(v):sim.business_tax_rate=v;company_rate.text="Company operating profit tax: %.0f%%"%(v*100))
	c.add_child(company_slider)
	resource_line(c,"Cumulative company taxes","$"+sim.fmt(sim.company_tax_collected)+"M","paid into public cash")
	if selected_region.get("firms",{}).is_empty():label(c,"Sector accounts will open on the next monthly settlement.",13,MUTED)
	for id in selected_region.get("firms",{}):
		var f=selected_region.firms[id]
		label(c,sim.firm_economy.LABELS.get(id,id),14,TEXT,true)
		resource_line(c,"Deposits / debt","$"+sim.fmt(f.deposits)+"M / $"+sim.fmt(f.loans)+"M")
		resource_line(c,"Last month sales / wages","$"+sim.fmt(f.last_sales)+"M / $"+sim.fmt(f.last_wages)+"M")
		var paid_jobs=selected_region.pop*sim.workforce_fraction(selected_region)*(.48/.52)*float(selected_region.stats.employment)*float(selected_region.get("firm_month",{}).get("payroll_coverage",0))*float(f.last_wages)/maxf(.0001,float(selected_region.get("firm_month",{}).get("wages",0)))
		resource_line(c,"Estimated payroll-supported workers",sim.fmt(paid_jobs))

		resource_line(c,"Last month operating profit","$"+sim.fmt(f.last_profit)+"M","Cumulative taxes $"+sim.fmt(f.tax)+"M")
		resource_line(c,"Supplier purchases / receipts","$"+sim.fmt(f.procurement)+"M / $"+sim.fmt(f.get("contract_revenue",0))+"M")
		for enterprise in f.get("enterprises",[]):
			resource_line(c,str(enterprise.id)+" · %.1f%% market share"%(100*float(enterprise.share)),"$"+sim.fmt(enterprise.deposits)+"M / $"+sim.fmt(enterprise.loans)+"M")
			resource_line(c,"Quote / operating profit / failures","%.3f · $%sM · %d"%[enterprise.quote,sim.fmt(enterprise.last_profit),enterprise.failures])


	rule(c)
	label(c,"ECOLOGICAL LIMITS & ASSET RENEWAL",12,GOLD,true)
	metric(c,"Groundwater storage",float(selected_region.aquifer)/maxf(1,selected_region.aquifer_capacity))
	metric(c,"Surface water storage",float(selected_region.reserves.freshwater)/maxf(1,selected_region.surface_capacity))
	metric(c,"Geothermal heat reserve",float(selected_region.heat_stock_mwh)/maxf(1,selected_region.heat_capacity_mwh))
	metric(c,"Regional soil organic index",float(selected_region.soil_organic))
	metric(c,"External food supply soil index",sim.external_soil)
	resource_line(c,"Paid external farm capacity","%.1f%%"%(sim.external_food_capacity*100))
	resource_line(c,"Local food reserve",("%.2f days"%float(selected_region.stats.get("food_days",0))))
	resource_line(c,"Preserved food reserve","%.2f days"%sim.reserve_days(selected_region),"limiting food category / "+str(int(selected_region.government.get("reserve_target",92)))+" gross-day target")
	var civil=selected_region.civil_supply
	for good in ["goods","medicine"]:
		var days=float(civil.stock[good])/maxf(1,float(selected_region.pop)*float(sim.resilience.CIVIL_RATES[good]))
		resource_line(c,"Strategic "+good+" reserve","%.2f days"%days,sim.fmt(civil.stock[good])+" t held / "+sim.fmt(civil.capacity[good])+" t paid capacity")
	resource_line(c,"Basic goods remanufactured",sim.fmt(civil.local_produced)+" tonnes")
	if int(civil.days)>0:resource_line(c,"Civil supplies warehouse",str(int(civil.days))+" days to commissioning")
	for good in selected_region.agro_harvest:resource_line(c,"Cooperative "+good+" harvest",sim.fmt(selected_region.agro_harvest[good])+" t", "cumulative actual output")
	var preserved_mass=0.0;var preserved_used=0.0;var preserved_spoil=0.0
	for good in sim.RESERVE_RATES:
		preserved_mass+=float(selected_region.emergency_food[good])
		preserved_used+=float(selected_region.emergency_food_used[good])
		preserved_spoil+=float(selected_region.emergency_food_spoiled[good])
	resource_line(c,"Preserved food stock",sim.fmt(preserved_mass),"tonnes")
	resource_line(c,"Emergency food released / spoiled",sim.fmt(preserved_used)+" / "+sim.fmt(preserved_spoil),"tonnes since installation")
	resource_line(c,"Selected-region preserved purchase costs","$"+sim.fmt(selected_region.emergency_food_cost)+"M")
	resource_line(c,"Strategic reserve purchased",sim.fmt(sim.buffer_food_purchased),"tonnes (cumulative)")
	resource_line(c,"Strategic reserve cost","$"+sim.fmt(sim.buffer_food_cost_m)+"M")
	resource_line(c,"Flexible peak demand shifted",sim.fmt(sim.shifted_peak_mwh),"MWh (cumulative)")
	resource_line(c,"Demand-response spending","$"+sim.fmt(sim.demand_response_cost_m)+"M")
	resource_line(c,"Selected region pre-transfer poverty","%.2f%%"%(float(selected_region.stats.get("market_poverty",selected_region.stats.poverty))*100))
	resource_line(c,"Post-transfer poverty","%.2f%%"%(100*float(selected_region.stats.poverty)))
	resource_line(c,"Household assistance spending","$"+sim.fmt(sim.household_support_cost_m)+"M")
	var support=CheckButton.new();support.text="Fund targeted household income assistance";support.button_pressed=sim.social_safety_net;support.toggled.connect(func(v):sim.social_safety_net=v);c.add_child(support)
	var response=CheckButton.new();response.text="Schedule flexible peak load into shoulder hours";response.button_pressed=sim.smart_load_management;response.toggled.connect(func(v):sim.smart_load_management=v);c.add_child(response)
	var reserve=CheckButton.new();reserve.text="Buy strategic food reserves with spare daily freight";reserve.button_pressed=sim.food_security_stockpile;reserve.toggled.connect(func(v):sim.food_security_stockpile=v);c.add_child(reserve)
	resource_line(c,"External farm capital invested","$"+sim.fmt(sim.external_food_investment)+"M")
	resource_line(c,"Industrial water withdrawal",sim.fmt(selected_region.stats.get("industrial_water",0)),"m³/day")
	resource_line(c,"Components awaiting renewal",str(selected_region.renewal_backlog))
	resource_line(c,"Completed renewal orders",str(sim.renewal_completed))
	resource_line(c,"Replaced materials recovered",sim.fmt(sim.renewal_recovered),"tonnes")
	resource_line(c,"Replacement residue",sim.fmt(sim.renewal_residue),"tonnes")
	resource_line(c,"Farm regeneration contracts","$"+sim.fmt(sim.ecology_cost_m)+"M")
	var renewal=CheckButton.new();renewal.text="Director schedules component renewal";renewal.button_pressed=sim.auto_renewal;renewal.toggled.connect(func(v):sim.auto_renewal=v);c.add_child(renewal)
	var groundwater=CheckButton.new();groundwater.text="Preserve 15% of aquifers except in water emergencies";groundwater.button_pressed=sim.groundwater_protection;groundwater.toggled.connect(func(v):sim.groundwater_protection=v);c.add_child(groundwater)
	var soil=CheckButton.new();soil.text="Fund sustainable external food contracts";soil.button_pressed=sim.agricultural_contracts;soil.toggled.connect(func(v):sim.agricultural_contracts=v);c.add_child(soil)
	rule(c)
	research_panel(c)
	var chk=CheckButton.new();chk.text="Automatic paid waste routing";chk.button_pressed=sim.waste_routing;chk.toggled.connect(func(v):sim.waste_routing=v);c.add_child(chk)
	resource_line(c,"Waste transferred",sim.fmt(sim.waste_shipped),"tonnes")
	resource_line(c,"Materials recovered",sim.fmt(sim.recovered_mass),"tonnes")
	resource_line(c,"Fresh uranium market reserve",sim.fmt(sim.market_reserves.get("uranium",0)),"tonnes")
	resource_line(c,"Hazardous rejects contained",sim.fmt(sim.hazardous_stored),"tonnes")
	resource_line(c,"Mineral fill used",sim.fmt(sim.mineral_fill_used),"tonnes")
	label(c,"Waste prevention (paid reuse and repair services)",12,GOLD,true)
	var prevention=HSlider.new();prevention.min_value=0;prevention.max_value=.5;prevention.step=.05;prevention.value=sim.waste_prevention
	prevention.editable=sim.research.get("regenerative_materials",0)>=1
	prevention.value_changed.connect(func(v):sim.waste_prevention=v);c.add_child(prevention)
	rule(c)
	label(c,"REGIONAL BUSINESS AND LABOR",12,GOLD,true)
	var firms={}
	for r in sim.regions:
		for t in r.tiles.values():
			if t.remaining>0 and not t.get("upgrade_pending",false):continue
			var d=sim.catalog[t.id]
			if d.category not in ["Food","Manufacturing","Extraction","Services","Recovery"]:continue
			if not firms.has(d.category):firms[d.category]={"sites":0,"jobs":0.0}
			firms[d.category].sites+=1;firms[d.category].jobs+=float(d.jobs)*t.level*t.condition
	for category in firms:resource_line(c,category+" clusters",str(firms[category].sites),sim.fmt(firms[category].jobs)+" jobs")
	rule(c)
	label(c,"ACHIEVEMENTS",12,GOLD,true)
	for goal in sim.milestones:label(c,"Population reached: "+sim.fmt(float(goal)),14,ACCENT)
	if sim.longest_goal_days>=36500:label(c,"100-year legacy objective",14,ACCENT)
	if sim.longest_extended>=36500:label(c,"100-year low-waste civilization",14,ACCENT)
	if sim.longest_extended>=182500:label(c,"500-year low-waste civilization",14,ACCENT)
	if sim.longest_extended>=365000:label(c,"1,000-year low-waste civilization",14,ACCENT)

func scenario_panel():
	subheading(detail_content,"Scenario campaigns","Each scenario places its own constraints on the simulation. Select a challenge to replace the current unsaved world.")
	var c=detail_scroll()
	if sim.scenario_id!="standard":
		resource_line(c,"Active scenario",sim.scenario_id,"End day "+str(sim.scenario_until))
		resource_line(c,"Objective value","%.3f / %.3f"%[sim.scenario_value(),sim.scenario_data.threshold],sim.scenario_result)
		var active=sim.scenario_data
		if active.get("mode","")=="average":resource_line(c,"Running average","%.4f"%(active.get("sum",0)/maxf(1,active.get("samples",0))))
		if active.get("mode","")=="hold":resource_line(c,"Continuous days","%d / %d"%[active.get("streak",0),active.hold_days])
	for item in sim.scenarios:
		var id=str(item.id)
		label(c,item.name,17,TEXT,true)
		var body=label(c,item.description+" • "+item.get("mode","deadline").capitalize()+" • "+str(item.days)+" days",12,MUTED);body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button(c,"Start "+item.name,func():confirm_scenario(id))
		rule(c)

func confirm_scenario(id:String):
	var dlg=ConfirmationDialog.new()
	dlg.title="Start scenario?";dlg.dialog_text="Unsaved progress will be replaced. The local save slot remains untouched."
	detail_window.add_child(dlg)
	dlg.confirmed.connect(func():
		set_speed(0);director.running=false;set_toast(sim.start_scenario(id));switch_region(0);detail_window.hide();update_all(true);dlg.queue_free())
	dlg.canceled.connect(dlg.queue_free);dlg.popup_centered(Vector2i(460,160))

func confirm_demolish():
	if selected.x<0 or sim.get_tile(region,selected).is_empty():
		set_toast("Select a structure first.")
		return
	var dialog=ConfirmationDialog.new()
	dialog.title="Demolish selected site?"
	var t=sim.get_tile(region,selected)
	var d=sim.catalog[t.id]
	dialog.dialog_text="Remove %s for $%.2fM? Recover %s t rubble and %s t scrap."%[d.name,d.cost*.025,sim.fmt(d.materials.get("concrete",0)*t.level*.75),sim.fmt(d.materials.get("steel",0)*t.level*.4)]
	dialog.confirmed.connect(func(): set_toast(sim.demolish(region,selected));dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	root.add_child(dialog)
	dialog.popup_centered(Vector2i(420,140))

func open_detail(type:String):
	if tutorial_step==4 and type=="resources":tutorial_step=5;update_tutorial()
	if is_instance_valid(detail_window):
		detail_window.queue_free()
	detail_type=type
	detail_window=Window.new()
	detail_window.title={"living":"Living civilization","routes":"Scheduled freight","controls":"Controls","goals":"World objectives","research":"Research","resources":"Regional resources","trade":"Commodity trade","ledger":"Financial ledger","policy":"Civilization policy","disasters":"Resilience & disasters","mobility":"District mobility","grid":"Electricity dispatch","guide":"Field guide","menu":"The Race to Feed the World","settings":"Settings","autoplay":"Autoplay / simulation laboratory","civilization":"Civilization command","scenarios":"Scenario campaigns"}[type]
	detail_window.size=Vector2i(730,640)
	detail_window.min_size=Vector2i(560,400)
	detail_window.theme=ui_theme
	detail_window.exclusive=false
	detail_window.transient=true
	detail_window.close_requested.connect(func(): detail_window.hide())
	root.add_child(detail_window)
	var wrapper=PanelContainer.new()
	wrapper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	detail_window.add_child(wrapper)
	detail_content=column(wrapper,10)
	populate_detail()
	detail_window.popup_centered(Vector2i(730,640))

func subheading(parent:Node,heading:String,desc:String=""):
	label(parent,heading,20,TEXT,true)
	if desc!="":
		var l=label(parent,desc,13,MUTED)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func populate_detail():
	clear_children(detail_content)
	match detail_type:
		"living":living_panel()
		"routes":routes_panel()
		"controls":controls_panel()
		"goals":goals_panel()
		"research":research_panel(detail_scroll())
		"resources": resources_panel()
		"grid": grid_panel()
		"trade": trade_panel()
		"mobility": mobility_panel()
		"ledger": ledger_panel()
		"policy": policy_panel()
		"disasters": disaster_panel()
		"guide": guide_panel()
		"menu": menu_panel()
		"settings": settings_panel()
		"autoplay": autoplay_panel()
		"civilization":civilization_panel()
		"scenarios":scenario_panel()

func detail_scroll()->VBoxContainer:
	var sc=ScrollContainer.new()
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	detail_content.add_child(sc)
	var c=column(sc,6)
	c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return c

func resource_line(parent:Node,heading:String,amount:String,extra:String=""):
	var h=row(parent,4)
	label(h,heading,13,TEXT)
	spacer(h)
	label(h,amount,13,ACCENT,true)
	if extra!="":
		var l=label(h,extra,11,MUTED)
		l.custom_minimum_size.x=120
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT

func grid_panel():
	var r=sim.regions[region]
	var d:Dictionary=r.get("power_dispatch",{})
	subheading(detail_content,sim.geography[region].name+" / Electricity dispatch","Actual last simulated day's generation, network receipts, daily storage and four six-hour load periods. MW is power; MWh is energy.")
	var c=detail_scroll()
	if d.is_empty():
		label(c,"Advance one day to calculate electricity dispatch.",14,GOLD,true)
		return
	var cover=clampf(float(d.served_mwh)/maxf(1,float(d.requested_mwh)),0,1)
	metric(c,"Total requested energy served",cover)
	resource_line(c,"Requested",sim.fmt(d.requested_mwh),"MWh")
	resource_line(c,"Delivered",sim.fmt(d.served_mwh),"MWh")
	resource_line(c,"Unserved",sim.fmt(maxf(0,float(d.requested_mwh)-float(d.served_mwh))),"MWh")
	rule(c)
	label(c,"FOUR SIX-HOUR LOAD PERIODS",12,GOLD,true)
	var periods=["00:00–06:00","06:00–12:00","12:00–18:00","18:00–24:00"]
	for i in range(d.slots.size()):
		var slot=d.slots[i]
		var served=float(slot.direct_mw)+float(slot.battery_mw);var required=float(slot.demand_mw)
		metric(c,periods[i]+" • "+sim.fmt(served)+" / "+sim.fmt(required)+" MW",served/maxf(1,required))
		resource_line(c,"Grid delivery / battery",sim.fmt(slot.direct_mw)+" / "+sim.fmt(slot.battery_mw),"MW")
		resource_line(c,"Storage after period",sim.fmt(slot.stored_mwh),"MWh")
	rule(c)
	label(c,"GENERATION BY SOURCE",12,GOLD,true)
	var mix=d.get("mix_mw",{});var ranked=mix.keys()
	ranked.sort_custom(func(a,b):return float(mix[a])>float(mix[b]))
	for id in ranked:
		var source=sim.catalog.get(id,{})
		resource_line(c,source.get("name",id),sim.fmt(float(mix[id])*24),"MWh")
		metric(c,"Share of total generation",float(mix[id])/maxf(1,float(d.generation_mw)))
	rule(c)
	label(c,"ENERGY BALANCE",12,GOLD,true)
	for item in [["Produced","generation_mw",24.0],["Generated energy reaching grid","generation_to_grid_mwh",1.0],["Generation blocked by local grid","grid_rejected_generation_mwh",1.0],["Storage before capacity change","storage_before_damage_mwh",1.0],["Inaccessible storage capacity","storage_capacity_loss_mwh",1.0],["Early battery contribution to grid","pre_dispatch_battery_mwh",1.0],["Grid input after interregional exchange","grid_input_mwh",1.0],["Direct grid delivery","direct_mwh",1.0],["Intraday storage discharge","battery_mwh",1.0],["Charging input","charging_input_mwh",1.0],["Charging loss","charge_loss_mwh",1.0],["Unallocated input","curtailed_mwh",1.0],["Remaining stored energy","final_stored_mwh",1.0]]:
		resource_line(c,item[0],sim.fmt(float(d.get(item[1],0))*float(item[2])),"MWh")
	var net=float(d.grid_input_mwh)-float(d.grid_source_mwh)
	resource_line(c,"Net regional grid exchange (signed)",sim.fmt(net),"MWh")
	if sim.utility_flow.has("power"):
		resource_line(c,"Federation-wide network loss",sim.fmt(float(sim.utility_flow.power.loss)*24),"MWh")
		label(c,"Electricity conservation: "+("PASS" if sim.dispatch_invariant() else "CHECK REQUIRED"),13,ACCENT if sim.dispatch_invariant() else BAD,true)
	else:label(c,"Network audit available after the next simulated day.",12,MUTED)

func resources_panel():
	var r=sim.regions[region]
	subheading(detail_content,sim.geography[region].name+" / Inventory","Stock is local. Tonnes except potable water (m³). Production and use are measured each simulated day.")
	var c=detail_scroll()
	label(c,"COMMODITIES",12,GOLD,true)
	for g in Civilization.GOODS:
		resource_line(c,g.replace("_"," ").capitalize(),sim.fmt(r.inventory[g]),"m³" if g=="water" else "tonnes")
	rule(c)
	label(c,"EXTRACTABLE RESERVES",12,GOLD,true)
	for g in r.reserves:
		resource_line(c,g.replace("_"," ").capitalize(),sim.fmt(r.reserves[g]),"m³" if g=="freshwater" else "tonnes")
	rule(c)
	label(c,"ACTIVE PROJECTS",12,GOLD,true)
	for k in r.tiles:
		var t=r.tiles[k]
		resource_line(c,sim.catalog[t.id].name+" @ "+k,(("Expansion %d days"%int(t.remaining)) if t.get("upgrade_pending",false) else ("%d days left"%int(t.remaining))) if t.remaining>0 else ("%.0f%% condition"%(t.condition*100)),"Scale "+str(int(t.level)))
		var d=sim.catalog[t.id]
		if not d.inputs.is_empty() or not d.outputs.is_empty():
			var out=PackedStringArray()
			var inputs=PackedStringArray()
			for g in d.inputs: inputs.append("%s %s"%( [g,sim.fmt(d.inputs[g]*t.level)] ))
			for g in d.outputs: out.append("%s %s"%( [g,sim.fmt(d.outputs[g]*t.level)] ))
			var flow=label(c,"Nominal per day: "+", ".join(inputs)+" → "+", ".join(out),11,MUTED)
			flow.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func trade_panel():
	var r=sim.regions[region]
	subheading(detail_content,sim.geography[region].name+" / Regional exchange","Trades consume endpoint and intermediate regional freight capacity. Overseas imports also require available daily market supply and remaining deposits. Water moves via interconnectors, not freight.")
	var h=row(detail_content)
	label(h,"Commodity",13,MUTED)
	commodity=OptionButton.new()
	commodity.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for g in Civilization.GOODS:
		if g!="water":commodity.add_item(g)
	h.add_child(commodity)
	var a=row(detail_content)
	label(a,"Quantity (tonnes)",13,MUTED)
	amount_edit=SpinBox.new()
	amount_edit.min_value=100
	amount_edit.max_value=100000000
	amount_edit.step=100
	amount_edit.value=100000
	a.add_child(amount_edit)
	label(a,"Other region",13,MUTED)
	other_region=OptionButton.new()
	for g in sim.geography: other_region.add_item(g.name,int(g.id))
	other_region.select((region+1)%8)
	a.add_child(other_region)
	var cmds=row(detail_content)
	button(cmds,"Buy external",func(): set_trade_feedback(sim.import_goods(region,commodity.get_item_text(commodity.selected),amount_edit.value)))
	button(cmds,"Sell external",func(): set_trade_feedback(sim.export_goods(region,commodity.get_item_text(commodity.selected),amount_edit.value)))
	button(cmds,"Transfer in",func(): set_trade_feedback(sim.transfer(other_region.get_selected_id(),region,commodity.get_item_text(commodity.selected),amount_edit.value)))
	button(cmds,"Transfer out",func(): set_trade_feedback(sim.transfer(region,other_region.get_selected_id(),commodity.get_item_text(commodity.selected),amount_edit.value)))
	var route_buttons=row(detail_content)
	button(route_buttons,"Schedule daily outbound",func():
		set_trade_feedback(sim.outlook.schedule(sim,region,other_region.get_selected_id(),commodity.get_item_text(commodity.selected),amount_edit.value,true)))
	button(route_buttons,"Manage routes",func():open_detail("routes"))
	detail_text=rich(detail_content,false)
	detail_text.size_flags_vertical=Control.SIZE_EXPAND_FILL
	commodity.item_selected.connect(func(_i): trade_info())
	other_region.item_selected.connect(func(_i): trade_info())
	trade_info()

func set_trade_feedback(msg:String):
	set_toast(msg)
	trade_info(msg)

func trade_info(msg:String=""):
	var r=sim.regions[region]
	var g=commodity.get_item_text(commodity.selected)
	var lines="[color=#e7c379]"+msg+"[/color]\n\n[b]Selected commodity[/b]\n"+g.replace("_"," ").capitalize()+("  •  $"+str(Civilization.PRICES[g])+"/tonne" if Civilization.PRICES.has(g) else "  •  internal recovery transfers only")+"\nLocal stock: "+sim.fmt(r.inventory[g])+"\nAvailable freight today: "+sim.fmt(maxf(0,sim.available_trade(r)-r.imports-r.exports))+" t\n\n[b]World inventory[/b]\n"
	lines+="External daily quota: "+sim.fmt(sim.market_config.daily.get(g,0))+" t/day\nRemaining today: "+sim.fmt(sim.market_left.get(g,sim.market_config.daily.get(g,0)))+" t\n"
	if sim.market_reserves.has(g):lines+="Remaining overseas deposit: "+sim.fmt(sim.market_reserves[g])+" t\n"
	var route_names=PackedStringArray()
	for index in sim.network.route(region,other_region.get_selected_id()):route_names.append(sim.geography[index].name)
	lines+="\n[b]Internal cargo route[/b] "+ " → ".join(route_names)+"\n"
	for other in sim.regions: lines+=sim.geography[other.id].name+"  "+sim.fmt(other.inventory[g])+" t\n"
	detail_text.text=lines

func mobility_panel():
	var planner=preload("res://scripts/mobility.gd").new()
	var result=planner.analyze(sim,region)
	subheading(detail_content,sim.geography[region].name+" / Mobility","Capacity-limited trips allocated from residential districts to accessible bus, metro, road and airport hubs. Routes avoid water and ridge cells; distances are district-scale, not walking distances.")
	var h=row(detail_content)
	label(h,"Requested trips "+sim.fmt(result.demand)+"/day",16,TEXT,true)
	spacer(h)
	label(h,"Served "+sim.fmt(result.served)+"/day",16,ACCENT,true)
	metric(detail_content,"Assigned passenger trips",result.served/maxf(1,result.demand))
	metric(detail_content,"Modeled district transit access",float(sim.regions[region].mobility_access))
	label(detail_content,"Unassigned demand: "+sim.fmt(result.unserved)+" · mean access distance %.1f districts"%result.mean_district_distance,13,MUTED)
	var c=detail_scroll()
	var monthly=sim.regions[region].get("journey",{})
	label(c,"MONTHLY PASSENGER NETWORK",12,GOLD,true)
	label(c,sim.transport_native_status,11,MUTED)
	if not monthly.is_empty():
		resource_line(c,"Last surveyed simulation day",str(monthly.day))
		resource_line(c,"Local passengers",sim.fmt(monthly.local_served),"of "+sim.fmt(monthly.local_requested)+" requested / representative day")
		resource_line(c,"Interregional departures",sim.fmt(monthly.external_served),"of "+sim.fmt(monthly.external_requested)+" requested")
		resource_line(c,"Interregional arrivals",sim.fmt(monthly.external_arrivals))
		resource_line(c,"Unserved passengers",sim.fmt(monthly.blocked))
		resource_line(c,"Mean journey duration","%.1f minutes"%float(monthly.mean_minutes))
		for mode in monthly.modes:
			resource_line(c,mode.capitalize(),sim.fmt(monthly.modes[mode])+" trips/day",sim.fmt(monthly.capacity[mode])+" terminal/road capacity")
			metric(c,mode.capitalize()+" share",float(monthly.modes[mode])/maxf(1,float(monthly.local_served)+float(monthly.external_served)))
		label(c,"OPERATING TIMETABLE",12,GOLD,true)
		resource_line(c,"Shared road utilization / delay","%.1f%% / %.1f min"%[100*float(monthly.get("road_utilization",0)),float(monthly.get("traffic_delay_minutes",0))])
		for mode in monthly.get("schedule",{}):
			var sc=monthly.schedule[mode]
			resource_line(c,mode.capitalize()+" daily departures",sim.fmt(sc.departures)+" / "+sim.fmt(sc.capacity_slots),"%.1f%% load; %.1f min queue"%[100*sc.load_factor,sc.queue_minutes])
		label(c,"DEPARTURES BY DESTINATION",12,GOLD,true)
		for link in sim.transport_snapshot.get("links",[]):
			if int(link.from)==region:resource_line(c,sim.geography[int(link.to)].name+" · "+str(link.mode),sim.fmt(link.passengers)+" passengers/day")
	else:label(c,"Passenger capacity is allocated at month end.",13,MUTED)
	rule(c)
	label(c,"DISTRICT ACCESS DIAGNOSTIC",12,GOLD,true)
	for mode in result.modes:resource_line(c,mode.capitalize(),sim.fmt(result.modes[mode])+" trips/day")
	rule(c)
	label(c,"HUB CAPACITY AND ASSIGNMENT",12,GOLD,true)
	for hub in result.hubs:
		resource_line(c,sim.catalog[hub.id].name+" @ "+sim.key(hub.p),sim.fmt(hub.served),"/ "+sim.fmt(hub.capacity)+" trips/day")
	rule(c)
	label(c,"INDIVIDUAL REPRESENTATIVE TRAFFIC TEST",12,GOLD,true)
	var traffic=preload("res://scripts/traffic_lab.gd").new().solve(sim,region,180)
	resource_line(c,"Representative trips arriving",str(traffic.arrivals),"of 180 agents")
	resource_line(c,"Unfinished / disconnected",str(traffic.blocked))
	resource_line(c,"Mean travel ticks","%.1f"%float(traffic.mean_ticks))
	resource_line(c,"Used route edges",str(traffic.edges.size()))
	resource_line(c,"Congestion waiting ticks",str(traffic.wait_ticks))
	resource_line(c,"Adaptive signal phase changes",str(traffic.get("signal_switches",0)))
	resource_line(c,"Signal / timetable waiting ticks",str(traffic.get("signal_wait_ticks",0))+" / "+str(traffic.get("schedule_wait_ticks",0)))
	for mode in traffic.modes:
		var m=traffic.modes[mode]
		resource_line(c,mode.capitalize(),str(m.arrived)+" / "+str(m.requested),"arrived; "+str(m.blocked)+" blocked")
	label(c,"Sample traffic agents use developed parcel connections and shared edge queues. This is a diagnostic, not 8 billion individually simulated journeys.",12,MUTED)

func ledger_panel():
	subheading(detail_content,"Double-entry public ledger","All amounts in millions of fictional dollars. Each journal entry debits and credits equal amounts.")
	var h=row(detail_content)
	label(h,"Cash $"+sim.fmt(sim.cash)+"M",20,ACCENT,true)
	spacer(h)
	label(h,"Debt $"+sim.fmt(sim.debt)+"M",15,GOLD,true)
	button(h,"Issue $5B bond",func(): sim.borrow(5000);populate_detail())
	button(h,"Repay $1B",func(): sim.repay(1000);populate_detail())
	var c=detail_scroll()
	var sum=0.0
	for k in sim.accounts: sum+=sim.accounts[k]
	var exact=sim.fixed_ledger.audit(sim.accounts,sim.cash)
	label(c,"EXACT PUBLIC TRIAL BALANCE  "+sim.fixed_ledger.cents_text(sim.fixed_ledger.residual())+" cents",12,ACCENT if exact else BAD,true)
	resource_line(c,"Fixed-point postings",sim.fmt(sim.fixed_ledger.postings),"since migration / founding")
	resource_line(c,"Legacy noncash opening correction",sim.fixed_ledger.cents_text(sim.fixed_ledger.opening_adjustment)+" cents")
	label(c,sim.rust_status,11,MUTED)
	if not sim.fiscal_snapshot.is_empty():
		var budget=sim.fiscal_snapshot
		label(c,"MONTH-END PUBLIC BUDGET · D"+str(budget.day),12,GOLD,true)
		resource_line(c,"Operating revenue","$"+sim.fmt(budget.revenue)+"M")
		resource_line(c,"Operating expenditure","$"+sim.fmt(budget.expenditure)+"M")
		resource_line(c,"Operating surplus / deficit","$"+sim.fmt(budget.surplus)+"M")
		resource_line(c,"Net financing / transfers","$"+sim.fmt(budget.financing)+"M")
		resource_line(c,"Change in treasury cash","$"+sim.fmt(budget.cash_change)+"M")
		resource_line(c,"Cash reconciliation error",sim.fixed_ledger.cents_text(budget.fixed.residual)+" cents" if budget.has("fixed") else "%.6f M"%float(budget.balance_error))
		var graph=preload("res://scripts/budget_chart.gd").new();c.add_child(graph);graph.setup(sim.fiscal_history,font_normal)
		label(c,"Most recent 12 month-end statements · constant model dollars",12,MUTED)

		for account in budget.lines:resource_line(c,account,"$"+sim.fmt(budget.lines[account])+"M")
		rule(c)

	var local_r=sim.regions[region]
	sim.regional_systems.ensure(local_r)
	var local_budget=local_r.government
	label(c,"SELECTED REGIONAL SUBTREASURY · "+str(sim.geography[region].name),12,GOLD,true)
	resource_line(c,"Cash / loan principal","$"+sim.fmt(local_budget.cash)+"M / $"+sim.fmt(local_budget.debt)+"M")
	if not local_budget.last.is_empty():
		var b=local_budget.last
		resource_line(c,"Opening treasury","$"+sim.fmt(b.opening)+"M")
		resource_line(c,"Local tax + grants","$"+sim.fmt(float(b.tax)+float(b.grant))+"M")
		resource_line(c,"Services + repairs + interest","$"+sim.fmt(float(b.operating)+float(b.capital)+float(b.interest))+"M")
		resource_line(c,"Net financing","$"+sim.fmt(float(b.borrow)-float(b.principal))+"M")
		resource_line(c,"Closing treasury","$"+sim.fmt(b.closing)+"M")
		resource_line(c,"Statement reconciliation","%.8f M"%float(b.error))
	rule(c)
	for k in sim.accounts: resource_line(c,k,"$"+sim.fmt(sim.accounts[k])+"M")
	rule(c)
	label(c,"LATEST TRANSACTIONS",12,GOLD,true)
	for idx in range(sim.ledger.size()-1,maxi(-1,sim.ledger.size()-101),-1):
		var e=sim.ledger[idx]
		var amount_text=sim.fixed_ledger.cents_text(e.minor)+" cents" if e.has("minor") and float(e.amount)<.001 else "$%.3fM"%float(e.amount)
		var tx=label(c,"D%04d  %s  |  %s"%[int(e.day),e.memo,amount_text],12,TEXT,true)
		tx.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var desc=label(c,"Dr "+e.debit+"   •   Cr "+e.credit,11,MUTED)
		desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func policy_panel():
	subheading(detail_content,"Civilization policy","Policy applies across all eight regions. Changes influence future simulated days.")
	label(detail_content,"PUBLIC TAX RATE",12,GOLD,true)
	var tax_label=label(detail_content,"%.0f%%"%(sim.tax_rate*100),20,TEXT,true)
	var tax=HSlider.new()
	tax.min_value=.05
	tax.max_value=.40
	tax.step=.01
	tax.value=sim.tax_rate
	tax.value_changed.connect(func(v): sim.tax_rate=v;tax_label.text="%.0f%%"%(v*100))
	detail_content.add_child(tax)
	label(detail_content,"GAS SHARE OF HEATING & HOUSEHOLD ENERGY",12,GOLD,true)
	var gas_label=label(detail_content,"%.0f%% gas / %.0f%% electric"%[sim.gas_share*100,(1-sim.gas_share)*100],18,TEXT,true)
	var gas=HSlider.new()
	gas.min_value=0
	gas.max_value=1
	gas.step=.05
	gas.value=sim.gas_share
	gas.value_changed.connect(func(v): sim.gas_share=v;gas_label.text="%.0f%% gas / %.0f%% electric"%[v*100,(1-v)*100])
	detail_content.add_child(gas)
	for pair in [["Automatic external emergency imports","imports",sim.import_policy],["Crop rotation / soil recovery","rotation",sim.rotation],["Geographic natural hazards","disasters",sim.disasters_enabled]]:
		var check=CheckButton.new()
		check.text=pair[0]
		check.button_pressed=pair[2]
		var field=pair[1]
		check.toggled.connect(func(v):
			match field:
				"imports": sim.import_policy=v
				"rotation": sim.rotation=v
				"disasters": sim.disasters_enabled=v
		)
		detail_content.add_child(check)
	var note=label(detail_content,"Enhanced construction codes cost more but reduce disaster damage. Economy construction saves money and materials at the cost of resilience. Gas use reduces electricity demand but creates a gas supply dependency.",13,MUTED)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(detail_content,"Apply & close",func(): detail_window.hide();set_toast("Global policy updated."))

func disaster_panel():
	var geo=sim.geography[region]
	subheading(detail_content,"Regional resilience / "+geo.name,"Natural events are weighted by geography and disrupt production, infrastructure and public health. Drills deliberately apply simulated damage.")
	label(detail_content,"RISK PROFILE",12,GOLD,true)
	for p in [["Coastal exposure",geo.coastal],["Seismic risk",geo.seismic],["Agricultural soil",geo.fertility]]: metric(detail_content,p[0],p[1])
	disaster_select=OptionButton.new()
	for name in ["random","Hurricane","Tsunami","Earthquake","Tornado","Fire","Flood","Heat wave","Drought","Epidemic","Blackout"]: disaster_select.add_item(name)
	detail_content.add_child(disaster_select)
	button(detail_content,"Run selected disaster drill",func():
		sim.disaster(region,disaster_select.get_item_text(disaster_select.selected))
		set_toast("Disaster drill applied: "+sim.regions[region].hazard)
		detail_window.hide())
	var c=detail_scroll()
	label(c,"INCIDENT LOG",12,GOLD,true)
	for e in sim.log_entries:
		var l=label(c,"Day %d  ·  %s"%[int(e.day),e.text],12,MUTED)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func guide_panel():
	subheading(detail_content,"Director's field guide","The objective: sustain eight billion people, secure essential services and maintain low poverty for 100 simulated years.")
	var t=rich(detail_content,false)
	t.size_flags_vertical=Control.SIZE_EXPAND_FILL
	t.text="""[b]01 / Select a region[/b]
Start in Harbor Crown. The eight maps continue operating when you switch. Each parcel represents a 25 km × 25 km regional development cluster, not a single literal facility.

[b]02 / Develop supply before population[/b]
Build water, sewage, housing, power, education and transport. Choose a construction category, select a site, configure scale and code, then click a vacant parcel. Projects reserve all materials and capital up front and take days to complete. Click a built site to inspect, repair, upgrade or demolish it.

[b]03 / Connect production and trade[/b]
Farms need fertilizer, energy and water. Grain becomes staples, ore becomes steel, and cement becomes concrete. Use Trade & stock to import and transfer materials. Rail, port and road infrastructure increase aggregate freight limits. External imports cost money.

[b]04 / Operate your economy[/b]
Advance a day or use 1×, 4× or 20×. Population responds to vacancy, jobs, services, health and nutrition. Use Ledger to inspect public accounts and issue or repay debt. Use Policy to change taxes, fuel choices, cropping and hazard settings.

[b]05 / Prepare for failure[/b]
Geographic events weaken infrastructure. Higher construction codes, repairs, emergency services, treatment, battery storage and cold-chain capacity improve resilience. A power shortage reduces manufacturing, water and food operations.

[b]06 / Win the long race[/b]
Food, water and power must all remain at least 99.9%, poverty below 3%, while sustaining 8B residents for 36,500 days. The goal timer resets if any condition falls below its threshold. Open Autoplay laboratory and use Victory test to run until this condition is achieved, or the test limit is reached.

[b]Controls[/b]
WASD / arrows or swipe to pan • Pinch or wheel to zoom • Q/E rotate • Shift + right drag to orbit • 1–3 views • F focus • J goals • Settings for bindings

[color=#a1bab7]Prototype model: rates and capacities are illustrative, not engineering-certified. Aggregate freight and population replace individual vehicles and people. Save is local, one slot.[/color]"""
	button(detail_content,"New mission (reset)",func():
		set_speed(0)
		director.running=false
		sim.reset()
		switch_region(0)
		detail_window.hide()
		set_toast("New mission started."))

func menu_panel():
	subheading(detail_content,"THE RACE TO FEED THE WORLD","Eight billion people. Finite resources. One future.  •  v0.16.0")
	label(detail_content,"CHOOSE YOUR MISSION",12,GOLD,true)
	var menu_items=detail_scroll()
	button(menu_items,"Continue current world",func():detail_window.hide())
	button(menu_items,"New game — starter civilization",func():confirm_new(false))
	button(menu_items,"Founding world — build from scratch",func():confirm_new(true))
	button(menu_items,"Living civilization • districts, council and history",func():open_detail("living"))
	button(menu_items,"Scenario campaigns",func():open_detail("scenarios"))
	button(menu_items,"Civilization command",func():open_detail("civilization"))
	button(menu_items,"Autoplay laboratory",func():open_detail("autoplay"))
	button(menu_items,"Load saved game",func():detail_window.hide();confirm_load())
	if FileAccess.file_exists(sim.save_path+".previous") or FileAccess.file_exists(sim.save_path+".rollback"):
		button(menu_items,"Load previous saved generation",func():confirm_previous_save())
	if FileAccess.file_exists("res://data/victory_world.json"):
		button(menu_items,"Explore original century world",func():confirm_benchmark())
	if FileAccess.file_exists("res://data/extended_world.json"):
		button(menu_items,"Explore v0.5 extended test world",func():confirm_benchmark("res://data/extended_world.json"))
	if FileAccess.file_exists("res://data/actual_v010_checkpoint.json"):
		button(menu_items,"Explore v0.10 endurance checkpoint",func():confirm_benchmark("res://data/actual_v010_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_eternal_checkpoint.json"):
		button(menu_items,"Explore 10,000 years • day 4,100,580",func():confirm_benchmark("res://data/actual_eternal_checkpoint.json"))
	button(menu_items,"Explore v0.16 • day 3,370,580",func():confirm_benchmark("res://data/actual_v016_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_v015_checkpoint.json"):
		button(menu_items,"Explore v0.15 • day 3,005,580",func():confirm_benchmark("res://data/actual_v015_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_v014_checkpoint.json"):
		button(menu_items,"Explore v0.14 • day 2,640,580",func():confirm_benchmark("res://data/actual_v014_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_v013_checkpoint.json"):
		button(menu_items,"Explore v0.13 • day 2,275,580",func():confirm_benchmark("res://data/actual_v013_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_v012_checkpoint.json"):
		button(menu_items,"Explore v0.12 living-world checkpoint",func():confirm_benchmark("res://data/actual_v012_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_v011_checkpoint.json"):
		button(menu_items,"Explore v0.11 resilience checkpoint",func():confirm_benchmark("res://data/actual_v011_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_v090_checkpoint.json"):
		button(menu_items,"Explore v0.9 endurance checkpoint",func():confirm_benchmark("res://data/actual_v090_checkpoint.json"))
	if FileAccess.file_exists("res://data/actual_1000_checkpoint.json"):
		button(menu_items,"Explore v0.8 thousand-year test checkpoint",func():confirm_benchmark("res://data/actual_1000_checkpoint.json"))
	button(menu_items,"Guided tutorial — start practice world",func():confirm_tutorial())
	button(menu_items,"Field guide",func():open_detail("guide"))
	button(menu_items,"Graphics & display settings",func():open_detail("settings"))
	button(menu_items,"Quit game",func():get_tree().quit())

func confirm_previous_save():
	var dialog=ConfirmationDialog.new()
	dialog.title="Load previous saved generation?"
	dialog.dialog_text="This opens the last protected save in memory, replacing unsaved progress. It does not overwrite the primary saved file."
	detail_window.add_child(dialog)
	dialog.confirmed.connect(func():
		set_speed(0);director.running=false
		set_toast(PlayerSave.load_previous(sim));switch_region(0);update_all(true)
		detail_window.hide();dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(500,180))

func confirm_benchmark(path:String="res://data/victory_world.json"):
	var dialog=ConfirmationDialog.new()
	dialog.title="Open the included test world?"
	dialog.dialog_text="This opens a snapshot from the automated test. Unsaved progress will be replaced; your local save slot is not overwritten."
	detail_window.add_child(dialog)
	dialog.confirmed.connect(func():
		set_speed(0)
		director.running=false
		var local_path=sim.save_path
		sim.save_path=path
		var message=sim.load_game()
		sim.save_path=local_path
		switch_region(0)
		detail_window.hide()
		update_all(true)
		set_toast("Benchmark: "+message)
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(480,180))

func confirm_tutorial():
	var dialog=ConfirmationDialog.new()
	dialog.title="Start a guided practice world?"
	dialog.dialog_text="This starts a new starter civilization for the tutorial. Unsaved progress will be replaced, but your local saved game is not overwritten."
	detail_window.add_child(dialog)
	dialog.confirmed.connect(func():
		sim.reset(false);start_tutorial();dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(500,180))

func tutorial_parcel()->Vector2i:
	# Select an actual vacant, buildable parcel instead of an arbitrary coordinate.
	for distance in range(15):
		for y in range(sim.SIZE):
			for x in range(sim.SIZE):
				var p=Vector2i(x,y)
				if absi(x-10)+absi(y-10)!=distance:continue
				if sim.terrain(0,p)=="land" and sim.get_tile(0,p).is_empty():return p
	return Vector2i(-1,-1)

func start_tutorial():
	set_speed(0)
	director.running=false
	detail_window.hide()
	switch_region(0)
	build_id="";choose_category("Housing");level_control.select(0);code_control.select(0)
	tutorial_step=0
	tutorial_start_sites=sim.stats.buildings
	update_tutorial()

func update_tutorial():
	if not is_instance_valid(tutorial_label):return
	tutorial_label.visible=tutorial_step>=0
	if tutorial_step<0:return
	var suggestion=tutorial_parcel()
	var target_text=("Suggested parcel %02d / %02d is highlighted."%[suggestion.x+1,suggestion.y+1]) if suggestion.x>=0 else "Select any vacant land parcel."
	var instructions=["Choose a housing project in Construction. Start with the smallest standard project.","Click a vacant land parcel to queue housing. "+target_text,"Advance at least one day using +1 day. Watch the construction period and economy.","Switch to Verdant Basin or any other region.","Open Resources to examine supplies and reserves.","Tutorial complete! Explore Trade, Ledger, Policy and Auto Test."]
	tutorial_label.text="TUTORIAL  %d/5 • %s"%[mini(tutorial_step+1,5),instructions[mini(tutorial_step,5)]]

func confirm_new(fresh:bool):
	var dialog=ConfirmationDialog.new()
	dialog.title="Start new civilization?"
	var select_mode=OptionButton.new()
	for mode in ["Standard","Easy","Hard","Expert","Realistic","Sandbox"]:select_mode.add_item(mode)
	var box=VBoxContainer.new()
	dialog.add_child(box)
	var hint=label(box,"Standard • normal markets and hazards.",13,MUTED)
	select_mode.item_selected.connect(func(i):hint.text=["Standard • normal markets and hazards.","Easy • $1,000M monthly aid.","Hard • extra disasters twice yearly.","Expert • quarterly hazards and 75% market capacity.","Realistic • quarterly hazards and 50% market capacity.","Sandbox • public subsidies, unranked. Material costs apply."][i])
	box.add_child(select_mode)
	label(box,"Unsaved progress will be replaced. Save first to keep it.",12,GOLD)
	detail_window.add_child(dialog)
	dialog.confirmed.connect(func():
		set_speed(0);director.running=false;tutorial_step=-1;update_tutorial();sim.reset(fresh);sim.outlook.civic.state.difficulty=select_mode.get_item_text(select_mode.selected);switch_region(0);detail_window.hide();dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(460,160))

func settings_panel():
	var body=detail_scroll()
	button(body,"Camera & keyboard shortcuts",func():open_detail("controls"))
	subheading(body,"Graphics and display","Choose a balance between landscape detail and performance.")
	var quality_box=OptionButton.new()
	for t in ["Low geometry / no shadows","Balanced","High detail / imported models"]:quality_box.add_item(t)
	quality_box.select(map.quality)
	quality_box.item_selected.connect(func(i):map.set_quality(i);save_preferences())
	body.add_child(quality_box)
	var full=CheckButton.new()
	full.text="Fullscreen"
	full.button_pressed=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	full.toggled.connect(func(v):DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v else DisplayServer.WINDOW_MODE_WINDOWED);save_preferences())
	body.add_child(full)
	var motion=CheckButton.new()
	motion.text="Animate weather, water, people and transport"
	motion.button_pressed=map.animate
	motion.toggled.connect(func(v):
		map.animate=v
		if is_instance_valid(map.water_material):map.water_material.set_shader_parameter("waves",1.0 if v else 0.0)
		save_preferences())
	body.add_child(motion)
	var climate=CheckButton.new()
	climate.text="Changing daylight"
	climate.button_pressed=map.daylight
	climate.toggled.connect(func(v):map.daylight=v;save_preferences())
	body.add_child(climate)
	if is_instance_valid(ambience):
		label(body,"Ambient sound",12,MUTED,true)
		var volume=HSlider.new()
		volume.min_value=-60;volume.max_value=-10;volume.step=1;volume.value=ambience.volume_db
		volume.value_changed.connect(func(v):ambient_volume=v;ambience.volume_db=v;save_preferences())
		body.add_child(volume)
		label(body,"Adaptive music • slide fully left to mute",12,MUTED,true)
		var music=HSlider.new()
		music.min_value=-60
		music.max_value=-10
		music.value=music_volume
		music.value_changed.connect(func(v):
			music_volume=v
			city_audio.music_db=v
			save_preferences())
		body.add_child(music)
		for field in ["traffic_db","alert_db","ui_db"]:
			label(body,field.trim_suffix("_db").capitalize()+" volume",12,MUTED)
			var control=HSlider.new()
			control.min_value=-60
			control.max_value=-5
			control.value=get(field)
			control.value_changed.connect(func(v):set(field,v);save_preferences())
			body.add_child(control)
	rule(body)
	label(body,"Tester diagnostics",12,GOLD,true)
	label(body,"Export a local JSON technical summary. No username, IP address, save contents or machine identifiers are included.",11,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(body,"Export diagnostics",func():set_toast(export_diagnostics()))
	button(body,"Back to game",func():detail_window.hide())

func settings_values()->Dictionary:
	return {"quality":map.quality,"motion":map.animate,"daylight":map.daylight,"fullscreen":DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN,"ambient_db":ambient_volume,"music_db":music_volume,"alert_db":alert_db,"traffic_db":traffic_db,"ui_db":ui_db}

func apply_preferences(values:Dictionary):
	for field in ["traffic_db","alert_db","ui_db"]:set(field,clampf(values.get(field,get(field)),-60,-5))
	map.set_quality(clampi(int(values.get("quality",1)),0,2))
	map.animate=bool(values.get("motion",true));map.daylight=bool(values.get("daylight",true))
	ambient_volume=clampf(float(values.get("ambient_db",-24.0)),-60,-10)
	music_volume=clampf(float(values.get("music_db",-32.0)),-60,-10)
	if is_instance_valid(city_audio):city_audio.music_db=music_volume
	if is_instance_valid(ambience):ambience.volume_db=ambient_volume
	if is_instance_valid(map.water_material):map.water_material.set_shader_parameter("waves",1.0 if map.animate else 0.0)
	if not test_mode:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if bool(values.get("fullscreen",false)) else DisplayServer.WINDOW_MODE_WINDOWED)

func load_preferences()->bool:
	var f=ConfigFile.new()
	if f.load(preference_path)!=OK:return false
	var values={}
	for k in ["quality","motion","daylight","fullscreen","ambient_db","music_db","traffic_db","alert_db","ui_db"]:
		if f.has_section_key("display",k):values[k]=f.get_value("display",k)
	for k in values.keys():
		if k in ["quality","ambient_db","music_db","traffic_db","alert_db","ui_db"] and not (values[k] is int or values[k] is float):values.erase(k)
		elif k in ["motion","daylight","fullscreen"] and not values[k] is bool:values.erase(k)
	apply_preferences(values)
	map.controls.load_config(f)
	var saved=f.get_value("catalog","blueprint",[])
	blueprint=[]
	if saved is Array and saved.size()<=400:
		for item in saved:
			if item is Array and (item.size()==4 or (item.size()==5 and item[4] is int and item[4]>=0 and item[4]<sim.Roads.NAMES.size())) and item[0] is Vector2i and item[1] is String and sim.catalog.has(item[1]) and item[2] is int and item[3] is int:blueprint.append(item)
	for key in ["favorites","recent"]:
		var ids=f.get_value("catalog",key,[])
		if ids is Array:set(key,ids.filter(func(id):return id is String and sim.catalog.has(id)))
	return true

func save_preferences()->bool:
	var f=ConfigFile.new()
	var values=settings_values()
	for k in values:f.set_value("display",k,values[k])
	map.controls.save_config(f)
	f.set_value("catalog","favorites",favorites)
	f.set_value("catalog","recent",recent)
	f.set_value("catalog","blueprint",blueprint)
	return f.save(preference_path)==OK

func diagnostic_summary()->Dictionary:
	return {"profile_us":day_profile,"game_version":ProjectSettings.get_setting("application/config/version"),"engine_version":Engine.get_version_info()["string"],"os_family":OS.get_name(),"renderer":RenderingServer.get_current_rendering_method(),"day":sim.day,"region":region,"regions":sim.regions.size(),"visual_quality":map.quality,"visual_motion":map.animate,"daylight_cycle":map.daylight,"representative_road_actors":map.road_count,"representative_pedestrians":map.pedestrian_count,"dispatch_audit":sim.dispatch_invariant() if sim.regions[0].has("power_dispatch") and sim.utility_flow.has("power") else null,"public_ledger_balanced":sim.fixed_ledger.audit(sim.accounts,sim.cash),"auto_invariant_issue_count":director.issues.size()}

func export_diagnostics()->String:
	var f=FileAccess.open(diagnostic_path,FileAccess.WRITE)
	if f==null:return "Could not save diagnostics."
	f.store_string(JSON.stringify(diagnostic_summary(),"  "));f.close()
	return "Diagnostics saved locally as beta_diagnostics.json. Share only if you choose."

func start_auto(fresh:bool):
	bulk_update=true
	director.start(fresh,int(auto_days.value),auto_victory)
	bulk_update=false
	if fresh:switch_region(0)
	tutorial_step=-1;update_tutorial()
	detail_window.hide()
	auto_button.text="Auto ON"
	update_all(true)
	set_speed(1000 if int(auto_days.value)>=3650 else 20)
	set_toast("Autoplay running. Pause or inspect Auto Test at any time.")

func confirm_auto():
	var dialog=ConfirmationDialog.new()
	dialog.title="Start fresh autoplay test?"
	dialog.dialog_text="This replaces the current world with eight empty maps, pioneer residents, and starter capital/inventory. Save current game first if needed."
	detail_window.add_child(dialog)
	dialog.confirmed.connect(func():start_auto(true);dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(480,180))

func autoplay_panel():
	subheading(detail_content,"Autoplay laboratory","The rule-based Director uses normal construction, imports, loans, production, repair and time. It records shortages and verifies stock and financial invariants.")
	auto_summary=rich(detail_content)
	auto_summary.text=director.summary()
	var controls=row(detail_content)
	label(controls,"Test length (days)",13,MUTED)
	auto_days=SpinBox.new()
	auto_days.min_value=30;auto_days.max_value=3650000;auto_days.step=1;auto_days.value=365
	controls.add_child(auto_days)
	button(controls,"100 years",func():auto_days.value=36500;auto_victory=false)
	button(controls,"Victory test (220y)",func():auto_days.value=80300;auto_victory=true)
	var long_controls=row(detail_content)
	button(long_controls,"500 years",func():auto_days.value=182500;auto_victory=false)
	button(long_controls,"1,000 years",func():auto_days.value=365000;auto_victory=false)
	button(long_controls,"10,000 years",func():auto_days.value=3650000;auto_victory=false)
	var options=OptionButton.new()
	for strategy in ["Balanced","Resilience","Industrialist","Environmentalist","Economist","Humanitarian","Urban planner","Survivalist"]:
		options.add_item(strategy)
		if strategy==director.strategy:options.select(options.item_count-1)
	options.item_selected.connect(func(i):director.strategy=options.get_item_text(i))
	long_controls.add_child(options)
	var start_controls=row(detail_content)
	button(start_controls,"Fresh world",func():confirm_auto())
	button(start_controls,"Current world",func():start_auto(false))
	label(start_controls,"Fresh test replaces unsaved progress.",12,MUTED)
	if sim.day>=85580 and sim.day<450580 and sim.stats.pop>=sim.TARGET:
		button(detail_content,"Run current world to day 450580",func():auto_days.value=450580-sim.day;auto_victory=false;start_auto(false))
	label(detail_content,"For a multi-century audited run, use CONTINUE_2000 on your computer; headless mode avoids rendering.",12,MUTED)
	var h=row(detail_content)
	button(h,"Pause time",func():set_speed(0))
	button(h,"Resume",func():set_speed(1000 if director.running and director.end_day-sim.day>=3650 else 20))
	button(h,"Fast test",func():
		if director.running:set_speed(1000);detail_window.hide())
	button(h,"Stop test",func():
		director.running=false;set_speed(0);director.sample();set_toast(director.write_report());populate_detail())
	button(h,"Save report",func():set_toast(director.write_report()))
	button(h,"Open report folder",func():OS.shell_open(ProjectSettings.globalize_path("user://")))
	var sc=detail_scroll()
	label(sc,"RECENT DECISIONS",12,GOLD,true)
	for msg in director.actions.slice(0,18):
		var l=label(sc,msg,12,TEXT)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	rule(sc)
	label(sc,"CONSTRAINTS / TEST FAILURES",12,GOLD,true)
	for msg in director.issues+director.failures.slice(0,18):
		var l=label(sc,msg,12,BAD)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	rule(sc)
	label(sc,"WORST DAILY REGIONAL SERVICE",12,GOLD,true)
	for region_id in director.regional_min:
		var m=director.regional_min[region_id]
		label(sc,"%s  |  food %.2f%%  |  water %.2f%%  |  power %.2f%%"%[sim.geography[int(region_id)].name,m.food*100,m.water*100,m.power*100],11,MUTED)
	rule(sc)
	label(sc,"PERIODIC METRICS",12,GOLD,true)
	for v in director.samples.slice(maxi(0,director.samples.size()-12)):
		var l=label(sc,"Day %d  |  %s people  |  %d sites  |  food %.1f%%  |  water %.1f%%  |  power %.1f%%"%[v.day,sim.fmt(v.population),v.sites,v.food*100,v.water*100,v.power*100],11,MUTED)
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func smoke_test():
	await get_tree().process_frame
	print("LAYOUT TEST: viewport=",root.size," map=",viewport_container.size," camera=",map_view.size)
	print("SMOKE BOOT: regions=",sim.regions.size()," catalog=",sim.catalog.size()," map=",map.site_root.get_child_count())
	advance(2)
	print("SMOKE DAYS: ",sim.day," pop=",sim.stats.pop," cash=",sim.cash)
	for i in range(8): switch_region(i)
	open_detail("ledger")
	detail_window.hide()
	open_detail("trade")
	detail_window.hide()
	open_detail("grid")
	assert(detail_type=="grid" and detail_content.get_child_count()>2)
	detail_window.hide()
	open_detail("mobility")
	detail_window.hide()
	open_detail("civilization")
	detail_window.hide()
	open_detail("ledger")
	detail_window.hide()
	open_detail("scenarios")
	detail_window.hide()
	open_detail("resources")
	detail_window.hide()
	open_detail("policy")
	detail_window.hide()
	open_detail("disasters")
	detail_window.hide()
	open_detail("guide")
	detail_window.hide()
	open_detail("menu")
	detail_window.hide()
	open_detail("settings")
	detail_window.hide()
	open_detail("autoplay")
	detail_window.hide()
	var chosen=Vector2i(10,10)
	var pixel=map.camera.unproject_position(map.map_position(chosen))
	assert(map.pick(pixel)==chosen)
	var previous=map.zoom
	map.change_zoom(.5)
	assert(map.zoom<previous)
	var magnify=InputEventMagnifyGesture.new()
	magnify.factor=1.5
	previous=map.zoom
	map.input_event(magnify)
	assert(map.zoom<previous)
	map.fit()
	var count_trees=0
	for group in map.foliage_root.get_children():
		if group.has_meta("source_instances"):count_trees+=group.get_meta("source_instances").size()
	assert(count_trees>100)
	preference_path="user://v012_smoke_preferences.cfg"
	var original=settings_values()
	apply_preferences({"quality":0,"motion":false,"daylight":false,"ambient_db":-41.0})
	assert(save_preferences())
	apply_preferences({"quality":2,"motion":true,"daylight":true,"ambient_db":-20.0})
	assert(load_preferences())
	assert(map.quality==0 and not map.animate and not map.daylight and ambient_volume==-41.0)
	apply_preferences(original)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(preference_path))
	diagnostic_path="user://v012_smoke_diagnostics.json"
	assert(export_diagnostics().begins_with("Diagnostics saved"))
	var info=JSON.parse_string(FileAccess.get_file_as_string(diagnostic_path))
	assert(info.game_version=="0.16.0" and info.regions==8 and info.public_ledger_balanced and not info.has("user"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(diagnostic_path))
	for page in ["Zones","Goals","Recovery","Lines","Families","Labs","News","Residents","Environment","District","Food","Atlas","Research","Council","History","Planning"]:
		living_tab=page
		open_detail("living")
		await get_tree().process_frame
		assert(detail_content.get_child_count()>=3)
		detail_window.hide()
	var sample_plan=road_plan(Vector2i(1,1),Vector2i(2,1),1.0,true)
	assert(sample_plan.points.size()==2)
	assert(batch_quote([[Vector2i.ZERO,"road",1,0],[Vector2i.ZERO,"road",1,0]],Vector2i(1,1),1.0).error!="")
	for overlay in ["Traffic","Housing","Food","Education","Healthcare","Employment","Flood risk","Soil","Terrain"]:map.update_overlay(overlay)
	assert(maintenance_quote(false).items.size()<=10)
	print("V016 living panels OK")
	print("V013 settings round trip and diagnostic export OK")
	# Complete the actual in-game onboarding workflow against a fresh starter.
	sim.reset(false);start_tutorial()
	assert(tutorial_step==0)
	choose_build("res_low")
	assert(tutorial_step==1)
	var parcel=tutorial_parcel()
	assert(parcel.x>=0)
	on_parcel(parcel)
	assert(tutorial_step==2 and sim.get_tile(0,parcel).id=="res_low")
	advance(1)
	assert(tutorial_step==3)
	switch_region(1)
	assert(tutorial_step==4)
	open_detail("resources")
	assert(tutorial_step==5)
	detail_window.hide()
	print("V013 guided tutorial: all five steps completed through real construction, one day, region switch and resource panel")
	print("SMOKE UI OK • zoom buttons, magnify handler, parcel picking, vegetation instances=",count_trees)
	get_tree().quit()

func benchmark_smoke_test():
	await get_tree().process_frame
	var local_path=sim.save_path
	var args=OS.get_cmdline_user_args()
	sim.save_path="res://data/extended_world.json" if "--extended-smoke-test" in args else "res://data/victory_world.json"
	for version in ["long","v010","v011","v012","v013","v014","v015","v016","eternal"]:
		if ("--%s-checkpoint-smoke-test"%version) in args:
			sim.save_path="res://data/actual_%s_checkpoint.json"%("1000" if version=="long" else version)
			break
	var result=sim.load_game()
	sim.save_path=local_path
	assert(result.begins_with("Local"))
	if "--v016-checkpoint-smoke-test" in args:
		assert(sim.day==3370580 and sim.regions.size()==8)
	if "--eternal-checkpoint-smoke-test" in args:
		assert(sim.day==4100580 and sim.regions.size()==8)
	if "--v015-checkpoint-smoke-test" in args:
		assert(sim.day==3005580 and sim.regions.size()==8)
		assert(sim.outlook.civic.state.history.size()==2000)
		living_tab="Food"
		open_detail("living")
		await get_tree().process_frame
		detail_window.hide()
	if "--v014-checkpoint-smoke-test" in args:
		assert(sim.day==2640580 and sim.regions.size()==8)
		assert(sim.outlook.civic.state.history.size()==1000)
		living_tab="History"
		open_detail("living")
		await get_tree().process_frame
		detail_window.hide()
	if "--v013-checkpoint-smoke-test" in args:
		assert(sim.day==2275580 and sim.regions.size()==8)
	assert(sim.stats.pop>=sim.TARGET and sim.longest_goal_days>=36500)
	for i in range(8):
		switch_region(i)
		await get_tree().process_frame
		assert(map.site_root.get_child_count()>0)
		print("BENCHMARK MAP ",i," parcels=",sim.regions[i].tiles.size())
	open_detail("mobility")
	detail_window.hide()
	open_detail("grid")
	detail_window.hide()
	open_detail("civilization")
	detail_window.hide()
	open_detail("ledger")
	detail_window.hide()
	open_detail("scenarios")
	detail_window.hide()
	open_detail("resources")
	detail_window.hide()
	var previous=map.zoom
	map.change_zoom(.5)
	assert(map.zoom<previous)
	print("BENCHMARK UI OK: day=",sim.day," population=",sim.stats.pop," current streak=",sim.goal_days," historical longest=",sim.longest_goal_days)
	get_tree().quit()

func _exit_tree():
	if is_instance_valid(ambience):
		ambience.stop()
		ambience.stream=null

func research_panel(c:VBoxContainer):
	button(c,"Applied research • 120 projects",func():living_tab="Research";open_detail("living"))
	label(c,"RESEARCH & TECHNOLOGY",12,GOLD,true)
	for tech in sim.research:
		var name=tech
		metric(c,tech.replace("_"," ").capitalize(),float(sim.research[tech]))
		button(c,"Fund "+tech.replace("_"," "),func():sim.research_focus=name;sim.research_budget=400;populate_detail())
	button(c,"Pause research",func():sim.research_budget=0;populate_detail())
	resource_line(c,"Research funding","$%.0fM/day"%sim.research_budget,sim.research_focus)

func right_panel_toggle():
	var panel_node=inspector.get_parent().get_parent()
	panel_node.visible=not panel_node.visible

func parcel_preview(p:Vector2i):
	preview.visible=(build_id!="" or projects.moving.x>=0) and p.x>=0
	status.text="Parcel %02d, %02d"%[p.x+1,p.y+1] if p.x>=0 else "Swipe • Pinch"
	status.tooltip_text=""
	if not preview.visible:return
	preview.rotation.y=orientation*PI/2
	var issue=projects.move_error(sim,region,projects.moving,p) if projects.moving.x>=0 else sim.placement_error(region,p,build_id,level_control.get_selected_id(),code_factor())
	preview.position=map.map_position(p)+Vector3.UP*.18
	preview.material_override.albedo_color=Color(.2,1,.5,.55) if issue=="" else Color(1,.18,.12,.65)
	status.text="Ready" if issue=="" else "Blocked"
	status.tooltip_text=issue

func goals_panel():
	subheading(detail_content,"A century of security","Hold all five targets for 36,500 consecutive days. Regional warnings flag local needs even when global coverage passes.")
	var c=detail_scroll()
	var st=sim.stats
	resource_line(c,"Qualifying days",str(sim.goal_days),"of 36,500")
	resource_line(c,"Best streak",str(sim.longest_goal_days),"days")
	resource_line(c,"Population",sim.fmt(st.pop),"≥ 8 billion")
	for key in ["food","water","power","poverty"]:
		resource_line(c,key.capitalize(),"%.4f%%"%(st[key]*100),"< 3%" if key=="poverty" else "≥ 99.9%")
	var last=sim.interruption
	if not last.is_empty():
		var failed=[]
		if last.population<Civilization.TARGET:failed.append("population")
		for key in ["food","water","power"]:
			if last[key]<.999:failed.append(key)
		if last.poverty>=.03:failed.append("poverty")
		subheading(c,"Last interruption","Day %d • %d days lost • %s"%[last.day,last.streak,", ".join(failed)])
		for record in last.get("regions",[]):
			for key in ["food","water","power"]:
				if record[key]<.999:
					resource_line(c,sim.geography[int(record.id)].name+" • "+key,"%.4f%%"%(100*record[key]))
	rule(c)
	var outlook=sim.outlook
	if outlook.tier>0:
		label(c,"Earned • "+outlook.TITLES[outlook.tier-1]+"  ·  "+str(outlook.tier)+(" district livery" if outlook.tier==1 else " district liveries"),15,Color(outlook.COLORS[outlook.tier-1]),true)
	for n in outlook.LEVELS:
		if st.pop<n*1000000:
			resource_line(c,"Next population milestone",sim.fmt(n*1000000))
			break
	subheading(c,"30-day outlook","Linear trends from the last 30 days or available history. These estimates assume unchanged conditions.")
	var forecast=outlook.forecast("population")
	if forecast.is_empty():label(c,"Advance two days to collect a trend.",12,MUTED)
	else:
		resource_line(c,"Population in 30 days",sim.fmt(maxf(0,forecast.projected)),str(forecast.span)+" day trend")
		resource_line(c,"Treasury in 30 days","$"+sim.fmt(outlook.forecast("cash").projected)+"M")
	label(c,"REGIONAL ADVISOR",13,GOLD,true)
	var advice={"power":"Review dispatch and storage","food":"Review imports and reserves","water":"Check supplies and treatment"}
	var count=0
	for i in range(sim.regions.size()):
		var stats=sim.regions[i].stats
		for key in ["water","food"]:
			var trend=outlook.forecast(key,i)
			if trend.get("empty_in",-1)>0 and trend.empty_in<=30:
				var target="trade" if key=="food" else "resources"
				button(c,"%s • %s reserves trending to zero in %d days"%[sim.geography[i].name,key,trend.empty_in],func():
					switch_region(i)
					open_detail(target))
		if stats.get("waste_pressure",0)>.5:
			button(c,sim.geography[i].name+" • High waste pressure — review recovery routes",func():
				switch_region(i)
				open_detail("civilization"))
		for key in advice:
			if stats.get(key,1)>=.999:continue
			count+=1
			var panel_type="grid" if key=="power" else "trade" if key=="food" else "resources"
			button(c,"%s • %s %.3f%% — %s"%[sim.geography[i].name,key,100*stats[key],advice[key]],func():
				switch_region(i)
				open_detail(panel_type))
	if count==0:label(c,"All reporting regions meet food, water and power thresholds.",13,ACCENT)
	for entry in sim.log_entries.slice(0,12):
		label(c,entry.text,12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func confirm_upgrade():
	if selected.x<0:return
	var tile=sim.get_tile(region,selected)
	if tile.is_empty() or tile.remaining>0 or tile.level>=sim.density_limit(region,tile.id):
		set_toast("Select an operational building below maximum scale.")
		return
	var d=sim.catalog[tile.id]
	var dialog=ConfirmationDialog.new()
	var parcel=selected
	var index=region
	dialog.title="Expand "+d.name+"?"
	dialog.dialog_text="Scale %d → %d • $%.2fM • %d days • 85%% of base materials"%[tile.level,tile.level+1,d.cost*.88,maxi(2,int(d.days*.45))]
	dialog.confirmed.connect(func():
		set_toast(sim.upgrade(index,parcel))
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	root.add_child(dialog)
	dialog.popup_centered()

func road_plan(start:Vector2i,end:Vector2i,code:float,include_start:bool=false)->Dictionary:
	var horizontal=route_quote(start,end,code,include_start,true)
	if start.x==end.x or start.y==end.y:return horizontal
	var vertical=route_quote(start,end,code,include_start,false)
	if vertical.error=="" and (horizontal.error!="" or vertical.cost<horizontal.cost):return vertical
	return horizontal

func route_quote(start:Vector2i,end:Vector2i,code:float,include_start:bool,x_first:bool)->Dictionary:
	var plan={"points":[],"cost":0.0,"error":"","axis":"east–west first" if x_first else "north–south first"}
	var point=start
	var required={}
	while point!=end or include_start:
		if include_start:include_start=false
		elif point.x!=end.x and (x_first or point.y==end.y):point.x+=signi(end.x-point.x)
		else:point.y+=signi(end.y-point.y)
		if sim.get_tile(region,point).get("id","")=="road":continue
		plan.error=sim.placement_error(region,point,"road",1,code)
		if plan.error!="":return plan
		plan.points.append(point)
		plan.cost+=sim.construction_cost(region,"road",1,code)
		var materials=sim.catalog.road.materials
		for key in materials:
			required[key]=required.get(key,0.0)+materials[key]*code
			if required[key]>sim.regions[region].inventory.get(key,0):
				plan.error="Not enough "+key+" for the route."
				return plan
	if plan.cost>sim.cash:plan.error="Insufficient capital for the route."
	if plan.points.is_empty():plan.error="No new road parcels."
	return plan

func confirm_diamond():
	if selected.x<0 or director.running:
		set_toast("Pause autoplay and inspect a clear center parcel first.")
		return
	var index=region
	var p=selected
	var quote=map.Interchange.plan(sim,index,p)
	if quote.error!="":set_toast(quote.error);return
	var dialog=ConfirmationDialog.new()
	dialog.title="Build grade-separated diamond?"
	dialog.dialog_text="Center %s • 13 parcels • $%.2fM • %.0f t asphalt\nFour one-way ramps link a raised east–west highway to the local road. Changing an interchange tile returns the roads to ground level."%[str(p),quote.cost,quote.asphalt]
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if region!=index or director.running:return
		bulk_update=true
		var result=map.Interchange.build(sim,index,p,quote)
		bulk_update=false
		update_all(true)
		set_toast(result))
	dialog.canceled.connect(dialog.queue_free)
	root.add_child(dialog)
	dialog.popup_centered()

func confirm_rebuild(index:int,p:Vector2i,kind:int):
	var quote=sim.Roads.rebuild(sim,index,p,kind,false)
	if not quote.begins_with("Rebuild as"):
		set_toast(quote)
		return
	var dialog=ConfirmationDialog.new()
	dialog.title="Rebuild road"
	dialog.dialog_text=quote
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if region!=index or director.running or sim.Roads.rebuild(sim,index,p,kind,false)!=quote:
			set_toast("Conditions changed. Review the quote again.")
			return
		set_toast(sim.Roads.rebuild(sim,index,p,kind,true))
		update_all(true))
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()

func confirm_road(start:Vector2i,end:Vector2i,include_start:bool=false):
	var kind=road_kind if build_id=="road" else 0
	var code=code_factor()
	var plan=road_plan(start,end,code,include_start)
	if plan.error!="":
		set_toast(plan.error)
		return
	var dialog=ConfirmationDialog.new()
	dialog.title=sim.Roads.NAMES[kind]
	dialog.dialog_text="%d new parcels • %s • $%.2fM"%[plan.points.size(),plan.axis,plan.cost]
	var index=region
	dialog.confirmed.connect(func():
		dialog.queue_free()
		var current=road_plan(start,end,code,include_start)
		if index!=region or current.error!="" or current.points!=plan.points or current.cost!=plan.cost:
			set_toast("Route changed. Review before building.")
			return
		bulk_update=true
		var count=0
		var order=projects.begin(sim,region)
		for parcel in current.points:
			var result=sim.build(region,parcel,"road",1,code,0,kind)
			if not result.begins_with("Construction queued"):break
			projects.record(sim,order,parcel)
			count+=1
		bulk_update=false
		update_all(true)
		set_toast("Queued %d of %d road parcels."%[count,current.points.size()]))
	dialog.canceled.connect(dialog.queue_free)
	root.add_child(dialog)
	dialog.popup_centered()

func undo_build():
	if director.running:
		set_toast("Stop autoplay before undoing a project.")
		return
	set_toast(projects.undo(sim))

func begin_move():
	if director.running or selected.x<0 or sim.get_tile(region,selected).is_empty():
		set_toast("Stop autoplay and select a completed building to relocate.")
		return
	var t=sim.get_tile(region,selected)
	if t.remaining>0 or t.id=="road" or t.get("renewal_days",0)>0:
		set_toast("Select a finished building without pending work.")
		return
	set_speed(0)
	choose_category(category)
	projects.moving=selected
	update_map_labels()
	set_toast("Choose a vacant parcel. Move fee $%.2fM. Escape cancels."%projects.move_cost(sim,t))

func confirm_move(destination:Vector2i):
	var source=projects.moving
	var problem=projects.move_error(sim,region,source,destination)
	if problem!="":
		map.select(source)
		set_toast(problem)
		return
	var t=sim.get_tile(region,source)
	var index=region
	var price=projects.move_cost(sim,t)
	var dialog=ConfirmationDialog.new()
	dialog.title="Relocate "+sim.catalog[t.id].name+"?"
	dialog.dialog_text="Move to parcel %d, %d for $%.2fM? The site keeps its age, condition and scale."%[destination.x+1,destination.y+1,price]
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if index!=region or not is_same(t,sim.get_tile(region,source)) or price!=projects.move_cost(sim,t):
			set_toast("Site changed. Select it again.")
			return
		set_toast(projects.relocate(sim,index,source,destination))
		if projects.moving.x<0:
			selected=destination
			map.select(destination)
			update_inspector())
	dialog.canceled.connect(func():map.select(source);dialog.queue_free())
	root.add_child(dialog)
	dialog.popup_centered()

func routes_panel():
	subheading(detail_content,"Scheduled freight","Routes use spare capacity after daily requirements. Two days of staple reserves are protected. A short shipment is retried the following day without adding a backlog.")
	button(detail_content,"Back to exchange",func():open_detail("trade"))
	var c=detail_scroll()
	if sim.outlook.contracts.is_empty():label(c,"No daily contracts. Schedule a shipment in Regional exchange.",13,MUTED)
	for cargo in sim.outlook.transit:
		resource_line(c,"#%d  %s"%[cargo.get("number",0),cargo.good.capitalize()],sim.fmt(cargo.tonnes)+" t","Due day "+str(cargo.due))
		var ports=row(c)
		for stop in [cargo.src,cargo.dst]:
			button(ports,("From " if stop==cargo.src else "To ")+sim.geography[stop].name,func():switch_region(stop);detail_window.hide())
	for order in sim.outlook.contracts:
		var line=row(c)
		label(line,sim.geography[order.src].name+" → "+sim.geography[order.dst].name+"  ·  "+order.good.capitalize(),14,TEXT,true)
		spacer(line)
		button(line,"Cancel",func():sim.outlook.contracts.erase(order);populate_detail())
		resource_line(c,"Dispatched / requested","%s / %s t"%[sim.fmt(order.delivered),sim.fmt(order.requested)])
		resource_line(c,"Total dispatched",sim.fmt(order.total)+" t")
		rule(c)

func living_panel():
	var office=sim.outlook.civic
	var st=office.state
	var r=sim.regions[region]
	subheading(detail_content,"Living civilization",sim.geography[region].name+"   •   Day "+str(sim.day))
	var nav=row(detail_content,3)
	button(nav,"↻",populate_detail)
	for tab in ["District","Food","Atlas","Research","Council","History","Planning"]:
		button(nav,tab,func():living_tab=tab;populate_detail())
	var local=row(detail_content,3)
	for tab in ["News","Residents","Environment","Zones","Goals","Recovery","Lines"]:
		button(local,tab,func():living_tab=tab;populate_detail())
	var extra=row(detail_content,3)
	for tab in ["Families","Labs"]:
		button(extra,tab,func():living_tab=tab;populate_detail())
	var c=detail_scroll()
	match living_tab:
		"Zones","Recovery","Goals","Families","Labs","Lines":
			preload("res://scripts/recovery_panel.gd").show(self,c,living_tab)
		"News":DistrictReport.newspaper(self,c)
		"Residents":DistrictReport.residents(self,c)
		"Environment":DistrictReport.environment(self,c)
		"Food":
			var sec=st.security
			subheading(c,"Food security","Local harvest and emergency storage")
			resource_line(c,"Hunger burden","%.1f%%"%(100*r.get("hunger",0)))
			resource_line(c,"Food coverage","%.1f%%"%(100*r.stats.get("food",0)))
			resource_line(c,"Farm districts","%d / 64 • %.0f t today"%[r.get("farm_count",0),r.get("farm_output",0)])
			resource_line(c,"Emergency reserve","%.1f days"%sim.reserve_days(r))
			resource_line(c,"Water available","%.1f days"%r.stats.get("water_reserve_days",0))
			button(c,"Fund a farm district • $8,500M • 90 days",func():set_toast(sim.FoodSecurity.expand(sim,r));populate_detail())
			subheading(c,"National policy","Reserve purchases depend on storage, trade and cash.")
			var settings=row(c,3)
			for days in [0,7,30,90,180,365]:
				button(settings,("✓ " if sec.reserve_days==days else "")+("Local" if days==0 else str(days)+"d"),func():sec.reserve_days=days;populate_detail())
			button(c,"Open immigration" if sec.closed else "Close immigration",func():sec.closed=not sec.closed;populate_detail())
			for metric in ["births","deaths","arrivals","displaced","shortage_region_days","shipments","shipped","harvest"]:
				resource_line(c,metric.capitalize()+(" (t)" if metric in ["shipped","harvest"] else ""),sim.fmt(sec[metric]))
		"Atlas":
			var atlas=preload("res://scripts/region_atlas.gd").new()
			atlas.world=sim
			atlas.selected_region=region
			atlas.chosen.connect(func(i):switch_region(i);populate_detail())
			var line=row(c)
			for mode in ["Food","Power","Water","Quality of life"]:
				var index=["Food","Power","Water","Quality of life"].find(mode)
				button(line,mode,func():atlas.mode=index;atlas.queue_redraw())
			c.add_child(atlas)
			label(c,"Select a region • circles show percentages • arrows show scheduled freight • amber indicates short shipments.",12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			for area in sim.regions:
				resource_line(c,sim.geography[area.id].name,sim.fmt(area.pop)+" residents","Net moves "+sim.fmt(area.get("relocation",{}).get("last_in",0)-area.get("relocation",{}).get("last_out",0)))
		"District":
			resource_line(c,"Rules",st.difficulty)
			if r.stats.has("calories"):
				resource_line(c,"Daily diet • modeled per resident","%.0f kcal  /  %.1f g protein"%[r.stats.calories,r.stats.protein_g])
				metric(c,"Least supplied food group",r.stats.diet_balance)
			resource_line(c,"Global food imports • since update",sim.fmt(st.total_imports)+" t")
			resource_line(c,"Finished domestic food output",sim.fmt(st.production)+" t")
			label(c,"Imports include raw ingredients. Processing can also contribute to finished output.",12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			button(c,"Prepare coastal or mountain land • $2,500M",func():
				var result=office.acquire(sim,region)
				if result.begins_with("Prepared"):switch_region(region)
				set_toast(result)
				populate_detail()).disabled=sim.cash<2500
			resource_line(c,"Quality of life","%.1f%%"%(100*office.quality(r)))
			resource_line(c,"Available parcels",str(sim.legal_parcels[region].size()-r.tiles.size()))
			resource_line(c,"Additional upgrade levels","%d / 3"%r.get("density",0))
			button(c,"Reinforce district • $5,000M",func():set_toast(sim.zone(region));populate_detail()).disabled=r.get("density",0)>=3 or sim.cash<5000
			label(c,"REGIONAL RESERVES",12,GOLD,true)
			for g in sim.RESERVE_RATES:
				resource_line(c,g.capitalize(),"%.2f days"%(r.inventory[g]/maxf(.001,r.pop*sim.RESERVE_RATES[g])))
			button(c,"View daily shipments and arrivals",func():open_detail("routes"))
			label(c,"WORLD CONTAINMENT",12,GOLD,true)
			resource_line(c,"Awaiting permanent isolation",sim.fmt(sim.hazardous_stored)+" t")
			resource_line(c,"Sealed / capacity",sim.fmt(st.sealed)+" / "+sim.fmt(st.repository)+" t")
			label(c,"Isolation costs $100 per tonne. Material remains accounted for in permanent storage.",12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			button(c,"Commission 100M tonnes of containment • $10,000M",func():set_toast(office.commission(sim));populate_detail()).disabled=sim.cash<10000
		"Research":
			label(c,"Applied research costs $10M per funded day. Changing branches resets progress.",13,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			var effects=["Crop yield +3%","Transit spoilage −10%","Generation +2%","Drinking demand −2%","Factory throughput +2%","Freight capacity +5%","Isolation +2,000 t/day","Medical coverage +2%","Study speed +10%","Build time −5%","Study speed +5%","Crop yield +1%"]
			for i in range(office.BRANCHES.size()):
				var n=office.level(i)
				resource_line(c,office.BRANCHES[i]+"   "+str(n)+"/10",effects[i])
				if n<10:
					var topic=office.PROJECTS[i].split("|")[n]
					var active=st.focus==i
					button(c,("Pause • " if active else "Study • ")+topic+"   %d / %d"%[st.progress if active else 0,365*(n+1)],func():
						if st.get("previous_focus",-1)!=i:st.progress=0
						st.previous_focus=i
						st.focus=-1 if active else i
						populate_detail())
		"Council":
			label(c,"ADMISSION TARGET",12,GOLD,true)
			var line=row(c)
			for billions in [8,10,12,15]:
				button(line,str(billions)+" billion",func():st.target=billions*1e9;sim.migration_target=st.target;populate_detail(),true).button_pressed=sim.migration_target==billions*1e9
			label(c,"The original 8B victory objective stays in effect. Housing and employment constrain arrivals.",12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			button(c,"Elections • "+("on" if sim.elections_enabled else "off"),func():sim.elections_enabled=not sim.elections_enabled;populate_detail())
			label(c,"Promise 99.9% coverage across all eight regions on election day. Success adds 4 approval points. Failure costs 12.",13,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			var choices=row(c)
			for pledge in ["food","water","power",""]:
				button(choices,pledge.capitalize() if pledge!="" else "No pledge",func():st.pledge=pledge;populate_detail(),true).button_pressed=st.pledge==pledge
			for entry in st.results.slice(-5):
				resource_line(c,"Day %d • %s"%[entry[0],entry[1]],"Kept" if entry[2] else "Missed")
			button(c,"Wealth-adjusted regional tax • "+("on" if st.progressive else "off"),func():st.progressive=not st.progressive;populate_detail())
			resource_line(c,"Emergency reserve",sim.fmt(st.reserve)+"M")
			var actions=row(c)
			for operation in ["grant","reserve","release"]:
				button(actions,operation.capitalize()+" $1,000M",func():set_toast(office.fund(sim,region,operation));populate_detail())
			resource_line(c,"Debt",sim.fmt(sim.debt)+"M")
			button(c,"Issue municipal bonds • $1,000M",func():sim.borrow(1000);populate_detail())
			button(c,"Repay up to $1,000M",func():sim.repay(1000);populate_detail()).disabled=sim.cash<=0 or sim.debt<=0
		"History":
			var graph=preload("res://scripts/history_chart.gd").new()
			graph.samples=st.history
			var choices=row(c)
			var metric=OptionButton.new()
			choices.add_child(metric)
			for name in graph.labels.slice(1):metric.add_item(name)
			metric.item_selected.connect(func(i):graph.metric=i+1;graph.queue_redraw())
			for span in [10,100,1000,2000]:
				button(choices,str(span)+" y",func():graph.span=span;graph.queue_redraw())
			c.add_child(graph)
			label(c,"Hover for annual values. Coverage and poverty are fractions. History begins when this save first runs in v0.14.",12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			resource_line(c,"Food coverage below target",str(st.food_days)+" days")
			resource_line(c,"Partial or missed shipments",str(st.delayed))
			resource_line(c,"Spoilage in transit",sim.fmt(st.spoiled)+" t")
			for entry in st.events.slice(-20):
				resource_line(c,"Day "+str(entry[0]),entry[1])
			for event in sim.log_entries.slice(0,10):
				label(c,"Day %d  •  %s"%[event.day,event.text],12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		"Planning":
			label(c,"Review up to ten affordable projects. Repair candidates are below 90% condition.",12,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			var actions=row(c)
			button(actions,"Review repairs",func():maintenance_dialog(false)).disabled=director.running
			button(actions,"Review upgrades",func():maintenance_dialog(true)).disabled=director.running
			if day_profile[3]>0:
				var count=day_profile[3]*1000.0
				resource_line(c,"Mean time per day • %d days"%day_profile[3],"%.2f ms planning • %.2f ms simulation • %.2f ms audit"%[day_profile[0]/count,day_profile[1]/count,day_profile[2]/count])
			resource_line(c,"Director • blocked decisions",str(director.blocked))
			for reason in director.reasons:
				resource_line(c,reason,str(director.reasons[reason]))
			for id in director.built_by_type:
				resource_line(c,sim.catalog[id].name,str(director.built_by_type[id]))
			button(c,"Open autoplay laboratory",func():open_detail("autoplay"))

var drag_origin=Vector2i(-1,-1)
var blueprint=[]

func map_input(event):
	if event is InputEventMouseButton and event.pressed and event.double_click:drag_origin=Vector2i(-1,-1)
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_origin=Vector2i(-1,-1)
			if not director.running and (build_id=="road" or event.shift_pressed) and projects.moving.x<0:
				if event.shift_pressed and build_id=="road" and selected.x>=0 and sim.get_tile(region,selected).get("id","")=="road":
					map.input_event(event)
					return
				drag_origin=map.pick(event.position)
				return
		elif drag_origin.x>=0:
			var a=drag_origin
			drag_origin=Vector2i(-1,-1)
			var b=map.pick(event.position)
			if b.x<0 or director.running:return
			if a==b:
				map.select(b)
				on_parcel(b)
				return
			if build_id=="road":
				confirm_road(a,b,true)
				return
			var batch=[]
			var origin=Vector2i(mini(a.x,b.x),mini(a.y,b.y))
			for y in range(origin.y,maxi(a.y,b.y)+1):
				for x in range(origin.x,maxi(a.x,b.x)+1):
					var point=Vector2i(x,y)
					if build_id=="":
						var t=sim.get_tile(region,point)
						if t.is_empty():continue
						batch.append([point-origin,t.id,mini(t.level,sim.maximum_scale(t.id)),t.get("orientation",0),sim.Roads.profile(t)])
					else:batch.append([point-origin,build_id,level_control.get_selected_id(),orientation])
			if batch.is_empty():set_toast("Empty selection.");return
			if build_id=="":
				blueprint=batch
				save_preferences()
				set_toast("Saved %d sites. Select a destination and press Command/Ctrl + V."%batch.size())
			else:confirm_batch(batch,origin)
			return
	map.input_event(event)

func batch_quote(batch:Array,origin:Vector2i,base_code:float)->Dictionary:
	var quote={"cost":0.0,"goods":{},"error":""}
	var seen={}
	for item in batch:
		var code=base_code*(sim.Roads.PRICE[item[4]] if item.size()>4 and item[1]=="road" else 1.0)
		var p=origin+item[0]
		if seen.has(p):quote.error="Overlapping sites.";return quote
		seen[p]=true
		quote.error=sim.placement_error(region,p,item[1],item[2],code)
		if quote.error!="":return quote
		quote.cost+=sim.construction_cost(region,item[1],item[2],code)
		var inputs=sim.catalog[item[1]].materials
		for g in inputs:
			quote.goods[g]=quote.goods.get(g,0.0)+inputs[g]*item[2]*code
			if quote.goods[g]>sim.regions[region].inventory[g]:quote.error="Insufficient "+g;return quote
	if quote.cost>sim.cash:quote.error="Insufficient funds."
	return quote

func confirm_batch(batch:Array,origin:Vector2i):
	if director.running or batch.is_empty() or origin.x<0:
		set_toast("Stop autoplay, save a blueprint and select its new origin.")
		return
	var index=region
	var factor=[1.0,1.2,.82][code_control.selected]
	var quote=batch_quote(batch,origin,factor)
	if quote.error!="":set_toast(quote.error);return
	var dialog=ConfirmationDialog.new()
	dialog.title="Build selected sites?"
	dialog.dialog_text="%d sites   •   $%.2fM"%[batch.size(),quote.cost]
	for g in quote.goods:dialog.dialog_text+="\n"+g.capitalize()+"   "+sim.fmt(quote.goods[g])+" t"
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if region!=index or director.running or batch_quote(batch,origin,factor)!=quote:
			set_toast("Conditions changed. Review selection again.")
			return
		bulk_update=true
		var order=projects.begin(sim,index)
		for item in batch:
			var p=origin+item[0]
			var kind=item[4] if item.size()>4 and item[1]=="road" else 0
			var result=sim.build(index,p,item[1],item[2],factor*sim.Roads.PRICE[kind],item[3],kind)
			if not result.begins_with("Construction queued"):break
			projects.record(sim,order,p)
		bulk_update=false
		update_all(true)
		set_toast("Queued %d of %d sites."%[order.items.size(),batch.size()]))
	dialog.canceled.connect(dialog.queue_free)
	root.add_child(dialog)
	dialog.popup_centered()

func maintenance_quote(upgrading:bool)->Dictionary:
	var r=sim.regions[region]
	var q={"cost":0.0,"items":[],"materials":{}}
	for k in r.tiles:
		var t=r.tiles[k]
		if t.remaining>0 or t.get("renewal_days",0)>0:continue
		var d=sim.catalog[t.id]
		if upgrading:
			if t.level>=sim.density_limit(region,t.id) or t.id in ["road","park"]:continue
			var ready=true
			for g in d.materials:
				if q.materials.get(g,0.0)+.85*d.materials[g]>r.inventory[g]:ready=false
			if not ready or sim.cash<q.cost+.88*d.cost:continue
			q.cost+=.88*d.cost
			for g in d.materials:q.materials[g]=q.materials.get(g,0.0)+.85*d.materials[g]
		else:
			var price=d.cost*t.level*(1-t.condition)*.35
			if t.condition>=.9 or sim.cash<q.cost+price:continue
			q.cost+=price
		q.items.append([k,t.id,t.level,t.condition])
		if q.items.size()==10:break
	return q

func maintenance_dialog(upgrading:bool):
	if director.running:return
	set_speed(0)
	var i=region
	var plan=maintenance_quote(upgrading)
	var dialog=ConfirmationDialog.new()
	dialog.title="Regional "+("upgrades" if upgrading else "repairs")
	var lines=PackedStringArray(["%d eligible sites   •   $%.2fM"%( [plan.items.size(),plan.cost] )])
	for item in plan.items:lines.append(sim.catalog[item[1]].name+"   "+item[0])
	for g in plan.materials:lines.append(g.capitalize()+"   "+sim.fmt(plan.materials[g])+" t")
	dialog.dialog_text="\n".join(lines)
	dialog.get_ok_button().disabled=plan.items.is_empty()
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if i!=region or director.running or plan!=maintenance_quote(upgrading):return
		bulk_update=true
		var count=0
		for item in plan.items:
			var result=sim.upgrade(i,sim.coords(item[0])) if upgrading else sim.repair(i,sim.coords(item[0]))
			if result.begins_with("Expansion") or result.begins_with("Condition"):count+=1
		bulk_update=false
		update_all(true)
		set_toast("%d projects approved."%count)
		populate_detail())
	dialog.canceled.connect(dialog.queue_free)
	detail_window.add_child(dialog)
	dialog.popup_centered()
