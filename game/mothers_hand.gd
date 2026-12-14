extends RefCounted

const SLEEVES:=preload("res://assets/joined_hands.webp")
const Boards:=preload("res://bridge_steps.gd")
const BRIDGE:=Vector2(741,513)
const Ink:=preload("res://glance_ink.gd")
const BUTTON:=Rect2(793,406,149,33)
const GAP:=35.0
const SPEED:=137.0
var side:=1.0
var pause_at_water:=0.
var snug:=false
var arc:=Vector2.INF
var last_child:=Vector2.INF
var path:Array[Vector2]=[]
var links:=preload("res://walkable_links.gd").new()
var people:=PackedVector2Array()
var home_route:=preload("res://walking_route.gd").new()
var home_steps:=PackedVector2Array()

func joined(g)->bool:
	return g.mother_walk.location==g.room and g.mother_walk.mode=="hand"

func lets_pass(g)->bool:
	return g.mother_walk.location==g.room and g.mother_walk.mode in ["hand","waiting","homeward"]

func can_offer(g)->bool:
	return g.screen=="walk" and not g.minimap.expanded and within_reach(g)

func within_reach(g)->bool:
	if not g.local_spots.has("mother") or not g.mother_walk.eligible(g):return false
	var trip=g.mother_walk
	if trip.location!="" and trip.mode not in ["hand","waiting","lead"]:return false
	return joined(g) or g.hero.distance_to(g.local_spots.mother.p)<80

func configure(g)->void:
	arc=Vector2.INF;last_child=Vector2.INF;pause_at_water=0.;snug=false
	path.clear()
	links.configure(g);people.clear()
	for guest in g.Map.objects(g.room,g.world):
		if guest.person and guest.id!="mother":people.append(guest.p)

func restore(g,save:Dictionary,same:bool)->void:
	var trip=g.mother_walk
	side=-1 if float(save.get("side",1))<0 else 1
	configure(g)
	if not same and trip.mode=="hand":
		var beside:Vector2=g.hero+Vector2(side*GAP,4)
		if not links.clear(g,g.hero,beside,people):
			var other:Vector2=g.hero+Vector2(-side*GAP,4)
			if links.clear(g,g.hero,other,people):
				side=-side
				beside=other
			else:beside=g.hero
		trip.foot=beside
		trip.previous=trip.foot

func take(g)->void:
	var trip=g.mother_walk
	if joined(g):
		trip.mode="waiting";trip.moving=false;trip.capture_state(g);g.refresh_sketch_spots();g.persist()
		if g.world.get("family_whistle",false):
			g.greeting.hand_words(g,"走远了，就吹一低一高，娘来找你。")
		else:g.greeting.hand_words(g,"我就在这儿等你。")
		return
	configure(g)
	if not links.clear(g,g.local_spots.mother.p,g.hero,people):
		g.alert("隔着东西，够不着娘的手。",1.7);return
	g.hoop.volley.end(g)
	trip.whistle_path.cancel()
	if trip.location=="":
		trip.location=g.room;trip.foot=g.local_spots.mother.p;trip.previous=trip.foot
		trip.leg=1;trip.facing=0;trip.age=1;trip.travel=0;trip.from=trip.BERTH
	side=1 if trip.foot.x>=g.hero.x else -1
	trip.mode="hand";g.screen="walk";g.scene_walk.stop();g.greeting.clear()
	var words:="咱们去靠窗的桌子看看？" if g.room=="tea" else "你带娘走，去西渡看看过路船。"
	if g.room=="market":words="慢些，别撞着小满的布架。"
	if Boards.available(g):words=Boards.RETURN_LINES[Boards.number(g)]
	elif g.room=="home" and g.notes.has("warm_palms") and not g.told.has("warm_hand_walk"):
		g.told["warm_hand_walk"]=true
		words="还是热的呢。走，咱们去西渡看看。"
	trip.capture_state(g);g.refresh_sketch_spots();g.persist()
	g.greeting.hand_words(g,words)

# At a narrow stop the child can hide Ma completely. Step around the
# child on the open side, keeping both the path and the clasp clear.
func sidestep(g,foot:Vector2)->bool:
	var child:Vector2=g.hero
	var delta:=foot-child
	if absf(delta.x)>17. or absf(delta.y)<21. or delta.length()>GAP+9.:return false
	var end:=child+Vector2(-side*GAP,4)
	var turn:=child+Vector2(-side*26,signf(delta.y)*24)
	# A last sliver of paving by the covered boat is narrower than a
	# normal stride. Keep the feet level and draw the joined arms in.
	var narrow:=not links.clear(g,child,end,people)
	if narrow:end=child+Vector2(-side*26,4)
	if not links.clear(g,child,end,people) or not links.clear(g,child,turn,people):return false
	if not links.clear(g,foot,turn,people) or not links.clear(g,turn,end,people):return false
	if Geometry2D.get_closest_point_to_segment(child,foot,turn).distance_to(child)<21.:return false
	side=-side;snug=narrow
	arc=turn
	return true

