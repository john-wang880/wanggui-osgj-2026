extends RefCounted

const BEATS:=[0.45,0.81,1.72]
const TAP:=preload("res://assets/knock.wav")
const REPLY:=preload("res://assets/pin_bump.wav")
const REPLAY:=Rect2(589,470,140,43)
const BACK:=Rect2(763,470,148,43)
const HAND:=Rect2(591,417,319,45)
const IVORY:=Color("#f3e9d0")
const AMBER:=Color("#ebc281")
var elapsed:=0.0
var heard:=0
var phase:="listen"
var taps:=PackedFloat64Array()
var glow:=0.0
var words:=""

func open(g)->void:
	g.moving=false
	g.screen="ferry_knock"
	replay()

func replay()->void:
	elapsed=0
	heard=0
	phase="listen"
	taps.clear()
	glow=0
	words="水边有人拿桨柄敲船舷。先听这一遍。"

func advance(g,dt:float)->void:
	elapsed+=dt
	glow=maxf(0,glow-dt)
	if phase=="listen":
		while heard<BEATS.size() and elapsed>=BEATS[heard]:
			heard+=1
			glow=.28
			g.play_foley(REPLY)
		if heard==3 and elapsed>BEATS[-1]+.36:
			phase="answer"
			words="轮到我了。照她的间隔，敲三下。"
	g.renderer.queue_redraw()

func knock(g)->void:
	if phase not in ["answer","retry"]:return
	if phase=="retry":
		taps.clear()
		phase="answer"
		words="再试一回。"
	if not taps.is_empty() and elapsed-taps[-1]<.08:return
	taps.append(elapsed)
	glow=.26
	g.play_foley(TAP)
	if taps.size()!=3:return
	var first:=taps[1]-taps[0]
	var second:=taps[2]-taps[1]
	if first<=1.2 and second>=maxf(.38,first*1.55):
		phase="done"
		words=response(g)
		if not g.told.get("ferry_knock",false):
			g.told["ferry_knock"]=true
			g.persist()
	else:
		phase="retry"
		words="前两下靠得近，第三下隔了一会儿。再敲，或听她重来。"

static func response(g)->String:
	if g.world.get("rescued",false):return "沈娘：「听见啦！告诉你爹，今晚不必再下河。」"
	if g.world.lamp:return "沈娘：「听见啦！把那盏灯带到南阶，我替你认认。」"
	return "沈娘：「听见啦！下南阶看看，有盏灯搁在水里！」"

func key(g,k:Key)->void:
	match k:
		KEY_R:replay()
		KEY_Q,KEY_ESCAPE:g.screen="walk"
		KEY_SPACE,KEY_E,KEY_ENTER:
			if phase=="done":g.screen="walk"
			else:knock(g)

func board_at(g)->Vector2:
	return (g.local_spots.ferry_board.p+Vector2(3,-51)-g.cam)*g.zoom_factor

func click(g,at:Vector2)->void:
	if BACK.has_point(at):g.screen="walk"
	elif REPLAY.has_point(at):replay()
	elif HAND.has_point(at) or at.distance_to(board_at(g))<=44:key(g,KEY_E)

func draw(v,g)->void:
	var board:=board_at(g)
	var boat:Vector2=(g.local_spots.boatwoman.p-g.cam-Vector2(0,58))*g.zoom_factor
	var from_boat:=phase=="listen"
	var origin:=boat if from_boat else board
	if glow>0:
		var strength:=clampf(glow/.28,0,1)
		for i in 2:
			var r:=14.0+(1-strength)*36+i*9
			v.draw_arc(origin,r,-2.2,-.94,25,Color(IVORY,strength*(1-.25*i)),2.3,true)
	if phase in ["answer","retry"]:
		v.draw_arc(board,14,0,TAU,30,Color("#5c4f38"),3,true)
		v.draw_arc(board,14,0,TAU,30,AMBER,1.4,true)
	var paper:=Rect2(572,226,359,292)
	var ink:=Color("#34453b")
	v.draw_rect(Rect2(paper.position+Vector2(3,4),paper.size),Color("#27382b6b"))
	v.draw_rect(paper,Color("#efe5cdec"))
	v.draw_line(Vector2(594,277),Vector2(909,277),Color("#ac9a75"),1)
	v.label_text(Vector2(595,263),"隔水应声",26,ink,true)
	v.wrapped_text(Vector2(597,305),words,311,18,ink,26)
	v.draw_line(Vector2(598,385),Vector2(899,385),Color("#bbaa854d"),1)
	var last:=BEATS[0]
	for i in heard:
		var p:=Vector2(606+(BEATS[i]-last)*154,378)
		v.draw_line(p+Vector2(-2,5),p+Vector2(1,-7),Color("#8a572d"),3.1,true)
	if not taps.is_empty():
		for t in taps:
			var x:=606+minf(t-taps[0],1.86)*154
			v.draw_circle(Vector2(x,396),3,Color("#43655e"),true,-1,true)
	var verb:="点木牌 / 空格　敲一下"
	if phase=="listen":verb="听船舷上的声音"
	elif phase=="done":verb="E　应过了，起身"
	if phase!="listen":v.draw_rect(HAND,Color("#d2bc90"))
	v.label_text(Vector2(605,445),verb,17,ink,true)
	v.label_text(Vector2(600,498),"R　再听",16,ink)
	v.label_text(Vector2(788,498),"Esc　起身",16,ink)
