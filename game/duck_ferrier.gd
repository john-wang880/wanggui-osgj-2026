extends RefCounted

const ENTRY:=Rect2(355,15,151,34)
var wait:=.6
var windup:=0.

func available(g)->bool:
	return g.room=="street" and g.local_spots.has("boatwoman")

func button(v)->void:
	v.draw_rect(ENTRY,Color("#334d48ed"));v.center(ENTRY.get_center()+Vector2(0,5),"C　跟沈娘赛",15,v.CREAM)

func advance(g,match_:RefCounted,step:float)->void:
	var duck=match_.racers[1]
	if duck.finish>=0.:return
	if duck.held:
		windup-=step
		if windup<=0.:
			match_.stroke(g,1,duck.aim*lerpf(27.,125.,duck.charge))
			wait=1.05+.17*sin(duck.strokes*1.51)
		return
	wait-=step
	if wait>0.:return
	var goal:Vector2=match_.layout.center(duck.gates) if duck.gates<2 else g.duck_course.BERTH
	var dy:float=goal.y-(duck.pos.y+duck.speed.y*.75)
	if absf(dy)>21.:
		duck.aim=Vector2.DOWN if dy>0. else Vector2.UP
		windup=clampf((absf(dy)*.71-28.)/146.,.055,.48)
	elif duck.speed.x<24. and goal.x-duck.pos.x>72.:
		duck.aim=Vector2.RIGHT;windup=.065
	else:
		wait=.34;return
	duck.held=true;duck.charge=0.

func cue(match_:RefCounted)->String:
	var duck=match_.racers[1]
	if match_.stage=="ready":return "沈娘握好了竿，等你解绳。"
	if match_.stage=="done":return "沈娘把两只木鸭摆回了埠边。"
	if duck.finish>=0.:return "我在埠口等你。对准两块木板中间。"
	if not duck.held:return "看我的鸭头。竿收回来，水还会推它走。"
	if duck.aim==Vector2.RIGHT:return "门正对着了，往下游拨。"
	return "往上拨一竿，等它自己滑过去。" if duck.aim==Vector2.UP else "往下拨一竿，等它自己滑过去。"
