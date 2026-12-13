extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const CREAM:=Color("#fff5db")
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const REACH:=25.
const DURATION:=.39
var finger:=Vector2.INF
var anchor:=Vector2.INF
var scooping:=false
var jumps:Array[Dictionary]=[]
var glint:=0.

func release()->void:
	anchor=Vector2.INF
	finger=Vector2.INF
	scooping=false

func reset()->void:
	release()
	jumps.clear()
	glint=0.

func tick(dt:float)->void:
	glint=fposmod(glint+dt,TAU)
	for i in range(jumps.size()-1,-1,-1):
		jumps[i].age+=dt
		if jumps[i].age>=DURATION:jumps.remove_at(i)

func take(g,p,i:int)->void:
	if p.marks[i]!=p.STONE:return
	p.collect(g,i)
	jumps.append({"from":p.ground(i),"age":0.,"slot":p.stock(g.world)-1})
	p.reply="一粒一粒，扫进帕里。"

# Check the entire segment. Fast strokes can cross several seeds between events.
func stroke(g,p,a:Vector2,b:Vector2)->void:
	var count:=jumps.size()
	for i in p.marks.size():
		if p.marks[i]!=p.STONE:continue
		var seed:Vector2=p.ground(i)
		var hit:=a if a==b else Geometry2D.get_closest_point_to_segment(seed,a,b)
		if hit.distance_squared_to(seed)<=REACH*REACH:take(g,p,i)
	if jumps.size()>count:g.play_foley(RUSTLE)

func drag(g,p,at:Vector2)->void:
	if absf(at.y-p.GROUND)>38.:
		anchor=Vector2.INF
		return
	stroke(g,p,anchor if anchor.is_finite() else at,at)
	anchor=at

func place(p,i:int)->Vector2:
	return Vector2(p.cloth+(i%3-1)*14+sin(i)*4,360+floori(i/3.)*9)

func contents(v,g,p)->void:
	var total:int=p.stock(g.world)
	for slot in total:
		var end:=place(p,slot)
		var pos:=end
		var angle:=slot*2.1
		for jump in jumps:
			if slot!=jump.slot:continue
			var t:=clampf(float(jump.age)/DURATION,0.,1.)
			pos=jump.from.lerp(end,t)-Vector2(0,252*t*(1.-t))
			angle+=t*TAU
			Light.wash(v,pos,Vector2(20,20),0,Color("#ffe67592"))
			break
		p.draw_seed(v,pos,angle,4.7)

func on_stone(v,p,i:int)->void:
	var at:Vector2=p.ground(i)
	var near:=finger.distance_squared_to(at)<=REACH*REACH or (scooping and absf(at.x-p.cloth)<REACH)
	Light.wash(v,at+Vector2(1,4),Vector2(14,4),0,Color("#2a1a0ec9"))
	Light.wash(v,at,Vector2(16,13),0,Color("#ffed9e92"))
	if near:
		Ink.ring(v,at,Ink.HONEY)
	else:
		var strength:=maxf(0.,cos(glint*3.+i*1.8))
		Ink.drop(v,at-Vector2(0,12+strength*3),Color(CREAM,.35+.65*strength),3+strength*2)
	p.draw_seed(v,at,i*.83,5.5)

func captions(v,g,p)->void:
	var title:="一碰就开"
	var help:="先挪手帕，再碰一碰鼓起的果荚。"
	var how:="鼠标移到帕边，或按 A / D 移动"
	var verb:="碰果荚"
	var left:int=p.marks.count(p.STONE)
	if not p.marks.is_empty():
		var total:int=p.stock(g.world)
		title="手帕还空着" if total==0 else "帕里有%s粒籽"%["零","一","两","三","四","五"][total]
		verb="拾花籽"
		if p.marks.has(p.FLYING):
			title="凤仙花籽"
			help="接住弹开的凤仙籽。"
			verb=""
		elif left>0:
			help="还有%d粒。按住划过石板，把籽扫进帕里。"%left
			how="也可以按住 E，沿石板用 A / D 移动"
			if p.reply.begins_with("挪"):how=p.reply
		else:
			verb="收好"
			help="粉蝶停下的地方，石缝里有松土。"
			if p.stock(g.world)==0 or g.world.get("balsam_sown",[]).size()==2:help="帕子里有一股淡淡的花香。"
			how="回到檐下，再到街上去。"
	Ink.wash(v,Vector2(480,14),Vector2(214,63),.91)
	Ink.heading(v,title,Vector2(480,39),CREAM)
	Ink.wash(v,Vector2(921,22),Vector2(156,62),.91)
	Ink.action(v,p.BACK,"Esc","回瓦盆",p.BACK.has_point(finger),CREAM)
	Ink.wash(v,Vector2(199,553),Vector2(585,103),.96)
	if verb!="":Ink.action(v,p.ACTION,"E",verb,p.ACTION.has_point(finger),Ink.HONEY)
	v.label_text(Vector2(162,501),help,17,CREAM,true)
	v.label_text(Vector2(162,527),how,14,Color("#bdded5"))
