extends Control

var world
var terrain=[]
var center=Vector3.INF
var cached_region=-1
const COLORS={"water":Color("386d91"),"land":Color("467163"),"ridge":Color("857864")}
const SITES={"Housing":Color("b8e4c3"),"Power":Color("f2b957"),"Transport":Color("c3d2dd"),"Food":Color("a1c568"),"Water":Color("6bc9f1")}

func _ready():
	custom_minimum_size=Vector2(132,132)
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	tooltip_text="North up • Click to center the camera"

func _process(_delta):
	if not is_visible_in_tree():return
	if world.region!=cached_region:
		cached_region=world.region
		terrain.clear()
		for z in 20:
			for x in 20:
				terrain.append(COLORS.get(world.sim.terrain(cached_region,Vector2i(x,z)),Color("857864")))
		queue_redraw()
	if center!=world.target:
		center=world.target
		queue_redraw()

func _draw():
	if terrain.is_empty():return
	var cell=size/20
	draw_rect(Rect2(Vector2.ZERO,size),Color("122d31"))
	for i in 400:
		var p=Vector2i(i%20,i/20)
		var tile=world.sim.get_tile(world.region,p)
		var color=terrain[i]
		if not tile.is_empty():
			color=SITES.get(world.sim.catalog[tile.id].category,Color("df9b80"))
			if tile.remaining>0:color=Color("edda93")
		draw_rect(Rect2(Vector2(p)*cell,cell-Vector2(.45,.45)),color)
	var marker=(Vector2(center.x,center.z)/40+Vector2(.5,.5)).clamp(Vector2.ZERO,Vector2.ONE)*size
	draw_circle(marker,5,Color.BLACK,false,3)
	draw_circle(marker,5,Color.WHITE,false,1.5)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var parcel=Vector2i(event.position/size*20).clamp(Vector2i.ZERO,Vector2i(19,19))
		world.controls.stop()
		world.target=world.map_position(parcel)
		world.position_camera()
		accept_event()
