extends RefCounted

# Two lines can be held side by side. A thought is a question or an
# observation, never a fact about the journey until the player commits.
const LINES := {
	"west": [
		[0,"落雨前出去的。"], [0,"他说西渡还有客。"],
		[1,"刚才这湾水一兜，就把那木托兜住了。"], [1,"绳子还没系回来。"]
	],
	"east": [
		[1,"绳子还没系回来。"], [1,"刚才这湾水一兜，就把那木托兜住了。"],
		[2,"我听见两下响，没瞧见人。"], [2,"就是墙脚吐出来的刨花。"]
	]
}
# A bit per line. Pairing in either order should prompt the same thought.
const THOUGHTS := {
	"west": {
		3:"娘见他出了门。后来的事，娘也只是听爹说的。",
		5:"爹出了门，木托漂到了西渡。中间呢？",
		6:"爹说要接客。沈娘只捞着了木托。",
		9:"娘看着他出去，沈娘守着那根空桩。",
		10:"说起西渡，就一定从那儿走了么？",
		12:"木托在水里，缆绳没回来。沈娘看见过爹吗？"
	},
	"east": {
		3:"绳子和木托都在说西渡。桥东呢？",
		5:"没系缆，响了两声。就能认出是爹吗？",
		6:"沈娘在西渡。桥东的声响，还得问茶伯。",
		9:"西渡空着一根桩，桥东的刨花又是谁留下的？",
		10:"一边是木托，一边是刨花。能断定来自同一条船吗？",
		12:"响声是听来的。茶伯眼里有刨花，没人影。"
	}
}
var marked: Array[int] = []
var hover := -1
var held := -1
var doubt := ""

func cancel() -> void:
	held = -1
	hover = -1

func clear() -> void:
	marked.clear()
	doubt = ""
	cancel()

func begin(i:int) -> void:
	held = i
	hover = i

# Releasing in the margin leaves the previous notes intact. Only the
# second endpoint commits the thread, even if either end was marked.
func release(g, point:Vector2) -> void:
	if held < 0:return
	var start := held
	held = -1
	hover = at(point)
	if hover < 0:return
	if hover == start:
		circle(g,start)
		return
	marked.assign([start,hover])
	doubt = ""
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func clip(i: int) -> Rect2:
	return Rect2(126+360*floori(i/2.),155+47*(i%2),348,46)

func at(point: Vector2) -> int:
	for i in 4:
		if clip(i).has_point(point): return i
	return -1

func circle(g, i: int) -> void:
	doubt = ""
	if marked.has(i):
		marked.erase(i)
	else:
		if marked.size()==2: marked.pop_front()
		marked.append(i)
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func thought(question: String) -> String:
	if held >= 0:
		if hover >= 0 and held != hover: return THOUGHTS[question][(1<<held)|(1<<hover)]
		return "把朱线牵到另一句话上。"
	if not doubt.is_empty():return doubt
	if marked.is_empty(): return "从一句话拖到另一句，或逐句点选。"
	if marked.size()==1: return "再找一句，跟这句话摆在一块儿。"
	return THOUGHTS[question][(1<<marked[0])|(1<<marked[1])]

const PAGE := Rect2(84,14,792,512)
const BACK := Rect2(699,449,140,44)
const PAPER := preload("res://assets/route_paper.webp")
const TEAL := Color("#28433d")
const INK := Color("#372d26")
const RUST := Color("#9a3825")
const MUTED := Color("#675a47")
const LINE := Color("#76532f64")

func heading(v,page,i:int) -> void:
	var who:int=LINES[page.question][i][0]
	var face := clip(i).position+Vector2(134,-32)
	page.PORTRAITS.paint(v,page.PEOPLE[who],Rect2(face-Vector2(26,26),Vector2(52,52)),true)
	v.draw_arc(face,27,0,TAU,48,TEAL,1.5,true)
	v.draw_arc(face,30,.28,4.8,42,LINE,1.,true)
	v.label_text(face+Vector2(43,7),page.NAMES[who],21,TEAL,true)

