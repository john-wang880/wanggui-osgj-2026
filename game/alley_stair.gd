extends RefCounted

# Tread boundaries follow the painted walls as they converge toward the upper turn.
const TREADS:=[Rect2(1255,493,79,87),Rect2(1247,432,76,71),
	Rect2(1237,381,71,62),Rect2(1230,335,63,56),Rect2(1228,270,46,75)]
const WATER:=[Rect2(1285,476,34,9),Rect2(1242,390,30,8)]
const CREST:=295.0
const RETURN_FOOT:=Vector2(1250,319)
const TRACK:=[Vector2(1117,648),Vector2(1184,634),Vector2(1274,617),Vector2(1292,537),
	Vector2(1272,472),Vector2(1281,427),Vector2(1285,392),Vector2(1266,352),Vector2(1247,299)]
const SPLASH:=preload("res://assets/step_stone.wav")

static func perspective(y:float)->float:
	return lerpf(.58,1.0,smoothstep(289,585,y))

static func after_step(g,before:Vector2)->bool:
	if before.y<=g.hero.y or g.hero.x<1228 or g.hero.y>557:return false
	for r:Rect2 in WATER:
		var lip:=r.get_center().y
		if before.y>lip and g.hero.y<=lip and g.hero.x>=r.position.x and g.hero.x<=r.end.x:
			if g.running:
				g.hero.y=lip+15;g.scene_walk.stop()
				g.alert("鞋底一滑，退下一级。慢走，或者踩旁边那截干石。",3.2)
			g.play_foley(SPLASH)
			break
	if before.y>CREST and g.hero.y<=CREST:
		g.world["mill_high_stair"]=true;g.seen_end=true;g.fact("mill_stair")
		g.enter("mill",Vector2(101,579),2);return true
	return false

static func print_sole(v,at:Vector2,angle:float,factor:float,left:bool)->void:
	var ink:=Color("#364740b5")
	v.draw_set_transform(at,angle,Vector2(factor*(-1 if left else 1),factor*.64))
	var sole:=PackedVector2Array([Vector2(-3,-9),Vector2(1,-10),Vector2(4,-7),Vector2(3,-2),Vector2(0,2),Vector2(-3,0),Vector2(-4,-4)])
	v.draw_colored_polygon(sole,ink)
	v.draw_line(Vector2(-1,4),Vector2(-2,7),ink,4,true)
	for y in [-7,-4,-1]:
		v.draw_line(Vector2(-2,y+1),Vector2(2,y-1),Color("#9caa8e9e"),1,true)
	v.draw_set_transform(Vector2.ZERO)

static func draw(v)->void:
	for j in range(TRACK.size()-1):
		var a:Vector2=TRACK[j];var b:Vector2=TRACK[j+1]
		var dir:=a.direction_to(b);var count:=maxi(2,roundi(a.distance_to(b)/18))
		for i in count:
			var p:=a.lerp(b,(i+.3)/count)
			var left:=posmod(i+j,2)==0
			var size_:=perspective(p.y)
			p+=dir.orthogonal()*(4.4 if left else -4.4)*size_
			print_sole(v,p,dir.angle()+PI*.5+.08*sin(i*1.7+j),size_,left)
	for r:Rect2 in WATER:
		var wet:=PackedVector2Array()
		for i in 23:
			var a:=TAU*i/23
			wet.append(r.get_center()+Vector2(cos(a),sin(a)*(.8+.13*cos(a*3)))*r.size*.5)
		v.draw_colored_polygon(wet,Color("#506b6a96"))
		v.draw_line(r.get_center()-Vector2(r.size.x*.33,.8),r.get_center()+Vector2(r.size.x*.24,.5),Color("#d7dfc0c9"),1.45,true)
