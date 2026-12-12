extends RefCounted

const Hud:=preload("res://hud_ink.gd")
const Ink:=Hud.Ink
const Light:=Hud.Light
const SILK:=Color("#ffcb7a")
const PALE:=Color("#fff2cf")

static func eyes(v,m) -> void:
	var hand=m.hand
	for i in m.CELLS.size():
		var at:Vector2=m.node(m.CELLS[i])
		var hot:bool=m.focus==i if m.by_key else hand.at.distance_to(at)<31
		if hot and m.stitches.size()<3:
			Ink.ring(v,at,PALE)
		elif hand.eligible(m,i):
			Light.wash(v,at,Vector2(37,37),0,Color("#ffd16b99"))
			Ink.drop(v,at,Color("#714622"),7)
			Ink.drop(v,at,PALE,5)
		elif i in m.stitches:
			Light.wash(v,at,Vector2(21,21),0,Color("#ff713072"))
			m.knot(v,at,Color("#e75935"))

static func shuttle(v,m) -> void:
	var hand=m.hand
	var box:Rect2=m.shuttle_box()
	var point:Vector2=hand.at if hand.sewing else box.position+Vector2(0,10)
	# Hold the tail off the mend so the sag and the last knot stay visible.
	var angle:=lerpf(PI-.36,.36,smoothstep(350.,570.,point.x)) if hand.sewing else 0.
	var shaft:=Vector2.from_angle(angle)
	var eye:=point+shaft*37
	if not m.stitches.is_empty():
		var anchor:Vector2=m.node(m.CELLS[m.stitches.back()])
		var slack:float=minf(eye.distance_to(anchor)*.18,42-m.tension*5)
		# When finishing on the left, let the spare line hang below
		# the patch instead of crossing the two strands being compared.
		var drift:=0.
		if not hand.sewing and anchor.x<440:
			drift=-(eye.x-anchor.x)*.42
			slack+=38
		m.strand(v,anchor,eye,slack,m.RED,drift)
	var glow:bool=hand.sewing or hand.winding or box.grow(14).has_point(hand.at)
	if glow or m.stitches.is_empty():
		Light.wash(v,point+shaft*75,Vector2(135,45),angle,Color("#ffc65c91") if glow else Color("#ffcb734a"))
	var face:=Rect2(Vector2(0,-10),box.size)
	for shadow in [true,false]:
		v.draw_set_transform(point+(Vector2(3,6) if shadow else Vector2.ZERO),angle)
		v.draw_texture_rect(m.SHUTTLE,face,false,Color("#13242298") if shadow else Color.WHITE)
	v.draw_set_transform(Vector2.ZERO)
	if hand.sewing:Ink.drop(v,point,PALE,4)

static func words(m,done:bool) -> String:
	if done:return "两指把网一撑，新补的一眼和旁边的一样宽。"
	if m.hint!="":return m.hint
	match m.stitches.size():
		0:return "拎起木梭，把朱线系在起毛的断头上。"
		1:return "邻眼有多宽，这一眼也该有多宽。兜过下面一个旧结。"
		2:return "把梭子穿回另一处断头。"
		_:
			if m.tension<3:return "余线垂着。把梭子往外抽，照着邻眼的弧度收紧。"
			if m.tension>4:return "旁边的结都歪了，松一点。"
			return "朱线绷得正好。比一比网眼的宽窄，再收结。"

static func draw(v,m,done:bool) -> void:
	var p:Vector2=m.hand.at
	if not done:
		eyes(v,m)
		shuttle(v,m)
	Hud.heading(v,214,true)
	v.label_text(Vector2(25,29),"南  堤",14,SILK,true)
	Hud.underline(v,Vector2(86,24),82)
	v.label_text(Vector2(23,61),"晒网架",25,PALE,true)
	Ink.wash(v,Vector2(904,26),Vector2(140,59),.86)
	Ink.action(v,m.EXIT,"Esc","起身",m.EXIT.has_point(p),PALE)
	Ink.wash(v,Vector2(246,498),Vector2(615,104),.94)
	v.label_text(Vector2(26,473),words(m,done),19,PALE,true)
	Hud.underline(v,Vector2(33,487),290)
	var hint:="朱线会留在这张网上。"
	if not done:
		if m.stitches.size()<3:
			hint="拖梭或点结穿线    ·    ← → 选结    E 穿线"
			if m.hand.sewing:hint="松手停针，按住最后一个结继续穿。"
			if m.stitches.size()==2 and m.hand.sewing:hint="划回起针的地方，可以退回上一针。"
		else:hint="松手放下木梭    ·    ← → 微调    E 收结" if m.hand.sewing else "左右拖梭收放    ·    ← → 微调    E 收结"
	v.label_text(Vector2(26,515),hint,15,Hud.REED)
	if not done and not m.stitches.is_empty():
		Ink.wash(v,Vector2(826,504),Vector2(250,67),.86)
		Ink.action(v,m.UNDO,"R","退一针",m.UNDO.has_point(p),PALE)
	if done or m.stitches.size()==3:
		var box:Rect2=m.TIE
		var tint:=Color("#ffdb97") if box.has_point(p) else Color("#f5daa4")
		v.draw_texture_rect(v.g.wayslip.PAPER,box.grow(3),false,tint)
		v.center(box.get_center()+Vector2(0,6),"起身" if done else "收结",17,Color("#43271e"),true)