func excerpt(v,page,i:int) -> void:
	var box := clip(i)
	var words: String = LINES[page.question][i][1]
	var active := (held==i or hover==i) if held>=0 else marked.has(i)
	var color := RUST if active else TEAL
	var size:=17 if words.length()>14 else 18
	var width:float=v.SANS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var key := box.get_center()-Vector2(width*.5+13,0)
	if hover==i or active:
		v.Hud.Ink.Light.wash(v,box.get_center(),Vector2(180,27),0.,Color(color,.13))
	v.draw_circle(key,10.5,color,true,-1,true)
	v.center(key+Vector2(0,5),str(i+1),14,Color("#fff1ce"),true)
	v.label_text(key+Vector2(20,6),words,size,RUST if active else INK)
	if active:
		var stroke:=PackedVector2Array()
		for n in 57:
			var t:float=-.2+n*(TAU+.4)/56.
			var x:float=(width*.5+31)*cos(t)
			stroke.append(box.get_center()+Vector2(x,19*sin(t)-.018*x+.9*cos(3*t)))
		v.draw_polyline(stroke,RUST,1.5,true)
	elif hover==i:
		var start := key+Vector2(20,13)
		v.draw_colored_polygon(PackedVector2Array([start,start+Vector2(1,2.8),start+Vector2(width,0),start+Vector2(width-3,-1)]),color)

func knot(v,page,i:int) -> Vector2:
	var words:String=LINES[page.question][i][1]
	var size:=17 if words.length()>14 else 18
	var radius:float=v.SANS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5+31
	var x:=radius if i<2 else -radius
	return clip(i).get_center()+Vector2(x,-.018*x+.9*signf(x))

func thread(v,page) -> void:
	var first := held
	var last := hover
	if first < 0:
		if marked.size()!=2:return
		first=marked[0]
		last=marked[1]
	if first==last:return
	var a:=knot(v,page,first)
	var b:Vector2=knot(v,page,last) if last>=0 else page.finger
	var left:=Vector2(480,a.y+8)
	var right:=Vector2(480,b.y+8)
	if last<0:
		right=a.lerp(b,.65)+Vector2(0,16)
	elif (first<2)==(last<2):
		# One speaker: turn in the gutter instead of crossing the other line.
		left.y=a.y
		right.y=b.y
	var points:=PackedVector2Array()
	for i in 33:points.append(a.bezier_interpolate(left,right,b,i/32.))
	v.draw_polyline(points,RUST,1.65,true)
	for point in [a,b]:
		v.draw_circle(point,4.2,RUST,true,-1,true)
		v.draw_circle(point,2.,Color("#ffdaa0"),true,-1,true)

func draw(v,page) -> void:
	v.draw_texture_rect(page.SHEET,Rect2(-8,-58,976,656),false,Color("#577975"))
	v.draw_rect(Rect2(0,0,960,540),Color("#07181ba8"))
	v.draw_texture_rect(PAPER,Rect2(PAGE.position+Vector2(7,10),PAGE.size),false,Color("#040e0ea3"))
	v.draw_texture_rect(PAPER,PAGE,false)
	v.center(Vector2(480,70),"爹从西渡上船了吗？" if page.question=="west" else "茶伯在桥东看见了什么？",26,TEAL,true)
	for side in [-1,1]:
		var left := Vector2(480+side*169,65)
		v.draw_line(left,left+Vector2(side*105,0),LINE,1.2,true)
		v.Hud.Ink.drop(v,left,RUST,4.4)
	v.draw_line(Vector2(480,116),Vector2(480,236),LINE,1.,true)
	heading(v,page,0)
	heading(v,page,2)
	for i in 4: excerpt(v,page,i)
	thread(v,page)
	v.center(Vector2(480,290),thought(page.question),19,RUST,true)
	v.draw_line(Vector2(172,311),Vector2(788,311),LINE,1.,true)
	var choices:Array=page.answers()
	for i in 2:
		var box:Rect2=page.ANSWERS[i]
		var hot:bool=i==page.reply
		if hot:
			v.draw_texture_rect(v.g.piling.PAPER,box,false,TEAL)
			v.wick_cursor(box.position+Vector2(37,26))
		v.center(box.get_center()+Vector2(0,7),choices[i],20,Color("#ffe1a1") if hot else INK,true)
	v.label_text(Vector2(138,478),"1 – 4  圈原话　 ↑ ↓  选结论　 E  落笔",16,MUTED)
	page.Walk.footer(v,page)
	v.center(BACK.get_center()+Vector2(0,6),"Esc  回图上",16,TEAL,true)
