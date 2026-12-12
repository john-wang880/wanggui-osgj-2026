extends RefCounted

static var YARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/alley_gate_lattice.webp")
const LAMP:=preload("res://assets/lamp_body.tres")
const LIGHT:=preload("res://room_light.gd")
const KNOCK:=preload("res://assets/knock.wav")
const SLIDE:=preload("res://assets/wood_slide.wav")
const CLINK:=preload("res://assets/lamp_glass.wav")
const PIVOT:=Vector2(782,280)
const FISH:=Vector2(278,280)
const SLOTS:=[277.0,505.0,717.0]
const LAMP_REST:=Vector2(98,338)
const EXIT:=Rect2(822,16,118,35)
const THROUGH:=Rect2(772,455,168,38)
const BARS:=[395.0,605.0]
const LEFT_END:=330.0

var hooked:=false
var grip:=false
var lamp_held:=false
var lamp_at:=LAMP_REST
var finger_y:=0.0
var lift:=0.0
var aim:=Vector2(505,307)
var slot:=1
var words:=""

func has_light(g)->bool:
	return g.world.lit and g.fit.carried(g.world)

func open(g)->void:
	g.screen="lattice_gate";g.moving=false;g.scene_walk.stop()
	hooked=false;grip=false;lamp_held=false;lamp_at=LAMP_REST
	slot=1;aim=Vector2(SLOTS[slot],307);lift=1 if g.world.gate_open else 0
	words="门闩搭在上头，巷口已经通了。" if g.world.gate_open else "左边是托木，右边钉着一枚铁轴。"
	if not g.world.gate_open and not g.world.hook:words="横木隔着门棂，手够不着。西渡台上的长钩倒伸得进来。"

func cancel(g)->void:
	hooked=false;grip=false;lamp_held=false
	if not g.world.gate_open:lift=0

func close(g)->void:
	cancel(g);g.screen="walk"

func bar_y(x:float)->float:
	return PIVOT.y+(x-PIVOT.x)*tan(lift*.235)

func rest_tip()->Vector2:
	return Vector2(aim.x,bar_y(aim.x)+14) if hooked else aim

func blocked(x:float)->bool:
	for column:float in BARS:
		if absf(x-column)<15:return true
	return false

func reach(g,at:Vector2)->void:
	if g.world.gate_open:return
	aim=at
	if not g.world.hook:
		words="指尖只摸得到门棂，横木还在里头。";return
	if at.x<184 or at.x>817 or blocked(at.x):
		words="笃。钩尖碰到了门棂。";g.play_foley(KNOCK);return
	if at.y<bar_y(at.x)-5 or at.y>bar_y(at.x)+48:
		words="钩尖探进了空处。横木的下沿就在眼前。";return
	if at.x>LEFT_END:
		words="右头钉在铁轴上，纹丝不动。" if at.x>636 else "钩子顺着湿木头滑开了。左头有一道磨白的提耳。"
		g.play_foley(KNOCK);return
	if absf(at.x-SLOTS[0])>32:
		words="横木边上磨得很滑。得钩住垂下来的那只提耳。";return
	hooked=true;finger_y=at.y
	words="提耳挂住了。顺着它往上托。"

func raise_bar(g,amount:float)->void:
	lift=clampf(amount,0,1)
	if lift<.93:return
	lift=1;hooked=false;grip=false
	g.world.gate_open=true;g.fact("gate");g.motion="gate";g.motion_time=.9
	g.play_foley(SLIDE);g.persist()
	words="咯哒。横木越过托口，搭稳了。门后是条石板巷。"

func lit_at(g,p:Vector2)->float:
	if not has_light(g):return 0
	return clampf(1.0-lamp_at.distance_to(p)/202.0,0,1)

func look_at_mark(g)->void:
	if not g.world.gate_open:
		words="横木压得严严的，背后瞧不清。";return
	if lit_at(g,FISH)<.42 and not g.notes.has("gate_fish"):
		words="门木上有几道细白线。要是有盏灯从旁边照过来……";return
	g.fact("gate_fish");g.persist()
	words="炭笔画的小鱼，尾巴上多了一点。谁从这么矮的地方画的？"

