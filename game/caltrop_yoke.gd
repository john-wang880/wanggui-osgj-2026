extends RefCounted

static var PAN:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/caltrop_pan.webp")
const FRUIT:=preload("res://assets/water_caltrop.webp")
static var BENCH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/yoke_workbench.webp")
const SHADOW:=preload("res://assets/foot_shadow.tres")
const START:=Vector2(210,597)
const RACK:=Vector2(462,641)
const AGAIN:=Rect2(759,310,180,35)
const BUTTON:=Rect2(759,352,180,35)
const WALK:=Rect2(562,478,186,46)
const LIFT:=Rect2(760,479,173,43)
const BACK:=Rect2(818,16,119,37)
const Ink:=preload("res://glance_ink.gd")
const Light:=preload("res://room_light.gd")
const Mist:=preload("res://town_chart_art.gd")
const PAPER:=Color("#fff0d8")
const GOLD:=Color("#ffdb8b")
const STABLE:=Color("#bdffe2")
const SHADE:=Color("#22140d")
const FLIGHT:=.31
const FRUIT_POS:=[Vector2(-.18,-.03),Vector2(.12,-.09),Vector2(-.04,.09),Vector2(.23,.08),Vector2(-.28,.10),Vector2(.04,-.23),Vector2(-.10,-.14),Vector2(.09,.02)]
var tilt:=0.0
var swing:=0.0
var velocity:=0.0
var last_move:=Vector2.ZERO
var strides:=0.0
var travel:=0.0
const FALL:=.44
var airborne:=0.
var departed:=Vector2.ZERO
var grace:=0.
var drag_side:=-1
var drag_at:=Vector2.ZERO
var drag_from:=Vector2.ZERO
var cursor:=Vector2(-100,-100)
var picked:=-1
var flying:=-1
var vacancy:=-1
var launch:=Vector2.ZERO
var elapsed:=0.0
var span:=0.0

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
	cursor=Vector2(-100,-100);flying=-1;drag_side=-1;tilt=imbalance(bag);g.scene_walk.stop();g.moving=false;g.screen="caltrop_yoke"

func imbalance(bag:Dictionary)->float:return (float(bag.right)-float(bag.left))*.039

func settled(bag:Dictionary)->bool:
	return absi(int(bag.right)-int(bag.left))<=1

func advance(world:Dictionary,dt:float)->void:
	var bag:=record(world)
	var weight:=imbalance(bag)
	if drag_side>=0:weight+=.039 if drag_side==0 else -.039
	tilt=move_toward(tilt,weight,minf(dt,.1)*.75)
	if flying<0:return
	elapsed+=dt
	if elapsed>=span:flying=-1

func fruit_at(side:int,idx:int)->Vector2:
	return side_center(side)+FRUIT_POS[idx]*Vector2(273,273*.65)

func nearest(side:int,count:int,at:Vector2)->int:
	var best:=-1
	var shortest:=INF
	for i in count:
		var distance:=fruit_at(side,i).distance_squared_to(at)
		if distance<shortest:
			best=i
			shortest=distance
	return best

func shift(g,from:int,slot:=-1,placed:=false)->void:
	var bag:=record(g.world)
	var a:String=["left","right"][from];var b:String=["right","left"][from]
	if int(bag[a])<=0:return
	# Save the transfer immediately. A tap, key or drag only changes its path.
	drag_side=-1
	vacancy=slot
	flying=1-from
	launch=drag_at if placed else fruit_at(from,slot if slot>=0 else int(bag[a])-1)
	span=.15 if placed else FLIGHT
	elapsed=0.
	bag[a]-=1;bag[b]+=1
	g.play_foley(preload("res://assets/wood_slide.wav"));remember(g,bag)

func reset_swing()->void:
	swing=0;velocity=0;last_move=Vector2.ZERO;strides=0;travel=0
	airborne=0.;grace=0.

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
	return g.hero.distance_squared_to(at)<g.REACH_SQUARED

