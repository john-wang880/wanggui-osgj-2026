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

func cord(row:float,column:float)->Vector2:
	var t:=smoothstep(0,1,raised_amount)
	var span:=Vector2(102,137).lerp(Vector2(14,14),t)
	return Vector2(-54,-137)+row*span+Vector2(-12,-46)*column+Vector2(1,8)*sin(row*PI)

func _draw()->void:
	var post:=Vector2(-54,-134)
	draw_line(post,post+Vector2(-3,-59),Color("#654a33"),7,true)
	draw_line(post+Vector2(2,-1),post+Vector2(0,-59),Color("#c09e74"),2,true)
	var cleat:=Vector2(-2,-61)
	draw_line(cleat,cleat+Vector2(-1,-18),Color("#705033"),6,true)
	draw_polyline(PackedVector2Array([post+Vector2(-2,-55),cleat-Vector2(6,10),cleat-Vector2(0,14)]),Color("#af9165"),1.5,true)
	var perimeter:=PackedVector2Array([cord(0,0),cord(.5,0),cord(1,0),cord(1,1),cord(.5,1),cord(0,1)])
	draw_colored_polygon(perimeter,Color("#69564054"))
	var shade:=Color("#4e4937d8")
	var hemp:=Color("#c0a879")
	for row in 19:
		var t:=row/18.0
		if row<18:
			for col in 4:
				var a:=col/4.0
				var b:=(col+1)/4.0
				draw_line(cord(t,a),cord((row+1)/18.0,b),hemp,1.3,true)
				draw_line(cord(t,b),cord((row+1)/18.0,a),shade,1.1,true)
		if row%3==0:
			draw_circle(cord(t,1),3.2,Color("#cf9858"),true,-1,true)
			draw_circle(cord(t,0),2,Color("#454c47"),true,-1,true)
	for edge in [0.0,1.0]:
		var points:=PackedVector2Array()
		for row in 19:points.append(cord(row/18.0,edge))
		draw_polyline(points,shade,2.3,true)
	draw_line(post+Vector2(-2,-53),cord(0,1),hemp,2,true)
