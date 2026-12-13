extends RefCounted

static var STOVE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/family_iron_wok.webp")
const WOK := preload("res://assets/iron_wok_prop.webp")
static var RAW:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/fresh_tofu_slab.webp")
static var GOLD: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/tofu_golden_face.webp")
static var SPATULA:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/iron_wok_spatula.webp")
const PLATE := preload("res://assets/hearth_celadon_plate.webp")
const SIZZLE := preload("res://assets/tofu_sizzle.wav")
const PAN := Vector2(485,234)
const PASS := Vector2(843,286)
const LEAF := [Vector2(106,225),Vector2(149,286),Vector2(101,342)]
const SERVED := [Vector2(827,254),Vector2(855,288),Vector2(828,321)]
const SIZE := Vector2(82,59)
const INVITE := Rect2(243,466,259,31)
const EXIT := Rect2(840,16,99,32)

var slices:Array=[]
var chosen:=0
var grip:=-1
var finger:=Vector2.ZERO
var pickup:=Vector2.ZERO
var clock:=0.
var beat:=0.
var still:=false
var turn:=-1
var anim:=0.
var words:=""

static func available(g)->bool:return g.world.get("tofu_home",false) and not g.world.has("tofu_fried")
static func invited(g)->bool:return g.screen=="talk" and g.source==g.tofu.HOME and available(g)

func open(g)->void:
	if not available(g):return
	var pot:Dictionary=g.world.get("tofu_frying",{})
	slices=pot.get("slices",[]).duplicate(true)
	if slices.is_empty():
		for i in 3:slices.append({"stage":"leaf","p":LEAF[i],"face":0,"heat":[0.,0.],"chipped":false})
	chosen=clampi(int(pot.get("chosen",0)),0,2);grip=-1;turn=-1;anim=0.;clock=0.;beat=0.;still=false
	words="把荷叶上的一片放进锅。油先在边上起泡，等一圈金边浮出来，再下铲。" if pot.is_empty() else "锅里还留着刚才的火候。"
	g.screen="tofu_fry";g.moving=false;g.scene_walk.stop();g.persist()

func snapshot(g)->void:
	g.world["tofu_frying"]={"slices":slices.duplicate(true),"chosen":chosen}

func rest(g)->void:
	grip=-1;still=true;g.persist()

func tick(g,dt:float)->void:
	if still:return
	var step:=minf(dt,.25)
	clock+=step;anim=maxf(0.,anim-step)
	var heating:=false
	for i in slices.size():
		var s:Dictionary=slices[i]
		if s.stage!="pan" or (grip==i and finger.distance_to(pickup)>8.):continue
		var reach:=clampf(Vector2(s.p).distance_to(PAN)/162.,0,1)
		var face:=int(s.face)
		var prev:=float(s.heat[face])
		s.heat[face]=minf(2.25,prev+step*lerpf(.24,.105,reach)/(1.+i*.1))
		heating=heating or prev<2.25
		if prev<.78 and float(s.heat[face])>=.78:g.play_foley(SIZZLE)
	if heating:
		beat+=step
		if beat>=1.5:beat=0.;g.persist()

func spot(i:int)->Vector2:return slices[i].p
func where(i:int)->String:return slices[i].stage
func pan_point(p:Vector2)->bool:return (p-PAN).length()<173.
func clear_space(i:int,p:Vector2)->bool:
	for j in slices.size():
		if j!=i and where(j)=="pan" and (spot(j)-p).abs().x<75. and (spot(j)-p).abs().y<54.:return false
	return true

func lay(g,i:int,at:Vector2)->void:
	if where(i)=="plate":return
	if not clear_space(i,at):words="两片挨得太紧，旁边还有一处空油。";return
	var fresh:=where(i)=="leaf"
	slices[i].p=at;slices[i].stage="pan";chosen=i
	if fresh:g.play_foley(SIZZLE)
	words="滋的一声。白边还是软的。" if fresh else "挪到这里，再看一眼贴锅的那条边。"
	g.persist()

