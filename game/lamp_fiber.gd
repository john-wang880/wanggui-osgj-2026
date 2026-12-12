extends RefCounted

static var ROUGH:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/lamp_hemp_rough.webp")
static var POLISHED:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/lamp_hemp_burnished.webp")
const SCRAPE := preload("res://assets/hemp_rough.wav")
const GLIDE := preload("res://assets/hemp_smooth.wav")
static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_outstretched_hand.webp")
const BOX := Rect2(115,150,728,167)
const GRIP := Rect2(124,204,388,83)
const END := Rect2(520,174,302,126)
const BACK := Rect2(819,18,119,36)
var turn:=0.
var touched:=0
var held:=""
var first_y:=0.
var first_turn:=0.
var start:=Vector2.ZERO
var finger:=Vector2(742,244)
var words:=""
var motion:=0
var keyboard:=false

func open(g)->void:
	var old:Dictionary=g.world.get("lamp_hemp",{})
	turn=clampf(float(old.get("angle",0.)),0.,1.)
	touched=3 if g.notes.has("fiber") else clampi(int(old.get("felt",0)),0,3)
	release();words="";finger=Vector2(742,244)
	g.screen="lamp_fiber";g.moving=false

func keep(g)->void:
	g.world["lamp_hemp"]={"angle":turn,"felt":touched};g.persist()

func release()->void:
	held="";motion=0;keyboard=false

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
		held="";words="手指滑下了木托。沿断口的绳股摸一遍。";return
	var face:=side()
	if face<0:words="再捻过去些，绳子侧着，摸不全。";return
	var distance:=at.x-start.x
	if absf(distance)<87:return
	if face==0 and distance>0:
		words="往外捋，绒毛伏下了。反过来摸呢？";start=at;return
	held="";motion=0
	g.play_foley(SCRAPE if face==0 else GLIDE)
	words="逆着摸，断丝一根根挂住指腹。" if face==0 else "这面压得又平又亮，手指一路滑过去。"
	if touched&(1<<face):return
	touched|=1<<face
	if touched==3:
		g.fact("fiber");keep(g)
		g.say("阿澄","断绳一面起毛，一面磨得发亮。木托还好好的。是什么一直蹭着它？")
	else:keep(g)

func key(g,k:Key,down:bool)->void:
	if not down:
		if motion!=0 and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:release()
		return
	if k in [KEY_ESCAPE,KEY_Q]:release();keep(g);g.choices("lamp_detail");return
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
		if held=="turn":roll(g,first_turn+(p.y-first_y)/98.)
		elif held=="rub":rub(g,p)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if BACK.has_point(p):release();keep(g);g.choices("lamp_detail")
		elif GRIP.has_point(p):release();held="turn";first_y=p.y;first_turn=turn
		elif END.has_point(p):release();start_rub(p)
	elif held=="turn":
		roll(g,first_turn+(p.y-first_y)/98.);release();keep(g)
	elif held=="rub":rub(g,p);release()

func draw(v,g)->void:
	v.draw_texture_rect_region(g.lamp_marks.BACK,Rect2(0,0,960,540),Rect2(362,154,960,540))
	v.draw_rect(Rect2(0,0,960,540),Color("#25302a24"))
	var q:=smoothstep(.29,.71,turn)
	var box:=BOX;box.position.y-=4.*sin(turn*PI)
	var shadow:=box;shadow.position+=Vector2(3,6)
	v.draw_texture_rect(POLISHED if q>.5 else ROUGH,shadow,false,Color("#342f2988"))
	if q<1.:v.draw_texture_rect(ROUGH,box,false,Color(1,1,1,1.-q))
	if q>0.:v.draw_texture_rect(POLISHED,box,false,Color(1,1,1,q))
	if held=="rub":
		v.draw_texture_rect(HAND,Rect2(finger-Vector2(4,43),Vector2(449,133)),false)
	elif held=="turn":
		v.draw_set_transform(Vector2(350,235+8*turn),0,Vector2(-1,1))
		v.draw_texture_rect(HAND,Rect2(-4,-43,443,131),false)
		v.draw_set_transform(Vector2.ZERO)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,418,78),false)
	v.label_text(Vector2(30,47),"木托上的断绳",26,v.CREAM,true)
	v.draw_rect(BACK,Color("#293f36ef"));v.center(BACK.get_center()+Vector2(0,6),"Esc　收起",15,v.CREAM)
	v.rect(0,425,960,115,Color("#253a32f8"))
	var tip:=words
	if tip=="":
		if touched==3:tip="两面都摸过了。磨亮的那道贴着什么？"
		elif side()==1 and not (touched&2):tip="断口贴着托板的这一面发亮。顺着绳股捋过去。"
		elif side()==0 and touched==2:tip="这面散开了。试着逆着丝头往里摸。"
		elif touched!=0:tip="摸过一面了。捻住完好的绳股，翻过来再试试。"
		else:tip="托角留下半截麻绳。用指头抿一抿断口。"
	v.label_text(Vector2(34,466),tip,21,v.CREAM,true)
	v.label_text(Vector2(35,511),"拖左边的绳股上下翻面，沿右边断口横着摸　　R 翻面　按住 ← → 捋绳",16,v.MINT)
