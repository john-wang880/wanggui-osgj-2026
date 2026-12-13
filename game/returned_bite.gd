extends RefCounted

const BOWL := preload("res://assets/celadon_bowl.webp")
const FOOD := [preload("res://assets/supper_shoot.webp"),preload("res://assets/supper_greens.webp"),preload("res://assets/supper_fish.webp")]
const TAP := preload("res://assets/tea_lid_answer.wav")
const HOME := Vector2(746,353)
const Light := preload("res://room_light.gd")
const Ink := preload("res://glance_ink.gd")
const BACK := Rect2(817,16,120,37)
const MAP := Rect2(625,367,884,497)
const FIELD := "family_returned_bites"
const SERVED := ["笋尖","青菜心","鱼肚肉"]
const INVITE := ["爹把筷子倒了个头，给你挑了","娘把盘子往桌心送了送，捡了"]
const WORDS := [
	["「尖尖上最嫩，小时候你专挑这块。」","「菜心给你。我吃叶子也一样。」","「刺挑过了，拿碗接着。」"],
	["「你听，这片笋还脆呢。」","「灶上才起的，趁它还青。」","「娘把鱼肚这块留给你了。」"]
]

var parent := -1
var dish := -1
var bowl := HOME
var offset := Vector2.ZERO
var dragging := false
var landing := -1.
var origin := Vector2.ZERO
var clock := 0.
var finished := false
var frozen := false
var reaching := KEY_NONE
var hover := Vector2(-1,-1)
var words := ""

static func eligible(g,seat:int)->bool:
	return seat in [0,1] and g.serving.portion(g.world,seat)>=0 and not g.world.get(FIELD,{}).has(g.serving.FAMILY[seat])

static func tasted(g,seat:int)->String:
	var given:Dictionary=g.world.get(FIELD,{})
	return given.get(g.serving.FAMILY[seat],"")

static func journal(g)->String:
	var lines:=PackedStringArray()
	for seat in 2:
		var food:=tasted(g,seat)
		if food!="":lines.append(g.serving.FAMILY[seat]+"递来"+food+"，我端着碗接住了。")
	return "".join(lines)

func open(g,seat:int)->void:
	if not eligible(g,seat) or g.serving.held>=0:return
	parent=seat;dish=g.serving.portion(g.world,seat)
	bowl=HOME;dragging=false;landing=-1;clock=0;finished=false;words="";frozen=false
	reaching=KEY_NONE;hover=Vector2(-1,-1)
	g.screen="returned_bite"

func freeze()->void:
	reaching=KEY_NONE;dragging=false;frozen=true

func reach(g,k:Key,press:bool)->void:
	if landing>=0 or dragging:return
	if press:
		if reaching!=KEY_NONE:return
		if fits():receive(g)
		else:reaching=k;words=""
	elif k==reaching:
		reaching=KEY_NONE
		if fits():receive(g)
		else:words="再往前递一点，我等着你。"


func tip()->Vector2:
	var rest:=Vector2(356,235) if parent==0 else Vector2(586,194)
	return rest+Vector2(5*sin(clock*.9),3*cos(clock*.75))

func mouth()->Vector2:return bowl-Vector2(0,22)

func set_bowl(p:Vector2)->void:
	bowl=p.clamp(Vector2(85,102),Vector2(860,386));words=""

func fits()->bool:
	var aim:=mouth()-tip()
	return absf(aim.x)<54 and aim.y>=12 and aim.y<=60

func receive(g)->void:
	dragging=false
	if finished:leave(g);return
	if landing>=0:return
	if not fits():
		words="把碗口托到筷尖底下，再接这一口。";return
	origin=tip();landing=0

func step(g,dt:float)->void:
	if frozen:return
	var span:=minf(.1,dt)
	clock+=span
	if reaching!=KEY_NONE:
		# Keep holding under the chopsticks. The player chooses when to let go.
		set_bowl(bowl.move_toward(tip()+Vector2(0,55),span*340.))
	if landing<0 or finished:return
	landing=minf(1.,landing+span*2.5)
	if landing<1:return
	finished=true
	if not eligible(g,parent):leave(g);return
	var tray:Dictionary=g.world.get(FIELD,{}).duplicate()
	var food:String=SERVED[dish]
	if dish==2 and g.serving.dish_name(g.world,dish,parent)=="西渡蒸鲫":food="西渡鲫的鱼肚肉"
	tray[g.serving.FAMILY[parent]]=food;g.world[FIELD]=tray
	g.fact("returned_bite");g.play_foley(TAP);g.persist()

func leave(g)->void:
	reaching=KEY_NONE;dragging=false;landing=-1;g.screen="supper_serving"
	if finished:g.serving.words=g.serving.FAMILY[parent]+"把筷子收回去了。"+WORDS[parent][dish]
	g.renderer.queue_redraw()

