extends RefCounted

static var PAN:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/caltrop_pan.webp")
const FRUIT:=preload("res://assets/water_caltrop.webp")
static var BENCH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/yoke_workbench.webp")
const SHADOW:=preload("res://assets/foot_shadow.tres")
const START:=Vector2(210,597)
const RACK:=Vector2(462,641)
const BUTTON:=Rect2(759,352,180,35)
const LIFT:=Rect2(760,479,173,43)
const BACK:=Rect2(16,16,119,37)
const FRUIT_POS:=[Vector2(-.18,-.03),Vector2(.12,-.09),Vector2(-.04,.09),Vector2(.23,.08),Vector2(-.28,.10),Vector2(.04,-.23),Vector2(-.10,-.14),Vector2(.09,.02)]
var tilt:=0.0
var swing:=0.0
var velocity:=0.0
var last_move:=Vector2.ZERO
var strides:=0.0
var travel:=0.0
var drag_side:=-1
var drag_at:=Vector2.ZERO
var drag_from:=Vector2.ZERO

static func record(world:Dictionary)->Dictionary:
	return world.get("caltrop_yoke",{"state":"set","room":"home","at":START,"left":6,"right":2})

static func spots(room:String,world:Dictionary)->Array:
	var bag:=record(world);var found:=[]
	if bag.state=="set" and bag.room==room:found.append(["chestnut_yoke",bag.at,"墙边的菱角担" if bag.at==START and room=="home" else "放下的菱角担"])
	if bag.get("loose_room","")==room:found.append(["loose_caltrop",bag.loose,"地上的红菱角"])
	return found

func carrying(g)->bool:return record(g.world).state=="carried"

func remember(g,bag:Dictionary,spots_changed:bool=false)->void:
	g.world["caltrop_yoke"]=bag
	if spots_changed:g.refresh_sketch_spots()
	g.persist()

func unpack(g)->void:
	var bag:=record(g.world)
	if bag.state!="set":return
	drag_side=-1;tilt=imbalance(bag);g.scene_walk.stop();g.moving=false;g.screen="caltrop_yoke"

func imbalance(bag:Dictionary)->float:return (float(bag.right)-float(bag.left))*.039

func shift(g,from:int)->void:
	var bag:=record(g.world)
	var a:String=["left","right"][from];var b:String=["right","left"][from]
	if int(bag[a])<=0:return
	bag[a]-=1;bag[b]+=1
	g.play_foley(preload("res://assets/wood_slide.wav"));remember(g,bag)

func reset_swing()->void:
	swing=0;velocity=0;last_move=Vector2.ZERO;strides=0;travel=0

func lift(g)->void:
	var bag:=record(g.world);bag.state="carried";drag_side=-1
	if bag.get("pocket",false):
		bag["left" if int(bag.left)<=int(bag.right) else "right"]+=1;bag.erase("pocket")
	if g.room=="home" and g.Map.Supper.where(g.world)=="hand":g.world.erase("rice_place")
	reset_swing();g.screen="walk";g.chosen_spot=""
	remember(g,bag,true);g.alert("娘说，菱角送到西渡沈娘手里就好。拐弯时慢些。",4)

func set_down(g,open:bool)->void:
	var bag:=record(g.world)
	bag.state="set";bag.room=g.room;bag.at=g.hero
	remember(g,bag,true);reset_swing()
	if open:unpack(g)

func leaving(g,dest:String)->void:
	if carrying(g) and g.room!=dest:
		if dest not in ["home","street"]:set_down(g,false)
		else:reset_swing()

func at_quay(g)->bool:
	if g.room!="street" or not carrying(g):return false
	var at:Vector2=g.local_spots.boatwoman.p if g.local_spots.has("boatwoman") else RACK
	return g.hero.distance_to(at)<77

func deliver(g)->void:
	if not at_quay(g):return
	var bag:=record(g.world)
	bag.state="given";bag.room="street";bag.at=RACK+Vector2(-3,-3);bag["received"]=int(bag.left)+int(bag.right)
	g.fact("caltrop_quay");remember(g,bag,true);reset_swing()
	if g.local_spots.has("boatwoman"):
		g.say("沈娘","红菱还带着水呢！替我谢过你娘。","她数了数，收下%d枚，把两只竹篮稳稳搁到借用台旁。"%int(bag.received))
	else:g.say("阿澄","沈娘的凳子空着。我把%d枚红菱搁在借用台边，叶子盖好，她回来就能看见。"%int(bag.received))

func action(g)->void:
	if not carrying(g):return
	if at_quay(g):deliver(g)
	else:set_down(g,true)

