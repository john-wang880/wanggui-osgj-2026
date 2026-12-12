extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Mist := preload("res://town_chart_art.gd")
const Rail := preload("res://rail_song.gd")
const GOLD := Color("#ffdb95")
const PALE := Color("#fff2d4")
const JADE := Color("#9be3cd")
const INK := Color("#0a2123")

# Lacquered bamboo. The heel stays in the same hand when the tip lifts.
static func stick(v,at:Vector2,angle:float,lift:float) -> void:
	var tip:=Vector2(202,-lift)
	v.draw_set_transform(at,angle)
	v.draw_line(Vector2(2,6),Vector2(207,6+lift*.14),Color("#2d150c8d"),9.,true)
	v.draw_line(Vector2(1,3),Vector2(203,3),Color("#1f0c0994"),6.,true)
	for band in 3:
		var y0:float=band*4.-6
		var y1:float=y0+4.
		var colors:=[Color("#58331b"),Color("#f9d488"),Color("#b67b36"),Color("#61391a")]
		v.draw_polygon(PackedVector2Array([Vector2(0,y0),tip+Vector2(0,y0*.44),tip+Vector2(0,y1*.44),Vector2(0,y1)]),PackedColorArray([colors[band],colors[band].darkened(.12),colors[band+1].darkened(.1),colors[band+1]]))
	var u:=tip.normalized()
	var n:=u.orthogonal()*5.35
	for i in [8,14,46,52]:
		v.draw_line(u*i-n,u*i+n,Color("#832e1b"),3.,true)
	v.draw_line(u*17-n,u*17+n,Color("#ffdc86"),1.5,true)
	v.draw_set_transform(Vector2.ZERO)

static func sticks(v,e) -> void:
	var hit:=sin(PI*e.phase/.36) if e.motion==Rail.WOOD else 0.
	stick(v,Vector2(110,418),-.26,0.)
	stick(v,Vector2(114,443),-.29,hit*17.)
	if hit>.05:
		v.draw_arc(Vector2(307,384),14+14*(1.-hit),-.85,.9,16,Color(GOLD,hit),2.1,true)

# Draw in table coordinates. Antialiasing a scaled unit circle also scales
# its feathered edge, which would let the water spill over the rim.
static func water(v,center:Vector2,phase:float) -> void:
	var edge:=PackedVector2Array()
	var tint:=PackedColorArray()
	for i in 64:
		var t:=TAU*i/64.
		edge.append(center+Vector2(80*cos(t),16*sin(t)))
		tint.append(Color("#d6d8ab").lerp(Color("#688566"),.44-.43*sin(t)+.09*cos(t)))
	v.draw_polygon(edge,tint)
	var glint:=PackedVector2Array()
	for j in 21:
		var a:float=-2.95+j*.077
		glint.append(center+Vector2(73*cos(a),13*sin(a)))
	v.draw_polyline(glint,Color("#fff6d9"),1.35,true)
	if phase<=.16:return
	var wave:=PackedVector2Array()
	var r:=14+fmod((1.-phase)*119.,50.)
	for i in 23:
		var t:float=-.3+i*.15
		wave.append(center+Vector2(r*cos(t),r*.20*sin(t)))
	v.draw_polyline(wave,Color("#ffefbd"),1.3,true)