func flip(g,i:int)->void:
	if where(i)!="pan":return
	var s:Dictionary=slices[i];var heat:=float(s.heat[int(s.face)])
	if heat<.70:
		s.chipped=true;words="铲尖带下一个嫩角。娘说，下一面等它自己松开。"
	elif heat<1.52:words="铲尖顺着金边滑了进去。翻过来，这一面正香。"
	else:words="翻过来已经有了焦斑。锅边的油温和些。"
	s.face=1-int(s.face);chosen=i;turn=i;anim=.33;g.play_foley(SIZZLE);g.persist()

func outcome(s:Dictionary)->String:
	var lower:=minf(float(s.heat[0]),float(s.heat[1]));var upper:=maxf(float(s.heat[0]),float(s.heat[1]))
	if upper>=1.52:return "焦边"
	if s.chipped:return "掉角"
	if lower<.70:return "嫩白"
	return "两面金黄"

func plate(g,i:int)->void:
	if where(i)!="pan":return
	var s:Dictionary=slices[i]
	if minf(float(s.heat[0]),float(s.heat[1]))<.36:
		words="这片还有一面没热透。翻过来看，让它再贴一会儿锅。";return
	s.stage="plate";s.p=SERVED[i];chosen=i;words="一片落进青盘。趁热把其余的也盛上。"
	for j in 3:
		if where(j)!="plate":g.persist();return
	var meal:Array=[]
	for part:Dictionary in slices:meal.append(outcome(part))
	g.world["tofu_fried"]=meal;g.world.erase("tofu_frying");g.fact("tofu_fried")
	g.source=g.tofu.HOME;g.refresh_sketch_spots()
	var who:="阿芸" if g.local_spots.has("mother") else "阿澄"
	g.say(who,meal_words(meal,who=="阿芸"));g.persist()

static func meal_words(meal:Array,mother:bool)->String:
	if meal.has("焦边"):return "这一片有焦边，我爱这口脆的。你留两片嫩的。" if mother else "锅心那片有道深褐色的边。摆在青盘里，一眼就认得。"
	if meal.has("掉角"):return "这个角掉了，刚好我先尝一口。听，旁边两片还在轻轻响。" if mother else "少的一角也盛起来了。娘回来，一准知道是哪一片先翻的。"
	if meal.has("嫩白"):return "这一块边上还白，里头倒嫩。咱们两样都有了。" if mother else "这一片早盛了一会儿，边上还白着。"
	return "两面都金灿灿。阿澄，下回这口锅可交给你了。" if mother else "三片都金灿灿的，给娘留一片最齐整的。"

func leave(g)->void:
	grip=-1;g.persist();g.screen="walk";g.chosen_spot=""

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if still:return
	if k in [KEY_1,KEY_2,KEY_3]:chosen=int(k)-int(KEY_1);return
	var i:=chosen
	match k:
		KEY_E,KEY_SPACE,KEY_ENTER:
			if where(i)=="leaf":lay(g,i,PAN+Vector2((i-1)*90.,0))
			elif where(i)=="pan":flip(g,i)
		KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
			if where(i)=="pan":
				var delta:=-35. if k in [KEY_A,KEY_LEFT] else 35.
				var to:=spot(i)+Vector2(delta,0)
				if pan_point(to):lay(g,i,to)
		KEY_F:plate(g,i)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if still:return
	if e is InputEventMouseMotion:finger=p;return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	finger=p
	if e.pressed:
		if EXIT.has_point(p):leave(g);return
		for i in range(2,-1,-1):
			if Rect2(spot(i)-SIZE*.5,SIZE).has_point(p) and where(i)!="plate":
				grip=i;chosen=i;pickup=p;return
	elif grip>=0:
		var i:=grip;grip=-1
		if where(i)=="pan" and p.distance_to(pickup)<=8.:flip(g,i)
		elif p.distance_to(PASS)<89.:plate(g,i)
		elif pan_point(p):lay(g,i,p)

