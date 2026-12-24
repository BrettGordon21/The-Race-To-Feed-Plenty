extends RefCounted

const DEFAULTS = {
	"zones":[KEY_F7],"tilt_up":[KEY_PAGEUP],"tilt_down":[KEY_PAGEDOWN],"living":[KEY_F8],"guide":[KEY_F1],"policy":[KEY_F2],"grid":[KEY_F4],"civilization":[KEY_F6],
	"west":[KEY_A,KEY_LEFT], "east":[KEY_D,KEY_RIGHT],
	"north":[KEY_W,KEY_UP], "south":[KEY_S,KEY_DOWN],
	"turn_left":[KEY_Q], "turn_right":[KEY_E], "rotate":[KEY_R],
	"zoom_in":[KEY_EQUAL,KEY_KP_ADD,KEY_PLUS], "zoom_out":[KEY_MINUS,KEY_KP_SUBTRACT],
	"focus":[KEY_F], "fit":[KEY_HOME], "regional":[KEY_1], "district":[KEY_2], "street":[KEY_3],
	"pause":[KEY_SPACE], "inspect":[KEY_I], "build":[KEY_B], "demolish":[KEY_X],
	"resources":[KEY_G], "mobility":[KEY_T], "ledger":[KEY_L], "research":[KEY_U],
	"next_region":[KEY_TAB], "hide_ui":[KEY_F10], "save":[KEY_F5], "load":[KEY_F9],
	"rotate_site":[KEY_Z], "copy_site":[KEY_C], "move_site":[KEY_M], "follow":[KEY_V], "goals":[KEY_J], "performance":[KEY_F3]
}
const SPEEDS = ["pan","zoom","rotation"]
var options = {"pan":1.0,"zoom":1.0,"rotation":1.0,"invert_zoom":false,"invert_swipe":false,"edge_pan":false,"reduced_motion":false}
var bindings = {}
var views = {}
var bookmarks = {}
var velocity = Vector2.ZERO
var following: Node3D
var transition = {}
var elapsed = 0.0

func _init():
	bind(DEFAULTS)

func bind(keys:Dictionary):
	bindings=keys.duplicate(true)
	for action in DEFAULTS:
		var name="city_"+action
		if not InputMap.has_action(name):InputMap.add_action(name)
		InputMap.action_erase_events(name)
		for code in bindings[action]:
			var event=InputEventKey.new()
			event.keycode=code
			InputMap.action_add_event(name,event)

func rebind(action:String,code:int)->String:
	if code in [KEY_NONE,KEY_ESCAPE,KEY_SHIFT,KEY_CTRL,KEY_META,KEY_ALT] or code in range(KEY_4,KEY_9+1):
		return "Reserved key"
	for other in bindings:
		if other!=action and code in bindings[other]:return "Used by "+other.capitalize()
	var updated=bindings.duplicate(true)
	updated[action]=[code]
	bind(updated)
	return ""

func load_config(config:ConfigFile):
	for key in options:
		var value=config.get_value("camera",key,options[key])
		if key in SPEEDS:
			if value is float and is_finite(value):options[key]=clampf(value,.25,3)
		elif value is bool:options[key]=value
	var saved=config.get_value("camera","bindings",{})
	if not saved is Dictionary:return
	var used=[]
	for action in DEFAULTS:
		var codes=saved.get(action,DEFAULTS[action])
		saved[action]=codes
		if not codes is Array or codes.is_empty():return
		for code in codes:
			if not code is int or code<=0 or code in used:return
			used.append(code)
	bind(saved)

func save_config(config:ConfigFile):
	for key in options:config.set_value("camera",key,options[key])
	config.set_value("camera","bindings",bindings)

func snapshot(m)->Dictionary:
	return {"target":m.target,"zoom":m.zoom,"yaw":m.yaw,"pitch":m.pitch,"street_perspective":m.street_perspective}

func restore(m,state:Dictionary):
	stop()
	for key in state:m.set(key,state[key])
	m.position_camera()

func stop():
	velocity=Vector2.ZERO
	following=null
	transition.clear()

func preset(m,level:int):
	stop()
	var initial=snapshot(m)
	if level<0:m.fit()
	else:m.camera_level(level)
	if not options.reduced_motion and initial.street_perspective==m.street_perspective:
		transition={"start":initial,"end":snapshot(m)}
		elapsed=0.0
		for key in initial:m.set(key,initial[key])
		m.position_camera()

func follow(m,walking:bool=false,category:String="")->bool:
	var closest=INF
	stop()
	for actor in m.vehicles:
		if walking and actor.get("kind","")!="walk":continue
		if category=="Bus" and not actor.get("bus",false):continue
		if category=="Truck" and not actor.get("truck",false):continue
		if category=="Car" and (not actor.get("road",false) or actor.get("bus",false) or actor.get("truck",false)):continue
		if not is_instance_valid(actor.node):continue
		var distance=m.target.distance_squared_to(actor.node.global_position)
		if distance<closest:
			closest=distance
			following=actor.node
	return following!=null

func tick(m,delta:float,area:Control):
	var move=Input.get_vector("city_west","city_east","city_north","city_south")
	var turn=Input.get_axis("city_turn_left","city_turn_right")
	if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META) or Input.is_key_pressed(KEY_ALT):
		move=Vector2.ZERO
		turn=0
	if options.edge_pan:
		var p=area.get_local_mouse_position()
		if Rect2(Vector2.ZERO,area.size).has_point(p):
			move+=Vector2(int(p.x>area.size.x-10)-int(p.x<10),int(p.y>area.size.y-10)-int(p.y<10))
	if move.length_squared()>0 or turn!=0:
		transition.clear()
		following=null
	if not transition.is_empty():
		elapsed+=delta
		var t=smoothstep(0.0,.3,elapsed)
		m.target=transition.start.target.lerp(transition.end.target,t)
		m.zoom=lerpf(transition.start.zoom,transition.end.zoom,t)
		m.pitch=lerpf(transition.start.pitch,transition.end.pitch,t)
		m.position_camera()
		if t>=1:transition.clear()
		return
	if is_instance_valid(following) and following.is_inside_tree():
		m.target=following.global_position
		m.position_camera()
	var desired=move.limit_length()*options.pan*(1250 if Input.is_key_pressed(KEY_SHIFT) else 510)
	velocity=desired if options.reduced_motion else velocity.lerp(desired,1-exp(-15*delta))
	if velocity.length_squared()>.1:m.pan_by(-velocity*delta)
	if turn:
		m.yaw+=turn*delta*options.rotation*1.6
		m.position_camera()
