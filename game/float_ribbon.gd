extends RefCounted

static var BENCH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/quay_lamp_seat.png")
const CHIP:=preload("res://assets/river_splinter.webp")
const BOARD:=Rect2(151,160,610,87)
const BIND:=Vector2(348,208)
const STRIP:=Rect2(217,291,377,46)
const CLOSE:=Rect2(820,19,114,35)
const TAKE:=Rect2(761,469,164,43)
const WORLD_RIBBON:=Rect2(1060,409,22,17)
const WORLD_INLET:=Rect2(1017,408,65,36)

var dragging:=false
var tied:=false
var grip:=.5
var pointer_at:=Vector2.ZERO
var feedback:=""

func prepare()->void:
	dragging=false
	tied=false
	feedback=""

func around_notch(at:Vector2)->bool:
	return ((at-BIND)/Vector2(65,49)).length_squared()<=1

func hover_knot()->int:
	return 1 if grip>=.32 and grip<=.68 else 0

func input(g,e:InputEventMouse,at:Vector2)->bool:
	if e is InputEventMouseMotion:
		if not dragging:return false
		pointer_at=at
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if e.pressed:
		if CLOSE.has_point(at):
			prepare();g.screen="walk"
		elif tied:
			if around_notch(at):
				tied=false;feedback="布解开了，换个地方捏住再系。"
			elif BOARD.grow(9).has_point(at) or TAKE.has_point(at):
				g.Channel.take_knot(g)
			else:return false
		elif STRIP.has_point(at):
			grip=clampf((at.x-STRIP.position.x)/STRIP.size.x,0,1)
			pointer_at=at;dragging=true;feedback=""
		elif BOARD.has_point(at):
			g.knot_flipped=not g.knot_flipped
			feedback="摸到一个木节，靠着它系，布就不容易滑走。"
		else:return false
	elif dragging:
		dragging=false
		if around_notch(at):
			g.knot_pick=hover_knot()
			tied=true
			g.play_foley(preload("res://assets/paper_rustle.wav"))
			feedback="两边各留了一截。上了水，还能认得这对短尾巴。" if g.knot_pick==1 else "一头长一头短。最长的这截顺着水贴下来。"
		else:feedback="布又滑开了。靠木节那一段收得住。"
	else:return false
	return true

func ribbon(view,a:Vector2,b:Vector2,bend:Vector2,width:float)->void:
	var path:=PackedVector2Array()
	var rim:=PackedVector2Array()
	var tint:=PackedColorArray()
	var top:=PackedVector2Array()
	var bottom:=PackedVector2Array()
	for i in 21:
		var t:=i/20.0
		var middle:=a.lerp(b,t)+bend*sin(PI*t)
		var across:=(b-a+bend*PI*cos(PI*t)).normalized().orthogonal()
		var spread:=width*(.89+.11*sin(t*13.0+.4))
		top.append(middle-across*spread)
		bottom.append(middle+across*spread)
		path.append(middle)
	for i in top.size():
		rim.append(top[i])
		tint.append(Color("#cb7051").lerp(Color("#983f35"),(1+sin(i*.53))*.34))
	for i in range(bottom.size()-1,-1,-1):
		rim.append(bottom[i])
		tint.append(Color("#783b32").lerp(Color("#bd5745"),(1+sin(i*.44))*.32))
	view.draw_polygon(rim,tint)
	view.draw_polyline(top,Color("#ecc09aaf"),1.3,true)
	view.draw_polyline(bottom,Color("#60392d"),1.5,true)
	for i in range(2,20,3):
		view.draw_line(top[i],bottom[i]+Vector2(2,0),Color("#6a382939"),1,true)
	var strand:Vector2=(path[-1]-path[-2]).normalized()
	for i in 5:
		var edge:=top[-1].lerp(bottom[-1],i/4.0)
		view.draw_line(edge,edge+strand*(2+(i*3)%5),Color("#c17a61"),1.2,true)

