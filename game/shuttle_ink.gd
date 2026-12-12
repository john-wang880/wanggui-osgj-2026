extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const PAPER:=Color("#fff2d8")
const GOLD:=Color("#ffda91")
const JADE:=Color("#9ff9d1")
const DARK:=Color("#112a28f4")

static func sight(v,j,w:Dictionary)->void:
	if j.on_target(w):
		var at:=Vector2(j.RINGS[w.goal],j.GROUND)
		Ink.Light.wash(v,at,Vector2(83,24),0,Color("#ffdf84ac"))
		for dir in [-1.,1.]:
			var spark:=at+Vector2(dir*54.,0)
			Ink.drop(v,spark,DARK,8.)
			Ink.drop(v,spark,GOLD,6.)
		if w.phase=="air":
			var x:float=w.x+w.vx*j.flight_left(w)
			Ink.drop(v,Vector2(x,j.GROUND),DARK,7.)
			Ink.drop(v,Vector2(x,j.GROUND),PAPER,5.)
		else:
			Ink.wash(v,at-Vector2(0,68),Vector2(68,31),.93)
			v.center(at-Vector2(0,62),"进圈了",18,GOLD,true)
		return
	if w.phase!="air" or not j.step.receiving(j,w):return
	var at:=Vector2(w.x,j.GROUND-w.h-4.)
	var armed:bool=j.step.holding()
	var dir:int=j.step.side if armed else w.face
	var ready:bool=j.step.ready(j,w,dir)
	if not armed and not ready:return
	if ready:
		Ink.Light.wash(v,at,Vector2(43,43),0,Color("#65faba70"))
		Ink.ring(v,at,JADE)
		var label:=at+Vector2(-62 if at.x>480 else 62,-50)
		Ink.wash(v,label,Vector2(62,28),.89)
		v.center(label+Vector2(0,6),"松手" if armed else "抬脚",17,JADE,true)
	else:
		var tip:=at+Vector2(0,-50)
		Ink.drop(v,tip,DARK,8.)
		Ink.drop(v,tip,GOLD,6.)
	var ground:=Vector2(w.x,j.GROUND+2)
	var ink:=JADE if ready else GOLD
	for side in [-1,1]:
		var p:=ground+Vector2(18*side,0)
		Ink.drop(v,p,DARK,5.)
		Ink.drop(v,p,ink,3.5)

static func caption(j,w:Dictionary)->String:
	if j.on_target(w) and w.phase=="air":
		return "快进圈了，先按住，等它落地。" if j.step.holding() else "快进圈了，收脚等它落地。"
	if j.step.holding():
		if not j.step.receiving(j,w):return "等娘踢回来，再看毽子上的青圈。"
		if j.step.ready(j,w,j.step.side):return "松手，踢出去！"
		return "追着影子跑，青圈亮起时松手。"
	if w.phase=="hand":
		if j.duet:return "按住 L 抛给娘，青圈亮起时松手。"
		return "按住 %s 抛毽，青圈亮起时松手。"%("L" if w.goal==1 else "J")
	if j.hint!="":return j.hint
	if w.phase=="ground":return "点地上的花毽，拾起来接着玩。"
	return "按住追毽，瞄准粉圈再松手。" if not j.duet else "朝着娘，再送一脚。"

static func draw(v,g,j,w:Dictionary)->void:
	sight(v,j,w)
	var best:=int(g.world.get("shuttle_duet_best" if j.duet else "shuttle_best",0))
	var count:int=w.passes if j.duet else w.count
	Ink.wash(v,Vector2(73,12),Vector2(245,108),.91)
	Ink.drop(v,Vector2(27,31),GOLD,8.)
	v.label_text(Vector2(44,39),"和娘对踢" if j.duet else "门前踢毽",22,PAPER,true)
	v.label_text(Vector2(164,37),("接回 %d" if j.duet else "连踢 %d")%count,17,GOLD,true)
	var note:="往娘那边踢" if j.duet else ("踢进右边的粉圈" if w.goal==1 else "踢进左边的粉圈")
	if best>0:note+="    ·    最多 %d 次"%best
	v.label_text(Vector2(28,66),note,15,PAPER,true)
	Ink.wash(v,Vector2(919,19),Vector2(151,74),.9)
	Ink.action(v,j.EXIT,"Esc","回水街",false,PAPER)
	Ink.wash(v,Vector2(470,567),Vector2(935,143),.97)
	var text:=caption(j,w)
	v.label_text(Vector2(27,492),text,17,PAPER,true)
	v.label_text(Vector2(27,520),"← →  挪步      ·      点按踢毽，长按追落点",14,Color("#c8dece"),true)
	if w.phase=="ground":
		Ink.action(v,j.RIGHT,"E","拾起花毽",true,GOLD)
		return
	for i in 2:
		var box:Rect2=[j.LEFT,j.RIGHT][i]
		var active:bool=j.step.holding() and j.step.side==i*2-1
		var aimed:bool=i==(1 if j.duet else w.goal)
		var label:String=["往左踢","往右踢"][i]
		var tint:=GOLD if aimed else PAPER
		if w.phase=="hand":label=["朝左抛起","朝右抛起"][i]
		if active and j.on_target(w):
			label="按住等落地"
		elif active:
			var ready:bool=j.step.ready(j,w,j.step.side)
			label="松手踢" if ready else "追毽中"
			if ready:tint=JADE
			v.draw_line(box.position+Vector2(9,39),box.position+Vector2(104,39),tint,1.,true)
		Ink.action(v,box,"J" if i==0 else "L",label,active,tint)