static func tea(v,g,e) -> void:
	var counter=g.tea_counter
	var pouring:bool=e.motion==Rail.WATER
	var lid:float=sin(PI*e.phase/.36) if e.motion==Rail.RING else 0.
	var tilt:float=0.
	if pouring:tilt=smoothstep(.0,.24,e.phase)*smoothstep(.0,.21,.95-e.phase)
	var center:=Vector2(461,385)
	Ink.Light.wash(v,Vector2(465,449),Vector2(124,18),0.,Color("#351409aa"))
	v.draw_texture_rect(counter.BOWL,e.BOWL,false)
	if e.song.order.slice(0,e.step).has(Rail.WATER) or (pouring and e.phase<.71):
		water(v,center,e.phase if pouring else 0.)
	var grip:=Vector2(724,287).lerp(Vector2(553,244),tilt)
	var angle:float=-.49*tilt+.024*lid
	if e.held:
		grip+=(e.hand-e.origin).clamp(Vector2(-228,-117),Vector2(77,21))-Vector2(0,32)
		if e.hover==Rail.WATER:
			grip=Vector2(553,244)
			angle=-.31
	var shadow:=Vector2(grip.x+18,432)
	Ink.Light.wash(v,shadow,Vector2(148,27),0.,Color("#3316068c",.55-.22*tilt))
	if pouring and tilt>.9:
		var spout:=grip+Vector2(-108,26).rotated(angle)
		var stream:=PackedVector2Array([spout,spout+Vector2(-4,10),center])
		v.draw_polyline(stream,Color("#867a5dc1"),7.,true)
		v.draw_polyline(stream,Color("#fff1be"),3.,true)
		v.draw_line(center-Vector2(5,0),center+Vector2(4,0),PALE,2.,true)
	v.draw_set_transform(grip,angle)
	v.draw_texture_rect(counter.KETTLE,Rect2(-115,-50,230,209),false)
	v.draw_set_transform(Vector2.ZERO)
	if lid>.01:
		var cap:=grip+Vector2(28,10)
		v.draw_arc(cap,34+18*(1.-lid),-2.95,-.45,32,Color(GOLD,lid),2.,true)

static func music(v,e) -> void:
	Ink.wash(v,Vector2(81,84),Vector2(270,135),.96)
	v.label_text(Vector2(27,42),"桌上的柳桥",23,PALE,true)
	for i in 3:
		var x:=56.+i*71.
		var active:bool=e.playing==i or (e.playing<0 and e.step==i)
		var tint:Color=JADE if i<e.step else (GOLD if active else v.MINT)
		if i>0:Ink.drop(v,Vector2(x-35.5,75),Color(GOLD,.68),3.)
		if active:Ink.Light.wash(v,Vector2(x,76),Vector2(49,28),0.,Color("#ffca643d"))
		v.center(Vector2(x,81),Rail.WORD[e.song.order[i]],16,tint,true)
		if i<e.step:Ink.drop(v,Vector2(x,93),JADE,3.)
	var title:="E   听娘说" if e.finished else ("R   停下" if e.playing>=0 else "R   再听一遍")
	v.label_text(Vector2(30,122),title,16,GOLD,true)

static func draw(v,g,e) -> void:
	v.draw_texture_rect(g.shared_tea.WINDOW,Rect2(0,0,960,540),false)
	sticks(v,e)
	tea(v,g,e)
	music(v,e)
	Ink.wash(v,Vector2(887,27),Vector2(118,46),.84)
	v.center(e.CLOSE.get_center()+Vector2(0,5),"Esc　放下" if e.held else ("Esc　停下" if e.playing>=0 else "Esc　起身"),16,PALE)
	var message:String=e.hint
	if e.playing>=0:message="柳桥上，"+Rail.NAME[e.song.order[e.playing]]+"。"
	if e.held:message="把壶嘴挪到碗沿，松手倒水。"
	var w:float=v.SERIF.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
	var at:=Vector2(42+w*.5,247)
	Ink.wash(v,at,Vector2(w*.76+38,53),.92)
	v.center(at+Vector2(0,6),message,19,PALE,true)
	Mist.mist(v,Rect2(0,443,960,97),Color(INK,0),Color(INK,.95))
	if e.finished:
		v.center(Vector2(480,508),"E　听娘说",21,GOLD,true)
		return
	for i in 3:
		var label:String=["3　碰壶盖","2　倒水","1　敲筷子" if not e.struck else "1　再敲一下"][i]
		var p:Vector2=e.OBJECTS[i].get_center()
		var hot:bool=e.hover==i
		if hot or e.motion==i:
			Ink.Light.wash(v,p+Vector2(0,42),Vector2(125,40),0.,Color("#ffdb762b"))
			Ink.drop(v,Vector2(p.x,471),GOLD,5.)
		v.center(Vector2(p.x,508),label,18,GOLD if hot else PALE,true)