func deliver(g)->void:
	if not at_quay(g):return
	var bag:=record(g.world)
	bag.state="given";bag.room="street";bag.at=RACK+Vector2(-3,-3);bag["received"]=int(bag.left)+int(bag.right)
	g.notice_time=0.
	g.fact("caltrop_quay");remember(g,bag,true);reset_swing()
	if g.local_spots.has("boatwoman"):
		g.say("沈娘","红菱还带着水呢！替我谢过你娘。","她数了数，收下%d枚，把两只竹篮稳稳搁到借用台旁。"%int(bag.received),"caltrop_leaf")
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
	airborne=0.
	grace=.85
	g.play_foley(preload("res://assets/wood_slide.wav"))
	travel=0;remember(g,bag,true)

func recover(g,bag:Dictionary,delta:Vector2)->void:
	if bag.get("loose_room","")!=g.room:return
	# An explicit click on the fruit already has a walk-and-pick action.
	if g.scene_walk.spot_id=="loose_caltrop" or delta.is_zero_approx():return
	var here:Vector2=g.hero
	var gap:Vector2=bag.loose-here
	if gap.length_squared()>16.*16. or gap.length_squared()>=(gap+delta).length_squared():return
	pickup(g)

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
	grace=maxf(0.,grace-dt)
	if bag.has("loose"):
		if airborne>0.:
			airborne=maxf(0.,airborne-dt)
			if airborne<=0.:
				g.play_foley(preload("res://assets/tea_wood_tap.wav"))
				g.renderer.queue_redraw()
		else:recover(g,bag,delta)
		return
	if travel<40 or grace>0. or delta.is_zero_approx():return
	var strain:=absf(swing)+absf(imbalance(bag))*2.6
	if strain<.92:return
	var side:String="left" if int(bag.left)>=int(bag.right) else "right"
	if int(bag[side])<=0:return
	bag[side]-=1;bag["loose_room"]=g.room
	var edge:=Vector2(-21 if side=="left" else 21,6)
	var drop:Vector2=g.hero+edge
	bag["loose"]=drop if g.can_stand(drop) else g.hero-delta
	var angle:=imbalance(bag)*.8+swing*.13
	var tilt_side:=(-1. if side=="left" else 1.)
	var offset:=Vector2.from_angle(angle)*53.*tilt_side+Vector2(26.*sin(swing*.55),-59.+28.*cos(swing*.55))
	departed=g.hero+offset*(1.08 if g.room=="home" else .94)
	airborne=FALL
	if g.scene_walk.taking_yoke:g.scene_walk.stop()
	travel=0;remember(g,bag,true);g.alert("红菱滚出来了。走回去，或点它拣回。",3)

func side_center(i:int)->Vector2:
	return Vector2(278 if i==0 else 682,307+(1 if i==1 else -1)*sin(tilt)*145)

func can_depart(g)->bool:
	var bag:=record(g.world)
	return drag_side<0 and bag.state=="set" and settled(bag) and not bag.has("loose") and g.room in ["home","street"] and not at_quay(g) and not g.walking_with_father() and not g.mother_walk.hand.joined(g)

func depart(g)->void:
	if not can_depart(g):return
	lift(g)
	walk_on(g)

func walk_on(g)->void:
	g.greeting.clear()
	g.alert("石路尽头就是西渡。按 E 歇脚，也能自己走。",3.)
	g.scene_walk.take_yoke(g)

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_Q:g.screen="walk";drag_side=-1
		KEY_LEFT,KEY_A:shift(g,1)
		KEY_RIGHT,KEY_D:shift(g,0)
		KEY_E,KEY_ENTER,KEY_SPACE:lift(g)
		KEY_T:depart(g)

func over(side:int,at:Vector2)->bool:
	return ((at-side_center(side))/Vector2(155,105)).length_squared()<1.1

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	cursor=at
	if e is InputEventMouseMotion:
		if drag_side>=0:drag_at=at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if BACK.has_point(at):key(g,KEY_ESCAPE);return
		if LIFT.has_point(at):lift(g);return
		if WALK.has_point(at):depart(g);return
		var side:=0 if at.x<480 else 1
		if not over(side,at):return
		var bag:=record(g.world)
		picked=nearest(side,bag.left if side==0 else bag.right,at)
		if picked<0:return
		flying=-1;drag_from=at;drag_at=at;drag_side=side
	elif drag_side>=0:
		var side:=drag_side
		drag_side=-1
		drag_at=at
		if at.distance_to(drag_from)<9:shift(g,side,picked)
		elif over(1-side,at):shift(g,side,picked,true)

