extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")
const Art:=preload("res://town_chart_art.gd")
const LATCH:=Rect2(792,489,145,45)
const SERVE:=Rect2(660,489,126,45)

static func marker(v,point:Vector2,hot:bool,tint:Color)->void:
	if hot:Ink.ring(v,point,Quay.CREAM)
	Ink.drop(v,point,Quay.NIGHT,7.)
	Ink.drop(v,point,tint,4.7)

static func show(v,g,p)->void:
	Quay.heading(v,"西渡 · 活水鱼围",p.EXIT,"起身",p.finger)
	var basket:bool=g.world.get("quay_carp_basket",false)
	var action:=SERVE
	var gate:bool=LATCH.has_point(p.finger) or p.at_gate(p.finger)
	var item:bool=action.has_point(p.finger) or (p.BANK if basket else p.DISH).has_point(p.finger)
	Art.mist(v,Rect2(0,450,960,60),Color(Quay.NIGHT,0),Color(Quay.NIGHT,.94))
	Art.mist(v,Rect2(0,510,960,30),Color(Quay.NIGHT,.94),Quay.NIGHT)
	Ink.wash(v,Vector2(298,490),Vector2(375,63),.69)
	Ink.Light.wash(v,p.DISH.get_center(),Vector2(52,24),0.,Color("#ffc760",.47 if not basket else .26))
	Ink.Light.wash(v,p.PIN,Vector2(30,30),0.,Color("#ffb34b",.33+.15*sin(p.age*3.5)))
	var words:String=p.words
	var hint:="点米碟，再点水面　·　方向键移水纹"
	if basket:hint="点鱼篓，再点围里的水　·　方向键移水纹"
	if p.rest:
		words="手里的东西搁稳了。";hint="点一下，接着看鱼。"
	elif not p.hand.is_empty():
		words="把篓口斜过来，让它自己游出来。" if p.hand=="creel" else "捻好这一小撮米了。"
		hint="再点一下水面。" if p.tapped else "移到水面松手。"
		if p.hand=="rice" and p.gate_open and not p.swimmers.is_empty():
			hint="撒到红绳外头，能引一尾回河。"
			g.fishing.rings(v,p.OUTLET,14.+sin(p.age*4.)*4.,.97)
	else:
		if basket:marker(v,p.BANK.get_center()-Vector2(0,29),item,Quay.GOLD)
		marker(v,p.DISH.get_center(),p.DISH.has_point(p.finger),Quay.CREAM)
		marker(v,p.PIN,gate,Quay.BLUE if p.gate_open else Quay.GOLD)
		if gate:words="点一下红绳，把竹门放回去。" if p.gate_open else "提起红绳，让竹门朝里开。"
		Ink.action(v,action,"1" if basket else "F","倾篓" if basket else "撒米",item,Quay.GOLD)
		Ink.action(v,LATCH,"R","落网门" if p.gate_open else "开网门",gate,Quay.BLUE)
	Ink.drop(v,Vector2(96,483),Quay.GOLD,5.)
	var size_:=18
	while size_>14 and v.SERIF.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x>542:size_-=1
	v.label_text(Vector2(111,489),words,size_,Quay.PAPER,true)
	v.label_text(Vector2(96,521),hint,16,Quay.GOLD,true)