static func paint_food(v,box:Rect2,heat:float,chipped:bool)->void:
	var outline:=PackedVector2Array([Vector2(0,.05),Vector2(.06,0),Vector2(.99,.015),Vector2(1,.92),Vector2(.96,1),Vector2(.03,.98),Vector2(0,.93)])
	if chipped:
		outline[0]=Vector2(0,.30);outline[1]=Vector2(.20,0)
	var poly:=PackedVector2Array()
	for uv in outline:poly.append(box.position+uv*box.size)
	v.draw_polygon(poly,PackedColorArray([Color.WHITE]),outline,RAW)
	var skin:=smoothstep(.22,.93,heat);var scorch:=smoothstep(1.39,2.2,heat)
	if skin>.002:v.draw_polygon(poly,PackedColorArray([Color(1.,1.,1.,skin).lerp(Color(.36,.23,.17,1.),scorch)]),outline,GOLD)

static func draw_saved_wok(v,rect:Rect2,draft:Dictionary)->void:
	v.draw_texture_rect(WOK,rect,false)
	for s:Dictionary in draft.get("slices",[]):
		if s.stage!="pan":continue
		var uv:Vector2=(Vector2(s.p)-Vector2(226,13))/Vector2(519,453)
		var size:=rect.size*Vector2(.16,.13)
		paint_food(v,Rect2(rect.position+uv*rect.size-size*.5,size),float(s.heat[1-int(s.face)]),s.chipped)

static func draw_plate(v,rect:Rect2,meal:Array)->void:
	v.draw_texture_rect(PLATE,rect,false)
	for i in mini(meal.size(),3):
		var pos:=rect.position+rect.size*Vector2([.22,.48,.28][i],[.20,.40,.56][i])
		paint_food(v,Rect2(pos,rect.size*Vector2(.34,.22)),2. if meal[i]=="焦边" else (.38 if meal[i]=="嫩白" else 1.),meal[i]=="掉角")

func draw(v,g)->void:
	v.draw_texture_rect(STOVE,Rect2(0,0,960,540),false)
	for i in 3:
		var s:Dictionary=slices[i];var held:=grip==i and finger.distance_to(pickup)>8.
		var at:=finger if held else spot(i);var box_size:=SIZE
		if where(i)=="plate":box_size*=.79
		if turn==i and anim>0:box_size.y*=1.-sin(PI*anim/.33)*.79
		var box:=Rect2(at-box_size*.5,box_size)
		var bottom:=float(s.heat[int(s.face)]);var top:=float(s.heat[1-int(s.face)])
		if where(i)=="pan" and not held:
			var tint:=Color("#e4cf92").lerp(Color("#d58c39"),smoothstep(.22,.78,bottom)).lerp(Color("#69391f"),smoothstep(1.38,1.9,bottom))
			v.draw_line(box.position+Vector2(3,box.size.y+1),box.end-Vector2(4,-1),tint,4.,true)
			for k in 7:
				var phase:=fposmod(clock*(1.2+k*.012)+k*.315+i*.19,1.)
				var point:=Vector2(box.position.x+6+fposmod(k*13.17,box.size.x-10),box.end.y+4.+phase*5.)
				v.draw_arc(point,1.+phase*2.4,0,TAU,9,Color(1,.87,.60,sin(phase*PI)*.65),1.,true)
		paint_food(v,box,top,s.chipped)
		if s.chipped:v.draw_circle(box.position+Vector2(3,4),3.,Color("#d3aa69"),true,-1,true)
		if chosen==i and not held:
			v.draw_line(box.position+Vector2(1,box.size.y+8),box.position+Vector2(15,box.size.y+8),Color("#f0dfaa"),2.,true)
	var handle:=Vector2(588,344)
	if grip>=0 or turn>=0 and anim>0.:
		var near:=finger if grip>=0 else spot(turn)
		handle=near+Vector2(7,-83)
	v.draw_texture_rect(SPATULA,Rect2(handle,Vector2(132,93)),false)
	v.draw_rect(EXIT,Color("#364336ed"));v.center(EXIT.get_center()+Vector2(0,5),"Esc　离灶",15,v.CREAM)
	v.draw_rect(Rect2(0,476,960,64),Color("#28362dee"))
	v.label_text(Vector2(19,500),words,17,v.CREAM)
	v.label_text(Vector2(19,526),"拖进锅，轻点翻面，拖到青盘盛出　　1／2／3 选片　 E 下锅或翻面　 ← → 挪动　 F 盛出",14,v.DIM)
