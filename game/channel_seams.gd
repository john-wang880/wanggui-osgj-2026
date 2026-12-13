extends RefCounted

# Each joint sits directly over the culvert. The timber stays out of sight
# until the stone mouth. Only the moving water betrays its passage.
const Channel:=preload("res://float_channel.gd")
const JOINTS:=[Vector2(1050,470),Vector2(1029,511),Vector2(1007,548),Vector2(997,592),Vector2(982,628)]
const BOARD:=preload("res://assets/boarding_plank.webp")
const SHADE:=Color("#172f32a6")
const LIME:=Color("#d6d7b59c")

static func inlet(v)->void:
	var at:=Vector2(1047,427)
	v.shade(at+Vector2(3,5),Vector2(47,14))
	v.draw_set_transform(at,.068,Vector2.ONE)
	# Stone trough with a recessed spillway, worn lips and a scrap of cloth.
	var lip:=PackedVector2Array([Vector2(-33,-7),Vector2(-31,-11),Vector2(28,-11),Vector2(31,-7),Vector2(28,9),Vector2(-31,10)])
	v.draw_colored_polygon(lip,Color("#4b534a"))
	v.draw_texture_rect(BOARD,Rect2(-31,-11,62,8),false,Color("#bacfc1"))
	v.draw_colored_polygon(PackedVector2Array([Vector2(-28,-6),Vector2(29,-6),Vector2(26,3),Vector2(-28,3)]),Color("#214243"))
	v.draw_line(Vector2(-22,-3),Vector2(26,-4),Color("#5d9b90"),3,true)
	v.draw_texture_rect(BOARD,Rect2(-33,2,63,10),false)
	for x in [-28,21]:
		v.draw_line(Vector2(x,2),Vector2(x,9),Color("#493930"),3.2,true)
		v.draw_line(Vector2(x+1,2),Vector2(x+1,9),Color("#dcba83"),1.,true)
	v.draw_texture_rect(v.CHANNEL_WOOD,Rect2(5,-16,24,6),false)
	v.draw_texture_rect(v.CHANNEL_WOOD,Rect2(10,-12,21,5),false)
	var cloth:=PackedVector2Array([Vector2(18,-17),Vector2(25,-17),Vector2(24,-10),Vector2(33,-6),Vector2(30,0),Vector2(22,-7),Vector2(18,-8)])
	v.draw_colored_polygon(cloth,Color("#b6392b"))
	v.draw_polyline(PackedVector2Array([cloth[0],cloth[1],cloth[2],cloth[3]]),Color("#ffa87a"),1.4,true)
	v.draw_set_transform(Vector2.ZERO)

static func joints(v)->void:
	# Borrow the stone of the bridge from the already visible painting.
	# Keeping each end horizontal makes the five wet seams line up.
	var paving:Texture2D=v.STREET
	var begin:=Vector2(1054,431)
	for i in JOINTS.size()+1:
		var finish:Vector2=JOINTS[i] if i<JOINTS.size() else Vector2(977,649)
		var span:=Vector2(16,0)
		var tile:=PackedVector2Array([begin-span,begin+span,finish+span,finish-span])
		var sample:=Vector2(648.+i*39.,483.)
		var uv:=PackedVector2Array()
		for p in [Vector2(0,0),Vector2(38,0),Vector2(38,55),Vector2(0,55)]:
			uv.append((sample+p)/paving.get_size())
		v.draw_line(begin,finish,Color("#3347496c"),36.,true)
		v.draw_polygon(tile,PackedColorArray([Color("#acbab8c4")]),uv,paving)
		v.draw_line(tile[0],tile[3],Color("#536154b0"),2.,true)
		v.draw_line(tile[1],tile[2],Color("#ecdfbda8"),1.5,true)
		begin=finish
	for i in JOINTS.size():
		var at:Vector2=JOINTS[i]
		var extra:=float(i%3)
		v.shade(at,Vector2(24+extra,8))
		v.draw_set_transform(at,.03*sin(i*3.7),Vector2.ONE)
		var cut:=PackedVector2Array([Vector2(-19,0),Vector2(-10,-1),Vector2(-5,-1),Vector2(-1,-2),Vector2(6,-1),Vector2(17+extra,-1)])
		v.draw_polyline(cut,SHADE,3.,true)
		v.draw_line(Vector2(-14,1),Vector2(5,1),LIME,1.1,true)
		v.draw_line(Vector2(6,1),Vector2(18,0),LIME,1.,true)
		v.draw_line(Vector2(-11,-1),Vector2(8,-1),Color("#213b39"),1.2,true)
		for k in 3:
			var pos:=Vector2(-16+3*k,sin(i+k)-2.)
			v.draw_circle(pos,1.6+.42*sin(k+i),Color("#4a6842"),true,-1,true)
			v.draw_line(pos-Vector2(.4,.5),pos-Vector2(1.7,1.9),Color("#a4b967"),1.,true)
		v.draw_set_transform(Vector2.ZERO)

static func time_at(i:int)->float:
	# Use the same start, exit and clock as the real piece, including
	# after a save or pause. The joints are not equally spaced.
	var f:=inverse_lerp(Channel.NORTH_POINTS[1].y,Channel.NORTH_POINTS[2].y,JOINTS[i].y)
	return lerpf(Channel.ENTRY_TIME,Channel.MOUTH_TIME,f)

static func glint(v,t:float)->void:
	if t<Channel.ENTRY_TIME or t>=Channel.MOUTH_TIME:return
	for i in JOINTS.size():
		var at:Vector2=JOINTS[i]
		var age:=t-time_at(i)
		if age<-.57 or age>.8:continue
		var light:=smoothstep(-.57,0.,age)*(1.-smoothstep(.03,.8,age))
		var where:=at+Vector2(9*sin(age*2.4),-.8)
		v.draw_texture_rect(preload("res://room_light.gd").wash_texture(),Rect2(where-Vector2(26,9),Vector2(52,18)),false,Color("#86ffe7",.74*light))
		v.draw_line(where-Vector2(5,0),where+Vector2(4,0),Color("#fcffd4",light),1.8,true)
		for k in 2:
			var hop:=clampf((age+.27-k*.24)*2.23,0.,1.)
			if hop<=0 or hop>=1:continue
			var drop:=at+Vector2(10.*hop-6+k*4,-sin(hop*PI)*(6+k*4))
			v.draw_circle(drop,1.65,Color("#dffff6",light),true,-1,true)
