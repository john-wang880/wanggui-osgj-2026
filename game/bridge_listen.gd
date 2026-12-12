extends RefCounted

static var VIEW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/listening_bridge_rail.webp")
static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/cat_outstretched_hand.webp")
const TRICKLE:=preload("res://assets/rail_water_trickle.wav")
const BOARD:=preload("res://assets/river_splinter.webp")
const WIDE:=1500.
const POST:=Vector2(1342,136)
const WEST:=Vector2(349,129)
const DRAIN:=Vector2(877,111)
const BACK:=Rect2(814,14,124,37)
const FOLLOW:=Rect2(714,482,221,41)
const RAIL:=Rect2(0,380,960,95)
var song:=preload("res://rail_song.gd").new()
var ear:=650.
var held:=false
var paused:=false
var mouse_hold:=false
var left:=false
var right:=false
var origin:=0.
var from_x:=0.
var age:=0.
var wait:=.35
var first:=true
var first_at:=-2000.
var beat:=0.
var ring_time:=0.
var words:=""

func available(g)->bool:
	return g.room=="street" and g.local_spots.has("bridge") and g.hero.distance_to(g.local_spots.bridge.p)<122 and not g.walking_with_father()

func open(g)->void:
	if not available(g):return
	g.scene_walk.stop();g.knocking.end_listening();g.knocking.stop();g.moving=false
	ear=clampf(float(g.world.get("bridge_rail_ear",650.)),65.,WIDE-65.);age=0.;wait=.35;first=true;beat=0.;ring_time=0.
	song.enter(g)
	release();words="";paused=false;g.screen="bridge_listen";g.persist()

func offset()->float:return song.camera if song.index>=0 else clampf(ear-480.,0.,WIDE-960.)
func strength()->float:return exp(-absf(ear-POST.x)/260.)
func release()->void:
	song.lift()
	held=false;mouse_hold=false;left=false;right=false;first_at=-2000.

func move_to(p:float)->void:
	ear=clampf(p,65.,WIDE-65.)
	if absf(ear-first_at)>26.:first_at=-2000.
	words=""

func leave(g)->void:
	song.stop(g,self)
	release();g.world["bridge_rail_ear"]=ear;g.knocking.stop();g.sound.stop();g.screen="walk";g.persist()

func follow(g)->void:
	if not g.notes.has("rail_pair"):
		words="先贴住石沿，等一等同一处接连来的两下。";return
	leave(g);g.scene_walk.spot_id="plank";g.scene_walk.route_to(g,g.local_spots.plank.p)

func knock(g)->void:
	beat=1.
	var span:float=POST.x-ear
	g.knocking.sound(clampf(span/285.,-.91,.91),lerpf(-34.,-7.,strength())-(0. if held else 4.))
	if not held or absf(span)>97.:
		first_at=-2000.;return
	if first:first_at=ear;return
	if absf(first_at-ear)>26.:return
	first_at=-2000.
	if not g.notes.has("rail_pair"):
		g.fact("rail_pair");g.fact("two_knocks");g.persist()
	song.found(g,song.WOOD)
	words="两下都从东边这根桩传来。下桥，到桩边摸一摸。"

func tick(g,dt:float)->void:
	if paused:return
	var step:=minf(dt,.20)
	age+=step
	if song.index>=0:
		song.replay(g,self,step)
		return
	wait-=step;beat=maxf(0.,beat-step*3.5);ring_time+=step
	if not mouse_hold and left!=right:move_to(ear+(1 if right else -1)*275.*step)
	song.listen(g,self,step)
	if ring_time>=3.17:
		ring_time=0.
		if absf(ear-WEST.x)<110.:g.play_foley(g.landing.METAL)
		elif absf(ear-DRAIN.x)<135.:g.play_foley(TRICKLE)
	if wait<=0.:
		knock(g);wait+=.40 if first else 1.70;first=not first

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if paused:return
	if e is InputEventMouseMotion:song.hover=song.PLAY.has_point(p)
	if e is InputEventMouseMotion and mouse_hold:
		move_to(from_x+(p.x-origin)*1.6);return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if mouse_hold:release();g.persist()
		return
	if song.PLAY.has_point(p):song.play(g,self);return
	if g.table_echo.HOME.has_point(p):g.table_echo.head_home(g);return
	if BACK.has_point(p):leave(g);return
	if g.rail_sieve.INVITE.has_point(p):g.rail_sieve.open(g);return
	if song.index<0 and g.notes.has("rail_pair") and FOLLOW.has_point(p):follow(g);return
	if not RAIL.has_point(p):return
	song.stop(g,self)
	var scene_x:=p.x+offset();move_to(scene_x);origin=p.x;from_x=ear;mouse_hold=true;held=true;first_at=-2000.

