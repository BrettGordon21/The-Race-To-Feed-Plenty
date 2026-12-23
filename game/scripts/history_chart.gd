extends Control

var samples=[]
var metric=1
var span=100
var pointer=-1
var labels=["Day","Population","Treasury ($M)","Food","Power","Water","Poverty","Contained tonnes","Annual food imports (t)"]

func _ready():
	custom_minimum_size=Vector2(300,194)
	mouse_exited.connect(func():pointer=-1;queue_redraw())
	resized.connect(queue_redraw)

func _gui_input(event):
	if event is InputEventMouseMotion:
		pointer=roundi(clampf((event.position.x-12)/maxf(1,size.x-24),0,1)*(mini(span,samples.size())-1))
		queue_redraw()

func _draw():
	var data=samples.slice(maxi(0,samples.size()-span))
	var font=get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO,size),Color("11272c"))
	if data.is_empty():
		draw_string(font,Vector2(12,45),"Advance to the next year for the first observation.")
		return
	var values=[]
	for sample in data:values.append(float(sample[metric]))
	var low=values.min()
	var high=values.max()
	var index=pointer if pointer>=0 and pointer<data.size() else data.size()-1
	draw_string(font,Vector2(12,22),"%s    Day %d    %.5f"%[labels[metric],data[index][0],values[index]],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e9cd8b"))
	var prev=Vector2.ZERO
	for j in range(values.size()):
		var x=12+(size.x-24)*j/maxf(1,values.size()-1)
		var pos=Vector2(x,156-108*(values[j]-low)/maxf(.000000001,high-low))
		if j>0:draw_line(prev,pos,Color("73d9b2"),2,true)
		if j==index:
			draw_line(Vector2(x,32),Vector2(x,164),Color("efbf70"))
			draw_circle(pos,4,Color("efbf70"))
		prev=pos
	draw_string(font,Vector2(12,182),"%.5f min   /   %.5f max   •   %d annual samples"%[low,high,data.size()],HORIZONTAL_ALIGNMENT_LEFT,-1,12)
