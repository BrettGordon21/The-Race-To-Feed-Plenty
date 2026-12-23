extends Control
signal chosen(index:int)
const LOCATIONS=[Vector2(.17,.46),Vector2(.33,.14),Vector2(.68,.13),Vector2(.83,.47),Vector2(.48,.44),Vector2(.74,.8),Vector2(.25,.8),Vector2(.47,.68)]
var world
var selected_region=0
var mode=0
func _ready():
	custom_minimum_size=Vector2(320,290)
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	resized.connect(queue_redraw)
func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for i in range(8):
			if event.position.distance_to(LOCATIONS[i]*size)<22:
				chosen.emit(i)
				break
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("102529"))
	for pair in UtilityNetwork.LINKS:
		draw_line(LOCATIONS[pair[0]]*size,LOCATIONS[pair[1]]*size,Color("3e5c62"),2,true)
	for route in world.outlook.contracts:
		var path=world.network.route(route.src,route.dst)
		for j in range(1,path.size()):
			var a=LOCATIONS[path[j-1]]*size
			var b=LOCATIONS[path[j]]*size
			var u=a.direction_to(b)
			var mid=a.lerp(b,.58)+u.orthogonal()*4
			var ink=Color("e4a853") if route.delivered<route.requested else Color("78dab4")
			draw_line(a+u.orthogonal()*4,b+u.orthogonal()*4,ink,2,true)
			for sign_value in [-1,1]:draw_line(mid,mid-u*7+u.orthogonal()*sign_value*4,ink,2,true)
	for i in range(8):
		var p=LOCATIONS[i]*size
		var r=world.regions[i]
		var value=[r.stats.food,r.stats.power,r.stats.water,world.outlook.civic.quality(r)][mode]
		var color=Color("ed7753").lerp(Color("65ccaa"),clampf((value-.7)/.3,0,1))
		if i==selected_region:draw_circle(p,20,Color("eec070"))
		draw_circle(p,17,color)
		draw_string(get_theme_default_font(),p+Vector2(-16,4),"%d"%roundi(100*value),HORIZONTAL_ALIGNMENT_CENTER,32,12,Color("102529"))
		draw_string(get_theme_default_font(),p+Vector2(-63,33),world.geography[i].name,HORIZONTAL_ALIGNMENT_CENTER,126,11)
