extends RefCounted

const STANDING:=preload("res://assets/egret_standing.webp")
const FEEDING:=preload("res://assets/egret_feeding.webp")
static var WINGS:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/egret_wingbeat.webp")
const FISH:=preload("res://assets/quay_carp.webp")
const SNAG:=preload("res://assets/river_snag.webp")
const STOPS:=[Vector2(224,314),Vector2(464,135),Vector2(809,164),Vector2(859,185)]
const LOOKOUT:=[Vector2(290,293),Vector2(469,201),Vector2(777,215),Vector2(837,236)]
const PLACES:=["西渡沉木边","桃树下的石尖","听鸟棚边","芦苇脚下"]
const WING_ORDER:=[0,1,2,1]
const FLIGHT:=2.9

var perch:=0
var before:=0
var flight:=FLIGHT
var quiet:=0.0
var settle:=0.0
var words:=""
var caption_time:=0.0
var attentive:=true

func open(w:Dictionary)->void:
	perch=clampi(int(w.get("skiff_egret_perch",0)),0,3)
	before=perch;flight=FLIGHT;settle=.55;quiet=0;words="";caption_time=0;attentive=true

func quiet_inputs()->void:
	quiet=0;attentive=false

func bird_hit(at:Vector2)->bool:
	if flight<FLIGHT:return false
	var size:=Vector2(47,43) if perch==0 else Vector2(39,37)
	return Rect2(STOPS[perch]-Vector2(size.x*.5,size.y),size+Vector2(0,5)).has_point(at)

func look(g,skiff)->void:
	attentive=true
	if skiff.pos.distance_to(STOPS[perch])<=80:
		skiff.brake(g)
		words="我把桨放平。它还站在那儿。"
	else:
		skiff.course.clear();skiff.held.clear();skiff.aim=LOOKOUT[perch];skiff.anchored=false
		words="水边有一抹白。留一点距离，划过去看看。"
	caption_time=2.6

func take_off(g,disturbed:bool)->void:
	before=perch;perch=perch+1 if perch<2 else (3 if perch==2 else 2)
	flight=0;quiet=0;settle=.7
	words="桨边的浪扑过去了。它一抬腿就飞了起来。" if disturbed else "它把颈子收起来，贴着河面飞过去了。"
	caption_time=3
	g.world["skiff_egret_perch"]=perch
	g.persist()

func tick(g,skiff,dt:float)->void:
	caption_time=maxf(0,caption_time-dt)
	if flight<FLIGHT:
		flight=minf(FLIGHT,flight+dt);return
	settle=maxf(0,settle-dt)
	if not attentive or settle>0 or (g.notes.has("skiff_egret") and g.screen!="skiff_fieldbook"):return
	var distance:float=skiff.pos.distance_to(STOPS[perch])
	if distance<44 and skiff.velocity.length()>42:
		take_off(g,true);return
	if distance>82 or skiff.velocity.length()>10 or skiff.aim.is_finite() or skiff.course.tracing:
		quiet=0;return
	var previous:=quiet
	quiet+=dt
	if previous<1.15 and quiet>=1.15:
		words="尖嘴往水里一探。它叼起一尾小鱼，仰起脖子吞了下去。"
		caption_time=2.8
		if not g.world.has("egret_first_fish"):
			g.world["egret_first_fish"]=perch;g.persist()
	if quiet<3.1:return
	if perch<2 or g.notes.has("skiff_egret"):take_off(g,false)
	else:
		words="白鹭收了翅，落在听鸟棚这一岸。芦根边的水又静了。";caption_time=4
		g.fact("skiff_egret");g.persist()

func ripple(v,at:Vector2,t:float)->void:
	var arc:=PackedVector2Array()
	for j in 19:
		var a:=PI*.05+PI*1.8*j/18.0
		arc.append(at+Vector2(cos(a)*(3+13*t),sin(a)*(.7+3*t)))
	v.draw_polyline(arc,Color(.92,.91,.75,.62*(1-t)),1,true)

func pose()->int:
	if flight<FLIGHT:return 2
	return 1 if quiet>=1.15 and quiet<2.15 else 0

func surface()->Vector2:
	var t:=minf(flight/FLIGHT,1.0)
	return STOPS[before].lerp(STOPS[perch],smoothstep(0,1,t))

func subject()->Vector2:
	if flight>=FLIGHT:return STOPS[perch]-Vector2(0,10 if pose()==1 else 17)
	var height:=sin(flight/FLIGHT*PI)*minf(55,STOPS[before].distance_to(STOPS[perch])*.20)
	return surface()-Vector2(0,10+height)

func span()->float:
	return lerpf(62.0 if before==0 else 53.0,53.0,flight/FLIGHT)

# Measured in river coordinates. The reflection doesn't need to fit in
# the frame, but the head and the tips of the wings should.
func silhouette()->Rect2:
	if flight<FLIGHT:
		var extent:=span()
		return Rect2(subject()-Vector2(.5,.54)*extent,Vector2.ONE*extent)
	var feeding:=pose()==1
	var tex:=FEEDING if feeding else STANDING
	var height:float=(24 if feeding else 39) if perch==0 else (18 if feeding else 29)
	var size:=Vector2(height*tex.get_width()/tex.get_height(),height)
	return Rect2(STOPS[perch]-size*Vector2(.49,1),size)

func draw(v,camera:Transform2D)->void:
	v.draw_texture_rect(SNAG,Rect2(189,308,62,13),false)
	if flight<FLIGHT:
		var start:Vector2=STOPS[before];var end:Vector2=STOPS[perch]
		var water:=surface()
		var p:=subject()
		var frame:int=WING_ORDER[floori(flight*6.8)%4]
		var size:=span()
		var src:=Rect2(frame*300,0,300,300)
		var facing:=1.0 if end.x>=start.x else -1.0
		v.draw_set_transform_matrix(camera*Transform2D(0,Vector2(facing,.3),0,water+Vector2(3,2)))
		v.draw_texture_rect_region(WINGS,Rect2(-size*.5,-size*.54,size,size),src,Color("#36594442"))
		v.draw_set_transform_matrix(camera*Transform2D(0,Vector2(facing,1),0,p));v.draw_texture_rect_region(WINGS,Rect2(-size*.5,-size*.54,size,size),src)
		return
	var foot:Vector2=STOPS[perch]
	var feeding:=pose()==1
	var tex:=FEEDING if feeding else STANDING
	var outline:=silhouette()
	var size:=outline.size
	var h:=size.y
	var at:=outline.position
	v.draw_texture_rect(tex,Rect2(foot-Vector2(size.x*.49,0),Vector2(size.x,-h*.26)),false,Color("#7096854d"))
	v.draw_texture_rect(tex,Rect2(at,size),false)
	if feeding:
		var beak:=foot-Vector2(size.x*.47,2)
		ripple(v,beak,quiet-1.15)
		if quiet>1.6:v.draw_texture_rect(FISH,Rect2(beak-Vector2(3,1),Vector2(9,4)),false)
	elif quiet>=2.15 and quiet<2.6:
		v.draw_texture_rect(FISH,Rect2(at+Vector2(-2,h*.12),Vector2(8,4)),false)
