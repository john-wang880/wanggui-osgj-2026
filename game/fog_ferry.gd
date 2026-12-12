extends RefCounted

static var RIVER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mist_ferry_rail.webp")
static var VENDOR: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tofu_vendor.webp")
const WORDS := Rect2(482,308,448,201)
const SKIFF := preload("res://assets/tofu_ferry_skiff.webp")
const SHOAL := preload("res://assets/mist_shoal.webp")
const LAMP := preload("res://assets/lamp_body.webp")
const Light := preload("res://room_light.gd")
const ID := "tofu_ferry"
const FOOT := Vector2(511,739)
const WORLD_BOAT := Rect2(589,698,55,80)
const START := Vector2(672,129)
const BERTH := Vector2(229,324)
const STONES := [Rect2(513,199,269,42),Rect2(265,264,139,30)]
const RAIL_Y := 416.
const CLOSE := Rect2(836,14,107,35)
const TALK := Rect2(85,252,110,28)

var boat:=START
var lantern_x:=672.
var shutter:=false
var moving_lamp:=false
var offset:=0.
var turn:=0.
var velocity:=Vector2.ZERO
var age:=0.
var since_save:=0.
var blocked:=false
var rest:=false
var words:=""

static func docked(g)->bool:return g.world.get("tofu_ferry_docked",false)
static func on_own_lamp(g)->bool:return g.active=="lamp" and g.world.lit and g.fit.carried(g.world)
static func menu(g,id:String)->void:
	if id!="boatwoman" or g.room!="street":return
	if not docked(g):
		g.options.append(["接着给卖豆腐的小船引路" if g.world.has("fog_ferry_work") else "替沈娘举岸灯，引雾里的小船靠埠","fog:begin"])

func open(g)->void:
	if docked(g):speak(g);return
	var work:Dictionary=g.world.get("fog_ferry_work",{})
	boat=work.get("boat",START);lantern_x=clampf(float(work.get("lamp",START.x)),88.,850.)
	shutter=false;moving_lamp=false;rest=false;blocked=false;age=0;since_save=0;turn=0;velocity=Vector2.ZERO
	words="周伯隔水喊：「灯往哪边，我就往哪边撑！把光一遮，我就在水上等。」"
	if not work.is_empty():words="白豆腐还盖着布，周伯在上次停桨处等灯。"
	if on_own_lamp(g):words="把找回来的灯挂上铜杆。雾那头有人应：「看得见！你把光往哪边递，我就往哪边撑。」"
	g.scene_walk.stop();g.moving=false;g.screen="fog_ferry"

func keep(g)->void:
	if docked(g):return
	var work:={"boat":boat,"lamp":lantern_x}
	if g.world.get("fog_ferry_work",{})==work:return
	g.world["fog_ferry_work"]=work;g.persist()

func pause(g)->void:
	moving_lamp=false;shutter=false;velocity=Vector2.ZERO;rest=true;keep(g)

func speak(g)->void:
	if not docked(g):return
	g.chosen_spot="";g.source=ID;g.fact("tofu_boat_witness")
	var first:="方才我从外水过来，看见一盏灯搁在木托上。低阶旁有道回水，枝桠把它拦住了。"
	if g.fit.carried(g.world):first="是这盏！我来时看见木托漂在低阶外面。那两盘豆腐还腾着热气，我记得清楚。"
	g.say("周伯",first,"人我没看见。你若要找他，还得顺着岸上人的话慢慢问。");g.persist()

func moor(g)->void:
	boat=BERTH;velocity=Vector2.ZERO;shutter=false;moving_lamp=false
	g.world.erase("fog_ferry_work");g.world["tofu_ferry_docked"]=true
	g.fact("tofu_ferry_in");g.refresh_sketch_spots();g.play_foley(preload("res://assets/water_dip.wav"));g.persist()
	words="周伯把缆绳抛上桩，揭起豆腐上的湿布。现在能和他说话了。"

func lamp_box()->Rect2:return Rect2(lantern_x-27,RAIL_Y-9,54,86)

func toggle(g)->void:
	if docked(g):speak(g);return
	rest=false;shutter=not shutter
	words="灯门推开了。船家朝灯的方向送了一桨。" if shutter else "挡住灯，周伯把桨横在水面，停下来等。"
	if not shutter:keep(g)