func shift_lamp(to:Vector2)->void:
	lamp_at=to.clamp(Vector2(40,102),Vector2(920,418))

func pointer(g,event:InputEventMouse,at:Vector2)->void:
	if event is InputEventMouseMotion:
		if lamp_held:shift_lamp(at)
		elif grip and hooked:raise_bar(g,(finger_y-at.y)/96)
		elif not hooked and not g.world.gate_open:aim=at.clamp(Vector2(140,100),Vector2(832,433))
		return
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:return
	if not event.pressed:
		if lamp_held:shift_lamp(at);lamp_held=false
		elif grip and hooked:
			raise_bar(g,(finger_y-at.y)/96)
			if hooked:cancel(g);words="一松手，横木落回托口。"
		return
	if EXIT.has_point(at):close(g);return
	if g.world.gate_open and THROUGH.has_point(at):g.Story.run(g,"enteralley");return
	if has_light(g) and Rect2(lamp_at-Vector2(27,71),Vector2(54,94)).has_point(at):
		lamp_held=true;g.play_foley(CLINK);return
	if g.world.gate_open:
		if at.distance_to(FISH)<47:look_at_mark(g)
		return
	reach(g,at);grip=hooked

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if k==KEY_F and has_light(g):
		var stand:=Vector2(FISH.x+58,305) if g.world.gate_open else Vector2(SLOTS[slot]+58,305)
		lamp_at=stand if lamp_at.distance_to(stand)>2 else LAMP_REST
		return
	if g.world.gate_open:
		if k in [KEY_V,KEY_R]:look_at_mark(g)
		elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:g.Story.run(g,"enteralley")
		return
	if hooked:
		if k in [KEY_W,KEY_UP]:raise_bar(g,lift+.34)
		elif k in [KEY_S,KEY_DOWN,KEY_E]:cancel(g);words="横木落回槽底。"
		return
	match k:
		KEY_A,KEY_LEFT:slot=maxi(0,slot-1)
		KEY_D,KEY_RIGHT:slot=mini(2,slot+1)
		KEY_E,KEY_ENTER,KEY_SPACE:reach(g,Vector2(SLOTS[slot],307));return
		_:return
	aim=Vector2(SLOTS[slot],307)

func timber(v,rect:Rect2,source:Rect2,tint:=Color.WHITE)->void:
	v.draw_rect(Rect2(rect.position+Vector2(4,5),rect.size),Color("#191b16ab"))
	v.draw_texture_rect_region(YARD,rect,source,tint)
	v.draw_line(rect.position,Vector2(rect.end.x,rect.position.y),Color("#bb9566ad"),1.2,true)
	v.draw_line(Vector2(rect.position.x,rect.end.y),rect.end,Color("#1e241eae"),2.1,true)

func fish(v,g)->void:
	var alpha:=lerpf(.17,.92,lit_at(g,FISH))
	var ink:=Color(.86,.77,.56,alpha)
	var path:=PackedVector2Array([Vector2(-23,0),Vector2(-17,-5),Vector2(-8,-8),Vector2(2,-7),Vector2(9,-3),Vector2(17,-8),Vector2(14,0),Vector2(18,7),Vector2(8,3),Vector2(0,7),Vector2(-11,7),Vector2(-20,3),Vector2(-23,0)])
	v.draw_set_transform(FISH,-.13,Vector2.ONE)
	v.draw_polyline(path,ink,2.1,true);v.draw_circle(Vector2(-15,-1),1.6,ink)
	v.draw_circle(Vector2(20,0),1.7,ink);v.draw_set_transform(Vector2.ZERO)

func hook(v)->void:
	var head:=rest_tip()
	var shaft:=head+Vector2(29,15)
	var end:=head+Vector2(183,245)
	v.draw_line(shaft+Vector2(3,2),end+Vector2(3,2),Color("#2b251d"),15,true)
	v.draw_line(shaft,end,Color("#967549"),12,true)
	v.draw_line(shaft-Vector2(3,0),end-Vector2(3,0),Color("#d5b77b"),2.1,true)
	for t in [.32,.65,.88]:
		var node:=shaft.lerp(end,t)
		v.draw_line(node-Vector2(4,-3),node+Vector2(6,-4),Color("#604b33"),3,true)
	var metal:=PackedVector2Array([shaft+Vector2(11,18),shaft,head+Vector2(20,3),head+Vector2(9,7),head,head+Vector2(0,-10)])
	v.draw_polyline(metal,Color("#353d36"),7,true);v.draw_polyline(metal,Color("#afaa8c"),2,true)