static func basket(v,at:Vector2,w:float,count:int,skip:=-1,roll:=Vector2.ZERO)->void:
	var size:=Vector2(w,w*.65)
	v.draw_texture_rect(PAN,Rect2(at-size*.5,size),false)
	for i in clampi(count,0,8):
		if i==skip:continue
		var pos:Vector2=at+FRUIT_POS[i]*size
		if i==count-1:pos+=roll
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

func flying_at(bag:Dictionary)->Vector2:
	var target:=fruit_at(flying,int(bag.left if flying==0 else bag.right)-1)
	var t:=clampf(elapsed/span,0.,1.)
	var height:=clampf(launch.distance_to(target)*.26,15.,99.)
	return launch.lerp(target,t)-Vector2(0,4.*t*(1.-t)*height)

func raised(v,at:Vector2,turn:float)->void:
	v.draw_texture_rect(SHADOW,Rect2(at-Vector2(44,0),Vector2(88,39)),false)
	v.draw_set_transform(at,turn,Vector2.ONE)
	v.draw_texture_rect(FRUIT,Rect2(-36,-28,72,56),false)
	v.draw_set_transform(Vector2.ZERO)

func rim(v,at:Vector2,ready:bool)->void:
	var tint:=STABLE if ready else GOLD
	var edge:=PackedVector2Array()
	for j in 33:edge.append(at+Vector2.from_angle(PI*(.15+.70*j/32.))*Vector2(141,82))
	v.draw_polyline(edge,Color("#471c0b99"),5,true)
	v.draw_polyline(edge,tint,1.7,true)
	for end in [edge[0],edge[-1]]:Ink.drop(v,end,tint,5.5)

func words(bag:Dictionary)->String:
	if drag_side>=0:
		if over(1-drag_side,drag_at):return "松手，红菱就落在这篮里。"
		return "把这枚红菱送到另一边。"
	if not settled(bag):
		return "左篮沉了，往右挪一枚。" if bag.left>bag.right else "右篮沉了，往左挪一枚。"
	if bag.has("loose"):return "担子稳了。还有一枚红菱落在家里。" if bag.loose_room=="home" else "担子稳了。还有一枚红菱落在街上。"
	if bag.has("pocket"):return "挑起来，衣袋里那枚也放回去。"
	return "两篮齐了。送到西渡，给沈娘尝鲜。"

