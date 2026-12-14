extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const BUTTON:=Rect2(258,18,164,40)
const WEST:=Rect2(246,241,214,36)
const NOTE:="ring_answer"
const RED:=Color("#ff9572")
const GOLD:=Color("#ffd475")
var stage:=0
var wrong:=false

func reset()->void:
	stage=0
	wrong=false

func offered(g,d)->bool:
	return d.hand.is_empty() and not d.shoulder and not d.wind and d.silk.tied(g) \
		and g.notes.has("paired_thread") and g.mother_walk.hand.joined(g)

func gold(g)->int:
	return 1 if g.world.get("thread_right",false) else -1

func invite(g,d)->void:
	if not offered(g,d):return
	stage=1
	wrong=false
	# Ma's own thread is on the opposite side from the player's first stitch.
	d.silk.tug.stop()
	d.silk.tug.swing=gold(g)*.6
	d.silk.tug.age=0.

func answer(g,d,side:int)->void:
	if not offered(g,d) or stage not in [1,2]:return
	if side!=0 and side!=gold(g):
		wrong=true
		return
	wrong=false
	stage+=1
	if stage==3 and not g.notes.has(NOTE):
		g.fact(NOTE)
		g.persist()

func can_listen(g,d)->bool:
	return stage==3 and offered(g,d) and not g.world.lamp and not g.world.get("landing_in_net",false)

func listen(g,d)->void:
	if not can_listen(g,d):return
	d.leave(g)
	# Put the drawing away for this walk. P still restores the same side
	# and the same unfinished stamps on returning to the paper.
	if g.wayslip.has_paper(g) and g.wayslip.opened(g):g.wayslip.fold(g)
	g.chart_index=g.Guide.choices(g).find("west")
	g.pin_selection()
	if g.hero.distance_squared_to(g.local_spots.exit.p)<g.REACH_SQUARED:g.chosen_spot="exit"
	g.alert("到西渡的低木阶上，听听船篷。",3.)

func draw(v,g,d,tug)->void:
	if not offered(g,d):return
	Ink.wash(v,BUTTON.get_center(),Vector2(110,32),.87)
	var label:="喊娘来敲" if stage==0 else ("再敲一回" if stage==3 else "再听一下")
	Ink.action(v,BUTTON,"U",label,false,RED)
	if stage==0:return
	var center:=Vector2(353,229)
	var line:="娘拨了拨红线。「记得在船上，怎么应爹吗？」"
	var action:="牵金线，答两下"
	if wrong:
		line="娘笑了。「这头红的，是娘缝的呀。」"
		action="试试另一边"
	elif stage==2:
		line="娘竖起一根手指，等着。"
		action="还差一声"
	elif stage==3:
		line="「嘘，外头人还当咱家落雨呢。」"
		action="两只燕子挨在了一起。"
	Ink.wash(v,center,Vector2(302,89),.95)
	v.center(center+Vector2(0,-7),line,18,Color("#fff0ce"),true)
	if can_listen(g,d):
		Ink.action(v,WEST,"T","去西渡听船篷",false,Ink.GREEN)
	else:v.center(center+Vector2(0,24),action,16,Ink.GREEN,true)
	for i in 3:
		var dot:=center+Vector2(-33+i*29+(9 if i else 0),-39)
		if i<stage:Ink.drop(v,dot,RED if i==0 else GOLD,7.)
		else:v.draw_arc(dot,4.6,0,TAU,22,GOLD,1.3,true)
	if stage<3:
		var p:Vector2=tug.knot(d)+Vector2(22*gold(g),33).rotated(tug.tilt(d))
		v.draw_arc(p,15.,0,TAU,28,Color("#543a29"),3.6,true)
		v.draw_arc(p,15.,0,TAU,28,GOLD,1.45,true)
