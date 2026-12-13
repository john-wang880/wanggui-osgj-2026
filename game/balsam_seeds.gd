extends RefCounted

static var BRANCH: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/balsam_branch.webp")
const Wing:=preload("res://seed_butterfly.gd")
const POD:=preload("res://assets/balsam_pod.webp")
const SPLIT:=preload("res://assets/balsam_split.webp")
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
var marks:Array=[]
var time:=0.0
var cloth:=543.0
var target:=543.0
var moving:=0
var paused:=false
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
	g.garden.rest(g)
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
		collect(g,i);reply="指尖拈起一粒，放进帕里。"
	elif i>=0:reply="挪到那粒褐色小籽跟前，再拾起来。"

func end(g)->void:
	for i in marks.size():
		if marks[i]==FLYING:marks[i]=STONE
	keep(g);moving=0;g.screen="eaves_garden";g.refresh_sketch_spots()

func focus_lost(g)->void:
	moving=0;target=cloth;paused=true;keep(g)

func tick(g,dt:float)->void:
	if paused:return
	var span:=minf(dt,.12)
	var old_cloth:=cloth
	if moving!=0:target=clampf(cloth+moving*380*span,103,854)
	cloth=move_toward(cloth,target,span*720)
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
		if (moving>0 and k in [KEY_D,KEY_RIGHT]) or (moving<0 and k in [KEY_A,KEY_LEFT]):moving=0;target=cloth
		return
	match k:
		KEY_ESCAPE,KEY_F:end(g)
		KEY_E,KEY_ENTER,KEY_SPACE:
			if marks.is_empty():open_pod(g)
			else:pick_here(g,cloth)
		KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
			moving=-1 if k in [KEY_A,KEY_LEFT] else 1
			target=clampf(cloth+moving*13,103,854)

func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if at.y>231 and at.y<477:target=clampf(at.x,103,854);moving=0
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed:return
	if BACK.has_point(at):end(g);return
	if marks.is_empty() and (POD_RECT.grow(8).has_point(at) or ACTION.has_point(at)):
		open_pod(g);return
	if at.y>GROUND-26 and at.y<GROUND+25:
		var i:=nearest_stone(at.x)
		if i>=0 and ground(i).distance_to(at)<24:collect(g,i);return
	if ACTION.has_point(at):pick_here(g,cloth);return
	if at.y>231 and at.y<477:target=clampf(at.x,103,854);moving=0

func draw_seed(v,at:Vector2,tilt:float,r:=4.6)->void:
	v.draw_set_transform(at,tilt,Vector2(1,.69))
	v.draw_circle(Vector2.ZERO,r+1,Color("#493820"),true,-1,true)
	v.draw_circle(Vector2(-.3,-.5),r-.3,Color("#795432"),true,-1,true)
	v.draw_circle(Vector2(-r*.28,-r*.28),r*.28,Color("#d7af73"),true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

func scatter(v,center:Vector2,total:int)->void:
	for i in total:
		draw_seed(v,center+Vector2((i%3-1)*14+sin(i)*4,floori(i/3.0)*9),i*2.1,4.7)

func draw(v,g)->void:
	v.draw_texture_rect(BRANCH,Rect2(0,0,960,540),false)
	v.draw_texture_rect(POD if marks.is_empty() else SPLIT,POD_RECT if marks.is_empty() else SPLIT_RECT,false)
	g.testimony.button(v,BACK,"Esc  回瓦盆")
	v.draw_texture_rect(CLOTH,Rect2(cloth-98,313,196,78),false)
	scatter(v,Vector2(cloth,360),stock(g.world))
	for i in marks.size():
		if marks[i]==FLYING:
			var at:=airborne(i,time)
			var trail:Vector2=(SPEEDS[i]+Vector2.DOWN*GRAVITY*time).normalized()*8
			v.draw_line(at-trail,at,Color("#87745b86"),2,true);draw_seed(v,at,time*(4+i))
		elif marks[i]==STONE:
			var at:=ground(i)
			v.draw_line(at+Vector2(-4,3),at+Vector2(6,3),Color("#493b3450"),3,true)
			draw_seed(v,at,i*.83)
	v.draw_rect(Rect2(0,477,960,63),Color("#283e35ee"))
	if marks.is_empty():g.testimony.button(v,ACTION,"E  碰一下果荚")
	elif marks.has(STONE):g.testimony.button(v,ACTION,"E  拾脚边的籽")
	else:v.center(ACTION.get_center()+Vector2(0,5),"帕里 · %d 粒"%stock(g.world),18,Color("#f0ddae"),true)
	var help:="把手帕张在下边，再碰一下那枚鼓起来的果荚。"
	if not marks.is_empty():
		if marks.has(FLYING):help="看着弹出去的籽，挪帕子去接。"
		elif marks.has(STONE):help=reply if reply!="" else "有的籽掉在石缝旁。伸手点它，还拾得回来。"
		else:help="这几粒收好了。家门外和茶铺前的石缝里都有松土。"
	v.label_text(Vector2(214,502),help,16,Color("#fcf1d9"))
	var controls:="Esc 回瓦盆" if marks.count(KEPT)==SPEEDS.size() else "鼠标在帕边移动，或按住 A / D"
	v.label_text(Vector2(214,525),controls,13,Color("#cbd9c5"))

func plant_pos(g)->Vector2:
	return (FEET[site]-g.cam)*g.zoom_factor

func visit(g,i:int)->void:
	if g.world.get("balsam_sown",[]).has(i):
		g.say("阿澄","碎瓦还立在这里。底下压着我那一粒凤仙籽。");return
	if stock(g.world)==0:return
	site=i;picked=false;finger=Vector2.INF;g.scene_walk.stop()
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
		else:picked=true;finger=plant_pos(g)+Vector2(0,-24)

func sow_pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if picked:finger=at
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if picked and plant_pos(g).distance_to(at)<32:sow(g);return
	if not e.pressed:return
	if BACK.has_point(at):picked=false;g.screen="walk"
	elif SOW_CLOTH.has_point(at):picked=true;finger=at

func draw_sow(v,g)->void:
	v.draw_texture_rect(CLOTH,SOW_CLOTH,false)
	scatter(v,SOW_CLOTH.get_center(),maxi(0,stock(g.world)-(1 if picked else 0)))
	if picked:draw_seed(v,finger,0,6)
	var pos:=plant_pos(g)
	v.draw_arc(pos,18,0,TAU,32,Color("#eddda7c8"),1.6,true)
	g.testimony.button(v,BACK,"Esc  收手")
	v.draw_rect(Rect2(0,479,960,61),Color("#283e35ed"))
	v.label_text(Vector2(30,515),"把指尖这粒放进石缝　·　E 落籽" if picked else "从手帕里拈一粒，种在"+NAMES[site]+"　·　E 拈籽",17,Color("#fff3d8"))

func butterfly(g,i:int)->bool:
	return g.room=="street" and g.screen=="walk" and not g.world.get("balsam_sown",[]).has(i) and stock(g.world)>0

func touches(g,place:Vector2,i:int)->bool:
	if place.distance_squared_to(FEET[i])<24*24:return true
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
		elif butterfly(g,i):Wing.draw(v,pos,g.age,i)