func draw(v,g)->void:
	v.draw_texture_rect(YARD,Rect2(0,0,960,540),false)
	# A narrower board behind the swinging bar carries the child's chalk sketch.
	timber(v,Rect2(246,73,66,383),Rect2(67,109,92,570),Color("#ab9b82"))
	fish(v,g)
	timber(v,Rect2(150,299,91,17),Rect2(382,13,338,38))
	timber(v,Rect2(157,275,15,38),Rect2(106,128,27,163))
	# The axle sits on an extension of the right jamb, behind the moving timber.
	timber(v,Rect2(758,253,92,53),Rect2(300,735,239,55),Color("#a39581"))
	v.draw_rect(Rect2(772,257,19,46),Color("#504d3f"))
	for y in [262.0,298.0]:v.draw_circle(Vector2(781,y),2.4,Color("#b0a187"),true,-1,true)
	v.draw_set_transform(PIVOT,lift*.235,Vector2.ONE)
	timber(v,Rect2(-627,-17,645,34),Rect2(290,13,916,48),Color("#e5c49b"))
	# The worn lifting staple stands proud of the free end even by daylight.
	v.draw_polyline(PackedVector2Array([Vector2(-520,7),Vector2(-519,21),Vector2(-514,25),Vector2(-498,25),Vector2(-493,20),Vector2(-493,7)]),Color("#352e23"),6,true)
	v.draw_polyline(PackedVector2Array([Vector2(-520,8),Vector2(-518,20),Vector2(-514,23),Vector2(-498,23),Vector2(-495,19),Vector2(-495,8)]),Color("#c0ab83"),2,true)
	v.draw_circle(Vector2.ZERO,12,Color("#312e27"),true,-1,true);v.draw_circle(Vector2(-1,-1),8,Color("#8f8874"),true,-1,true)
	v.draw_line(Vector2(-4,3),Vector2(4,-3),Color("#423f33"),2,true)
	v.draw_set_transform(Vector2.ZERO)
	for column:float in BARS:
		timber(v,Rect2(column-13,65,26,402),Rect2(110 if column<500 else 178,113,43,561))
	if has_light(g):
		LIGHT.wash(v,lamp_at,Vector2(185,134),-.12,Color(1,.71,.32,.28))
		v.draw_texture_rect(LAMP,Rect2(lamp_at-Vector2(23,69),Vector2(46,78)),false)
		var flame:=lamp_at-Vector2(0,13)
		v.draw_circle(flame,5,Color("#e8a34987"),true,-1,true)
		v.draw_circle(flame-Vector2(0,1),2.4,Color("#ffe6a8"),true,-1,true)
		LIGHT.lantern(v,flame,27)
	if not g.world.gate_open and g.world.hook:hook(v)
	v.draw_rect(EXIT,Color("#304138ee"));v.center(EXIT.get_center()+Vector2(0,6),"Esc  退开",15,v.CREAM)
	if g.world.gate_open:
		v.draw_rect(THROUGH,Color("#324639ee"));v.center(THROUGH.get_center()+Vector2(0,6),"E  穿过格门",16,v.CREAM)
	var guide:="A D  移钩    E  挂住提耳    ↑  向上托" if g.world.hook else "Esc  回水街"
	if g.world.gate_open:guide="R  察看木痕"
	if has_light(g):guide+="     F  把灯挪到跟前"
	v.draw_rect(Rect2(0,496,960,44),Color("#23362fed"))
	v.label_text(Vector2(18,523),words,15,v.CREAM)
	var width:float=v.SANS.get_string_size(guide,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
	v.label_text(Vector2(945-width,522),guide,13,Color("#d9c9a6"))
