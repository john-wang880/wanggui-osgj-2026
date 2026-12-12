extends RefCounted

const Art := preload("res://tide_rubbing_art.gd")
const Rubbing := preload("res://tide_rubbing.gd")
static var RIVER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_window.png")
const ENTER := Rect2(66,478,218,40)
const PIN := Rect2(713,452,184,46)
const BACK := Rect2(52,454,135,44)
const SCALE := 1.55
const ORIGIN := Vector2(168,106)
const GRAIN := Color("#d2a67c")
const IVORY := Color("#faefd4")
var displacement := Vector2.ZERO
var grip := Vector2.ZERO
var dragging := false
var pinned := false
var feedback := ""

func open(g) -> void:
	if Rubbing.saved(g.world).is_empty() or Rubbing.saved(g.world,"tide_shop_print").is_empty():return
	dragging=false
	pinned=false
	move_paper(g,Vector2(112,-42))
	g.screen="tide_window"

static func sheet(slip:Dictionary) -> Rect2:
	return Rect2(ORIGIN + Vector2.DOWN * slip.slot * Art.ROW_STEP * SCALE, Art.STONE_PAPER.size * SCALE)

static func shared_trace(a:Dictionary,b:Dictionary) -> String:
	var common:int=a.mask & b.mask
	if Rubbing.mud_seen(mini(a.slot,b.slot),common):return "泥线"
	if Rubbing.nail_seen(maxi(a.slot,b.slot),common):return "钉帽"
	return ""

func move_paper(g,offset:Vector2) -> void:
	var home:=sheet(Rubbing.saved(g.world))
	var pos:=(home.position+offset).clamp(Vector2(87,83),Vector2(877,408)-home.size)
	displacement=pos-home.position
	feedback=""

func pin(g) -> void:
	dragging=false
	if pinned:
		g.screen="compare_rubbings"
		return
	var trace:=shared_trace(Rubbing.saved(g.world),Rubbing.saved(g.world,"tide_shop_print"))
	if trace.is_empty():
		feedback="两纸没有共用的印子。回南市石尺，把同一段再擦宽些。"
	elif absf(displacement.x)>10 or absf(displacement.y)>9:
		feedback="还有重影。试着让两张纸上的%s合在一起。"%trace
	else:
		displacement=Vector2.ZERO
		pinned=true
		var already_copied:=Rubbing.matches_letter(g.world)
		Rubbing.transcribe(g)
		if already_copied:g.play_foley(preload("res://assets/paper_rustle.wav"))
		feedback="两道%s合成一道。把水尺笺捎给西渡的沈娘。"%trace

func key(g,k:Key) -> void:
	match k:
		KEY_Q,KEY_ESCAPE:
			dragging=false
			g.screen="compare_rubbings"
		KEY_E,KEY_SPACE,KEY_ENTER:pin(g)
		KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_UP,KEY_W,KEY_DOWN,KEY_S:
			if pinned:return
			var dir:=Vector2.ZERO
			if k in [KEY_A,KEY_LEFT]:dir=Vector2.LEFT
			elif k in [KEY_D,KEY_RIGHT]:dir=Vector2.RIGHT
			elif k in [KEY_W,KEY_UP]:dir=Vector2.UP
			else:dir=Vector2.DOWN
			move_paper(g,displacement+dir*10)

func pointer(g,e:InputEventMouse,at:Vector2) -> void:
	var upper:=sheet(Rubbing.saved(g.world))
	upper.position+=displacement
	if e is InputEventMouseButton:
		if e.button_index!=MOUSE_BUTTON_LEFT:return
		if not e.pressed:
			if dragging:move_paper(g,at-grip-sheet(Rubbing.saved(g.world)).position)
			dragging=false
		elif BACK.has_point(at):key(g,KEY_ESCAPE)
		elif PIN.has_point(at):pin(g)
		elif not pinned and upper.has_point(at):
			grip=at-upper.position
			dragging=true
	elif e is InputEventMouseMotion and dragging:
		move_paper(g,at-grip-sheet(Rubbing.saved(g.world)).position)

func draw(view,g) -> void:
	var lower:=Rubbing.saved(g.world,"tide_shop_print")
	var upper:=Rubbing.saved(g.world)
	var base:=sheet(lower)
	var top:=sheet(upper)
	top.position+=displacement
	view.draw_texture_rect(RIVER,Rect2(0,-35,960,510),false)
	view.draw_rect(Rect2(0,0,960,540),Color("#34453c52"))
	for x:float in [36,806,912]:
		wood(view,Rect2(x,0,11,421))
	wood(view,Rect2(0,64,960,10))
	wood(view,Rect2(0,419,960,11))
	view.draw_rect(Rect2(0,0,960,63),Color("#26372ff0"))
	view.label_text(Vector2(62,43),"临窗叠拓",27,IVORY,true)
	view.label_text(Vector2(717,41),"桥东茶铺　·　后窗",17,Color("#ddceb0"),true)
	Art._paper_shadow(view,base)
	Art.impression(view,base,lower.slot,lower.mask)
	clip_at(view,base.position+Vector2(35,8))
	Art.impression(view,top,upper.slot,upper.mask,.54)
	view.draw_line(top.position+Vector2(1,4),top.position+Vector2(1,top.size.y-4),Color("#f4e4b4c9"),2,true)
	Art._turned_corner(view,top)
	if pinned:clip_at(view,top.end-Vector2(28,6))
	view.draw_rect(Rect2(0,430,960,110),Color("#253932"))
	view.label_text(Vector2(61,484),"‹  回茶柜",19,IVORY)
	var hint:=feedback
	if hint=="":
		var mark:=shared_trace(lower,upper)
		hint="拖动上层薄纸，让两道%s重合。"%mark if mark!="" else "透过两页薄纸，看看有没有共同的墨迹。"
	view.wrapped_text(Vector2(203,468),hint,485,18,IVORY,23)
	if not pinned:view.label_text(Vector2(204,520),"鼠标拖纸　/　方向键微移",15,Color("#c1c5b0"))
	view.draw_rect(PIN,Color("#dabd87"))
	view.center(PIN.get_center()+Vector2(0,7),"E　收好笺" if pinned else "E　夹住两张纸",18,Color("#303e34"),true)

static func wood(view,box:Rect2) -> void:
	view.draw_rect(box,Color("#523c2f"))
	view.draw_rect(box,Color("#83654c"),false,2)
	view.draw_line(box.position+Vector2(3,3),box.end-Vector2(3,3),Color("#987456"),1)

static func clip_at(view,at:Vector2) -> void:
	var jaw:=PackedVector2Array([at+Vector2(-10,-12),at+Vector2(9,-13),at+Vector2(7,13),at+Vector2(-7,15)])
	view.draw_colored_polygon(jaw,Color("#715039"))
	view.draw_line(jaw[0],jaw[1],GRAIN,3,true)
	view.draw_line(at+Vector2(-8,0),at+Vector2(8,-1),Color("#c6ab6e"),3,true)