func details(v,bag:Dictionary)->void:
	Mist.mist(v,Rect2(0,0,960,113),Color(SHADE,.59),Color(SHADE,0))
	Ink.wash(v,Vector2(56,13),Vector2(197,89),.84)
	Ink.heading(v,"一担红菱",Vector2(113,46),PAPER)
	Ink.wash(v,Vector2(931,20),Vector2(172,73),.89)
	Ink.action(v,BACK,"Esc","搁下",BACK.has_point(cursor),PAPER)
	Mist.mist(v,Rect2(0,371,960,129),Color(SHADE,0),Color(SHADE,.94))
	Mist.mist(v,Rect2(0,500,960,40),Color(SHADE,.94),Color("#140f0d"))
	var stable:=settled(bag) and drag_side<0
	var tint:=STABLE if stable else GOLD
	Ink.drop(v,Vector2(31,462),tint,5.)
	v.label_text(Vector2(46,469),words(bag),21,PAPER,true)
	v.draw_line(Vector2(32,486),Vector2(190,486),Color(tint,.58),1.,true)
	Ink.drop(v,Vector2(199,486),tint,3.4)
	v.label_text(Vector2(31,517),"点篮子或拖动红菱　　← → 挪一枚",16,GOLD,true)
	var hot:=LIFT.has_point(cursor)
	if stable or hot:Light.wash(v,LIFT.get_center(),Vector2(130,51),0,Color(tint,.16))
	Ink.action(v,Rect2(796,483,122,37),"E","挑上肩",hot,tint)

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
		var contact:=clampf((p.y-264.)/86.,0.,1.)
		v.draw_texture_rect(SHADOW,Rect2(p.x-162,372,324,51),false,Color(1,1,1,.52+contact*.48))
		v.draw_texture_rect(SHADOW,Rect2(p.x-111,p.y+43,222,49),false,Color(1,1,1,contact))
		var t:float=(p.x-start.x)/(end.x-start.x)
		var knot:=start.lerp(mid,t).lerp(mid.lerp(end,t),t)
		for sign_ in [-1,1]:
			var rim_at:=p+Vector2(112*sign_,-12)
			v.draw_line(knot,rim_at,Color("#54371e"),4.2,true)
			v.draw_line(knot-Vector2.RIGHT,rim_at-Vector2.RIGHT,Color("#e4b56c"),1.6,true)
		for j in range(-2,3):
			v.draw_line(knot+Vector2(j*3-1,-6),knot+Vector2(j*3+1,7),Color("#855225"),3.,true)
			v.draw_line(knot+Vector2(j*3-1,-6),knot+Vector2(j*3,1),Color("#ffd483"),1.5,true)
		var count:int=bag.left if i==0 else bag.right
		var skip:=picked if i==drag_side else -1
		if flying==i:skip=count-1
		# The last fruit rolls into the gap left by the one picked up.
		var roll:=Vector2.ZERO
		if flying==1-i and vacancy>=0 and vacancy<count:
			skip=vacancy
			roll=(fruit_at(i,vacancy)-fruit_at(i,count))*smoothstep(0.,span,elapsed)
			count+=1
		basket(v,p,273,count,skip,roll)
		if drag_side==1-i:rim(v,p,over(i,cursor))
		elif drag_side<0 and count>0 and over(i,cursor):rim(v,p,false)
	details(v,bag)
	if can_depart(g):
		Ink.action(v,Rect2(578,483,163,37),"T","沿石路去西渡",WALK.has_point(cursor),STABLE)
	if drag_side>=0:raised(v,drag_at-Vector2(0,13),-.14)
	elif flying>=0:raised(v,flying_at(bag),sin(elapsed/span*PI)*.45*(1 if flying else -1))

func returning(g)->bool:
	return g.scene_walk.spot_id=="loose_caltrop" and carrying(g)

func can_return(g)->bool:
	if not g.local_spots.has("loose_caltrop") or not carrying(g) or airborne>0.:return false
	if g.screen!="walk" or g.minimap.expanded or g.hold or g.greeting.reply.opened:return false
	if g.fish_pen.trail.swimming(g) or g.bamboo_inlet.offer(g) or g.market_lock.offer(g):return false
	return g.hero.distance_squared_to(g.local_spots.loose_caltrop.p)>=g.REACH_SQUARED

func road_label(g)->String:
	if not carrying(g) or g.screen!="walk" or g.minimap.expanded or g.hold or g.greeting.reply.opened:return ""
	if returning(g) or g.scene_walk.taking_yoke:return "先停下"
	if g.fish_pen.trail.swimming(g) or g.bamboo_inlet.offer(g) or g.market_lock.offer(g):return ""
	var bag:=record(g.world)
	if bag.has("loose"):return "回去拣红菱" if can_return(g) else ""
	if not settled(bag) or at_quay(g) or g.room not in ["home","street"]:return ""
	if g.walking_with_father() or g.mother_walk.hand.joined(g):return ""
	return "沿石路去西渡"

func road_action(g)->void:
	if road_label(g).is_empty():return
	if returning(g) or g.scene_walk.taking_yoke:
		g.scene_walk.stop()
		g.alert("停一停，担子还在肩上。",1.4)
	elif can_return(g):
		g.scene_walk.visit(g,"loose_caltrop")
		g.notice_time=0.
	else:walk_on(g)
	g.renderer.queue_redraw()

func hud(v,g)->void:
	if not carrying(g):return
	var give:=at_quay(g)
	var road:=road_label(g)
	if not road.is_empty():
		Ink.wash(v,AGAIN.get_center(),Vector2(142,37),.95)
		Ink.action(v,AGAIN,"T",road,false,GOLD)
	Ink.wash(v,BUTTON.get_center(),Vector2(142,38),.95)
	Ink.action(v,BUTTON,"J",("送给沈娘" if g.local_spots.has("boatwoman") else "放在借用台边") if give else "歇肩，调一调担",give,GOLD if give else PAPER)
