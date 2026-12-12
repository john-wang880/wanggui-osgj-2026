extends RefCounted

# The scrap can be seen before meeting anyone or finding a ticket.
const Print:=preload("res://watermark_ink.gd")
const STACK:=Rect2(616,164,83,52)
const KEEP:=Rect2(504,482,178,45)
const VISIT:=Rect2(709,482,220,45)
const LEAVE:=Rect2(825,17,119,40)
const RUSTLE:=preload("res://assets/paper_rustle.wav")
var slant:=0.
var rest:=0.
var down:=Vector2.INF
var moved:=false
var warned:=false

func open(g)->void:
	slant=0.
	down=Vector2.INF
	warned=false
	g.screen="paper"

func can_keep(g)->bool:
	return g.notes.has("watermark") and not g.notes.has("paper_boat") and not g.world.get("kept_paper",false)

func visit(g)->bool:
	return g.notes.has("watermark") and not g.notes.has("paper_boat") and g.room=="mill" and g.local_spots.has("douzi")

func keep(g,walk:bool)->void:
	if walk and not visit(g):return
	if can_keep(g):
		g.world["kept_paper"]=true
		g.play_foley(RUSTLE)
		g.persist()
	elif not (walk and g.world.get("kept_paper",false)):
		warned=not g.notes.has("watermark")
		return
	g.screen="walk"
	g.alert("把裁剩的一角鱼纹纸收进袖口。")
	if walk:g.scene_walk.visit(g,"douzi")

func cancel()->void:
	if down.is_finite():slant=rest
	down=Vector2.INF

func settle(g)->void:
	warned=false
	if absf(slant)>=.87:
		slant=signf(slant)
		if not g.notes.has("watermark"):
			g.fact("watermark")
			g.persist()
	g.play_foley(RUSTLE)

func tip(g,dir:int)->void:
	slant=clampf(slant+dir*.5,-1.,1.)
	settle(g)

func key(g,k:Key)->void:
	if down.is_finite():
		if k in [KEY_ESCAPE,KEY_Q,KEY_R]:cancel()
		return
	match k:
		KEY_A,KEY_LEFT:tip(g,-1)
		KEY_D,KEY_RIGHT:tip(g,1)
		KEY_ENTER,KEY_E,KEY_SPACE:keep(g,false)
		KEY_O:keep(g,true)
		KEY_ESCAPE,KEY_Q,KEY_R:g.screen="walk"

func tilt(at:Vector2)->void:
	if absf(at.x-down.x)>5.:moved=true
	if moved:slant=clampf(rest+(at.x-down.x)/154.,-1.,1.)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if down.is_finite():tilt(p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if LEAVE.has_point(p):g.screen="walk";return
		if KEEP.has_point(p) and can_keep(g):keep(g,false);return
		if VISIT.has_point(p):keep(g,true);return
		if Geometry2D.is_point_in_polygon(p,Print.outline(slant)):
			down=p
			moved=false
			warned=false
			rest=slant
	elif down.is_finite():
		tilt(p)
		down=Vector2.INF
		if moved:settle(g)
		else:tip(g,-1 if p.x<Print.CENTER.x else 1)

func hint(g)->String:
	if warned:return "再斜过来些，看看纸里究竟藏着什么。"
	if absf(slant)>=.87:
		if down.is_finite():return "看见鱼眼了。稳住，松手。"
		if g.notes.has("paper_boat"):return "豆子折的那条船上，也有这么一尾。"
		if g.notes.has("ticket_fibre"):return "原来渡条里那一小截，是这尾鱼的尾巴。"
		return "帘丝里藏着一尾鱼。拿给豆子，他准喜欢。"
	if absf(slant)>.45:return "鱼尾巴？再往右斜一点。" if slant>0. else "这一点圆圆的，像只眼睛。再往左斜一点。"
	if absf(slant)>.24:return "先透出来几根细丝。再往这边斜一点。"
	return "朝窗外举起这张薄纸。两边的光不一样。"
