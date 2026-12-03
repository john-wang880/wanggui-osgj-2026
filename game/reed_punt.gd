extends RefCounted

const DECK:=preload("res://assets/bamboo_punt.webp")
const SPLASH:=preload("res://assets/water_dip.wav")
const TIE:=preload("res://assets/wood_slide.wav")
const IDS:=["punt_west","punt_east","punt_south"]
const NAMES:=["西桩","听鸟棚下","南堤网架"]
const POSTS:=[Vector2(322,484),Vector2(1180,484),Vector2(394,744)]
const BERTHS:=[Vector2(326,521),Vector2(1178,529),Vector2(440,667)]
static var water_polygon:=PackedVector2Array([
	Vector2(291,511),Vector2(413,507),Vector2(1107,509),Vector2(1237,523),
	Vector2(1282,563),Vector2(1250,587),Vector2(1105,596),Vector2(1030,620),
	Vector2(980,602),Vector2(890,625),Vector2(827,660),Vector2(773,673),Vector2(654,619),
	Vector2(589,618),Vector2(490,695),Vector2(426,690),Vector2(391,654),Vector2(328,624),Vector2(291,574)
])
const BRAKE:=Rect2(561,481,155,40)
const MOOR:=Rect2(744,481,194,40)
var velocity:=Vector2.ZERO
var cooldown:=0.0
var stroke_dir:=Vector2.RIGHT
var save_distance:=0.0
var touch_message:=""
var message_time:=0.0

func dock(w:Dictionary)->int:return clampi(int(w.get("punt_dock",1)),0,2)

func aboard(g)->bool:return g.room=="marsh" and g.world.get("punt_aboard",false)

func floatable(pos:Vector2)->bool:return pos.is_finite() and Geometry2D.is_point_in_polygon(pos,water_polygon)

func reset()->void:
	velocity=Vector2.ZERO;cooldown=0;save_distance=0;touch_message="";message_time=0

func nearest(p:Vector2)->int:
	for i in BERTHS.size():
		if p.distance_squared_to(BERTHS[i])<65*65:return i
	return -1

func target(g,at:Vector2)->String:
	for i in POSTS.size():
		if at.distance_squared_to(POSTS[i]-Vector2(0,10))<23*23:return IDS[i]
	var i:=dock(g.world)
	if Rect2(Vector2(BERTHS[i])-Vector2(65,25),Vector2(130,48)).has_point(at):return IDS[i]
	return ""

func board(g,index:int)->void:
	if index!=dock(g.world):
		g.alert("桩上的绳圈是空的。小竹排系在"+str(NAMES[dock(g.world)])+"。",3);return
	reset();g.scene_walk.stop();g.screen="walk";g.chosen_spot=""
	g.hero=BERTHS[index];g.previous_hero=g.hero;g.drawn_hero=g.hero
	g.world["punt_aboard"]=true
	g.play_foley(TIE);seat_companion(g);g.persist()
	g.renderer.queue_redraw();g.scene_view.effects.queue_redraw()

func seat_companion(g)->void:
	if not g.walking_with_father():return
	g.follow_foot=g.hero+Vector2(-29,-2);g.previous_foot=g.follow_foot
	g.local_spots.father.p=g.follow_foot;g.follow_facing=g.facing

func disembark(g)->void:
	var to:=nearest(g.hero)
	if to<0:
		touch_message="水还深。把排头撑到系着蓝布的岸桩旁。";message_time=2.8;return
	var from:=dock(g.world)
	g.world["punt_dock"]=to;g.world.erase("punt_aboard");reset()
	g.hero=POSTS[to];g.previous_hero=g.hero;g.drawn_hero=g.hero
	g.chosen_spot="";g.facing=3;g.play_foley(TIE)
	if g.walking_with_father():g.reset_companion(g.hero)
	if from!=to and not g.notes.has("punt_landing"):
		g.world["punt_from"]=from;g.world["punt_to"]=to;g.fact("punt_landing")
	g.alert("绳圈套住了。竹排留在"+str(NAMES[to])+"。",3.2)
	g.scene_view.effects.queue_redraw();g.renderer.queue_redraw();g.persist()

func push(g,dir:Vector2)->void:
	if cooldown>.15 or dir.length_squared()<.01:return
	stroke_dir=dir.normalized()
	velocity=velocity*.25+stroke_dir*166
	cooldown=.63
	g.facing=(2 if dir.x>0 else 1) if absf(dir.x)>absf(dir.y) else (0 if dir.y>0 else 3)
	g.play_foley(SPLASH)

func brake()->void:
	velocity*=.12;cooldown=.5
	touch_message="篙尖抵住了泥底，排头慢下来了。";message_time=2

func action(g)->void:
	if g.Needle.within_reach(g):g.Needle.try_lift(g)
	else:disembark(g)

func click(g,at:Vector2)->void:
	var place:Vector2=g.cam+at/g.zoom_factor
	if BRAKE.has_point(at):brake();return
	if MOOR.has_point(at):action(g);return
	if g.Needle.hit(g,place) and g.Needle.within_reach(g):g.Needle.try_lift(g);return
	var near:=nearest(g.hero)
	if near>=0 and place.distance_to(POSTS[near])<39:
		disembark(g);return
	if at.y<458:push(g,place-g.hero)

