extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Light := preload("res://room_light.gd")
const Chart := preload("res://town_chart_art.gd")
const Mat := preload("res://cat_pounce.gd")
const PAGE := Rect2(0,0,960,540)
const FLIP := Rect2(763,477,168,49)
const DOWN := Rect2(580,166,111,98)
const DARK := Color("#0a2120")
const EDGE := Vector2(144,567)
const LEFT := Vector2(0,525)
const RIGHT := Vector2(355,536)
const SIZE := Vector2(355,582)
# Corners of the plate in the hands, in the coordinates of the final shot.
const PLATE := [Vector2(158,76),Vector2(815,122),Vector2(684,444),Vector2(158,398)]

static func pane(v, texture:Texture2D, a:Vector2, b:Vector2, top_a:Vector2, top_b:Vector2, ua:Vector2, ub:Vector2)->void:
	# Carry each upright past the rim so the feet overlap the plate.
	var aa:=a+(a-top_a)*((SIZE.y-ua.y)/ua.y)
	var bb:=b+(b-top_b)*((SIZE.y-ub.y)/ub.y)
	var u:=ua.x/SIZE.x
	var w:=ub.x/SIZE.x
	v.draw_colored_polygon(PackedVector2Array([top_a,top_b,bb,aa]),Color.WHITE,
		PackedVector2Array([Vector2(u,0),Vector2(w,0),Vector2(w,1),Vector2(u,1)]),texture)

static func lift(v,g,page) -> void:
	var t := smoothstep(0.,.68,page.tilt)
	var approaching := t*t
	v.draw_texture_rect(Mat.MAT,PAGE,false,Color("#95ada7"))
	Chart.mist(v,PAGE,Color(DARK,.36),Color(DARK,.65))
	Light.wash(v,Vector2(481,388),Vector2(179,32),.035,Color("#111811db",.91*(1.-t)))
	# Two horizontal axes of the lamp after yaw and pitch. The footprint
	# changes sign as the lower rim passes the viewer's horizon.
	var yaw:=.6*(1.-t)
	var pitch:=-.21+.735*t
	var size:float=151.+(PLATE[1].x-PLATE[0].x-151.)*approaching
	var front:=Vector2(460,374).lerp(PLATE[0],approaching)
	var far:Vector2=front+size*Vector2(cos(yaw),sin(yaw)*sin(pitch))+Vector2(0,PLATE[1].y-PLATE[0].y)*approaching
	var left:=front+size*Vector2(-sin(yaw),cos(yaw)*sin(pitch))
	var height:=size*2.21*cos(pitch)
	var corner:=front+Vector2(115*t,-height)
	var end:=far+Vector2(-114*t,-height+19)
	var wing:=corner+(left-front)*(1.-.31*t)
	if pitch>.0001:
		var uv:=PackedVector2Array()
		for pt in PLATE:uv.append((page.BACK_CROP.position+pt*page.BACK_CROP.size/PAGE.size)/page.BACK.get_size())
		var points:=PackedVector2Array([front,far,far+left-front+Vector2(PLATE[2].x-PLATE[1].x,0)*approaching,left])
		var value:=lerpf(.39,1.,t)
		v.draw_colored_polygon(points,Color(value,value,value),uv,page.BACK)
		# Rolled metal along the junction, behind the two little feet.
		v.draw_polyline(points.slice(1,4),Color("#413631"),size*.012,true)
		v.draw_line(front,left,Color("#574736"),size*.015,true)
		v.draw_line(left,front,Color("#bb915c"),size*.003,true)
	v.draw_colored_polygon(PackedVector2Array([front.lerp(corner,.047),far.lerp(end,.047),far,front]),Color("#483e35"))
	v.draw_line(front,far,Color("#bc9663"),size*.005,true)
	# The left pane turns away when its two uprights line up.
	if (left-front).cross(corner-front)>32.:
		pane(v,page.BODY,left,front,wing,corner,LEFT,EDGE)
	pane(v,page.BODY,front,far,corner,end,EDGE,RIGHT)
	if g.world.get("lit",false):
		Light.lantern(v,front.lerp(far,.25).lerp(corner.lerp(end,.25),.34),112)
	if page.tilt>.61:
		v.draw_texture_rect_region(page.BACK,PAGE,page.BACK_CROP,Color(1,1,1,smoothstep(.61,.79,page.tilt)))
	if page.tilt==0. and not page.turned:
		var p:=Vector2(633,213)
		Ink.wash(v,p,Vector2(70,66))
		v.center(p+Vector2(0,-10),"往下翻",17,Ink.GREEN,true)
		for y in [7,15]:
			v.draw_polyline(PackedVector2Array([p+Vector2(-7,y),p+Vector2(0,y+7),p+Vector2(7,y)]),Ink.GREEN,2,true)

static func draw(v,g,page) -> void:
	if page.pair.open:page.pair.draw(v,g,page);return
	if page.turned and not page.rolling():v.draw_texture_rect_region(page.BACK,PAGE,page.BACK_CROP)
	else:lift(v,g,page)
	Chart.mist(v,Rect2(0,0,960,99),Color(DARK,.93),Color(DARK,0))
	Chart.mist(v,Rect2(0,349,960,125),Color(DARK,0),Color(DARK,.99))
	v.draw_rect(Rect2(0,474,960,66),DARK)
	Ink.heading(v,"灯底的印子",Vector2(147,48),v.CREAM)
	v.center(page.CLOSE.get_center()+Vector2(0,5),"Esc   收起",16,v.MINT)
	if page.rolling():return
	if page.turned and g.world.get("lamp_pattern",false):g.testimony.button(v,page.MATCH_PAPER,"R　拿纸样比对")
	if page.turned and page.crescent.glint>=0.:page.crescent.light_crease(v)
	if page.turned and page.focus==1:page.crescent.draw(v)
	if page.turned and page.focus>=0 and not page.crescent.active():
		var at:Vector2=page.SPOTS[page.focus]
		var radius:float=page.RADII[page.focus]
		for angle:float in [-2.7,.44]:
			v.draw_arc(at,radius,angle,angle+.74,12,DARK,4,true)
			v.draw_arc(at,radius,angle,angle+.74,12,Ink.HONEY,1.6,true)
		var pos:=at+Vector2(radius+73,-36)
		Ink.wash(v,pos,Vector2(96,32))
		v.center(pos+Vector2(0,6),page.MARKS[page.focus],17,v.CREAM,true)
	var words:String=page.feedback
	if page.crescent.active():words="沿着铜片上的月牙，从一头摸到另一头。"
	elif words=="":words="那一锤滑了，打出弯弯的一道。我还记得。" if page.turned else "我替爹补过一盏这样的灯。翻过来看看。"
	v.label_text(Vector2(38,450),words,22,v.CREAM,true)
	if page.turned:
		v.label_text(Vector2(38,501),"沿着凹痕拖动，或按住 Z 描下",16,v.MINT)
		if page.pair.ready(g,page):Ink.action(v,page.pair.INVITE,"U","和娘一起辨认",false,Ink.HONEY)
		v.label_text(Vector2(615,501),"← →   换一处",16,v.MINT)
		Ink.action(v,FLIP,"E","细看",false,Ink.HONEY)
	else:
		v.label_text(Vector2(38,501),"按住灯身往下翻",16,v.MINT)
		Ink.action(v,FLIP,"E","翻到灯底",false,Ink.HONEY)
