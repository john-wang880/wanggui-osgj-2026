extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Art := preload("res://town_chart_art.gd")
const Dialogue := preload("res://river_dialogue.gd")
const NIGHT := Color("#071c20")
const MILK := Color("#fff0d1")
const HONEY := Color("#ffdb91")
const JADE := Color("#b7e4cf")
var last_line := ""
var rows := PackedStringArray()

static func frame(v, title: String, back: Rect2, hover: Vector2) -> void:
	Ink.wash(v, Vector2(47,24), Vector2(296,89))
	Ink.heading(v, title, Vector2(151 if title.length()>6 else 135,43), MILK)
	Ink.wash(v, back.get_center(), Vector2(144,52))
	Ink.action(v, back, "Esc", "回桌边", back.has_point(hover), JADE)
	Art.mist(v, Rect2(0,432,960,49), Color(NIGHT,0), Color(NIGHT,.96))
	Art.mist(v, Rect2(0,481,960,59), Color(NIGHT,.96), NIGHT)

func text(v, line: String, hint: String) -> void:
	if last_line != line:
		last_line = line
		rows = Dialogue.spoken_rows(v,line,"",904,18)
	for i in rows.size():
		v.label_text(Vector2(30,489-(rows.size()-1-i)*22),rows[i],18,MILK,true)
	v.label_text(Vector2(31,522),hint,16,JADE)

static func rim(v, at: Vector2, size: Vector2, hot: bool) -> void:
	var curve := PackedVector2Array()
	for i in 21:
		var angle := PI*(.1+.04*i)
		curve.append(at+Vector2(cos(angle),sin(angle))*size)
	v.draw_polyline(curve,Color("#3c251bcc"),4.0,true)
	v.draw_polyline(curve,HONEY if hot else Color("#fff5daae"),2.2 if hot else 1.3,true)
	if hot:
		Ink.drop(v,curve[10],NIGHT,6)
		Ink.drop(v,curve[10],HONEY,4)

func draw(v,g,s) -> void:
	var done: bool = s.next_seat(g.world)<0
	var serving: bool = s.held>=0
	var seat: int = s.hit(s.tip,true) if s.carried else s.focus
	for i in s.FAMILY.size():
		var dish: int = s.portion(g.world,i)
		var bowl: Vector2 = s.screen_point(s.BOWL_AT[i])
		if g.notes.has("osmanthus_home"):
			for petal in [Vector2(-4,-2),Vector2(3,1),Vector2(0,-4)]:
				v.draw_circle(bowl+petal,1.7,Color("#e9b749"),true,-1,true)
		if dish>=0:
			g.returned_bite.draw_food(v,dish,bowl+Vector2(2,-3),22.)
		elif serving:
			rim(v,bowl+Vector2(0,4),s.BOWL_REACH[i]*Vector2(.83,1.05),i==seat)
	if not done:
		var point: Vector2 = s.tip if s.carried else s.screen_point(s.BOWL_AT[s.focus] if serving else s.DISH_AT[s.focus])
		if not serving:
			rim(v,point,s.DISH_REACH[s.focus]*Vector2(.76,.86),true)
		g.returned_bite.sticks(v,point+Vector2(75,-81),point,2.5)
		if serving:g.returned_bite.draw_food(v,s.held,point,26.)
	frame(v,"桌上的第一筷",s.BACK,s.hover)
	var line: String = s.words
	var hint := "E  回桌边"
	if done:
		if line.is_empty():line="一家人都动了筷子。"
	elif serving:
		var dish: String = s.dish_name(g.world,s.held)
		if seat<0:line="筷子上还夹着"+dish+"。"
		elif s.portion(g.world,seat)>=0:line=s.FAMILY[seat]+"已经接过一筷了。剩下的先给旁边的人。"
		else:line="把"+dish+"夹给"+s.FAMILY[seat]+"。"
		hint="拖到碗里松手" if s.carried else "点碗放下　·　← →  选碗　 E  放下　 R  换菜"
	else:
		if line.is_empty():line="娘把菜盘往桌心送了送。"
		hint=s.dish_name(g.world,s.focus)+"　·　拖到碗里　　← →  选菜　 E  夹起"
	text(v,line,hint)
	if not serving:
		for i in 2:
			if g.returned_bite.eligible(g,i):
				Ink.action(v,s.OFFERS[i],str(i+1),"接"+s.FAMILY[i]+"的菜",s.OFFERS[i].has_point(s.hover),HONEY)
