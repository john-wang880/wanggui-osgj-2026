extends RefCounted

static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/west_willow.webp")
const SHAVING:=preload("res://assets/river_splinter.webp")
const WORLD_BRANCH:=Rect2(526,658,49,29)
const CORK:=Vector2(485,155)
const SNAG:=Vector2(524,287)
const CLOSE:=Rect2(820,19,116,35)
enum ObjectAt { NONE, NET, TAIL, WOOD }

var held:=ObjectAt.NONE
var focus:=ObjectAt.NONE
var grip:=Vector2.ZERO
var pointer_at:=Vector2.ZERO
var words:=""

func has_float(g)->bool:return g.world.get("float_rest_north",false)

func loose(g)->bool:return g.world.get("float_west_loose",false)

func open(g)->void:
	held=ObjectAt.NONE
	focus=ObjectAt.NONE
	words=""
	g.source="drift_west";g.screen="west_catch"

func rest(g)->Vector2:
	var bob:=Vector2(sin(g.age*1.5)*2,cos(g.age*1.3)*1.5)
	return (Vector2(396,339) if loose(g) else Vector2(555,324))+bob

func wood(g)->Vector2:
	if held==ObjectAt.WOOD and loose(g):return pointer_at+grip
	return rest(g)

func shore(at:Vector2)->bool:
	return at.x>=0 and at.y>3 and at.y<430 and at.x<198+.18*at.y

func object_at(g,at:Vector2)->int:
	if at.distance_to(CORK)<27:return ObjectAt.NET
	if not has_float(g):return ObjectAt.NONE
	if not loose(g) and at.distance_to(SNAG)<24:return ObjectAt.TAIL
	var offset:Vector2=(at-wood(g)).rotated(.07)
	if Rect2(-90,-25,180,50).has_point(offset):return ObjectAt.WOOD
	return ObjectAt.NONE

func lift_tail(g)->void:
	if not has_float(g) or loose(g):return
	g.world["float_west_loose"]=true
	words="布尾脱开了。木片漂到了我手边。"
	focus=ObjectAt.WOOD
	g.play_foley(g.landing.SPLASH);g.persist()

func inspect_net()->void:
	words="红褐色的是旧网浮，线一直牵到岸上。一拉就紧。"

func start_grip(g,target:int,at:Vector2)->void:
	focus=target
	held=target
	pointer_at=at
	match target:
		ObjectAt.NET:inspect_net()
		ObjectAt.TAIL:words="一截布挂在枝尖上。捏着它，顺枝梢往外带。"
		ObjectAt.WOOD:
			grip=rest(g)-at
			words="我托住了木片。旁边就是干石阶。" if loose(g) else "木片一动，布就绷紧了。先看看它挂在哪儿。"

func let_go(g,at:Vector2)->void:
	var item:=held
	held=ObjectAt.NONE
	match item:
		ObjectAt.TAIL:
			if at.x<SNAG.x-32 and at.y>=SNAG.y-3:lift_tail(g)
			else:words="叶子抖了一下，布还勾在枝尖。"
		ObjectAt.WOOD:
			if not loose(g):return
			if shore(at):g.Channel.collect_west(g)
			else:words="手还在水面上。木浮落回回水里。"

func leave(g)->void:
	held=ObjectAt.NONE;g.screen="walk"

func pointer(g,e:InputEventMouse,at:Vector2)->bool:
	if e is InputEventMouseMotion:
		pointer_at=at
		if held==ObjectAt.NONE:focus=object_at(g,at)
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		if CLOSE.has_point(at):leave(g);return true
		var target:=object_at(g,at)
		if target==ObjectAt.NONE:return false
		start_grip(g,target,at)
	elif held!=ObjectAt.NONE:let_go(g,at)
	else:return false
	return true

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if held!=ObjectAt.NONE:return
	var choices:=[ObjectAt.NET]
	if has_float(g):
		if not loose(g):choices.append(ObjectAt.TAIL)
		choices.append(ObjectAt.WOOD)
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		var step:=-1 if k in [KEY_A,KEY_LEFT] else 1
		var prev:=choices.find(focus)
		focus=choices[posmod(prev+step,choices.size())] if prev>=0 else choices[0 if step>0 else -1]
		return
	if k not in [KEY_E,KEY_ENTER,KEY_SPACE]:return
	if focus==ObjectAt.NONE:focus=choices[1] if choices.size()>1 else ObjectAt.NET
	match focus:
		ObjectAt.NET:inspect_net()
		ObjectAt.TAIL:lift_tail(g)
		ObjectAt.WOOD:
			if loose(g):g.Channel.collect_west(g)
			else:words="一头勾着枝梢。得先挑开那截红布。"

func draw(view,g)->void:
	view.draw_texture_rect(BANK,Rect2(0,0,960,540),false)
	if has_float(g):
		var pos:=wood(g)
		var kind:int=g.world.get("float_knot_north",0)
		view.draw_set_transform(pos,-.07,Vector2(.37,.37))
		view.draw_texture_rect(SHAVING,Rect2(-221,-24,440,60),false,Color("#46564977"))
		view.draw_texture_rect(SHAVING,Rect2(-220,-32,440,64),false)
		g.ribbon.knot(view,kind,Vector2(-64,0))
		view.draw_set_transform(Vector2.ZERO)
		if not loose(g):
			var end:=SNAG
			if held==ObjectAt.TAIL:end+= (pointer_at-SNAG).limit_length(25)
			g.ribbon.ribbon(view,pos+Vector2(-22,9),end,Vector2(-10,1),4.8)
			view.draw_arc(end,6,2.8,5.8,12,Color("#c77c63"),2.4,true)
	if focus!=ObjectAt.NONE and (focus==ObjectAt.NET or has_float(g)):
		var at:=CORK if focus==ObjectAt.NET else SNAG if focus==ObjectAt.TAIL else wood(g)
		var text:="旧网浮" if focus==ObjectAt.NET else "枝梢的布尾" if focus==ObjectAt.TAIL else "回水里的木片"
		var corner:=Vector2(clampf(at.x+24,12,822),clampf(at.y-39,54,384))
		view.draw_rect(Rect2(corner,Vector2(113,27)),Color("#26392fe6"))
		view.center(corner+Vector2(56,19),text,15,view.CREAM)
	view.draw_texture_rect(view.TITLE_SHADE,Rect2(0,0,433,77),false)
	view.label_text(Vector2(31,47),"西渡拦枝",27,view.CREAM,true)
	view.draw_rect(CLOSE,Color("#26392fea"));view.center(CLOSE.get_center()+Vector2(0,6),"起身　Esc",15,view.CREAM)
	view.rect(0,432,960,108,Color("#233730f5"))
	var line:=words
	if line=="":
		if not has_float(g):line="网线上拴着旧浮子。枝杈间只有几片柳叶。"
		elif loose(g):line="那块红布木浮已经离开枝梢，还贴着岸边转。"
		else:line="枝头有一抹红。是我在北渠系的那块吗？"
	view.label_text(Vector2(34,473),line,22,view.CREAM,true)
	var help:="拖到左边的石阶上" if loose(g) else "试一试水里的东西"
	view.label_text(Vector2(35,514),help+"　　← → 选择　 E 动手",16,view.MINT)
