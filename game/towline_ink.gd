extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Mist := preload("res://town_chart_art.gd")
const NIGHT := Color("#082527")
const PAPER := Color("#fff4df")
const GOLD := Color("#ffdb8b")
const CREAM := Color("#ffefbc")
const BLUE := Color("#94eaf1")

static func arrow(v,at:Vector2,tangent:Vector2) -> void:
	var tail:=at-tangent*8.
	var wing:=tangent.orthogonal()*4.
	var path:=PackedVector2Array([tail+wing,at,tail-wing])
	v.draw_polyline(path,NIGHT,4.,true)
	v.draw_polyline(path,CREAM,1.8,true)

static func end_mark(v,at:Vector2,active:bool,tint:Color) -> void:
	if active:
		for side in [-1.,1.]:
			v.draw_arc(at,23,side*PI*.5-.76,side*PI*.5+.76,22,NIGHT,4.,true)
			v.draw_arc(at,23,side*PI*.5-.76,side*PI*.5+.76,22,CREAM,1.6,true)
			arrow(v,at+Vector2(15.*side,side*17.),Vector2(.74*side,-.67*side))
	Ink.drop(v,at,NIGHT,8.)
	Ink.drop(v,at,tint,5.5)

const LAMP:=preload("res://assets/lamp_body.tres")
const FOOT:=Vector2(-9,-1)

# Only the foot belongs to the river plane. The handle stays above the
# plate as the player turns the narrow end toward the bank.
static func lantern(v,hull:Transform2D)->void:
	var seat:=hull*FOOT
	var wash:=Ink.Light.wash_texture()
	v.draw_texture_rect(wash,Rect2(seat-Vector2(33,12),Vector2(68,25)),false,Color("#151819e3"))
	v.draw_texture_rect(LAMP,Rect2(seat+Vector2(-24,-72),Vector2(49,81)),false,Color("#e7e3ce"))

static func reflection(v,hull:Transform2D)->void:
	var foot:Vector2=hull*FOOT
	var size_:Vector2=LAMP.get_size()
	for i in 8:
		var p:=foot+Vector2(-23.+3.*sin(foot.y*.21+float(i)*2.6),14.+i*5.5)
		var src:=Rect2(Vector2(0,.8-i*.11)*size_,size_*Vector2(1,.092))
		v.draw_texture_rect_region(LAMP,Rect2(p,Vector2(49,4.6)),src,Color(.32,.51,.49,.50-.058*i))

static func jam(v,post:Vector2) -> void:
	for i in [0.,PI]:
		v.draw_arc(post,31,i+.18,i+PI-.18,25,NIGHT,4.4,true)
		v.draw_arc(post,31,i+.18,i+PI-.18,25,Color("#ffae75"),2.,true)
	Ink.drop(v,post+Vector2(0,-32),GOLD,6.)

static func waterline(v) -> void:
	# Keep the downhill grip in front of the shade during a full turn.
	Mist.mist(v,Rect2(0,411,960,38),Color(NIGHT,0),NIGHT)

static func draw(v,n,left:Vector2,right:Vector2) -> void:
	var side:int=n.grip_side if n.gripping else n.end_at(n.hover)
	var flush:bool=n.depth<=n.BANK+.1 and absf(n.angle)<=16.
	if n.foul>=0:jam(v,n.POSTS[n.foul])
	if not n.hauling:
		end_mark(v,left,side==-1,GOLD)
		end_mark(v,right,side==1,BLUE)
	if n.hauling and not n.ready_to_lift():
		var sideways:Vector2=n.along.orthogonal()
		for sign_ in [-1.,1.]:
			var edge:Vector2=n.near_hand()+sideways*sign_*35.
			if edge.y<433.:arrow(v,edge,sideways*sign_)
	if n.gripping:
		var pivot:=Vector2(n.MIDDLE,n.shown_depth())
		v.draw_circle(pivot,4.,NIGHT)
		v.draw_circle(pivot,2.4,CREAM)
	elif n.hauling and n.ready_to_lift():
		Ink.wash(v,Vector2(481,161),Vector2(109,31),.92)
		v.center(Vector2(481,167),"一起提！",19,GOLD,true)
	Ink.wash(v,Vector2(44,21),Vector2(188,65),.94)
	Ink.drop(v,Vector2(28,31),GOLD,6)
	v.label_text(Vector2(43,39),"两股缆过桩",22,PAPER,true)
	Ink.wash(v,Vector2(908,21),Vector2(167,63),.9)
	v.center(n.EXIT.get_center()+Vector2(0,5),"Esc　起身",16,GOLD if n.EXIT.has_point(n.hover) else PAPER,true)
	v.draw_rect(Rect2(0,449,960,91),NIGHT)
	var words:String=n.words
	if words=="":
		if n.depth<=n.BANK+.1:words="再收一把，咱们一起提。" if flush else "把木托转平，让两头都挨着石阶。"
		elif n.depth<282.:words="两边都是桩。顺着桩缝慢慢收。"
		elif absf(n.angle)<35.:words="木托横着过不去。握住缆绳，朝旁边带一带。"
		else:words="窄头朝岸。让沈娘慢慢收缆。"
	v.label_text(Vector2(31,474),words,19,GOLD if n.foul>=0 else PAPER,true)
	if n.hauling:
		var how:="W / S 收放　·　A / D 转向　·　F 松手" if n.manual_keys else "顺着绳收放，往旁边带就能转向。松手换一把。"
		if n.ready_to_lift():how="按 F 和沈娘一起提。" if n.manual_keys else "现在松手，和沈娘一起提。"
		v.label_text(Vector2(31,509),how,16,BLUE,true)
		return
	v.label_text(Vector2(31,505),"拖绳收放，侧拉转向　·　也能拖木托两头　　　← → 转向　F 握缆",16,Color("#c0dfcf"),true)
	Ink.action(v,n.PULL,"E","合力提灯" if flush else "收缆",n.PULL.has_point(n.hover),GOLD)
	Ink.action(v,n.GIVE,"S","回缆",n.GIVE.has_point(n.hover),Color("#c0dfcf"))
