extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Mist:=preload("res://town_chart_art.gd")
const Shed:=preload("res://net_shed_ink.gd")

static var WATCH:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_close_watch.webp")
static var SNIFF:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_close_sniff.webp")
static var CHEEK:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_close_cheek.webp")
static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_outstretched_hand.webp")
static var SHED: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/cat_shed_eye.webp")
static var COURT: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/cat_dyer_eye.webp")
const PURR:=preload("res://assets/cat_purr.wav")
const SHADOW:=preload("res://assets/foot_shadow.tres")
const BACK:=Rect2(804,479,134,51)
const FOOT:=Vector2(300,417)
const HEIGHT:=278.0
const LIMITS:=Rect2(355,125,543,291)
var previous_screen:="walk"
var state:="watch"
var hand:=Vector2.ZERO
var target:=Vector2.ZERO
var held:={}
var paused:=false
var phase:=0.0
var timer:=0.0
var offset:=0.0
var stretch:=0.0
var contact:=Vector2.ZERO
var touch:=""
var familiar:=false

func open(g,back:String="walk")->void:
	previous_screen=back
	state="watch";touch="";offset=0;stretch=0;phase=0;timer=0;paused=false
	held.clear()
	hand=Vector2(718,277);target=hand
	familiar=g.world.has("cat_trust")
	g.scene_walk.stop();g.moving=false;g.screen="cat_greeting"

func close(g)->void:
	held.clear();g.screen=previous_screen

func focus_lost()->void:
	held.clear();target=hand;paused=true

func key(g,k:Key,down:bool)->void:
	if k in [KEY_ESCAPE,KEY_Q] and down:close(g);return
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		if down:
			paused=false;held[k]=true;target=hand
		else:held.erase(k)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseButton:
		if e.button_index!=MOUSE_BUTTON_LEFT or not e.pressed:return
		if BACK.has_point(at):close(g);return
	if at.y>=469:return
	paused=false;held.clear();target=at.clamp(LIMITS.position,LIMITS.end)

func axis(positive:Key,alt:Key,negative:Key,other:Key)->float:
	return float(held.has(positive) or held.has(alt))-float(held.has(negative) or held.has(other))

func texture()->Texture2D:
	if state=="content":return CHEEK
	if state=="sniff" or state=="touch":return SNIFF
	return WATCH

func height_now()->float:
	return HEIGHT+stretch-(20.0 if state=="shy" else 0.0)+sin(phase*2.8)*1.1

func body()->Rect2:
	var h:=height_now()
	var tex:=texture()
	return Rect2(FOOT+Vector2(offset,-h),tex.get_size()*(h/tex.get_height()))

func nose()->Vector2:
	var r:=body()
	var y:float=.224 if texture()==WATCH else (.189 if texture()==SNIFF else .150)
	return r.position+r.size*Vector2(.978,y)

func finish(g,gesture:String)->void:
	touch=gesture;state="content";timer=0
	if not g.world.has("cat_trust"):
		g.world["cat_trust"]=gesture;g.world["cat_hand_room"]=g.room
	g.fact("cat_hand");g.play_foley(PURR);g.persist()

