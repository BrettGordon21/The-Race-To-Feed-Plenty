extends Control
## Editable simulation history is the source; chart uses one shared monetary scale.
var history:Array=[]
var font:Font
const INC=Color("6bc5ac")
const EXP=Color("d8b16d")
const GRID=Color("3b4c57")
const TXT=Color("aebdc5")

func setup(data:Array,chart_font:Font):
	history=data.slice(maxi(0,data.size()-12))
	font=chart_font
	custom_minimum_size=Vector2(310,154)
	resized.connect(queue_redraw)
	queue_redraw()

func compact(n:float)->String:
	if absf(n)>=1000000:return "%.1fT"%(n/1000000)
	if absf(n)>=1000:return "%.1fB"%(n/1000)
	return "%.0fM"%n

func _draw():
	if history.is_empty() or font==null:return
	var left=58.0;var right=size.x-10
	var top=13.0;var bottom=size.y-31
	var highest=1.0
	for item in history:highest=maxf(highest,maxf(float(item.revenue),float(item.expenditure)))
	for i in range(5):
		var v=float(i)/4
		var y=lerpf(bottom,top,v)
		draw_line(Vector2(left,y),Vector2(right,y),GRID,1)
		draw_string(font,Vector2(3,y+4),compact(highest*v),HORIZONTAL_ALIGNMENT_LEFT,-1,11,TXT)
	var width=(right-left)/history.size()
	for i in range(history.size()):
		var item=history[i]
		var center=left+width*(i+.5)
		var w=maxf(2,width*.28)
		var revenue=maxf(0,float(item.revenue))/highest*(bottom-top)
		var spending=maxf(0,float(item.expenditure))/highest*(bottom-top)
		draw_rect(Rect2(center-w-1,bottom-revenue,w,revenue),INC)
		draw_rect(Rect2(center+1,bottom-spending,w,spending),EXP)
		if i==0 or i==history.size()-1 or i%3==0:
			draw_string(font,Vector2(center-14,bottom+15),"D"+str(int(item.day)),HORIZONTAL_ALIGNMENT_LEFT,-1,9,TXT)
	draw_rect(Rect2(left,size.y-10,8,8),INC)
	draw_string(font,Vector2(left+13,size.y-3),"Revenue",HORIZONTAL_ALIGNMENT_LEFT,-1,11,TXT)
	draw_rect(Rect2(left+92,size.y-10,8,8),EXP)
	draw_string(font,Vector2(left+105,size.y-3),"Expenditure",HORIZONTAL_ALIGNMENT_LEFT,-1,11,TXT)
