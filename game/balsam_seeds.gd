extends RefCounted

static var BRANCH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/balsam_branch.webp")
const Bloom:=preload("res://seed_bloom.gd")
const Gift:=preload("res://seed_keepsake.gd")
const Wing:=preload("res://seed_butterfly.gd")
const POD:=preload("res://assets/balsam_pod.webp")
static var SPLIT: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/balsam_split.webp")
const CLOTH:=preload("res://assets/balsam_cloth.webp")
const POCKET:="裹凤仙籽的手帕"
const PLACES:=["balsam_by_home","balsam_by_tea"]
const FEET:=[Vector2(274,480),Vector2(1108,458)]
const NAMES:=["家门外的石缝","茶铺前的石缝"]
const POD_RECT:=Rect2(324,98,139,90)
const SPLIT_RECT:=Rect2(324,76,145,123)
const START:=Vector2(426,123)
const CATCH_Y:=341.0
const GROUND:=441.0
const GRAVITY:=450.0
const SPEEDS:=[Vector2(-108,-116),Vector2(12,-175),Vector2(102,-97),Vector2(185,-151),Vector2(267,-111)]
const PEEK:=Rect2(814,420,132,32)
const ACTION:=Rect2(22,487,174,34)
const BACK:=Rect2(818,16,119,32)
const SOW_CLOTH:=Rect2(28,355,230,89)
enum {FLYING,STONE,KEPT}
var sweep:=preload("res://pod_sweep.gd").new()
var marks:Array=[]
var time:=0.0
var cloth:=543.0
var target:=543.0
var moving:=0
var paused:=false
var planting:=preload("res://seed_sowing.gd").new()
var site:=0
var picked:=false
var finger:=Vector2.INF
var reply:=""

static func stock(world:Dictionary)->int:
	var seen:Array=world.get("balsam_seeds",[])
	var planted:Array=world.get("balsam_sown",[])
	return maxi(0,seen.count(KEPT)-planted.size())

static func shows(world:Dictionary,i:int)->bool:
	return stock(world)>0 or world.get("balsam_sown",[]).has(i)

func open(g)->void:
	g.garden.rest(g);sweep.reset()
	marks=g.world.get("balsam_seeds",[]).duplicate()
	time=g.world.get("pod_flight",0.0);cloth=g.world.get("pod_cloth_x",543.0)
	target=cloth;moving=0;reply="";paused=false
	g.screen="balsam_pod"

func keep(g)->void:
	if not marks.is_empty():
		g.world["balsam_seeds"]=marks.duplicate();g.world["pod_flight"]=time
	g.world["pod_cloth_x"]=cloth;g.persist()

func open_pod(g)->void:
	if not marks.is_empty():return
	time=0;marks=[FLYING,FLYING,FLYING,FLYING,FLYING];reply=""
	g.play_foley(preload("res://assets/paper_rustle.wav"));keep(g)

func airborne(i:int,t:float)->Vector2:
	return START+SPEEDS[i]*t+Vector2.DOWN*(GRAVITY*.5*t*t)

func at_height(i:int,y:float)->float:
	var vy:float=SPEEDS[i].y
	return (sqrt(vy*vy+2*GRAVITY*(y-START.y))-vy)/GRAVITY

func ground(i:int)->Vector2:
	return Vector2(airborne(i,at_height(i,GROUND)).x,GROUND+sin(i*2.1)*8)

func collect(g,i:int)->void:
	marks[i]=KEPT;g.fact("balsam_seedcloth")
	keep(g)
	if stock(g.world)==1:g.refresh_sketch_spots()

func nearest_stone(x:float)->int:
	var nearest:=-1;var distance:=INF
	for i in marks.size():
		if marks[i]!=STONE:continue
		var delta:=absf(ground(i).x-x)
		if delta<distance:distance=delta;nearest=i
	return nearest

func pick_here(g,x:float)->void:
	var i:=nearest_stone(x)
	if i>=0 and absf(ground(i).x-x)<87:
		sweep.take(g,self,i);g.play_foley(sweep.RUSTLE)
	elif i>=0:reply="挪到那粒褐色小籽跟前，再拾起来。"

func end(g)->void:
	for i in marks.size():
		if marks[i]==FLYING:marks[i]=STONE
	keep(g);moving=0;g.screen="eaves_garden";g.refresh_sketch_spots()