func pickup(g)->void:
	var bag:=record(g.world)
	if bag.get("loose_room","")!=g.room or g.hero.distance_to(bag.loose)>80:return
	bag.erase("loose");bag.erase("loose_room")
	if bag.state=="given":
		bag["keepsake"]=true;g.alert("我把落下的这一枚红菱收进自己的衣袋。")
	elif bag.state=="set":
		bag["pocket"]=true;g.alert("我把红菱收进衣袋，再挑起担时就能放回去。")
	else:
		var side:String="left" if int(bag.left)<=int(bag.right) else "right"
		bag[side]+=1;g.alert("我拣起红菱，放回轻一点的那头。")
	travel=0;remember(g,bag,true)

func motion(g,delta:Vector2,dt:float)->void:
	if not carrying(g) or dt<=0:return
	var bag:=record(g.world);var speed:=delta/dt
	var accel:=speed-last_move;last_move=speed
	var step:=minf(dt,.08)
	strides+=delta.length()*.065;travel+=delta.length()
	velocity+=clampf((-accel.x-.52*accel.y)*.009,-2.4,2.4)
	var wanted:=sin(strides)*minf(speed.length()/550.0,.55)
	velocity+=((wanted-swing)*17-velocity*3.4)*step
	swing=clampf(swing+velocity*step,-1.0,1.0)
	if travel<40 or bag.has("loose") or delta.is_zero_approx():return
	var strain:=absf(swing)+absf(imbalance(bag))*2.6
	if strain<.92:return
	var side:String="left" if int(bag.left)>=int(bag.right) else "right"
	if int(bag[side])<=0:return
	bag[side]-=1;bag["loose_room"]=g.room
	var edge:=Vector2(-21 if side=="left" else 21,6)
	var drop:Vector2=g.hero+edge
	bag["loose"]=drop if g.can_stand(drop) else g.hero-delta
	travel=0;remember(g,bag,true);g.alert("一枚红菱滚到了脚边。停下来，点它就能拣回。",3)

func side_center(i:int)->Vector2:
	return Vector2(278 if i==0 else 682,307+(1 if i==1 else -1)*sin(tilt)*145)

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_Q:g.screen="walk";drag_side=-1
		KEY_LEFT,KEY_A:shift(g,1)
		KEY_RIGHT,KEY_D:shift(g,0)
		KEY_E,KEY_ENTER,KEY_SPACE:lift(g)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if drag_side>=0:drag_at=at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if BACK.has_point(at):key(g,KEY_ESCAPE);return
		if LIFT.has_point(at):lift(g);return
		var side:=0 if at.x<480 else 1
		if ((at-side_center(side))/Vector2(151,99)).length_squared()<1.1:
			drag_from=at;drag_at=at;drag_side=side
	elif drag_side>=0:
		var side:=drag_side;drag_side=-1
		if at.distance_to(drag_from)<9 or ((at-side_center(1-side))/Vector2(155,105)).length_squared()<1.1:shift(g,side)

static func basket(v,at:Vector2,w:float,count:int)->void:
	var size:=Vector2(w,w*.65)
	v.draw_texture_rect(PAN,Rect2(at-size*.5,size),false)
	for i in clampi(count,0,8):
		var pos:Vector2=at+FRUIT_POS[i]*size
		var fs:=Vector2(w*.23,w*.18)
		v.draw_set_transform(pos,[-.25,.32,-.09,.16][i%4],Vector2.ONE)
		v.draw_texture_rect(FRUIT,Rect2(-fs*.5,fs),false)
	v.draw_set_transform(Vector2.ZERO)

static func bamboo(v,a:Vector2,mid:Vector2,b:Vector2,width:float)->void:
	var line:=PackedVector2Array()
	for i in 25:
		var t:=i/24.0
		line.append(a.lerp(mid,t).lerp(mid.lerp(b,t),t))
	v.draw_polyline(line,Color("#6a462a"),width,true)
	for i in line.size():line[i]-=Vector2(0,width*.20)
	v.draw_polyline(line,Color("#cdaa65"),width*.5,true)
	for i in [3,7,10,14,18,21]:
		var p:=line[i]
		v.draw_line(p-Vector2(0,width*.39),p+Vector2(-1,width*.43),Color("#916b37"),maxf(.85,width*.18),true)

static func binding(v, center:Vector2, angle:float, ratio:float)->void:
	v.draw_set_transform(center, angle, Vector2.ONE * ratio)
	var tail:=PackedVector2Array([Vector2(-1,0),Vector2(3,0),Vector2(6,7),Vector2(4,6),Vector2(3,8)])
	v.draw_colored_polygon(tail,Color("#932e1f"))
	v.draw_line(Vector2(1,1),Vector2(4,6),Color("#ed8a41"),.8,true)
	for i in [-2,0,2]:
		v.draw_line(Vector2(i-.6,-2),Vector2(i+.6,2),Color("#842e1a"),2.25,true)
		v.draw_line(Vector2(i-.6,-2),Vector2(i+.1,.5),Color("#ed6931"),1.6,true)
	v.draw_set_transform(Vector2.ZERO)

