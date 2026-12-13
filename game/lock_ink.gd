extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")

static func rest(v,f)->void:
	v.draw_rect(Rect2(0,0,960,540),Color("#10202671"))
	var at:=Vector2(480,246)
	Ink.wash(v,at,Vector2(435,165))
	Quay.tide(v,at-Vector2(113,47),-1,Quay.GOLD)
	Quay.tide(v,at+Vector2(113,-47),1,Quay.GOLD)
	v.center(at-Vector2(0,39),"在水闸边歇脚",24,Quay.PAPER,true)
	v.center(at-Vector2(0,4),"正在重玩，原来的进度会保留。" if v.g.sample_replay else "留在这里，下回可以接着开闸。",16,Ink.GREEN)
	Ink.action(v,f.TITLE,"T","回标题" if v.g.sample_replay else "存档回标题",false,Quay.PAPER)
	Ink.action(v,f.BACK,"B","随船回西渡",false,Quay.PAPER)
	Ink.action(v,f.HAND,"E","接着走",false,Quay.GOLD)

static func draw(v,f)->void:
	Quay.heading(v,"纸坊水口 · 过菜船",f.PAUSE,"接着走" if f.paused else "歇脚",Vector2.INF)
	Quay.mist(v)
	if f.paused:
		rest(v,f)
		return
	var guide:="点岸边走动　·　← → 走　 E 动手"
	var label:=""
	var status:=""
	match f.nearby():
		"inlet":
			if f.crossing>0.:status="船已过闸"
			else:
				guide="点红把手开关水口　·　右键或 R 退水"
				label="合上水口" if f.admission==1 else "拧开放水"
		"hoist":
			if f.lift>=1.:status="闸板已挂稳"
			elif f.level<.94:guide="等水面涨到白痕，再收绳"
			else:
				guide="往下拽绳结，再抬手　·　也可以一直按住 E"
				label="按住收闸绳" if f.stroke<0. else ""
		"stairs":
			if f.crossing>=1.:
				label="进纸坊"
				guide="点石梯，随阿婆上岸"
			else:
				status="在石梯等船"
				guide="点岸边走回木闸" if f.lift<1. else "等船头靠稳"
	Quay.caption(v,f.instructions(),guide,Quay.PAPER,Quay.GOLD,655.)
	if not label.is_empty():
		Ink.action(v,f.HAND,"E",label,f.turning,Quay.GOLD)
	elif not status.is_empty():
		v.center(f.HAND.get_center()+Vector2(-15,6),status,17,Ink.GREEN,true)

static func rope(v,f,grip:Vector2,knot:Vector2)->void:
	var cord:=PackedVector2Array([Vector2(f.DIVIDE,141),Vector2(f.ROPE_X,146),grip,knot])
	v.draw_polyline(cord,Color("#603e24"),3.7,true)
	v.draw_polyline(cord,Color("#ce9655"),1.5,true)
	if f.level>=.94 and f.lift<1. and not f.paused:
		var gold:=Quay.GOLD
		Ink.Light.wash(v,knot,Vector2(20,22),0.,Color(gold,.66))
		v.draw_arc(knot,9,0,TAU,24,Quay.NIGHT,2.7,true)
		v.draw_arc(knot,9,0,TAU,24,gold,1.6,true)
		var sign_:=1. if f.stroke<84. else -1.
		var at:=knot+Vector2(0,sign_*(18+sin(f.clock*4)*2))
		var barb:=PackedVector2Array([at+Vector2(-5,0),at+Vector2(0,5*sign_),at+Vector2(5,0)])
		v.draw_polyline(barb,Quay.NIGHT,4,true)
		v.draw_polyline(barb,gold,2,true)
	Ink.drop(v,knot,Color("#6b241c"),6.2)
	Ink.drop(v,knot,Color("#ed6837"),4.)