func focus_lost(g)->void:
	sweep.release();moving=0;target=cloth;paused=true;keep(g)

func animating()->bool:
	# A missed seed still twinkles until it is picked up.
	return not paused and (moving!=0 or target!=cloth or not sweep.jumps.is_empty() or marks.has(FLYING) or marks.has(STONE))

func pod_zone(at:Vector2)->int:
	if BACK.has_point(at):return 1
	if ACTION.has_point(at):return 2
	if marks.is_empty() and POD_RECT.grow(8).has_point(at):return 3
	return 0

func paint_pointer(g,e:InputEventMouse,at:Vector2)->bool:
	var motion:=e is InputEventMouseMotion
	if g.screen=="balsam_sow":
		var hand:=picked
		var before:int=planting.zone(self,g,planting.hover)
		sow_pointer(g,e,at)
		return not motion or hand or before!=planting.zone(self,g,at)
	var old:=pod_zone(sweep.finger)
	pointer(g,e,at)
	# Actual cloth motion is drawn by tick, even if the mouse has stopped.
	return not motion or old!=pod_zone(at) or marks.has(STONE)

func tick(g,dt:float)->void:
	if paused:return
	var span:=minf(dt,.12)
	sweep.tick(span)
	var old_cloth:=cloth
	if moving!=0:target=clampf(cloth+moving*380*span,103,854)
	cloth=move_toward(cloth,target,span*720)
	if sweep.scooping and marks.has(STONE) and old_cloth!=cloth:
		sweep.stroke(g,self,Vector2(old_cloth,GROUND),Vector2(cloth,GROUND))
	if marks.is_empty() or not marks.has(FLYING):return
	var old:=time
	time+=span
	for i in marks.size():
		if marks[i]!=FLYING:continue
		var meet:=at_height(i,CATCH_Y)
		if old<meet and time>=meet:
			var x:=lerpf(old_cloth,cloth,(meet-old)/span)
			if absf(airborne(i,meet).x-x)<=73:
				collect(g,i);continue
		if time>=at_height(i,GROUND):
			marks[i]=STONE;keep(g)

func key(g,k:Key,down:bool)->void:
	if not down:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:sweep.scooping=false
		if (moving>0 and k in [KEY_D,KEY_RIGHT]) or (moving<0 and k in [KEY_A,KEY_LEFT]):moving=0;target=cloth
		return
	match k:
		KEY_ESCAPE,KEY_F:end(g)
		KEY_E,KEY_ENTER,KEY_SPACE:
			if marks.is_empty():open_pod(g)
			elif marks.has(STONE):
				sweep.scooping=true
				pick_here(g,cloth)
			elif not marks.has(FLYING):end(g)
		KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
			moving=-1 if k in [KEY_A,KEY_LEFT] else 1
			target=clampf(cloth+moving*13,103,854)

func pointer(g,e:InputEvent,at:Vector2)->void:
	sweep.finger=at
	if e is InputEventMouseMotion:
		if sweep.anchor.is_finite():sweep.drag(g,self,at)
		if at.y>231 and at.y<477:target=clampf(at.x,103,854);moving=0
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if sweep.anchor.is_finite():sweep.drag(g,self,at)
		sweep.anchor=Vector2.INF
		return
	if BACK.has_point(at):end(g);return
	if marks.is_empty() and (POD_RECT.grow(8).has_point(at) or ACTION.has_point(at)):
		open_pod(g);return
	if marks.has(STONE) and absf(at.y-GROUND)<=38.:
		sweep.drag(g,self,at)
		return
	if ACTION.has_point(at):
		if marks.has(STONE):pick_here(g,cloth)
		elif not marks.has(FLYING):end(g)
		return
	if at.y>231 and at.y<477:target=clampf(at.x,103,854);moving=0

