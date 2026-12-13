extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Map:=preload("res://town_chart_art.gd")
const RICE:=Color("#fff3d6")
const GREEN:=Color("#a7ecdc")
const GOLD:=Color("#ffda91")
const NIGHT:=Color("#081f21")

# A crest reaches the post with each pulse, even when the plank is pinned.
static func incoming(v,t)->void:
	var rise:float=t.surge
	if rise<=0.:return
	var at:Vector2=t.wood_center()+Vector2(-181.+154.*rise,15)
	v.draw_set_transform(at,-.075,Vector2(1.,.32))
	for i in 3:
		var a:=sin(PI*rise)*(.85-.17*i)
		var radius:=35.+rise*36.+i*12.
		v.draw_arc(Vector2.ZERO,radius,-1.4,1.35,25,Color(GREEN,a),2.,true)
	v.draw_set_transform(Vector2.ZERO)

# Each half of the pair remembers its own outcome. A late press can leave
# one sounding strike and one silent wave, never a false pair.
static func marks(v,t)->void:
	var origin:=Vector2(45,469)
	v.draw_line(origin,origin+Vector2(39,0),Color(GOLD,.63),1.,true)
	for i in 2:
		var at:=origin+Vector2(i*39,0)
		var sound:bool=(t.knocks & (1<<i))!=0
		var wet:bool=(t.knocks & (4<<i))!=0
		var tint:Color=GOLD if sound else GREEN if wet else Color("#9bb2a7")
		var active:bool=(sound or wet) and i==int(t.next_first)
		v.draw_circle(at,14.,NIGHT,true,-1,true)
		if active and t.wave>0:
			v.draw_arc(at,14.+9.*(1.-t.wave),0.,TAU,38,Color(tint,t.wave),1.8,true)
		v.draw_arc(at,13.,0,TAU,36,tint,1.3,true)
		if wet:
			for y in [-3.,1.]:
				v.draw_arc(at+Vector2(0,y-3),7.,.49,PI-.49,16,tint,1.6,true)
		elif sound:
			for dx in range(-2,3):
				var h:=7.-absf(dx)*2.5
				var p:=at+Vector2(dx*2.8,0)
				v.draw_line(p-Vector2(0,h),p+Vector2(0,h),tint,1.55,true)
		else:Ink.drop(v,at,tint,3.2)

static func target(v,t)->void:
	var at:Vector2=t.RING if t.focus==t.IRON else t.wood_center()
	var held:bool=t.held>=0
	var tint:=GREEN if held else GOLD
	var label:=at+Vector2(0,-93 if t.focus==t.IRON else -71)
	var reach:=label+Vector2(0,41)
	v.draw_line(label+Vector2(0,14),reach,tint,1.25,true)
	Ink.drop(v,reach,tint,5.)
	Ink.wash(v,label,Vector2(98,32),.95)
	var word:="系缆的铜环" if t.focus==t.IRON else "漂来的木片"
	if held:word="压着铜环" if t.focus==t.IRON else "按着木片"
	v.center(label+Vector2(0,6),word,17,tint,true)

static func draw(v,g,t)->void:
	var pact:bool=g.window_knock.agreed(g)
	var window:bool=pact and not g.window_knock.words.is_empty()
	Ink.wash(v,Vector2(44,20),Vector2(263,85),.94)
	v.label_text(Vector2(32,40),"柳桥   ·   东桩",20,RICE,true)
	if pact:
		Ink.wash(v,Vector2(128,69),Vector2(246,39),.94)
		v.label_text(Vector2(31,74),"Z   敲木桩      C   重听茶伯的约声",15,GOLD)
	Ink.wash(v,Vector2(910,30),Vector2(123,55),.88)
	v.center(t.CLOSE.get_center()+Vector2(0,6),"回桥上   Esc",16,RICE)
	if t.blow>.12:
		var at:Vector2=t.CONTACT-Vector2(5,31.-10.*t.blow)
		Ink.wash(v,at,Vector2(40,32),t.blow)
		v.center(at+Vector2(0,6),"笃",21,Color(GOLD,t.blow),true)
	if t.focus>=0:target(v,t)
	Map.mist(v,Rect2(0,375,960,92),Color(NIGHT,0.),Color(NIGHT,.92))
	Map.mist(v,Rect2(0,467,960,73),Color(NIGHT,.92),NIGHT)
	marks(v,t)
	v.label_text(Vector2(116,476),g.window_knock.words if window else t.caption,20,RICE,true)
	if t.can_read(g):
		Ink.action(v,t.NOTE,"Tab","翻到木片那一页",false,GOLD)
	var prompt:="按住铜环或木片，听一阵再松手"
	if t.held>=0:
		prompt="松手，听那两下会不会回来" if t.silenced_pair else "再等等，让水推过来"
	elif t.await_return:prompt="松开了，听下一股水"
	v.label_text(Vector2(34,518),prompt,16,GREEN if t.silenced_pair else v.MINT)
	v.label_text(Vector2(677,518),"← →   选物        按住 E   压住",16,GOLD)
