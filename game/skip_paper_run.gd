extends RefCounted

const FOLD:=preload("res://paper_current.gd")
const SHELF_BOAT:=Rect2(309,445,69,39)
const INVITE:=Rect2(24,15,196,37)
const AGAIN:=Rect2(760,475,168,40)
const START:=Vector2(424,325)
const FAR_REED:=Vector2(635,277)
const NEAR_REED:=Vector2(635,321)
const WATER:=Rect2(295,245,521,141)
var active:=false
var arrived:=false
var pos:=START
var speed:=Vector2.ZERO
var cursor:=START-Vector2(31,-4)
var throws:=0
var age:=0.
var save_after:=0.

func launch(g,stones,new_round:=false)->void:
	var saved:Dictionary={} if new_round else g.world.get("skip_paper_run",{})
	active=true;arrived=saved.get("arrived",false);pos=saved.get("pos",START);speed=saved.get("speed",Vector2.ZERO)
	throws=int(saved.get("throws",0));cursor=saved.get("cursor",START-Vector2(31,-4));age=float(saved.get("age",0.));save_after=0.
	stones.rest();stones.ripples.assign(saved.get("waves",[]).duplicate(true));stones.words=""
	stones.selected=int(saved.get("stone",0));stones.flying=bool(saved.get("flying",false))
	stones.depth=float(saved.get("depth",0.));stones.height=float(saved.get("height",0.));stones.speed=float(saved.get("forward",0.))
	stones.rise=float(saved.get("rise",0.));stones.bearing=float(saved.get("bearing",0.));stones.skips=int(saved.get("skips",0));stones.passed=false
	g.persist()

func save(g,stones)->void:
	g.world["skip_paper_run"]={"arrived":arrived,"pos":pos,"speed":speed,"cursor":cursor,"throws":throws,"age":fmod(age,TAU),
		"waves":stones.ripples.duplicate(true),"stone":stones.selected,"flying":stones.flying,"depth":stones.depth,"height":stones.height,
		"forward":stones.speed,"rise":stones.rise,"bearing":stones.bearing,"skips":stones.skips}

func leave(g,stones)->void:
	save(g,stones);stones.open(g);g.persist()

func target(p:Vector2)->void:
	cursor=p.clamp(WATER.position,WATER.end)

func cast(stones)->void:
	# Invert the first landing of this physical throw to put the pointer on the water.
	var low:=101.;var high:=429.
	for i in 14:
		var y:=(low+high)*.5
		var rise:float=stones.release_rise(y)
		var time:=(rise+sqrt(rise*rise+9.81))/9.81
		var z:float=time*stones.release_speed(y)
		var landing_y:float=lerpf(stones.HAND.y,206.,stones.distance_fraction(z))
		if landing_y<cursor.y:low=y
		else:high=y
	var fraction:float=(stones.HAND.y-cursor.y)/243.
	var bearing:float=stones.HAND.x+(cursor.x-stones.HAND.x)/fraction
	stones.aim=Vector2(stones.HAND.x+(bearing-stones.HAND.x)*(stones.HAND.y-high)/243.,high)
	throws+=1

func advance(g,stones,dt:float)->void:
	age+=dt
	if arrived:return
	for wave in stones.ripples:
		if wave.get("pushed",false):continue
		var across:Vector2=(pos-wave.p)/Vector2(1,.24)
		var radius:float=(6.+wave.age*48.)*wave.size
		if absf(across.length()-radius)>8.:continue
		wave["pushed"]=true
		var away:=across.normalized()
		speed+=away*Vector2(120.,47.)*clampf(float(wave.size),.5,1.35)
	var old:=pos
	pos=(pos+speed*dt).clamp(WATER.position+Vector2(36,11),WATER.end-Vector2(36,11));speed*=exp(-1.51*dt)
	if old.x<FAR_REED.x and pos.x>=FAR_REED.x:
		if pos.y>=FAR_REED.y+5 and pos.y<=NEAR_REED.y-5:
			arrived=true;speed=Vector2.ZERO
			g.world["skip_paper_best"]=mini(throws,int(g.world.get("skip_paper_best",throws)));g.fact("skip_paper_gate");g.play_foley(stones.ECHO);g.persist()
		else:stones.words="错过苇门了。从船头那边落石，把船送回门前再进。"
	save_after+=dt
	if save_after>=1.4:
		save_after=0.
		if stones.flying or speed.length()>.15 or not stones.ripples.is_empty():g.persist()

func reed(v,at:Vector2,front:bool)->void:
	var tip:=at+Vector2(3,-37)
	v.draw_line(at,at+Vector2(5,19),Color("#40675288"),2,true)
	v.draw_line(at,tip,Color("#6f623b"),3,true);v.draw_line(at-Vector2(1,0),tip-Vector2(1,0),Color("#d1b877"),1,true)
	var cloth:=PackedVector2Array([tip,tip+Vector2(17+sin(age*2)*2,2),tip+Vector2(12,5),tip+Vector2(17,8),tip+Vector2(0,7)])
	v.draw_colored_polygon(cloth,Color("#b45437") if front else Color("#a54b38"))
	v.draw_line(tip,tip+Vector2(11,1),Color("#e2ad81"),1,true)

func shelf(v)->void:
	v.draw_set_transform(SHELF_BOAT.get_center(),-.09,Vector2(.9,.9))
	FOLD.folded_hull(v)
	v.draw_set_transform(Vector2.ZERO)

func hull(v)->void:
	var tilt:=clampf(speed.y*.002+sin(age*2.8)*.026,-.22,.22)
	v.draw_set_transform(pos+Vector2(2,4),tilt,Vector2(1,.28))
	v.draw_circle(Vector2.ZERO,24,Color("#38545377"),true,-1,true)
	v.draw_set_transform(pos-Vector2(0,sin(age*2.)*.9),tilt)
	FOLD.folded_hull(v)
	v.draw_set_transform(Vector2.ZERO)

func field(v,stones)->void:
	reed(v,FAR_REED,false);hull(v);reed(v,NEAR_REED,true)
	if not arrived and not stones.flying:
		stones.ring(v,cursor,11,.88)
		v.draw_circle(cursor,1.7,Color("#ffedba"),true,-1,true)

func footer(v,g,stones)->void:
	var slip:=Rect2(328,460,618,73)
	v.draw_texture_rect(preload("res://assets/piling_paper.webp"),slip,false)
	var first:="把石片落在船后侧，让水纹把它往两面红旗之间推。"
	if arrived:first="纸船穿过苇门了！这趟用了 %d 片石头。"%throws
	elif stones.words.begins_with("错过苇门"):first=stones.words
	elif throws>0:first="水纹推开碰到的船舷。想往右走，就把石片落在它左边。"
	v.label_text(Vector2(344,485),first,16,Color("#392e22"),true)
	v.label_text(Vector2(345,513),"水面落点　·　方向键移动　空格抛石" if not arrived else "西渡石阶　·　最少 %d 投"%int(g.world.get("skip_paper_best",throws)),14,Color("#4b4734"))
	if arrived:
		v.draw_rect(AGAIN,Color("#3b594e"));v.center(AGAIN.get_center()+Vector2(0,6),"R　再放一只",17,v.CREAM)
	elif throws>0:v.label_text(Vector2(805,520),"已投 %d 片"%throws,15,Color("#634a36"))