func tick(g,delta:float)->void:
	if paused:return
	var dt:=minf(delta,.08)
	if dt<=0:return
	phase+=dt
	var motion:=Vector2(axis(KEY_RIGHT,KEY_D,KEY_LEFT,KEY_A),axis(KEY_DOWN,KEY_S,KEY_UP,KEY_W)).normalized()
	var before:=hand
	if not held.is_empty():
		hand=(hand+motion*122*dt).clamp(LIMITS.position,LIMITS.end);target=hand
	else:
		# A browser can deliver the entire short cheek stroke in one event.
		# Once invited, glide along the cheek at the same pace as the keys.
		# An abrupt reach past it must still let the cat pull away.
		var stroke:=target-contact
		var gentle:=state=="touch" and stroke.x>=-72. and stroke.x<=6. and absf(stroke.y)<28.
		hand=hand.move_toward(target,dt*(122. if gentle else 410.))
	var speed:=before.distance_to(hand)/dt
	var gap:=hand-nose()
	match state:
		"watch":
			stretch=move_toward(stretch,0,dt*48)
			offset=move_toward(offset,0,dt*40)
			if speed>195 and gap.x<24 and absf(gap.y)<40:
				state="shy";timer=0
			elif gap.x>=5 and gap.x<90 and absf(gap.y)<32 and speed<8:
				timer+=dt
				if timer>(.18 if familiar else .38):state="sniff";timer=0
			else:timer=0
		"shy":
			offset=move_toward(offset,-28,dt*96)
			if gap.x>118:state="watch";timer=0
		"sniff":
			if gap.length()>129 or (gap.x< -18 and speed>150):
				state="watch";timer=0;return
			stretch=move_toward(stretch,clampf(stretch-gap.y/.811,-62,52),dt*54)
			offset=move_toward(offset,clampf(offset+gap.x,-35,86),dt*45)
			if absf(gap.x)<9 and absf(gap.y)<8 and speed<25:
				timer+=dt
				if timer>.27:
					state="touch";timer=0;contact=hand
			else:timer=0
		"touch":
			var stroke:=hand-contact
			if stroke.length()>93 or speed>205:
				state="shy";timer=0
			elif stroke.x< -27 and absf(stroke.y)<28:finish(g,"stroke")
			elif stroke.length()<15 and speed<9:
				timer+=dt
				if timer>1.25:finish(g,"rub")
			else:timer=0
		"content":
			if hand.distance_to(contact)>113:
				state="watch";timer=0;familiar=true;return
			timer+=dt
			# The cat pushes its own cheek forward while its hind paws stay planted.
			var cheek_gap:=contact-nose()
			stretch=move_toward(stretch,clampf(stretch-cheek_gap.y/.85,-62,52),dt*39)
			offset=move_toward(offset,clampf(offset+cheek_gap.x+18+4*sin(timer*2),-40,86),dt*30)

func line()->String:
	match state:
		"watch":return "橘子认得这只手，又把脸转了过来。" if familiar else "它望着我的手。把指尖停在鼻子前，留一点空。"
		"shy":return "它缩了缩脖子。把手往回收，给它一点地方。"
		"sniff":return "胡须朝前了。它在往这里凑。"
		"touch":return "鼻尖凉凉的。等它来蹭，或往左轻抚腮边。"
		_:return "它顺着我的手，把脸送过来。掌心里听得见呼噜。" if touch=="stroke" else "我没动。橘子自己把脸颊贴了上来。"

func draw(v,g)->void:
	var market:bool=g.room=="market"
	v.draw_texture_rect(COURT if market else SHED,Rect2(0,0,960,540),false)
	if market and g.bell_cat.mode=="together":g.bell_cat.cat_at(v,g.bell_cat.KITTEN,Vector2(225,399),91,false)
	var r:=body()
	v.draw_texture_rect(SHADOW,Rect2(r.position.x-17,FOOT.y-12,r.size.x+37,23),false)
	v.draw_texture_rect(texture(),r,false)
	var size:=Vector2(475,475*HAND.get_height()/float(HAND.get_width()))
	var fingertip:=hand+Vector2(0,6) if state=="content" and touch=="stroke" else hand
	var sleeve:=Rect2(fingertip-Vector2(2,size.y*.371),size)
	if sleeve.end.x<960:
		v.draw_texture_rect_region(HAND,Rect2(sleeve.end.x-1,sleeve.position.y,961-sleeve.end.x,size.y),Rect2(HAND.get_width()-38,0,38,HAND.get_height()))
	v.draw_texture_rect(HAND,sleeve,false)
	Mist.mist(v,Rect2(0,385,960,105),Color(Shed.NIGHT,0),Color(Shed.NIGHT,.95))
	Mist.mist(v,Rect2(0,490,960,50),Color(Shed.NIGHT,.95),Color("#08181b"))
	Ink.drop(v,Vector2(27,470),Shed.GOLD,5.)
	v.label_text(Vector2(43,478),line(),20,Shed.CREAM,true)
	var help:="移动鼠标或按方向键伸手"
	if state=="touch":help="慢慢往左抚一下　·　停住等它蹭过来"
	elif state=="sniff":help="别急，让它闻一闻"
	elif state=="content":help="把手收回来，等它再看你"
	if paused:help="移动指尖，接着陪橘子玩"
	v.label_text(Vector2(42,517),help,16,Shed.GOLD,true)
	Ink.action(v,BACK,"Esc","退回" if previous_screen=="cat_stool" else "起身",false,Shed.CREAM)
