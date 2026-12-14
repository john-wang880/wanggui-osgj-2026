extends RefCounted

const Ink:=preload("res://hemp_ink.gd")

static var ROUGH:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/lamp_hemp_rough.webp")
static var POLISHED:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/lamp_hemp_burnished.webp")
const SCRAPE := preload("res://assets/hemp_rough.wav")
const GLIDE := preload("res://assets/hemp_smooth.wav")
static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_outstretched_hand.webp")
const THREAD:="木托上那半截绳"
const ASK:=Rect2(232,469,209,42)

func with_ma(g)->bool:
	return g.room=="street" and g.mother_walk.hand.joined(g) and g.local_spots.has("mother") \
		and g.fit.carried(g.world) and not g.notes.has("fiber") and not g.notes.has("report") and not g.world.get("met_father",false)

func question(g)->bool:
	return g.renderer.Narration.Lantern.found(g) and g.lines.size()==1 and with_ma(g)

func ask(g)->void:
	g.source="mother";g.last_action="motherlamp"
	g.told["showed_lamp"]=true
	var opening:="是他那盏。" if not g.world.has("crescent_side") else "月牙一点没变。"
	g.say("阿芸",opening+"你瞧"+THREAD+"，昨儿还好好的。摸摸看，怎么就断了？")
	g.persist()

func invited(g)->bool:
	return g.screen=="talk" and g.source=="mother" and g.speaker=="阿芸" and g.last_action=="motherlamp" \
		and not g.lines.is_empty() and str(g.lines[0]).contains(THREAD) and with_ma(g)

func follow(g)->void:
	g.lines.clear();g.after="";g.source="lamp_detail"
	g.Story.run(g,"fiber")

const BOX := Rect2(115,150,728,167)
const GRIP := Rect2(124,204,388,83)
const END := Rect2(520,174,302,126)
const BACK := Rect2(804,14,137,52)
var turn:=0.
var touched:=0
var held:=""
var arrow:=false
var first_y:=0.
var first_turn:=0.
var start:=Vector2.ZERO
var finger:=Vector2(742,244)
var words:=""
var motion:=0
var keyboard:=false

var from_bench:=false

func open(g,bench:=false)->void:
	from_bench=bench
	var old:Dictionary=g.world.get("lamp_hemp",{})
	turn=clampf(float(old.get("angle",0.)),0.,1.)
	touched=3 if g.notes.has("fiber") else clampi(int(old.get("felt",0)),0,3)
	release();words="";finger=Vector2(742,244)
	g.screen="lamp_fiber";g.moving=false

func keep(g)->void:
	g.world["lamp_hemp"]={"angle":turn,"felt":touched};g.persist()

func release()->void:
	held="";motion=0;keyboard=false;arrow=false

func side()->int:
	return 0 if turn<.29 else (1 if turn>.71 else -1)

func roll(g,value:float)->void:
	turn=clampf(value,0,1);words=""
	if side()<0:words="绳股在指间滚了半面。"

func start_rub(at:Vector2)->void:
	held="rub";start=at;finger=at

func rub(g,at:Vector2)->void:
	if held!="rub":return
	finger=at
	if not END.grow(9).has_point(at) or absf(at.y-start.y)>44:
		release();words="手指滑下了木托。沿断口的绳股摸一遍。";return
	var face:=side()
	if face<0:words="再捻过去些，绳子侧着，摸不全。";return
	var distance:=at.x-start.x
	if absf(distance)<87:return
	if face==0 and distance>0:
		words="往外捋，绒毛伏下了。反过来摸呢？";start=at;return
	release()
	g.play_foley(SCRAPE if face==0 else GLIDE)
	words="逆着摸，断丝一根根挂住指腹。" if face==0 else "这面压得又平又亮，手指一路滑过去。"
	if touched&(1<<face):return
	touched|=1<<face
	if touched==3:
		if from_bench:
			g.source="lamp_detail"
			g.last_action="fiber"
		g.fact("fiber");keep(g)
		g.say("阿澄","断绳一面起毛，一面磨得发亮。木托还好好的。是什么一直蹭着它？")
	else:keep(g)

func key(g,k:Key,down:bool)->void:
	if not down:
		if motion!=0 and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:release()
		return
	if k in [KEY_ESCAPE,KEY_Q]:
		release();keep(g)
		if from_bench:g.lamp_bench.open(g)
		else:g.choices("lamp_detail");g.focus=1
		return
	if k in [KEY_R,KEY_UP,KEY_DOWN,KEY_W,KEY_S]:
		release();roll(g,(0. if turn>.5 else 1.) if k==KEY_R else (1. if k in [KEY_DOWN,KEY_S] else 0.));keep(g);return
	var dir:=-1 if k in [KEY_LEFT,KEY_A] else (1 if k in [KEY_RIGHT,KEY_D] else 0)
	if dir==0:return
	if held!="rub" or motion!=dir:
		start_rub(Vector2(738 if dir<0 else 570,244));keyboard=true;motion=dir
	rub(g,finger+Vector2(dir*14,0))

func tick(g,dt:float)->void:
	if motion!=0 and held=="rub":
		var x:=clampf(finger.x+motion*minf(dt,.15)*220.,552.,773.)
		rub(g,Vector2(x,finger.y))

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if keyboard:return
		if held=="turn":roll(g,first_turn+(p.y-first_y)/98.)
		elif held=="rub":rub(g,p-Vector2(0,96) if arrow else p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if BACK.has_point(p):key(g,KEY_ESCAPE,true)
		elif Ink.FLIP.has_point(p):key(g,KEY_R,true)
		elif Ink.LOOSE.has_point(p) and side()==0 and not (touched&1):key(g,KEY_LEFT,true)
		elif Ink.SMOOTH.has_point(p) and side()==1 and not (touched&2):key(g,KEY_RIGHT,true)
		elif Ink.TURN.has_point(p):key(g,KEY_R,true)
		elif GRIP.has_point(p):release();held="turn";first_y=p.y;first_turn=turn
		elif Ink.ARROW.has_point(p) and side()>=0 and not (touched&(1<<side())):
			release()
			arrow=true
			start_rub(p-Vector2(0,96))
		elif END.has_point(p):release();start_rub(p)
	elif keyboard:release()
	elif held=="turn":
		roll(g,first_turn+(p.y-first_y)/98.);release();keep(g)
	elif held=="rub":rub(g,p-Vector2(0,96) if arrow else p);release()

func message()->String:
	var tip:=words
	if tip=="":
		if touched==3:tip="两面都摸过了。磨亮的那道贴着什么？"
		elif side()==1 and not (touched&2):tip="断口贴着托板的这一面发亮。顺着绳股捋过去。"
		elif side()==0 and touched==2:tip="这面散开了。试着逆着丝头往里摸。"
		elif touched!=0:tip="摸过一面了。捻住完好的绳股，翻过来再试试。"
		else:tip="断丝朝外散着。逆着摸，会不会挂手？"
	return tip

func draw(v,g)->void:
	Ink.draw(v,g,self)
