extends RefCounted

const POST=Vector2(496,764)
const HOOP:=Vector2(562,737)
const NET_INK:=preload("res://assets/scoop_bamboo.svg")

static func float_box(g)->Rect2:
	var net:bool=g.world.get("landing_in_net",false)
	var center:=HOOP+Vector2.DOWN if net else Vector2(565,709)+Vector2(2*sin(g.age),2*cos(g.age*1.2))
	# In the close-up the lever, ring, and pole share physical coordinates.
	# On the street the painting and the clickable silhouette share a box.
	if not net and g.screen!="bank_hook":
		if g.world.get("tofu_ferry_docked",false):return Rect2(center-Vector2(30,21),Vector2(51,24))
		return Rect2(center-Vector2(27,28),Vector2(68,32.5))
	return Rect2(center-Vector2(23,19),Vector2(46,22))

static func street_tray(v,g,box:Rect2)->void:
	if g.world.get("landing_in_net",false) or g.screen=="bank_hook":
		v.draw_texture_rect(FLOAT,box,false)
		return
	var foot:=box.position+box.size*Vector2(.46,.90)
	var age:float=g.age
	var wash:=preload("res://room_light.gd").wash_texture()
	v.draw_texture_rect(wash,Rect2(foot-Vector2(42,10),Vector2(84,20)),false,Color("#04272bea"))
	# Broken stripes follow the water. Keep the lamp itself unlit.
	var size_:=FLOAT.get_size()
	for i in 5:
		var p:=foot+Vector2(-box.size.x*.46+sin(age*2.+i*3.)*2.,1.+i*3.1)
		var sample:=Rect2(Vector2(0,.78-i*.164)*size_,size_*Vector2(1,.15))
		v.draw_texture_rect_region(FLOAT,Rect2(p,Vector2(box.size.x*.97,2.6)),sample,Color(.81,.97,1.,.49-i*.074))
	v.draw_texture_rect(FLOAT,box,false,Color(1.25,1.2,1.1))
	var glint:=smoothstep(.45,1.,cos(age*1.74))
	if glint<=0.:return
	var ring_:=box.position+box.size*Vector2(.92,.674)
	var ray:=Vector2(12.,1.85)*glint
	for span in [ray,Vector2(ray.y,ray.x*.69)]:
		v.draw_texture_rect(wash,Rect2(ring_-span,span*2.),false,Color(1.,.93,.77,glint))
	v.draw_texture_rect(wash,Rect2(ring_-Vector2(3,3),Vector2(6,6)),false,Color(1.,1.,.98,glint))

static var WATER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/lamp_eddy.png")
static var FLOAT:CanvasTexture:
	get:
		if not FLOAT:FLOAT=tray_ink()
		return FLOAT

# One painting appears both as a few pixels on the street and as a
# full-size inspection. Keep the filtering local to the transparent tray.
static func tray_ink() -> CanvasTexture:
	var ink := CanvasTexture.new()
	const Cache=preload("res://painting_cache.gd")
	ink.diffuse_texture=Cache.fetch(Cache.FLOATING_LAMP)
	ink.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return ink

const SPLASH=preload("res://assets/water_dip.wav")
const GLASS=preload("res://assets/lamp_glass.wav")
const WOOD=preload("res://assets/wood_slide.wav")
const METAL=preload("res://assets/iron_clasp.wav")
const Controls := preload("res://eddy_controls.gd")
const TRIPS := {
	"today": ["上回泊船", "那今天呢？"],
	"eddy": ["那木托", "去看木托"],
	"caught": ["进了兜网", "去收网"],
	"rack": ["钩柄搭在台上", "去借长钩"],
	"lamp": ["低木阶", "下到水边"],
	"scoop_post": ["兜网的竹圈", "去兜网"],
	"look": ["横枝", "细看木托"]
}
var trip := ""
var wave := preload("res://eddy_wave.gd").new()
var hover := Vector2.INF
var method:="look"
var pick:=0
var hint:=0
var words:=""
var movement:=""
var progress:=1.0
var from_net:=false
var pulling:=false
var pull_start:=Vector2.ZERO
var pull_span:=Vector2.ZERO
var pull_amount:=0.0
var pole_tap:=false
const OVER_HOOP:=.83