func move(g,dt:float,dir:Vector2)->void:
	cooldown=maxf(0,cooldown-dt);message_time=maxf(0,message_time-dt)
	if dir.length_squared()>.01:push(g,dir)
	var before:Vector2=g.hero
	var distance:=velocity*(1-exp(-1.6*dt))/1.6
	if floatable(g.hero+Vector2(distance.x,0)):g.hero.x+=distance.x
	else:velocity.x=0
	if floatable(g.hero+Vector2(0,distance.y)):g.hero.y+=distance.y
	else:velocity.y=0
	if distance.length_squared()>1 and before.distance_squared_to(g.hero)<.09:
		touch_message="篙尖碰到浅泥了。顺着芦根横撑一篙。";message_time=2
	velocity*=exp(-1.6*dt)
	if velocity.length_squared()<.04:velocity=Vector2.ZERO
	seat_companion(g)
	save_distance+=before.distance_to(g.hero)
	if save_distance>=32 or (velocity.is_zero_approx() and save_distance>0):
		save_distance=0;g.persist()

func journal(w:Dictionary)->String:
	return "我从"+str(NAMES[clampi(int(w.get("punt_from",1)),0,2)])+"解了缆，自己撑到"+str(NAMES[clampi(int(w.get("punt_to",0)),0,2)])+"。排头挨到岸桩，才好伸手套绳。"

func draw_world(v,g)->void:
	for i in POSTS.size():
		var foot:Vector2=POSTS[i]+Vector2(3,9)
		if i==2:
			var end:=Vector2(BERTHS[i]).lerp(foot,.40)
			var span:=end-foot
			for j in 9:
				var edge:=foot+span*(j/9.0)
				v.draw_line(edge+Vector2(-10,-2),edge+Vector2(10,2),Color("#67513b"),8,true)
				v.draw_line(edge+Vector2(-10,-4),edge+Vector2(10,0),Color("#a8895d"),3,true)
		v.draw_line(foot+Vector2(1,1),foot+Vector2(-1,-26),Color("#574b33"),6,true)
		v.draw_line(foot,foot+Vector2(-1,-25),Color("#b59764"),2,true)
		v.draw_colored_polygon(PackedVector2Array([foot+Vector2(-4,-22),foot+Vector2(2,-22),foot+Vector2(13,-14),foot+Vector2(4,-15)]),Color("#648c9c"))
	g.Needle.draw(v,g)
	var afloat:=aboard(g)
	var center:Vector2=g.drawn_hero if afloat else BERTHS[dock(g.world)]
	var size:=Vector2(136,45)
	var rect:=Rect2(center-size*.5+Vector2(0,2),size)
	v.draw_texture_rect(DECK,Rect2(rect.position+Vector2(0,5),size),false,Color("#314d4970"))
	v.draw_texture_rect(DECK,rect,false)
	if not afloat:
		var end:Vector2=POSTS[dock(g.world)]+Vector2(0,-6)
		v.draw_polyline(PackedVector2Array([center+Vector2(-37,4),center.lerp(end,.55)+Vector2(-10,8),end]),Color("#9a8360"),2.5,true)
	else:
		var tip:=center+Vector2(16,-20)-stroke_dir*(34+cooldown*40)
		var grip:=center+Vector2(11,-43)
		v.draw_line(tip,grip+(grip-tip)*.55,Color("#554e33"),4,true)
		v.draw_line(tip+Vector2(-1,0),grip+(grip-tip)*.55,Color("#c3ae74"),2,true)
		if not velocity.is_zero_approx():
			var tail:=center-velocity.normalized()*43
			for i in 2:
				var offset:=Vector2(6,6+i*9)
				v.draw_polyline(PackedVector2Array([tail-offset-velocity.normalized()*16,tail,tail+offset-velocity.normalized()*16]),Color("#e1e0c482"),1.6,true)

func hud(v,g)->void:
	var near:=nearest(g.hero)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,386,70),false)
	v.label_text(Vector2(29,44),"芦湾撑排",25,v.CREAM,true)
	v.rect(0,463,960,77,Color("#283e35ed"))
	var ready:bool=g.Needle.within_reach(g)
	var words:="点水面撑一篙　／　WASD 连撑"
	if ready:words="旁边漂着一缕朱线。等排头稳了再伸手。"
	if message_time>0:words=touch_message
	v.label_text(Vector2(28,509),words,17,v.CREAM)
	v.draw_rect(BRAKE,Color("#435b4c"));v.center(BRAKE.get_center()+Vector2(0,5),"R　插篙刹住",16,v.CREAM)
	if ready:
		v.draw_rect(MOOR,Color("#dcc59a"));v.center(MOOR.get_center()+Vector2(0,5),"E　捞起网梭",16,Color("#304039"))
	elif near>=0:
		v.draw_rect(MOOR,Color("#e0c796"));v.center(MOOR.get_center()+Vector2(0,5),"E　靠"+str(NAMES[near]),16,Color("#304039"))
	else:v.center(MOOR.get_center()+Vector2(0,5),"找岸边的蓝布桩",15,v.MINT)