static func rig(v,at:Vector2,scale_:float,angle:float,sway:float,bag:Dictionary)->void:
	var direction:=Vector2(cos(angle),sin(angle))
	var tips:=[at-direction*53*scale_+Vector2(0,3)*scale_,at+direction*53*scale_+Vector2(0,3)*scale_]
	bamboo(v,tips[0]-direction*4*scale_,at-Vector2(0,8)*scale_,tips[1]+direction*4*scale_,3.8*scale_)
	binding(v,at-Vector2(0,2.5)*scale_,angle,scale_)
	for i in 2:
		var tip:Vector2=tips[i]
		var base:=tip+Vector2(sin(sway)*26,cos(sway)*28)*scale_
		for sign_ in [-1,1]:
			v.draw_line(tip,base+Vector2(14*sign_,-2)*scale_,Color("#6b5137"),maxf(1,1.6*scale_),true)
		v.draw_line(tip-Vector2(0,2)*scale_,tip+Vector2(0,2)*scale_,Color("#58341e"),2.7*scale_,true)
		v.draw_line(tip-Vector2(.5,2)*scale_,tip+Vector2(.5,1)*scale_,Color("#dda853"),1.1*scale_,true)
		basket(v,base+Vector2(0,4)*scale_,37*scale_,bag.left if i==0 else bag.right)

func draw(v,g)->void:
	var bag:=record(g.world)
	v.draw_texture_rect(BENCH if g.room=="home" else preload("res://painting_cache.gd").fetch("res://assets/cat_shed_eye.webp"),Rect2(0,0,960,540),false)
	var points:=[side_center(0),side_center(1)]
	var stand:=preload("res://assets/yoke_stand.webp")
	v.draw_texture_rect(SHADOW,Rect2(407,382,150,25),false)
	v.draw_texture_rect(stand,Rect2(425,87,110,308),false)
	var start:=Vector2(234,115-sin(tilt)*181)
	var end:=Vector2(726,115+sin(tilt)*181)
	var mid:=Vector2(480,82)
	bamboo(v,start,mid,end,13)
	binding(v,start.lerp(mid,.5).lerp(mid.lerp(end,.5),.5),tilt * .73,3.5)
	for i in 2:
		var p:Vector2=points[i]
		v.draw_texture_rect(SHADOW,Rect2(p.x-154,386,308,30),false)
		var t:float=(p.x-start.x)/(end.x-start.x)
		var knot:=start.lerp(mid,t).lerp(mid.lerp(end,t),t)
		for sign_ in [-1,1]:v.draw_line(knot,p+Vector2(112*sign_,-12),Color("#78623c"),3,true)
		v.draw_circle(knot,3.4,Color("#7a593c"),true,-1,true)
		var count:int=bag.left if i==0 else bag.right
		basket(v,p,273,count-(1 if i==drag_side else 0))
	if drag_side>=0 and (int(bag.left) if drag_side==0 else int(bag.right))>0:
		v.draw_texture_rect(FRUIT,Rect2(drag_at-Vector2(31,24),Vector2(62,48)),false)
	v.draw_rect(BACK,Color("#283a31ed"));v.center(BACK.get_center()+Vector2(0,6),"Esc　搁下",16,v.CREAM)
	v.draw_rect(Rect2(0,465,960,75),Color("#2b3b31"))
	var difference:int=int(bag.left)-int(bag.right)
	var line:="两边差不多了。顺着家门前的石路，送到西渡沈娘手里。"
	if difference>1:line="左头沉了。把左篮的红菱移几枚到右边，竹担就会抬起来。"
	if difference< -1:line="右头沉了。把右篮的红菱移几枚回来。"
	v.label_text(Vector2(30,494),line,18,v.CREAM)
	v.label_text(Vector2(31,522),"点菱角或拖过篮沿　·　← → 往那边挪一枚",15,Color("#bbc9b4"))
	v.draw_rect(LIFT,Color("#e0c28d"));v.center(LIFT.get_center()+Vector2(0,6),"挑上肩　E",18,Color("#2d342c"))

func hud(v,g)->void:
	if not carrying(g):return
	v.draw_rect(BUTTON,Color("#374734ee"));v.draw_key(BUTTON.position+Vector2(8,5),"J",23)
	v.label_text(BUTTON.position+Vector2(42,24),"把菱角送到岸边" if at_quay(g) else "歇肩，调一调担",15,v.CREAM)
