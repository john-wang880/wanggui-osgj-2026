extends RefCounted

static var KITCHEN: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/carp_kitchen.webp")
static var COVER:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/bamboo_steamer_lid.webp")
const RATTLE:=preload("res://assets/bamboo_lid.wav")
const SLIDE:=preload("res://assets/wood_slide.wav")
const RIM:=Vector2(473,158)
const TABLE:=Vector2(58,240)
const DISH:=Rect2(335,112,280,108)
const Sight:=preload("res://steamer_sight.gd")
var hover:=Vector2.INF
const LID_SIZE:=Vector2(431,183)
const FIREBOX:=Rect2(367,337,224,105)
const EXIT:=Rect2(817,18,115,35)
const ACTION:=Rect2(766,475,165,43)

var cover:=0.0
var heat:=.20
var cooked:=0.0
var clock:=0.0
var save_clock:=0.0
var rattle_wait:=0.0
var fan:=false
var dragging:=false
var grip_x:=0.0
var words:=""
var resting:=false

func available(world:Dictionary)->bool:
	return world.has("carp_steaming") or world.get("quay_carp_basket",false) and not world.get("carp_on_table",false)

func open(g)->void:
	if not available(g.world):return
	var draft:Dictionary=g.world.get("carp_steaming",{})
	if draft.is_empty():
		g.world.erase("quay_carp_basket");g.world.erase("west_carp_creel")
		if g.active=="carp":g.active="hands"
	cover=clampf(float(draft.get("cover",0)),0,1)
	heat=clampf(float(draft.get("heat",.2)),0,1)
	cooked=clampf(float(draft.get("cooked",0)),0,1)
	hover=Vector2.INF
	clock=0;save_clock=0;rattle_wait=0;dragging=false;fan=false;resting=false;words=""
	g.moving=false;g.screen="carp_steamer";keep(g)

func keep(g)->void:
	g.world["carp_steaming"]={"cover":cover,"heat":heat,"cooked":cooked}
	g.persist()

func rest(g)->void:
	fan=false;dragging=false;resting=true;keep(g)

func set_cover(g,fraction:float)->void:
	var previous:=cover
	cover=clampf(fraction,0,1);words=""
	if previous<.97 and cover>=.97:g.play_foley(SLIDE)

func center()->Vector2:
	var p:=TABLE.lerp(RIM,cover)
	var rattle:=clampf((heat-.84)*10,0,1)*cover
	return p+Vector2(sin(clock*24)*2,cos(clock*32)*2.1)*rattle

func tick(g,dt:float)->void:
	if resting:return
	var remaining:=minf(dt,.3)
	while remaining>.00001:
		var step:=minf(.0333,remaining);remaining-=step;clock+=step
		var fire:=.20+.09*cover
		if fan:fire=.72+.28*cover
		heat=move_toward(heat,fire,step*(.25 if fan else .15))
		if cooked<1 and cover>=.6 and heat>=.49 and heat<=.85:
			cooked=minf(1.0,cooked+step*.13)
		if cooked>=1:fan=false
		rattle_wait=maxf(0,rattle_wait-step)
		if heat>.85 and cover>.6 and cooked<1 and rattle_wait<=0:
			g.play_foley(RATTLE);rattle_wait=.78
	save_clock+=dt
	if save_clock>=1:save_clock=0;keep(g)

func finish(g)->void:
	if cooked<1:words="这会儿还没蒸透，笼边的汽要再走一阵。";return
	if cover>.23:words="先把笼盖揭到一旁，盘边才端得住。";return
	g.world.erase("carp_steaming");g.world["carp_on_table"]=true
	g.fact("steamed_carp");g.source="mother"
	var reply:="你爹就在桌边。来，把你钓的这尾摆在他够得着的地方。" if g.world.get("father_home",false) else "鱼先温在灶边。等你爹进门，这道就端到桌心去。"
	g.say("阿芸",reply);g.persist()

func key(g,k:Key,down:bool)->void:
	if not down:
		if k in [KEY_E,KEY_SPACE,KEY_ENTER]:fan=false
		return
	if k in [KEY_ESCAPE,KEY_Q]:
		keep(g);fan=false;dragging=false;g.screen="walk";return
	if resting:resting=false;return
	match k:
		KEY_A,KEY_LEFT:set_cover(g,cover-.1)
		KEY_D,KEY_RIGHT:set_cover(g,cover+.1)
		KEY_E,KEY_SPACE,KEY_ENTER:
			if cooked>=1:finish(g)
			else:fan=true;words=""
		KEY_F:finish(g)

func lid()->Rect2:
	return Rect2(center()-LID_SIZE*.5,LID_SIZE)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	hover=p
	if e is InputEventMouseMotion:
		if dragging:set_cover(g,(p.x-grip_x-TABLE.x)/(RIM.x-TABLE.x))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if dragging:set_cover(g,(p.x-grip_x-TABLE.x)/(RIM.x-TABLE.x))
		dragging=false;fan=false
		return
	if EXIT.has_point(p):key(g,KEY_ESCAPE,true);return
	if resting:resting=false;return
	if ACTION.has_point(p):
		if cooked>=1. and cover>.23:set_cover(g,0.)
		else:key(g,KEY_E,true)
	elif DISH.has_point(p) and cooked>=1. and cover<=.23:finish(g)
	elif FIREBOX.has_point(p) and cooked<1:fan=true;words=""
	elif lid().has_point(p):
		dragging=true;grip_x=p.x-center().x

func steam(v)->void:
	var strength:=clampf((heat-.30)*1.8,0,1)
	if strength<=.01:return
	var base:=Vector2(531,143).lerp(Vector2(647,153),cover)
	for i in 6:
		var phase:=fmod(clock*(.28+strength*.21)+i*.163,1)
		var p:=base+Vector2((i%3-1)*22+sin(phase*6+i)*10,-phase*(65+strength*41))
		var path:=PackedVector2Array()
		for j in 9:
			var t:=j/8.0
			path.append(p+Vector2(10*sin(t*4+phase*5+i),-24*t))
		var alpha:=sin(PI*phase)*minf(1.,strength*1.25)
		v.draw_polyline(path,Color(.99,.97,.9,alpha*.23),10,true)
		v.draw_polyline(path,Color(1.,.99,.96,alpha*.46),3.5,true)

func caption()->String:
	if resting:return "炉火先歇着。"
	if words!="":return words
	if cooked>=1:return "娘闻见葱姜香了。揭开笼盖，端出那盘银鲫。" if cover>.23 else "一尾蒸鲫，趁热端给娘。"
	if heat>.85:return "笼盖笃笃跳。松开扇火的手，等汽细一点。"
	if cover<.6:return "热汽从空处散了。捏着竹盖耳，把盖子挪上笼口。"
	if heat<.49:return "笼沿还安静着。扇一扇灶口，等白汽冒出来。"
	return "葱香透出来了。让这缕细汽再走一会儿。" if cooked>.5 else "白汽从笼沿慢慢钻出来了。照这个火候蒸。"

func draw(v)->void:
	var plate:=KITCHEN
	v.draw_texture_rect_region(plate,Rect2(0,-16,960,420),Rect2(0,0,1440,630))
	v.draw_texture_rect_region(plate,Rect2(0,404,960,136),Rect2(0,630,1440,90))
	Sight.fire(v,self)
	var box:=lid()
	v.draw_texture_rect(COVER,Rect2(box.position+Vector2(2,5),box.size),false,Color("#382c2147"))
	v.draw_texture_rect(COVER,box,false)
	steam(v)
	Sight.draw(v,self)