func key(g,k:Key,echo:bool,press:bool)->void:
	if press and k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if frozen:return
	if k in [KEY_E,KEY_SPACE,KEY_ENTER]:
		if finished and press and not echo:leave(g)
		elif not echo:reach(g,k,press)
		return
	if not press or landing>=0 or finished or reaching!=KEY_NONE:return
	match k:
		KEY_A,KEY_LEFT:set_bowl(bowl+Vector2(-23,0))
		KEY_D,KEY_RIGHT:set_bowl(bowl+Vector2(23,0))
		KEY_W,KEY_UP:set_bowl(bowl+Vector2(0,-18))
		KEY_S,KEY_DOWN:set_bowl(bowl+Vector2(0,18))

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if frozen:return
	hover=p
	if e is InputEventMouseMotion:
		if dragging:set_bowl(p+offset)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed and BACK.has_point(p):leave(g);return
	if finished:
		if e.pressed:leave(g)
		return
	if landing>=0:return
	if not e.pressed and reaching==KEY_UNKNOWN:
		reach(g,KEY_UNKNOWN,false);return
	if reaching!=KEY_NONE:return
	if e.pressed and p.distance_to(tip())<37 and not dragging:
		reach(g,KEY_UNKNOWN,true);return
	if e.pressed and ((p-bowl)/Vector2(94,62)).length()<1.1:
		dragging=true;offset=bowl-p;words=""
	elif not e.pressed and dragging:
		set_bowl(p+offset);receive(g)

static func sticks(v,from:Vector2,to:Vector2,opening:float)->void:
	var normal:=(to-from).normalized().orthogonal()
	for side:float in [-1.,1.]:
		var base:=from+normal*side*9.
		var end:=to+normal*side*opening
		v.draw_line(base+Vector2(2,3),end+Vector2(2,3),Color("#3a281952"),5,true)
		v.draw_colored_polygon(PackedVector2Array([base+normal*3.4,base-normal*3.4,end-normal*1.4,end+normal*1.4]),Color("#86582f"))
		v.draw_line(base+normal,end+normal,Color("#dfb57b"),1.2,true)

static func draw_food(v,d:int,at:Vector2,width:float)->void:
	var tex:Texture2D=FOOD[d]
	var size:=Vector2(width,width*tex.get_height()/tex.get_width())
	v.draw_texture_rect(tex,Rect2(at-size*.5,size),false)

func draw(v,g)->void:
	v.draw_texture_rect_region(g.serving.MEAL,Rect2(0,0,960,540),MAP)
	var rim:=mouth()
	var piece:=tip()
	if landing>=0:piece=origin.lerp(rim+Vector2(0,5),landing*landing)
	var end:=tip()
	if landing>=0:end=origin+Vector2(-67 if parent==0 else 50,-24)*landing
	var hand:=Vector2(-25,113) if parent==0 else Vector2(635,-24)
	var size:=Vector2(181,108)
	v.draw_texture_rect(BOWL,Rect2(bowl-size*.5,size),false)
	sticks(v,hand,end,4.+(landing*3. if landing>=0 else 0.))
	draw_food(v,dish,piece,46)
	var ready:=landing<0 and fits()
	if ready:
		var glint:=rim+Vector2(0,22)
		Light.wash(v,glint,Vector2(73,25),0,Color(1.,.78,.24,.58+.16*sin(clock*6.)))
		g.serving.place.rim(v,rim-Vector2(0,2),Vector2(83,24),true)
		Ink.drop(v,glint,Ink.SHADOW,9.)
		Ink.drop(v,glint,Color("#fff6ba"),7.)
	elif landing<0 and (hover.distance_to(tip())<37 or reaching!=KEY_NONE):
		Ink.drop(v,tip()+Vector2(0,24),Ink.SHADOW,7.)
		Ink.drop(v,tip()+Vector2(0,24),Ink.HONEY,5.)
	g.serving.place.frame(v,g.serving.FAMILY[parent]+"夹来的那一口",BACK,hover)
	var line:String=WORDS[parent][dish] if finished else INVITE[parent]+SERVED[dish]+"。"
	if words!="":line=words
	var hint:="拖碗到筷尖下　·　按住菜或 E  递碗　　方向键挪碗"
	if finished:hint="点一下或按 E，放下碗"
	elif landing>=0:hint=""
	elif ready:
		hint="松手，接这一口" if dragging or reaching!=KEY_NONE else "E  接菜"
	elif reaching!=KEY_NONE:hint="等碗沿亮起来再松手"
	g.serving.place.text(v,line,hint)
