extends "res://mill_art.gd"

func hinge_metal(a:Vector2,b:Vector2,width:float)->void:
	draw_line(a,b,Color("#393c37"),width+2,true)
	draw_line(a,b,Color("#999984"),width,true)

func fastening(p:Vector2)->void:
	draw_circle(p,2.7,Color("#39382f"),true,-1,true)
	draw_arc(p,1.7,PI,TAU,8,Color("#c2baa0"),1,true)

func board_face()->void:
	var play=g.board
	var fixed:bool=play.locked(g.world)
	var angle:=1.19
	if play.down(g.world):
		angle=0.0 if fixed else .065
		if play.swing>0:angle=lerpf(angle,1.19,smoothstep(0,.96,play.swing))
		if play.spring>0:angle+=sin((.65-play.spring)/.65*PI)*.23
	var pivot:=Vector2(678,487)
	var length:=Vector2(205*cos(angle)+27*sin(angle),-135*sin(angle))
	var breadth:=Vector2(-6,49)
	var tip:=pivot+length
	draw_colored_polygon(PackedVector2Array([pivot+breadth,pivot+breadth+Vector2(0,7),tip+breadth+Vector2(0,7),tip+breadth]),Color("#483725"))
	for i in 5:
		var left:=pivot+breadth*i/5.0
		var right:=pivot+breadth*(i+1)/5.0
		draw_colored_polygon(PackedVector2Array([left,left+length,right+length,right]),[Color("#967344"),Color("#b08c57"),Color("#927345"),Color("#ad8a55"),Color("#9b7c50")][i])
		draw_line(left,left+length,Color("#51452f"),1.8,true)
		draw_line(left+breadth*.08+length*.09,left+breadth*.08+length*.79,Color("#c09a67"),1.1,true)
	for f in [.09,.86]:
		var a:Vector2=pivot+length*f
		hinge_metal(a,a+breadth,4)
		fastening(a+breadth*.13);fastening(a+breadth*.87)
	for f in [.1,.85]:
		var a:Vector2=pivot+breadth*f
		hinge_metal(a-Vector2(10,0),a+length*.10,5);fastening(a-Vector2(6,0))
	draw_arc(tip+breadth*.22,6,0,TAU,16,Color("#d0c297"),2.5,true)
	var rope:=PackedVector2Array([Vector2(546,207),Vector2(638,305),Vector2(664,348),tip+breadth*.22])
	draw_polyline(rope,Color("#675739"),2.8,true);draw_polyline(rope,Color("#c3ac76"),1,true)

func hinge_field()->void:
	signpost(Vector2(58,547),"茶铺后廊");signpost(Vector2(1471,545),"染坊外院")
	draw_rect(Rect2(877,488,13,47),Color("#5c5e50"))
	for row in [489,529]:hinge_metal(Vector2(875,row),Vector2(895,row-1),3)
	var peg:=Vector2(496+sin(g.board.rattling*46)*g.board.rattling*6,292)
	timber(Vector2(496,317),peg,8);draw_arc(peg,4,0,TAU,12,Color("#a48353"),1.2,true)
	for at in [Vector2(544,205),Vector2(664,346)]:
		draw_circle(at,8,Color("#484c43"),true,-1,true);draw_arc(at,6,0,TAU,16,Color("#c6b898"),2.2,true)
	if not g.world.get("board_line",false):
		for j in 3:draw_arc(Vector2(447,352-j*2),12-j,0,TAU,20,Color("#a98b5b"),2.0,true)
	else:draw_polyline(PackedVector2Array([Vector2(540,209),Vector2(531,227),Vector2(536,251)]),Color("#c4a36f"),2.3,true)
	board_face()
	var latched:bool=g.board.locked(g.world)
	var last:=Vector2(648,552)
	for i in 7:
		var at:=last+Vector2(3,2.5*cos(i*.55))
		hinge_metal(last,at,1.8);last=at
	var pin:=Vector2(674,533) if latched else Vector2(648,555)
	if latched:draw_line(last,pin,Color("#7e8071"),2,true)
	hinge_metal(pin-Vector2(6,0),pin+Vector2(8,-3),4)
	if g.board.depart>0:
		var t:float=1.0-g.board.depart/2.4
		draw_person("teaman",Vector2(603,463).lerp(Vector2(187,321),t),1,floori(t*17)%4,2.0)
