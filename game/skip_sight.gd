extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const GOLD:=Color("#ffda91")
const JADE:=Color("#a7ffda")
const CREAM:=Color("#fff4dc")
const MIST:=Color("#cbdfd3")

static func bank(v,g,s)->void:
	Ink.wash(v,Vector2(924,13),Vector2(153,74),.94)
	Ink.action(v,s.BACK,"Esc","收船" if s.boat.active else ("收铃" if s.bells.active else "起身"),false,CREAM)
	Ink.wash(v,Vector2(71,6),Vector2(261,108),.93)
	if s.bells.active:
		s.bells.field(v)
		return
	if s.boat.active:
		Ink.drop(v,Vector2(28,33),GOLD,7.)
		v.label_text(Vector2(45,41),"水漂送纸船",21,CREAM,true)
		var count:="掷了 %d 片"%s.boat.throws
		if g.world.has("skip_paper_best"):count+="   ·   最少 %d 片"%int(g.world.skip_paper_best)
		v.label_text(Vector2(29,66),count,16,MIST,true)
		return
	if not s.flying:
		Ink.action(v,s.boat.INVITE,"G","用水漂送纸船",false,GOLD)
	else:
		Ink.drop(v,Vector2(30,31),GOLD,7.)
		v.label_text(Vector2(48,39),"桥下打水漂",20,CREAM,true)
	var best:int=g.world.get("skip_best",0)
	var score:="连弹 %d 下"%s.skips if s.flying or not s.words.is_empty() else "试试穿过桥洞"
	if best:score+="    ·    最多 %d 下"%best
	v.label_text(Vector2(30,64),score,16,CREAM,true)

static func guide(v,s)->void:
	var at:Vector2=s.first_splash()
	var heading:float=s.bearing_at(s.aim)
	var tint:=JADE if s.under_arch(heading) and not s.plunges() else GOLD
	var arch:=Vector2(clampf(heading,16.,944.),206)
	var along:Vector2=s.HAND.direction_to(at)
	var dashes:=PackedVector2Array()
	for i in range(1,ceili(s.HAND.distance_to(at)/17.)-1):
		var point:Vector2=s.HAND+along*(i*17.)
		dashes.append(point)
		dashes.append(point+along*6.)
	if not dashes.is_empty():
		v.draw_multiline(dashes,Ink.SHADOW,3.,true)
		v.draw_multiline(dashes,tint,1.5,true)
	Ink.Light.wash(v,at,Vector2(44,17),0,Color(tint,.48))
	s.ring(v,at,22,.98)
	Ink.drop(v,at,Ink.SHADOW,6.)
	Ink.drop(v,at,tint,4.)
	if not s.plunges():
		Ink.drop(v,arch,Ink.SHADOW,8.)
		Ink.drop(v,arch,tint,6.)
	s.stone(v,s.selected,s.HAND-Vector2(0,22),42,false)

static func prompt(s)->String:
	if s.flying:return "过桥了！" if s.passed else "听，水面上的声音。"
	if s.show_aim:
		if s.selected==2:return "圆黄石沉得快，只能溅起一朵水花。"
		if s.plunges():return "离岸太近了，再往远处瞄一点。"
		if not s.under_arch(s.bearing_at(s.aim)):return "往左瞄，让金点进桥洞。" if s.bearing_at(s.aim)>762 else "往右瞄，让金点进桥洞。"
		return "朝着桥洞了。松手！" if s.grip else "朝着桥洞了。按空格掷出。"
	if not s.words.is_empty():return s.words
	return "拣一片石头拖向桥洞，松手掷出。"

static func ledge(v,g,s)->void:
	Ink.wash(v,Vector2(468,576),Vector2(975,152),.98)
	if not s.flying and not s.boat.active and not s.bells.active:s.boat.shelf(v)
	for i in 3:
		var at:Vector2=s.SHELF[i]-Vector2(0,10)
		var chosen:bool=s.selected==i
		if chosen:Ink.Light.wash(v,at,Vector2(62,32),0,Color("#ffcd675e"))
		if (s.grip or s.flying) and chosen:s.stone(v,i,at,s.WIDTH[i]*.76)
		else:s.stone(v,i,at,s.WIDTH[i])
		v.center(Vector2(at.x,524),str(i+1)+"  "+s.NAMES[i],15,GOLD if chosen else CREAM,true)
		if chosen:Ink.drop(v,Vector2(at.x-40,518),GOLD,4.)
	if s.boat.active:
		s.boat.footer(v,g,s)
		return
	if s.bells.available(g,s):s.bells.button(v)
	var text:String=s.bells.prompt(s) if s.bells.active else prompt(s)
	var golden:bool=s.bells.cleared() if s.bells.active else s.passed and not s.words.is_empty()
	v.label_text(Vector2(363,493),text,18,GOLD if golden else CREAM,true)
	if s.bells.won() and not s.flying:
		Ink.action(v,s.bells.PAGE,"Tab","翻到三只铃那一页",false,JADE)
		return
	var cue:="白圈是第一处落水点" if s.show_aim else "1  2  3  换石片"
	v.label_text(Vector2(364,522),cue+"     ·     方向键瞄准    空格掷出",15,MIST,true)
