extends Node2D

# The wet lower hem gathers at the boat-well post. This small actor animates
# independently while the painting behind it stays cached.
var raised_amount:=0.0
var target:=0.0

func place(raised:bool,instant:bool)->void:
	target=1.0 if raised else 0.0
	if instant:raised_amount=target;queue_redraw()
	set_process(not is_equal_approx(raised_amount,target))

func _process(dt:float)->void:
	raised_amount=move_toward(raised_amount,target,dt*2.7)
	queue_redraw()
	if raised_amount==target:set_process(false)

# The weights run along the walk-blocking seam in NetShed.spread.
# Lift the back edge off the floor, folding it in as the hem rises.
func cord(row:float,column:float,lift:=raised_amount)->Vector2:
	var t:=smoothstep(0,1,lift)
	var span:=Vector2(104,135).lerp(Vector2(19,17),t)
	var width:=Vector2(12,-39).lerp(Vector2(5,-47),t)
	return Vector2(-57,-138)+row*span+width*column+Vector2(-3,4)*sin(row*PI)

func tie(up:bool)->Vector2:
	return position+cord(1,1,float(up))

func hit(p:Vector2)->bool:
	var a:=position+cord(0,.5)
	var b:=position+cord(1,.5)
	if p.distance_to(position+cord(1,1))<19:return true
	return Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)<23.

func _draw()->void:
	var post:=Vector2(-54,-134)
	draw_line(post,post+Vector2(-3,-59),Color("#50382b"),11,true)
	draw_line(post,post+Vector2(-3,-59),Color("#96613d"),7,true)
	draw_line(post+Vector2(2,-1),post+Vector2(-1,-59),Color("#d79d55"),2,true)
	draw_circle(post+Vector2(-3,-59),5.2,Color("#ffdc91"),true,-1,true)
	var hem:=PackedVector2Array()
	var head:=PackedVector2Array()
	var shadow:=PackedVector2Array()
	for i in 13:
		hem.append(cord(i/12.0,0))
		head.append(cord(i/12.0,1))
		shadow.append(hem[i]+Vector2(6,2))
	draw_polyline(shadow,Color("#391b1166"),9,true)
	var rim:=hem.duplicate()
	for i in range(12,-1,-1):rim.append(head[i])
	draw_colored_polygon(rim,Color("#18444392"))
	# A pair of interlaced diagonals per mesh. Batch the fine strands.
	var strands:=PackedVector2Array()
	for row in 12:
		var u:=row/12.0
		var v:=(row+1)/12.0
		for col in 3:
			var a:=col/3.0
			var b:=(col+1)/3.0
			strands.append(cord(u,a));strands.append(cord(v,b))
			strands.append(cord(u,b));strands.append(cord(v,a))
	draw_multiline(strands,Color("#f6da95d8"),1.05,true)
	for edge:PackedVector2Array in [hem,head]:
		draw_polyline(edge,Color("#4a352a"),4,true)
		draw_polyline(edge,Color("#ecc178"),1.8,true)
	draw_line(head[12],hem[12],Color("#efd399"),2,true)
	for row in range(0,13,2):
		var p:=hem[row]+Vector2(0,2)
		draw_circle(p,4.5,Color("#172627"),true,-1,true)
		draw_circle(p,3.1,Color("#657475"),true,-1,true)
		draw_circle(p-Vector2(0,1.5),1.7,Color("#dcf0dc"),true,-1,true)
		draw_circle(head[row],3.2,Color("#bd5a2c"),true,-1,true)
		draw_circle(head[row]-Vector2(0,1),2.2,Color("#ffd27e"),true,-1,true)
	var knot:=head[12]
	draw_line(post+Vector2(-2,-53),head[0],Color("#f1c985"),2,true)
	draw_circle(knot,5,Color("#882822"),true,-1,true)
	draw_circle(knot-Vector2(0,1),3,Color("#ff8a50"),true,-1,true)
	draw_polyline(PackedVector2Array([knot,knot+Vector2(7,2),knot+Vector2(9,11),knot+Vector2(14,16)]),Color("#c54125"),3.6,true)