func pushing()->bool:
	return pulling and method=="scoop" and pick==2

func release_pull() -> void:
	if wave.aiming:
		wave.reset()
		words = ""
	if pulling and pull_amount>0:
		movement="return_branch" if pick==0 else "return_tray"
		progress=0
	pulling=false

func pointer(g,event:InputEventMouse,at:Vector2) -> bool:
	hover = at
	if event is InputEventMouseMotion:
		if wave.aiming and not wave.keyboard:
			wave.aim(at)
			return true
		if not pulling: return false
		update_pull(at)
		return true
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT:return false
	if event.pressed:
		var command := Controls.key_at(self,at)
		if command != KEY_NONE:
			on_key(g,command)
			return true
	if wave.aiming:
		if not wave.keyboard:wave.point(g,at,event.pressed)
		return true
	if wave.flight < 1: return true
	if not event.pressed:
		if not pulling:return false
		update_pull(at)
		if pushing() and pole_tap:
			pulling=false
			touch(g)
		elif pull_amount>=OVER_HOOP:
			pulling=false
			touch(g)
			progress=pull_amount
		else:
			release_pull()
			if method=="scoop":words="水又把木托带开了。竿头放低，再往左送一点。"
			elif pick==0:words="一松手，枝梢又抵回来了。"
			else:words="水把木托带开了。再挂住侧环，沿着木阶往回拖。"
		return true
	if not movement.is_empty() or pulling:return false
	if wave.available(g) and at.distance_to(wave.STEP) < 46:
		wave.grab(g,at)
		return true
	var free:=float(bool(g.world.get("landing_branch_free",false)))
	var in_net:bool=g.world.get("landing_in_net",false)
	if method=="scoop" and in_net and g.renderer.on_bamboo_rim(at):
		touch(g)
		return true
	var base:Vector2=g.renderer.NET_MOUTH if in_net else g.renderer.EDDY_FLOAT
	var selected:=-1
	var nearest:=INF
	for i in 3:
		var target:Vector2=wave.FORK if i == 0 and wave.available(g) else g.renderer.lamp_part(i,free,base)
		if method=="scoop" and in_net:target=g.renderer.hoop_at(PI,base)
		var distance:=at.distance_to(target)
		var radius:float=[46,45,32][i]
		if distance<=radius and distance<nearest:
			selected=i
			nearest=distance
	if selected<0:return false
	pick=selected
	hint=0
	var push:=method=="scoop" and not in_net and pick==2 and free>0
	var hook:=method=="hook" and ((pick==0 and free==0) or (pick==2 and free>0))
	if not push and not hook:
		touch(g)
		return true
	pull_start=at
	pull_amount=0
	pulling=true
	pole_tap=push
	if push:
		pull_span=g.renderer.NET_MOUTH-base
		words="竿头抵住了板边。沈娘朝左边的竹圈努了努嘴。"
	elif pick==0:
		pull_span=g.renderer.twig_root(1)-g.renderer.twig_root(0)
		words="把横枝拨向左边的岸桩。"
	else:
		pull_span=g.renderer.DRY_STEP-base
		words="侧环挂住了。沿水面把木托拉向左边的低阶。"
	return true

func update_pull(at:Vector2) -> void:
	# Once the pole moves, returning to the start cancels the stroke.
	if at.distance_squared_to(pull_start)>12.*12.:pole_tap=false
	pull_amount=clampf((at-pull_start).dot(pull_span)/pull_span.length_squared(),0,1)