func knot(view,pick:int,bind:=BIND)->void:
	var a:=bind+Vector2(4,26)
	ribbon(view,a,a+Vector2(104 if pick==0 else 57,68 if pick==0 else 42),Vector2(13,-6),7)
	ribbon(view,a,a+Vector2(-17 if pick==0 else -37,22 if pick==0 else 60),Vector2(-11,8),6)
	ribbon(view,bind-Vector2(12,38),a,Vector2(4,-1),9)
	var bundle:=PackedVector2Array([a+Vector2(-11,-4),a+Vector2(-4,-10),a+Vector2(9,-7),a+Vector2(11,0),a+Vector2(3,7),a+Vector2(-7,5)])
	view.draw_colored_polygon(bundle,Color("#a04937"))
	view.draw_polyline(PackedVector2Array([bundle[0],bundle[1],bundle[2]]),Color("#cf8970"),2,true)
	view.draw_line(a+Vector2(-3,5),a+Vector2(4,-6),Color("#763a2e"),3,true)

func draw(view,g)->void:
	view.draw_texture_rect_region(BENCH,Rect2(0,0,960,540),Rect2(20,210,850,478))
	view.draw_rect(Rect2(0,0,960,426),Color("#433a2723"))
	view.draw_texture_rect(CHIP,Rect2(BOARD.position+Vector2(2,5),BOARD.size),false,Color("#483e3688"))
	if g.knot_flipped:
		view.draw_set_transform(BOARD.get_center(),0,Vector2(1,-1))
		view.draw_texture_rect(CHIP,Rect2(-BOARD.size*.5,BOARD.size),false,Color("#c2a887"))
		view.draw_set_transform(Vector2.ZERO)
	else:view.draw_texture_rect(CHIP,BOARD,false)
	if tied:knot(view,g.knot_pick)
	elif dragging:
		var width:=STRIP.size.x
		var left:=pointer_at+Vector2(-maxf(14,grip*width)*.69,24+grip*27)
		var right:=pointer_at+Vector2(maxf(14,(1-grip)*width)*.69,19+(1-grip)*40)
		ribbon(view,pointer_at,left,Vector2(-8,14),7)
		ribbon(view,pointer_at,right,Vector2(7,15),7)
		if around_notch(pointer_at):view.draw_arc(BIND,29,2.8,4.45,17,Color("#f2d6a5"),2,true)
	else:
		var start:=Vector2(STRIP.position.x+5,STRIP.get_center().y)
		ribbon(view,start,start+Vector2(STRIP.size.x-9,1),Vector2(0,-6),8)
	view.draw_texture_rect(view.TITLE_SHADE,Rect2(0,0,422,77),false)
	view.label_text(Vector2(31,47),"北渠的红布",27,view.CREAM,true)
	view.draw_rect(CLOSE,Color("#26392fe8"));view.center(CLOSE.get_center()+Vector2(0,6),"收起　Esc",15,view.CREAM)
	view.rect(0,426,960,114,Color("#24372ff8"))
	var words:=feedback
	if words=="":words="捏着布的这里，看看两头剩下多长。" if dragging else "这湾水里都是木屑。给我的这片系个记号。"
	view.label_text(Vector2(34,469),words,22,view.CREAM,true)
	if tied:
		view.label_text(Vector2(34,512),"点木片拿起　点绳结重系",16,view.MINT)
		view.draw_rect(TAKE,Color("#e2d1aa"))
		view.center(TAKE.get_center()+Vector2(0,7),"拿起木浮　E",17,Color("#2d4238"),true)
	else:
		view.label_text(Vector2(34,511),"捏住布的一处，拖到木节旁　　← → 选结　 R 翻面　 E 系好",16,view.MINT)
		view.label_text(Vector2(770,510),g.Channel.knot_name(g.knot_pick),16,view.GOLD,true)
