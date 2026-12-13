extends RefCounted

const Ink := preload("res://glance_ink.gd")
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

static func jam(v,post:Vector2,brace:bool) -> void:
	if brace:
		v.draw_circle(post,28.,Color("#ffc55540"),true,-1,true)
		for d in [0.,7.]:arrow(v,post+Vector2(0,d),Vector2.DOWN)
	for i in [0.,PI]:
		v.draw_arc(post,31,i+.18,i+PI-.18,25,NIGHT,4.4,true)
		v.draw_arc(post,31,i+.18,i+PI-.18,25,CREAM if brace else Color("#ffae75"),2.5 if brace else 2.,true)
	Ink.drop(v,post+Vector2(0,-32),GOLD,6.)

const Quay:=preload("res://quay_ink.gd")

static func sleeve(v,hand:Vector2,cloth:Texture2D)->void:
	var seam:=hand+Vector2(51,61)
	var axis:=Vector2(.53,.85)
	var cross:=axis.orthogonal()
	var length:=maxf(39.,(565.-seam.y)/axis.y)
	var far:=seam+axis*length
	var bend:=seam.lerp(far,.43)+cross*3.
	var outline:=PackedVector2Array([seam+cross*11.,bend+cross*17.,far+cross*24.,far-cross*24.,bend-cross*16.,seam-cross*12.])
	var uv:=PackedVector2Array([Vector2(.36,.33),Vector2(.29,.23),Vector2(.274,.127),Vector2(.413,.060),Vector2(.432,.19),Vector2(.49,.31)])
	v.draw_polygon(outline,PackedColorArray([Color.WHITE]),uv,cloth)
	for i in [-1.,1.]:
		var tuck:Vector2=bend+cross*i*13.
		v.draw_colored_polygon(PackedVector2Array([seam+cross*i*11.,tuck+cross*i*3.,far+cross*i*14.,tuck-cross*i*3.]),Color("#211b2e55"))
		v.draw_line(tuck-cross*i*3.,far+cross*i*14.,Color("#b1ada730"),1.5,true)

static func line_hint(v,n,flush:bool)->void:
	var words:String=n.words
	if n.ready_to_lift():
		words="就现在，跟沈娘一起提！"
	elif n.depth<=n.BANK+.1:
		words="木托贴住石阶了。再收一把，一起提。" if flush else "一头还探在外面。把木托转平。"
	elif n.foul>=0:
		words="木托抵着桩了。回一把缆，给它留点掉头的地方。"
		if n.on_post(n.hover):words="撑住这根桩，把木托往回送一截。"
	elif n.depth<282. and not n.hauling:words="两边都是桩。顺着桩缝慢慢收。"
	elif not n.hauling and absf(n.angle)>55.:words="窄头朝岸。趁现在收缆。"
	elif words.is_empty():words="木托横着过不去。握住缆绳，朝旁边带一带。"
	var tint:=GOLD if n.foul>=0 or n.ready_to_lift() else PAPER
	var how:="拖绳收放，侧拉转向　　← → 转木托　　F 握缆"
	if n.foul>=0:how="点亮起的桩或按 S 回缆　　← → 转木托"
	if n.hauling:
		how="W / S 收放　　A / D 转向　　F 松手" if n.manual_keys else "顺着绳收放，往旁边带就能转向。松手换一把。"
		if n.ready_to_lift():how="按 F 提灯" if n.manual_keys else "松手提灯"
	elif n.gripping:how="捏住木托往两边转，松手就能换去握缆。"
	Quay.caption(v,words,how,tint,BLUE if n.hauling else Color("#c3e4d9"))
	if n.hauling or n.gripping:return
	Ink.wash(v,Vector2(794,496),Vector2(221,64),.76)
	var back:bool=n.foul>=0
	Ink.action(v,n.PULL,"E","合力提灯" if flush else "收缆",n.PULL.has_point(n.hover),PAPER if back else GOLD)
	Ink.action(v,n.GIVE,"S","回缆",n.GIVE.has_point(n.hover) or n.on_post(n.hover),GOLD if back else PAPER)

static func draw(v,n,left:Vector2,right:Vector2) -> void:
	var side:int=n.grip_side if n.gripping else n.end_at(n.hover)
	var flush:bool=n.depth<=n.BANK+.1 and absf(n.angle)<=16.
	if n.foul>=0:jam(v,n.POSTS[n.foul],n.on_post(n.hover))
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
	Quay.heading(v,"两股缆过桩",n.EXIT,"起身",n.hover)
	line_hint(v,n,flush)