# The block joints, the lip and the stream all share the height of the
# lower reach. Draw the submerged part as broken reflections, never a
# stream pouring down through the surface of a full lock.
static func outlet(v,f,y:float)->void:
	var mouth:=Vector2(f.OUTLET_X,323)
	var wet:=clampf((y-304.)/21.,0.,1.)
	if wet>0.:
		var low:=Color("#152420",.92*wet)
		v.draw_line(mouth-Vector2(19,0),mouth+Vector2(19,0),Color("#1d2925",.72*wet),5,true)
		var tunnel:=PackedVector2Array()
		for i in 21:tunnel.append(mouth+Vector2.from_angle(PI+i*PI/20.)*12.4)
		v.draw_colored_polygon(tunnel,low)
		v.draw_line(mouth+Vector2(-13,3),mouth+Vector2(13,3),Color("#403227",.73*wet),2.,true)
		for i in 9:
			var a:=PI+PI*i/9.
			var b:=a+PI/9.
			var outside:=18. if i!=4 else 20.
			var corners:=PackedVector2Array([mouth+Vector2.from_angle(a)*12.,mouth+Vector2.from_angle(a)*outside,mouth+Vector2.from_angle(b)*outside,mouth+Vector2.from_angle(b)*12.])
			var tone:=Color("#807054").lerp(Color("#cbba91"),.33+.28*sin(i*7.)+.22*cos(a))
			v.draw_colored_polygon(corners,Color(tone,wet))
			v.draw_polyline(corners,Color("#32251e",.85*wet),1.4,true)
			v.draw_line(corners[1]+Vector2.DOWN,corners[2]+Vector2.DOWN,Color("#ffe7bb",wet*.71),1.,true)
		v.draw_line(mouth-Vector2(14,0),mouth+Vector2(14,0),Color("#ba9f71",.93*wet),2.6,true)
	var flow:int=f.admission if f.level>0. and f.level<1. else 0
	var drop:=maxf(0.,y-mouth.y)
	if flow>0 and drop>0.:
		var sheen:=Color("#cee5d1")
		for i in 11:
			var bank:=(i-5)*1.7
			var fall:=Vector2(mouth.x+bank*.8,mouth.y-3.)
			var foot:=Vector2(mouth.x+bank*1.27+sin(f.clock*6+i),y)
			v.draw_line(fall,foot,Color("#789f97c7"),2.4,true)
			var t:=fposmod(f.clock*2.6+sin(i*9.),1.)
			v.draw_line(fall.lerp(foot,t*t),fall.lerp(foot,minf(t*t+.31,1.)),Color(sheen,.68),1.3,true)
	if flow!=0:
		for i in 4:
			var t:=fposmod(f.clock*.86+i*.25,1.)
			if flow<0:t=1.-t
			var center:=Vector2(f.OUTLET_X+sin(f.clock*3.+i)*1.85,y+2+t*12.)
			var span:=9.+t*24.
			for side in [-1.,1.]:
				var edge:=center+Vector2(span*side,-1.)
				var crest:=PackedVector2Array([center+Vector2(span*.10*side,0),center+Vector2(span*.58*side,.21*sin(i*9+f.clock*2.)),edge])
				v.draw_polyline(crest,Color("#fffbdd",.8*(1.-t)),1.25,true)
				v.draw_line(edge,edge+Vector2(-3.*side,-1),Color("#ddece0",.72*(1.-t)),1.,true)

static func ladder(v,f)->void:
	var step:=Vector2(f.STAIRS,259)
	for side in [-1.,1.]:
		var a:=step+Vector2(13.*side,0)
		v.draw_line(a+Vector2(3,4),a+Vector2(6,45),Color("#15212669"),8,true)
		v.draw_line(a,a+Vector2(2,43),Color("#30271f"),6,true)
		v.draw_line(a,a+Vector2(2,42),Color("#94734a"),3.8,true)
		v.draw_line(a-Vector2.RIGHT,a+Vector2(1,41),Color("#efc584"),1.,true)
		v.draw_circle(a,3.,Color("#4d321f"),true,-1,true)
		v.draw_circle(a,1.7,Color("#e2bf83"),true,-1,true)
		var line:=PackedVector2Array()
		for i in 13:
			line.append(a+Vector2(2.+sin(i*3.6+f.clock*2.)*.9,43+i*2.7))
		v.draw_polyline(line,Color("#30443886"),5,true)
		v.draw_line(a+Vector2(-6,43),a+Vector2(12,43),Color("#fbefd69a"),1.3,true)
	for i in 7:
		var p:=step+Vector2(2+i*.45,7.+i*10.)
		if i>=4:
			v.draw_line(p-Vector2(12,0),p+Vector2(12,0),Color("#4c574688"),3,true)
			continue
		v.draw_line(p-Vector2(16,0),p+Vector2(14,0),Color("#382317"),5,true)
		v.draw_line(p-Vector2(16,1),p+Vector2(14,-1),Color("#c29962"),2.7,true)
		v.draw_line(p-Vector2(15,2),p+Vector2(11,-2),Color("#fadd9bb0"),1.,true)
		for dx in [-14,12]:v.draw_circle(p+Vector2(dx,0),1.4,Color("#5e4032"))