func open(g,how:String)->void:
	wave.reset()
	hover = Vector2.INF
	pulling=false;pull_amount=0
	method=how;hint=0;movement="";progress=1.0;from_net=false;words=""
	pick=2 if g.world.get("landing_branch_free",false) else 0
	if how=="scoop" and not g.world.get("landing_partner",false):
		g.world["landing_partner"]=true;g.persist()
		words="沈娘从上头攥住网缆：「我听着呢，你送过来。」"
	g.moving=false;g.screen="landing_lamp"

func unfold(g)->void:
	if g.world.lamp:return
	g.world["landing_partner"]=true;g.persist()
	invite(g,"沈娘","我把网缆绷在这根桩上。你从低木阶向南走几步，兜网的竹圈就在水边。","scoop_post")

func invite(g, speaker: String, line: String, id: String) -> void:
	g.say(speaker,line)
	if g.room == "street" and not g.world.lamp and (id != "rack" or not g.world.hook):
		trip = id

func phrase(g) -> String:
	if g.screen != "talk" or trip.is_empty() or g.lines.is_empty(): return ""
	if trip in ["today","eddy","caught"]:
		if trip=="caught" and (not g.local_spots.has("scoop_post") or g.world.lamp or not g.world.get("landing_in_net",false)):return ""
		if g.room!="street" or g.source!="boatwoman" or g.speaker!="沈娘":return ""
		if trip=="eddy" and (not g.local_spots.has("lamp") or g.world.lamp or g.world.get("landing_in_net",false)):return ""
	return TRIPS[trip][0] if g.lines[0].contains(TRIPS[trip][0]) else ""

func follow(g) -> void:
	if trip == "today":
		g.Story.run(g,"askfloat")
		g.persist()
	elif trip == "caught":
		walk_to(g,"scoop_post")
	elif trip == "eddy":
		g.lines.clear()
		g.after=""
		g.screen="walk"
		g.scene_walk.inspect_eddy(g)
	elif trip == "look":
		g.lines.clear()
		g.after = ""
		open(g,"look")
	else: walk_to(g,trip)

func caption(g)->String:
	if method=="scoop" and g.world.get("landing_in_net",false):return "兜网的提缆"
	return ["岸桩旁的浮枝" if g.world.get("landing_branch_free",false) else "横在托边的浮枝","旧灯的玻璃罩","木托的侧环" if method!="scoop" else "木托右侧的板边"][pick]

func clue(g)->String:
	if method=="scoop" and g.world.get("landing_in_net",false):
		return ["网口沉了半截。谁还握着上头那股绳？","沈娘已经攥住上端，脚边还留着一截提缆。","按 E 和沈娘一起收缆。"][hint-1]
	if hint<3 and g.world.get("landing_branch_free",false):
		if hint==1:return "浮枝贴岸了。木托上，哪一处能承得住力？"
		if method=="scoop":return "竹圈在木托左侧，竿头从右边的厚板上使劲。"
		if method=="hook":return "侧环钉在厚板上，用钩尖从环眼穿过去。"
		return "借用台上有长钩，南边木阶上的竹圈也够得着水面。"
	if hint==1:return "灯一直是正的。水在走，木托怎么停在这里？"
	if hint==2:return "顺着板边看。浮枝压在它前面，侧面的铁环和玻璃罩分得开。"
	if method=="look":return "按住空格，对准左边枝叉时松开。也可以直接去借钩，或找沈娘兜网。"
	if method=="hook":return "A / D 移到浮枝，E 拨开。再移到木托侧环，按 E 拖回。"
	return "先移到浮枝按 E 拨开，再用竹竿顶木托的板边，把它送进兜网。"

func inspect(g)->void:
	if method=="scoop" and g.world.get("landing_in_net",false):
		words="网底往下一沉，提缆绷直了。上头那一截还在沈娘手里。";return
	match pick:
		0:words="枝梢贴着岸桩，木托外沿能动了。" if g.world.get("landing_branch_free",false) else "木托轻轻顿了一下。横枝的叉口正抵着板边。"
		1:words="罩里那截灯芯还黑着。两道绑绳从木框绕到托下。"
		2:words="网口就在木托左边。板上有一块地方够竹竿抵住。" if method=="scoop" else "这是铆在厚木板上的铁环。水从环眼里穿过去。"

