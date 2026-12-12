extends RefCounted

static var BANK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mill_gangway.webp")
const PLANK:=preload("res://assets/boarding_plank.webp")
static var BOAT: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/newboat.png")
const OLD_HAND:=preload("res://assets/father_gangway.webp")
const YOUNG_HAND:=preload("res://assets/acheng_gangway.webp")
const SHADOW:=preload("res://assets/foot_shadow.tres")
const HULL:=Rect2(489,197,647,216)
const NEAR:=Vector2(258,248)
const JOIN:=Vector2(619,308)
const BEGIN:=231.0
const FINISH:=687.0
const ARM:=87.0
const EXIT:=Rect2(817,17,115,35)
const HAND:=Rect2(766,474,166,42)

var daughter:=0.0
var father:=0.0
var clock:=0.0
var walk_to:=INF
var left:=false
var right:=false
var supporting:=false
var resting:=false
var daughter_frame:=0.0
var father_frame:=0.0
var facing:=2
var sound_distance:=0.0
var words:=""

func open(g)->void:
	var draft:Dictionary=g.world.get("gangway_steps",{})
	father=clampf(float(draft.get("father",BEGIN)),BEGIN,FINISH)
	daughter=clampf(float(draft.get("daughter",BEGIN+34)),father+22,FINISH+46)
	clock=float(draft.get("tide",0));daughter_frame=0;father_frame=0;sound_distance=0;resting=false
	cancel();facing=2;words="爹在桩边等。先往船那头走两步，站稳了，再回身搭把手。"
	g.screen="mill_gangway";g.moving=false;g.scene_walk.stop();keep(g)

func cancel()->void:
	left=false;right=false;walk_to=INF;supporting=false

func keep(g)->void:
	g.world["gangway_steps"]={"daughter":daughter,"father":father,"tide":clock};g.persist()

func rest(g)->void:
	cancel();resting=true;keep(g)

func wave()->float:return 17*sin(clock*1.48)

func level()->bool:return absf(wave())<6.0

func floor_y(x:float)->float:
	if x<=NEAR.x:return NEAR.y
	if x<JOIN.x:return lerpf(NEAR.y,JOIN.y+wave()*.25,inverse_lerp(NEAR.x,JOIN.x,x))
	return JOIN.y+wave()-clampf((x-JOIN.x)*.029,0,4)

func hand(g)->void:
	left=false;right=false;walk_to=INF;supporting=false;facing=1
	var gap:=daughter-father
	if gap>ARM:
		words="指尖还差一截。往爹身边挪半步，再伸手。";return
	if gap<35:
		words="爹已经挨着你了。往前站一小段，再接他。";return
	supporting=true;words="爹搭住你的手，慢慢迈过来。"
	g.play_foley(preload("res://assets/step_wood.wav"))

func step(g,dt:float)->void:
	if resting:return
	var remaining:=minf(dt,.30)
	while remaining>.00001:
		var t:=minf(.025,remaining);remaining-=t;clock+=t
		var from:=daughter
		var direction:=float(right)-float(left)
		if not is_finite(walk_to):daughter+=direction*99*t
		else:
			daughter=move_toward(daughter,walk_to,99*t)
			if is_equal_approx(daughter,walk_to):walk_to=INF
		daughter=clampf(daughter,father+22,minf(father+147,FINISH+46))
		if absf(daughter-from)>.001:
			supporting=false;daughter_frame+=absf(daughter-from)*.11
			facing=2 if daughter>from else 1
			words="爹还够不着。回身走近一些。" if daughter-father>ARM else "脚下站稳了，可以回身扶爹。"
		if not supporting:continue
		var previous:=father
		var next:=minf(daughter-22,father+48*t)
		if father<=JOIN.x and next>JOIN.x and not level():
			father=JOIN.x;words="船头还在荡。等板头和船沿齐了，再搭把手。";supporting=false
			g.play_foley(preload("res://assets/water_dip.wav"))
		else:father=next
		father_frame+=(father-previous)*.115;sound_distance+=father-previous
		if sound_distance>33:
			sound_distance=0;g.play_foley(preload("res://assets/step_wood.wav"))
		if father>=FINISH:
			complete(g);return
		if father>=daughter-22:
			supporting=false;words="爹站稳了。你先走，再来接他。";keep(g)

func complete(g)->void:
	cancel();g.world.erase("gangway_steps");g.world["gangway_walked"]=true;g.fact("gangway_walked")
	g.enter("mill",Vector2(1222,706),2);g.ferry_seats.open(g)
	g.ferry_seats.words="爹扶着船头的桩坐下了。程婶牵着豆子，也上了船。"
	g.persist()

