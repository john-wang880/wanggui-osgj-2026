extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const FloatWood:=preload("res://assets/roll_float.webp")
const Bell:=preload("res://assets/roll_bell.webp")
const Chime:=preload("res://assets/little_bell.wav")
const PAGE:=Rect2(363,500,245,37)
const BUTTON:=Rect2(784,478,154,42)
const GOLD:=Color("#ffd48a")
const JADE:=Color("#abffdd")
# Near to far. Each splash can ring only the next float, and only once.
const COURSES:=[
	[Vector2(329,363)],
	[Vector2(371,339),Vector2(452,255)],
	[Vector2(493,319),Vector2(641,234),Vector2(691,206)]
]
var sound:=AudioStreamPlayer.new()
var active:=false
var course:=0
var rung:=0
var tried:=false
var wave:=0.

func available(g,s)->bool:
	return not s.boat.active and not s.flying and g.notes.has("skipping_arch")

func cleared()->bool:
	return active and rung==COURSES[course].size()

func won()->bool:
	return cleared() and course==COURSES.size()-1

func read(g,s)->void:
	if not won() or not g.notes.has("skip_three"):return
	s.rest()
	active=false
	s.close(g)
	g.play_foley(g.repair_drawer.RUSTLE)
	g.open_book()
	g.note_scroll=g.notes.size()-1-g.notes.find("skip_three")

func start(g,s)->void:
	if not active:
		course=clampi(int(g.world.get("skip_chimes",0)),0,COURSES.size())
		if course==COURSES.size():course=0
	else:
		if not cleared():return
		course=(course+1)%COURSES.size()
	s.rest()
	s.ripples.clear()
	s.words=""
	active=true
	tried=false
	rung=0
	wave=0.

func chime(pitch:float,volume:float)->void:
	sound.stream=Chime
	sound.volume_db=volume
	sound.pitch_scale=pitch
	sound.play()

func strike(g,at:Vector2)->void:
	if cleared():return
	var offset:Vector2=at-COURSES[course][rung]
	if (offset/Vector2(32.,13.)).length_squared()>1.:return
	chime([.84,1.06,1.26][rung],-9.)
	rung+=1
	wave=.55
	if not cleared():return
	g.world["skip_chimes"]=maxi(int(g.world.get("skip_chimes",0)),course+1)
	if course+1==COURSES.size():g.fact("skip_three")
	g.persist()

func prompt(s)->String:
	if cleared():
		if course==2:return "一声追着一声。去问问沈娘，她听见了吗？"
		return "响了！下一回要用同一片石头多敲一只。"
	if s.flying:return "叮！听听下一跳。" if rung>0 else "听，水花落下来了。"
	if s.show_aim:
		if course and s.plunges():return "得让石头跳起来。试试薄青片。"
		return "把白圈套在最近的木浮上，再松手。" if s.grip else "白圈对准最近的木浮，按空格。"
	if tried and rung==0:return "偏了。让第一圈水花落在木浮脚下。"
	if tried:return "还差 %d 只。沿着木浮排成的线再试一次。"%(course+1-rung)
	return ["让一朵水花摇响铜铃。","一片石头，前后两跳，敲响两只铃。","从近到远，用一片石头敲响三只铃。"][course]

func button(v)->void:
	if not active:Ink.action(v,BUTTON,"B","一石三响",false,GOLD)
	elif cleared():
		Ink.action(v,BUTTON,"E","再来一回" if course==2 else "下一串铃",false,JADE)

func field(v)->void:
	Ink.drop(v,Vector2(28,31),GOLD,7.)
	v.label_text(Vector2(46,39),"一石三响",21,v.CREAM,true)
	v.label_text(Vector2(160,38),["初试","双响","三响"][course],16,GOLD,true)
	v.label_text(Vector2(27,66),"已敲响 %d / %d 只"%[rung,course+1],16,JADE if cleared() else v.CREAM,true)
	for i in range(course,-1,-1):
		var at:Vector2=COURSES[course][i]
		var kick:=sin(wave*24.)*wave if rung==i+1 else 0.
		draw_float(v,at,lerpf(.66,1.,(at.y-206.)/157.),i<rung,kick)

static func draw_float(v,at:Vector2,size_:float,lit:bool,kick:=0.)->void:
	v.draw_set_transform(at,0,Vector2(size_,size_*.25))
	v.draw_circle(Vector2.ZERO,26,Color("#053a435b"),true,-1,true)
	v.draw_arc(Vector2.ZERO,34.,0,TAU,32,JADE if lit else Color("#ffefc1c0"),2.,true)
	var center:=at+Vector2(0,-3+kick*6)
	v.draw_set_transform(at,kick*.27,Vector2(size_,-size_*.48))
	v.draw_texture_rect(Bell,Rect2(-6,-42,24,30),false,Color("#49675c65"))
	v.draw_line(Vector2(-16,-3),Vector2(-11,-43),Color("#3650386f"),3.,true)
	v.draw_set_transform(center,kick*.32,Vector2.ONE*size_)
	if lit:Ink.Light.wash(v,Vector2(0,-13),Vector2(59,48),0,Color("#ffdf76ec"))
	v.draw_line(Vector2(-16,-3),Vector2(-11,-43),Color("#50301a"),4.,true)
	v.draw_line(Vector2(-11,-42),Vector2(12,-39),Color("#50301a"),4.,true)
	v.draw_line(Vector2(-11,-43),Vector2(12,-40),GOLD,1.4,true)
	v.draw_set_transform(center+Vector2(-1,1),.78+kick*.32,Vector2(size_,size_*.84))
	v.draw_texture_rect(FloatWood,Rect2(-27,-16,53,46),false)
	v.draw_set_transform(center,kick*.32,Vector2.ONE*size_)
	v.draw_texture_rect(Bell,Rect2(-7,-42,24,30),false,Color("#fff9de"))
	if lit:
		Ink.drop(v,Vector2(3,-48),Ink.SHADOW,8.)
		Ink.drop(v,Vector2(3,-48),GOLD,6.)
	v.draw_set_transform(Vector2.ZERO)