func free_twig(g)->void:
	g.world["landing_branch_free"]=true;g.play_foley(SPLASH);g.persist()

func touch(g)->void:
	hint=0
	if method=="look":inspect(g);return
	if method=="scoop" and g.world.get("landing_in_net",false):
		g.net_haul.open(g);return
	if pick==0:
		if g.world.get("landing_branch_free",false):inspect(g);return
		free_twig(g);movement="branch";progress=0
		words="枝梢从板边滑开，打个转，贴上了岸桩。"
		return
	if pick==1:
		movement="glass";progress=0;g.play_foley(GLASS)
		words="钩尖碰着玻璃，我赶紧松了劲。该让木托吃力。" if method=="hook" else "竹竿碰到灯罩了。得把它往木板上放低些。"
		return
	if not g.world.get("landing_branch_free",false):
		movement="snag";progress=0;g.play_foley(WOOD)
		words="托子只动了半寸。那根横枝还顶在前面。";return
	if method=="hook":land(g);return
	g.world["landing_in_net"]=true;movement="drift";progress=0
	words="板底滑过竹圈。沈娘喊：「接住了！一块儿收缆。」"
	g.play_foley(SPLASH);g.persist()

func land(g)->void:
	# Commit the item before the animation so quitting on the lifting frame is safe.
	from_net=g.world.get("landing_in_net",false)
	g.world["lamp"]=true;g.world["landing_method"]=method
	g.world.erase("landing_partner");g.world.erase("landing_in_net");g.world.erase("haul_net");g.world.erase("window_net_pose")
	g.active="hands";g.fact("dock_hook" if method=="hook" else "dock_scoop")
	movement="shore";progress=0;hint=0
	words="铁环吃住了钩。阿澄把木托慢慢拖上低阶。" if method=="hook" else "两人一齐提缆。水从网底漏光，木托稳稳靠上了低阶。"
	g.play_foley(METAL if method=="hook" else SPLASH)
	g.refresh_sketch_spots();g.persist()

func advance(g,dt:float)->void:
	if wave.impact<1.:wave.impact=minf(1.,wave.impact+dt/wave.SETTLE)
	if wave.aiming or wave.flight < 1:
		wave.tick(g,dt)
		return
	if movement.is_empty():return
	progress=minf(1,progress+dt/(1.05 if movement=="shore" else .65))
	if progress<1:return
	var finished:=movement;movement=""
	if finished=="shore":g.choices("lamp_detail")

func walk_to(g, id: String) -> void:
	if g.world.lamp or not g.local_spots.has(id): return
	g.lines.clear()
	g.after = ""
	g.screen = "walk"
	g.scene_walk.visit(g,id)

func on_key(g,k:Key)->void:
	if wave.waiting and k in [KEY_SPACE,KEY_H,KEY_F,KEY_O,KEY_R,KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:wave.reset()
	if (pulling or wave.aiming or wave.flight < 1) and k not in [KEY_ESCAPE,KEY_Q]:return
	if k in [KEY_ESCAPE,KEY_Q]:
		pulling=false
		wave.reset()
		movement="";g.screen="walk";return
	if movement=="shore":
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]:advance(g,2.0)
		return
	if not movement.is_empty():advance(g,2.0)
	if method == "look":
		if k == KEY_SPACE and wave.available(g):
			wave.begin(g,true)
			return
		if k == KEY_F:
			if g.world.hook:
				g.active = "hook"
				open(g,"hook")
			else: walk_to(g,"rack")
			return
		if k == KEY_O:
			walk_to(g,"scoop_post")
			return
	if k==KEY_H:hint=mini(3,hint+1);return
	hint=0
	if method!="scoop" or not g.world.get("landing_in_net",false):
		if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
			pick=posmod(pick+(-1 if k in [KEY_A,KEY_LEFT] else 1),3);words="";return
	if k==KEY_R:inspect(g)
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:touch(g)