func key(g,k:Key,down:bool)->void:
	if down and k==KEY_ESCAPE and song.index>=0:song.stop(g,self);return
	if down and k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if paused:return
	if down and k==KEY_O:g.table_echo.head_home(g);return
	if down and k==KEY_R:song.play(g,self);return
	if down and k==KEY_N:g.rail_sieve.open(g);return
	if song.index>=0:
		if not down or k not in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_SPACE,KEY_ENTER]:return
		song.stop(g,self)
	if k in [KEY_LEFT,KEY_A]:left=down
	elif k in [KEY_RIGHT,KEY_D]:right=down
	elif k in [KEY_SPACE,KEY_ENTER]:
		if mouse_hold:return
		held=down;first_at=-2000.
	elif down and k==KEY_E:follow(g)

func ink(v,p:Vector2,caption:String,alpha:float)->void:
	if alpha<.06:return
	v.center(p+Vector2(1,2),caption,17,Color(.19,.22,.17,alpha),true)
	v.center(p,caption,17,Color(.98,.94,.76,alpha),true)

func draw(v,g)->void:
	var camera:=Vector2(offset(),0)
	v.draw_texture_rect(VIEW,Rect2(-camera,Vector2(WIDE,500)),false)
	var anchor:Vector2=WEST-camera
	var ring:bool=song.order[song.index]==song.RING if song.index>=0 else absf(ear-WEST.x)<200.
	v.draw_set_transform(anchor, sin(age*5)*.11 if ring and ring_time<.4 else 0., Vector2(.75,1))
	v.draw_arc(Vector2(0,0),13,0,TAU,40,Color("#3b3329"),4,true)
	v.draw_arc(Vector2(-1,-1),12,-PI,.26,24,Color("#b59c6d"),1.4,true)
	v.draw_set_transform(Vector2.ZERO)
	if song.index<0 and song.glow<=0 and ring and ring_time<.38:ink(v,anchor+Vector2(7,34),"铮",1.-ring_time/.38)
	var post:Vector2=POST-camera
	var hit:=beat*beat
	var board:=post+Vector2(-78.+hit*15.,2.+sin(age*2.4)*2.)
	v.draw_set_transform(board,-.08+hit*.025);v.draw_texture_rect(BOARD,Rect2(-61,-8,121,18),false);v.draw_set_transform(Vector2.ZERO)
	if beat>.02:
		v.draw_set_transform(post,0,Vector2(1,.27))
		v.draw_arc(Vector2.ZERO,12.+(1.-beat)*76.,.12,PI,32,Color(.88,.92,.79,beat*.8),2.,true);v.draw_set_transform(Vector2.ZERO)
		if held:ink(v,post+Vector2(-16,-15),"笃",strength()*beat)
	if song.index<0:hand(v)
	song.Art.draw(v,g,self,song)

func hand(v)->void:
	var touch:=Vector2(ear-offset(),432.-(1.7 if held else 0.)+beat*strength()*(2. if held else 0.))
	if held:
		v.draw_set_transform(touch,0,Vector2(1,.32))
		v.draw_arc(Vector2.ZERO,8.+(1.-beat)*11.,-.15,PI*1.4,23,Color(.38,.26,.13,.27+.5*beat*strength()),1.6,true)
		v.draw_set_transform(Vector2.ZERO)
	v.draw_set_transform(touch,.71)
	v.draw_texture_rect(HAND,Rect2(-4,-13 if held else -23,143,52),false)
	v.draw_set_transform(Vector2.ZERO)