func follow_foot(g,trip,dt:float,at_rest:bool)->void:
	if not at_rest or trip.foot==arc:arc=Vector2.INF
	if not at_rest:snug=false
	var target:Vector2=g.hero+Vector2(side*(26. if snug else GAP),4)
	# Once both feet are planted there is no segment to trace. Keep
	# the step timer, bridge and boat interactions live in the caller.
	if at_rest and not arc.is_finite() and trip.foot==target and path.size()==1:return
	# Retain the last bend until she can see the child's path again.
	# Following a straight chord here can strand her behind the quay rail.
	if links.clear(g,trip.foot,g.hero,people):
		path.clear()
	elif not path.is_empty():
		while path.size()>1 and links.clear(g,trip.foot,path[1],people):path.pop_front()
	if path.is_empty() or path.back().distance_squared_to(g.hero)>1.:
		if path.size()>=2 and links.clear(g,path[-2],g.hero,people):path.pop_back()
		if path.size()<48:path.append(g.hero)
	if arc.is_finite():target=arc
	elif not links.clear(g,trip.foot,target,people):
		if at_rest and path.size()==1 and sidestep(g,trip.foot):target=arc
		else:target=path[0] if path.size()>1 else trip.foot.move_toward(g.hero,maxf(0,trip.foot.distance_to(g.hero)-GAP))
	var next:Vector2=trip.foot.move_toward(target,dt*(SPEED+50))
	if links.clear(g,trip.foot,next,people):
		trip.move_foot(g,next)

func step(g,dt:float)->void:
	var trip=g.mother_walk
	var at_rest:bool=g.hero==last_child and not g.scene_walk.destination.is_finite()
	last_child=g.hero
	follow_foot(g,trip,dt,at_rest)
	if trip.foot.distance_to(g.hero)>92:
		trip.mode="waiting";trip.moving=false;g.persist()
		g.alert("过不去，娘在这边等我。",2);return
	if g.room!="street":return
	# The same steps lead to the market. Wait for a real pause, including
	# when the child is using movement keys and has no marked destination.
	var waiting:bool=at_rest and g.hero.distance_to(trip.STREET[-1])<52 and trip.foot.distance_to(trip.STREET[-1])<65
	pause_at_water=pause_at_water+minf(.1,dt) if waiting else 0.
	if pause_at_water>=.3:
		if g.greeting.words==g.greeting.reply.BANK_LINE:g.greeting.clear()
		trip.mode="watch";trip.leg=trip.STREET.size();trip.facing=2;trip.moving=false;g.fact("hand_to_ferry");g.persist()
		g.alert("娘松开手，指着河上的菜船。",2.8)
	elif not g.notes.has("hand_bridge") and g.hero.distance_to(BRIDGE)<65 and trip.foot.distance_to(BRIDGE)<83:
		g.fact("hand_bridge");Boards.begin(g);g.persist();g.source="mother";g.say("阿芸","小时候你不敢过这座桥。你爹牵着你，每走一步，就让你数一块石板。","今天换你领娘走。咱们也数四块？")
	else:Boards.step(g)

func walk_home(g,dt:float)->void:
	var trip=g.mother_walk
	var door:Vector2=g.local_spots.exit.p if g.room=="tea" else trip.STREET[0]
	if g.room=="market":
		door=g.local_spots.north_w.p if trip.foot.x<750 else g.local_spots.north_e.p
	if walk_to(g,door,dt):trip.clear_walk(g)

func walk_to(g,door:Vector2,dt:float)->bool:
	var trip=g.mother_walk
	home_route.configure(g,"mother")
	if not home_route.built:home_route.fill_slice(g);return false
	if home_steps.is_empty():
		home_steps=home_route.find_path(g,{"id":g.Mark.ID,"p":door},trip.foot)
		if home_steps.is_empty():return false
	var goal:=home_steps[0]
	trip.move_foot(g,trip.foot.move_toward(goal,91*dt))
	if trip.foot==goal:home_steps.remove_at(0)
	return trip.foot.distance_to(door)<1

func button_text(g)->String:return "松开手" if joined(g) else "牵娘的手"

func prompt(v,g)->void:
	if not can_offer(g):return
	Ink.wash(v,BUTTON.get_center(),Vector2(130,33),.91)
	v.draw_texture_rect(SLEEVES,Rect2(BUTTON.position+Vector2(4,9),Vector2(32,14)),false)
	var key_box:=Rect2(BUTTON.position+Vector2(38,0),BUTTON.size-Vector2(38,0))
	Ink.action(v,key_box,"U",button_text(g),false,v.CREAM if joined(g) else Ink.HONEY)

func pose(sprite:Sprite2D,g,mother:Vector2,hero:Vector2)->void:
	var factor:=1.0 if g.room in g.Map.OUTDOORS else 1.15
	var delta:=hero-mother
	var sign_x:=1.0 if delta.x>=0 else -1.0
	var a:=mother+Vector2(sign_x*7,-48)*factor
	var b:=hero+Vector2(-sign_x*7,-46)*factor
	var line:=b-a
	sprite.visible=line.length()>5 and delta.length()<62
	if not sprite.visible:return
	sprite.position=(a+b)*.5
	sprite.rotation=line.angle() if sign_x>0 else (-line).angle()
	sprite.flip_h=sign_x<0
	sprite.scale=Vector2(clampf(line.length()+3,8,42)/SLEEVES.get_width(),11*factor/SLEEVES.get_height())
