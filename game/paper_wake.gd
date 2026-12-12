extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const PAGE:=Rect2(360,500,271,37)
const GOLD:=Color("#ffda91")
const FOAM:=Color("#f8ffdd")
const JADE:=Color("#a5ffdd")

static func gate(v,b)->void:
	var at:Vector2=b.FAR_REED.lerp(b.NEAR_REED,.5)
	var shade:=JADE if b.arrived else GOLD
	Ink.Light.wash(v,at,Vector2(58,26),0,Color(shade,.45))
	for pt in [b.FAR_REED,b.NEAR_REED]:
		v.draw_set_transform(pt,0,Vector2(1,.27))
		v.draw_arc(Vector2.ZERO,10.,0,TAU,18,Color(FOAM,.69),2.,true)
		v.draw_set_transform(Vector2.ZERO)
	for sign_ in [-1.,1.]:
		var tip:=at+Vector2(0,sign_*13)
		Ink.drop(v,tip,Ink.SHADOW,6.)
		Ink.drop(v,tip,shade,4.5)
	if b.arrived:Ink.Light.wash(v,b.pos,Vector2(59,38),0,Color("#ffda8ea8"))

static func bow(v,b)->void:
	var heading:Vector2=b.push_direction()
	if heading.is_zero_approx():return
	var tail:Vector2=b.pos+heading*38.
	var length_:=39. if b.steering else 21.
	var tip:=tail+heading*length_
	var fin:=tip-heading*10.
	var wing:=heading.orthogonal()*5.
	var path:=PackedVector2Array([tail,tip,fin+wing,tip,fin-wing])
	v.draw_polyline(path,Ink.SHADOW,3.7,true)
	v.draw_polyline(path,JADE if b.steering else FOAM,1.8,true)
	if b.steering:
		Ink.Light.wash(v,b.cursor,Vector2(27,15),0,Color("#ffe290b5"))

static func caption(b,s)->String:
	if b.arrived:return "纸船穿过苇门了！这趟用了 %d 片石头。"%b.throws
	if b.steering:return "朝想去的地方拖，松手往船后掷一片。"
	if s.flying:return "水纹碰到船舷，船就会动。"
	if b.pos.x>=b.FAR_REED.x:return "错过了。先把船送回红旗左边。"
	if b.throws==0:return "按住纸船，朝两面红旗之间拖，再松手。"
	if b.push_direction().is_zero_approx():return "靠近船舷落石，或从船上拖出一个方向。"
	return "看船头的箭头，水纹会把纸船推向那边。"

static func footer(v,b,s)->void:
	v.label_text(Vector2(363,493),caption(b,s),18,GOLD if b.arrived else v.CREAM,true)
	var hint:="也可以点水面   ·   方向键移动白圈    空格掷出"
	if b.arrived:
		Ink.action(v,b.AGAIN,"R","再放一只",false,GOLD)
		Ink.action(v,PAGE,"Tab","看看手记里的纸船",false,JADE)
		return
	v.label_text(Vector2(364,522),hint,15,Color("#cdeddd"),true)