func draw_seed(v,at:Vector2,tilt:float,r:=4.6)->void:
	v.draw_set_transform(at,tilt,Vector2(1,.69))
	v.draw_circle(Vector2.ZERO,r+1,Color("#493820"),true,-1,true)
	v.draw_circle(Vector2(-.3,-.5),r-.3,Color("#795432"),true,-1,true)
	v.draw_circle(Vector2(-r*.28,-r*.28),r*.28,Color("#d7af73"),true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	v.draw_texture_rect(BRANCH,Rect2(0,0,960,540),false)
	v.draw_texture_rect(POD if marks.is_empty() else SPLIT,POD_RECT if marks.is_empty() else SPLIT_RECT,false)
	if marks.is_empty() and POD_RECT.grow(8).has_point(sweep.finger):
		sweep.Ink.ring(v,START,sweep.Ink.HONEY)
	sweep.Light.wash(v,Vector2(cloth,407),Vector2(114,17),0,Color("#4734196e"))
	v.draw_texture_rect(CLOTH,Rect2(cloth-98,313,196,78),false)
	sweep.contents(v,g,self)
	for i in marks.size():
		if marks[i]==FLYING:
			var at:=airborne(i,time)
			var trail:Vector2=(SPEEDS[i]+Vector2.DOWN*GRAVITY*time).normalized()*8
			v.draw_line(at-trail,at,Color("#87745b86"),2,true);draw_seed(v,at,time*(4+i))
		elif marks[i]==STONE:sweep.on_stone(v,self,i)
	sweep.captions(v,g,self)

func plant_pos(g)->Vector2:
	return (FEET[site]-g.cam)*g.zoom_factor

func visit(g,i:int)->void:
	if g.world.get("balsam_sown",[]).has(i):
		if g.notes.has(g.seed_rain.PAGES[i]):Bloom.read(g,i)
		else:g.say("阿澄","碎瓦还立在这里。拿一片荷叶，给它浇点雨水吧。")
		return
	if stock(g.world)==0:return
	site=i;picked=false;finger=Vector2.INF;planting.reset();g.scene_walk.stop()
	g.screen="balsam_sow"

func sow(g)->void:
	if not picked or stock(g.world)==0:return
	var places:Array=g.world.get("balsam_sown",[]).duplicate()
	if places.has(site):return
	places.append(site);g.world["balsam_sown"]=places
	g.fact(PLACES[site]);g.screen="walk";picked=false
	g.refresh_sketch_spots();g.alert("籽落在松土里。我立了一片碎瓦作记号。");g.persist()

func sow_key(g,k:Key)->void:
	if k==KEY_ESCAPE:g.screen="walk";picked=false;return
	if k in [KEY_ENTER,KEY_E,KEY_SPACE]:
		if picked:sow(g)
		else:
			planting.held=stock(g.world)-1
			picked=true;finger=plant_pos(g)+Vector2(0,-22)

func sow_pointer(g,e:InputEvent,at:Vector2)->void:
	planting.pointer(self,g,e,at)

func draw_sow(v,g)->void:
	planting.draw(v,g,self)

func butterfly(g,i:int)->bool:
	return g.room=="street" and g.screen=="walk" and not g.world.get("balsam_sown",[]).has(i) and stock(g.world)>0

func touches(g,place:Vector2,i:int)->bool:
	if place.distance_squared_to(FEET[i])<24*24:return true
	if Bloom.touches(g,FEET[i],i,place):return true
	return butterfly(g,i) and place.distance_squared_to(Wing.at(FEET[i],g.age,i))<16*16

func street(v,g)->void:
	for i in 2:
		if not shows(g.world,i):continue
		var pos:Vector2=FEET[i]
		if not v.street_bounds().grow(12).has_point(pos):continue
		v.draw_colored_polygon(PackedVector2Array([pos+Vector2(-18,0),pos+Vector2(-5,-5),pos+Vector2(10,-4),pos+Vector2(19,0),pos+Vector2(4,4)]),Color("#6d5946"))
		v.draw_line(pos-Vector2(12,1),pos+Vector2(12,-2),Color("#534332"),1.4,true)
		if g.world.get("balsam_sown",[]).has(i):
			v.draw_colored_polygon(PackedVector2Array([pos+Vector2(-4,0),pos+Vector2(-3,-9),pos+Vector2(4,-12),pos+Vector2(6,-3),pos+Vector2(2,1)]),Color("#b77153"))
			v.draw_line(pos+Vector2(-3,-9),pos+Vector2(4,-12),Color("#e1b88c"),1.2,true)
			Bloom.draw(v,g,i,pos)
			Gift.street(v,g,i,pos)
		elif butterfly(g,i):Wing.draw(v,pos,g.age,i)