func leave(g)->void:
	cancel();keep(g);g.screen="walk"

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if resting:
		if down:resting=false
		return
	match k:
		KEY_A,KEY_LEFT:left=down;walk_to=INF
		KEY_D,KEY_RIGHT:right=down;walk_to=INF
		KEY_E,KEY_SPACE,KEY_ENTER:
			if down:hand(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return
	if EXIT.has_point(p):leave(g);return
	if resting:resting=false;return
	if HAND.has_point(p) or Rect2(father-31,floor_y(father)-112,62,122).has_point(p):hand(g);return
	if p.x<NEAR.x-80 or absf(p.y-floor_y(p.x))>38:
		words="脚要踩在板上。点爹前面一小段，阿澄就走过去。";return
	left=false;right=false;supporting=false
	walk_to=clampf(p.x,father+22,minf(father+147,FINISH+46))

# Keep feet planted on the moving boat. The two sleeves meet at the same point.
func offer_hand(v,texture:Texture2D,foot:Vector2,grip:Vector2,old:bool)->void:
	var height:=109.0 if old else 96.0
	var size:=texture.get_size()
	var width:=height*size.x/size.y
	var origin:=-width*(.334 if old else .59)
	var cuff:=origin+width*(.615 if old else .34)
	var cut:=size.x*(.615 if old else .34)
	var fingers:=grip-foot
	var dy:=clampf((fingers.y+height*(.536 if old else .619))/fingers.x,-.55,.55)
	v.draw_texture_rect(SHADOW,Rect2(foot-Vector2(22,4),Vector2(44,8)),false)
	v.draw_set_transform_matrix(Transform2D(Vector2(1,dy),Vector2.DOWN,foot))
	if old:
		v.draw_texture_rect_region(texture,Rect2(origin,-height,cuff-origin,height),Rect2(0,0,cut,size.y))
		v.draw_texture_rect_region(texture,Rect2(cuff,-height,maxf(1,fingers.x-cuff+1),height),Rect2(cut,0,size.x-cut,size.y))
	else:
		v.draw_texture_rect_region(texture,Rect2(cuff,-height,origin+width-cuff,height),Rect2(cut,0,size.x-cut,size.y))
		v.draw_texture_rect_region(texture,Rect2(fingers.x-1,-height,maxf(1,cuff-fingers.x+1),height),Rect2(0,0,cut,size.y))
	v.draw_set_transform(Vector2.ZERO)

func draw(v)->void:
	v.draw_texture_rect(BANK,Rect2(0,0,960,480),false)
	v.draw_texture_rect(BOAT,Rect2(HULL.position+Vector2(0,wave()),HULL.size),false)
	var end:=JOIN+Vector2(0,wave()*.25)
	var bearing:=NEAR.angle_to_point(end)
	v.draw_set_transform(NEAR,bearing)
	v.draw_texture_rect(PLANK,Rect2(-9,-11,NEAR.distance_to(end)+17,27),false)
	v.draw_set_transform(Vector2.ZERO)
	var old_foot:=Vector2(father,floor_y(father)+1)
	var young_foot:=Vector2(daughter,floor_y(daughter)+4)
	if supporting and daughter-father>=40:
		var grip:=old_foot.lerp(young_foot,.53)-Vector2(0,59)
		offer_hand(v,OLD_HAND,old_foot,grip,true)
		offer_hand(v,YOUNG_HAND,young_foot,grip,false)
	else:
		v.draw_person("father",old_foot,2,floori(father_frame)%4 if supporting else 0,2.35)
		v.draw_person("acheng",young_foot,facing,floori(daughter_frame)%4 if left or right or is_finite(walk_to) else 0,2.21)
	if is_finite(walk_to):
		v.draw_set_transform(Vector2(walk_to,floor_y(walk_to)),0,Vector2(1,.34))
		v.draw_arc(Vector2.ZERO,8,0,TAU,20,Color("#ecd9a9"),1.5,true);v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,356,64),false);v.label_text(Vector2(28,43),"纸坊 · 搀爹过跳板",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#293f38ed"));v.center(EXIT.get_center()+Vector2(0,6),"歇脚  Esc",15,v.CREAM)
	v.rect(0,450,960,90,Color("#2b4038"))
	var caption:=words
	if father==JOIN.x and not supporting and level():caption="这会儿板头和船沿齐了。爹朝你伸着手。"
	if resting:caption="两人都扶稳了。点一下，接着走。"
	v.label_text(Vector2(28,481),caption,17,v.CREAM);v.label_text(Vector2(28,516),"点板面或用 ← → 走　·　点爹的身影，回身接他",14,v.DIM)
	v.draw_rect(HAND,Color("#e4ca9a"));v.center(HAND.get_center()+Vector2(0,6),"搭把手  E",16,Color("#2c3b31"))