func slide(x:float)->void:
	lantern_x=clampf(x,88.,850.)

func leave(g)->void:
	moving_lamp=false;keep(g);g.screen="walk"

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if docked(g):
		if k in [KEY_E,KEY_SPACE,KEY_ENTER]:speak(g)
		return
	rest=false
	match k:
		KEY_LEFT,KEY_A:slide(lantern_x-29.)
		KEY_RIGHT,KEY_D:slide(lantern_x+29.)
		KEY_E,KEY_SPACE,KEY_ENTER:toggle(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if moving_lamp:slide(p.x+offset)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if moving_lamp:slide(p.x+offset);moving_lamp=false;keep(g)
		return
	if CLOSE.has_point(p):leave(g);return
	rest=false
	if docked(g):
		if TALK.has_point(p) or p.distance_to(BERTH)<65:speak(g)
		return
	var lamp:=lamp_box()
	if lamp.grow(8).has_point(p) and p.y>=RAIL_Y+23:toggle(g)
	elif absf(p.x-lantern_x)<38 and absf(p.y-RAIL_Y)<28:
		moving_lamp=true;offset=lantern_x-p.x;words="沿铜杆挪灯，船家瞧着灯走。"

func clear_shoal(at:Vector2,previous:Vector2)->Vector2:
	for rock:Rect2 in STONES:
		var radius:=rock.size*Vector2(.49,.39)+Vector2(10,9)
		var middle:=rock.get_center()
		var relative:=(at-middle)/radius
		if relative.length_squared()>=1.:continue
		# The pole can ease the bow sideways along the shallows, including back into deeper water.
		var rim:=radius.y*sqrt(maxf(0.,1.-relative.x*relative.x))+.005
		at.y=middle.y-rim if previous.y<=middle.y else middle.y+rim
	return at

func tick(g,dt:float)->void:
	if rest:return
	var t:=minf(dt,.2);age+=t
	if docked(g):return
	var desired:=Vector2.ZERO
	if shutter:
		desired.x=clampf((lantern_x-boat.x)*1.3,-104,104)
		desired.y=minf(22.,maxf(0.,BERTH.y-boat.y)*2.)
	velocity=velocity.move_toward(desired,t*(150. if shutter else 200.))
	var next:=boat+velocity*t
	next.x=maxf(next.x,lerpf(88.,220.,smoothstep(248.,304.,next.y)))
	var safe:=clear_shoal(next,boat)
	var stuck:=not safe.is_equal_approx(next)
	if stuck:
		next=safe;velocity.y=0
		if not blocked:words="船头到了浅石边，周伯点住桨。把灯移向旁边亮堂的水面。"
	elif blocked and not velocity.is_zero_approx():words="船头绕开了浅石。左岸的小木埠，还空着一根缆桩。"
	blocked=stuck;boat=next
	var heading:=clampf(-velocity.x*.009,-.72,.72)
	turn=lerp_angle(turn,heading,1.-exp(-3.5*t))
	if boat.y>=BERTH.y-1.5 and absf(boat.x-BERTH.x)<18.:
		moor(g);return
	if boat.y>BERTH.y-9. and absf(boat.x-BERTH.x)>50. and shutter:words="到了近岸。把灯挪到左边空桩旁，周伯才好抛缆。"
	since_save+=t
	if since_save>1.3:since_save=0.;keep(g)

static func prop(v,g)->void:
	if not docked(g):return
	v.draw_texture_rect(SKIFF,WORLD_BOAT,false)
	v.draw_line(WORLD_BOAT.get_center()+Vector2(-10,-26),Vector2(530,727),Color("#c5ac78"),1.5,true)

func draw(v,g)->void:
	v.draw_texture_rect(RIVER,Rect2(0,0,960,540),false)
	for rock:Rect2 in STONES:
		var reflection:=Rect2(rock.position+Vector2(2,rock.size.y*.45),rock.size*Vector2(1,.64))
		v.draw_texture_rect(SHOAL,reflection,false,Color("#536c6260"))
		v.draw_texture_rect(SHOAL,rock,false,Color("#bcc9bc"))
		for j in 6:
			var wave:=rock.position+rock.size*Vector2(.12+.147*j,.81+sin(age*1.6+j)*.027)
			v.draw_line(wave,wave+Vector2(6+j%3,0),Color("#d9e3d188"),1.2,true)
	var flag:=Vector2(171,282)
	v.draw_colored_polygon(PackedVector2Array([flag,flag+Vector2(1,4),flag+Vector2(17,sin(age*2)*2+6),flag+Vector2(15,1)]),Color("#a35440"))
	var depth:=clampf((boat.y-START.y)/(BERTH.y-START.y),0,1)
	var height:=lerpf(42.,88.,depth);var width:=height*SKIFF.get_width()/SKIFF.get_height()
	if velocity.length()>5:
		for n in 3:
			var elapsed:=fmod(age*.74+n/3.,1.)
			g.fishing.rings(v,boat-velocity.normalized()*(10.+elapsed*22.),6+elapsed*13.,.36*(1.-elapsed))
	v.draw_set_transform(boat+Vector2(0,sin(age*2.1)*.7),turn)
	v.draw_texture_rect(SKIFF,Rect2(-width*.5+2,-height*.5+3,width,height),false,Color("#46595069"))
	v.draw_texture_rect(SKIFF,Rect2(-width*.5,-height*.5,width,height),false,Color.WHITE.lerp(Color("#a1b2a8"),.34*(1.-depth)))
	v.draw_set_transform(Vector2.ZERO)
	if docked(g):v.draw_line(BERTH+Vector2(-9,26),Vector2(170,296),Color("#a38d66"),1.8,true)
	var lamp:=lamp_box()
	v.draw_arc(Vector2(lantern_x,RAIL_Y),8,PI*.92,TAU+.12,20,Color("#49382d"),3.2,true)
	v.draw_texture_rect(LAMP,lamp,false)
	var pane:=Rect2(lantern_x-12,RAIL_Y+29,24,23)
	if shutter:
		Light.lantern(v,pane.get_center(),54)
		Light.wash(v,pane.get_center(),Vector2(11,18),0,Color(1,.74,.32,.89))
		v.draw_circle(pane.get_center()+Vector2(0,5),2.5,Color("#fff3b8"),true,-1,true)
	else:
		v.draw_rect(pane,Color("#4c4b40ed"));v.draw_line(pane.position+Vector2(2,1),pane.end-Vector2(4,1),Color("#78786a"),1.2,true)
	v.draw_rect(CLOSE,Color("#35463deb"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　离开",15,v.CREAM)
	if docked(g):
		v.draw_rect(TALK,Color("#36483de8"));v.label_text(Vector2(96,272),"E　问周伯",15,v.CREAM)
	v.draw_rect(Rect2(0,504,960,36),Color("#283b35f2"))
	v.label_text(Vector2(16,528),words,15,v.CREAM)
	if not docked(g):
		var keybox:=Rect2(23,14,352,30)
		v.draw_rect(keybox,Color("#34483ee8"));v.label_text(keybox.position+Vector2(10,21),"拖提梁 / A D 挪灯　·　点灯门 / 空格 遮放灯光",14,v.CREAM)


func witness(v,g)->void:
	v.draw_texture_rect(VENDOR,Rect2(0,0,960,540),false)
	v.draw_rect(Rect2(WORDS.position+Vector2(3,4),WORDS.size),Color("#25352b55"))
	v.draw_texture_rect(preload("res://assets/route_paper.webp"),WORDS,false)
	v.label_text(WORDS.position+Vector2(32,47),"周伯",24,Color("#684936"),true)
	v.wrapped_text(WORDS.position+Vector2(32,82),str(g.lines[0]),384,19,Color("#3c3930"),28)
	if g.tofu.at_vendor(g):
		v.draw_rect(g.tofu.OFFER,Color("#485b47"));v.label_text(g.tofu.OFFER.position+Vector2(14,21),"T　接着称豆腐" if g.world.has("tofu_board") else "T　借周伯的棉线，分八两豆腐",16,v.CREAM)
	v.label_text(WORDS.position+Vector2(32,192 if g.tofu.at_vendor(g) else 175),"E 或点击纸面继续　·　Esc 收起",14,Color("#665e4a"))
