extends RefCounted

static var MAP: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/family_rivermap.webp")
const TOKENS:=[preload("res://assets/river_token_knot.webp"),preload("res://assets/river_splinter.webp"),preload("res://assets/river_token_cup.webp"),preload("res://assets/lamp_body.webp"),preload("res://assets/river_token_clamp.webp")]
const KEYS:=["knot","wood","cup","lamp","clamp"]
const NAMES:=["娘的红帕结","一片薄木","茶伯的盏","旧灯小像","木螺夹"]
const SITE:=[0,1,2,0,3]
const TITLES:=["西渡木埠","柳桥","桥东茶铺","旧纸坊"]
const GUIDE:=["west","bridge","tea","mill"]
const CENTRES:=[Vector2(148,349),Vector2(314,255),Vector2(540,302),Vector2(554,126)]
const RADII:=[Vector2(130,72),Vector2(118,66),Vector2(108,83),Vector2(153,84)]
const PINS:=[Vector2(122,325),Vector2(310,219),Vector2(552,256),Vector2(188,342),Vector2(550,86)]
const TRAY:=[Vector2(800,145),Vector2(898,152),Vector2(805,253),Vector2(897,256),Vector2(849,348)]
const WITNESS:=[
	"娘记得爹临走说，还有人等着搭船，让她把饭温着。",
	"我的手按住木片时，两响停了。松手后，水又推着它拍桩。",
	"茶伯守着炉子，听见桥那边两响。他没见到撑船的人。",
	"低阶捞起的灯托上，月牙补痕是我给爹缝过的。",
	"阿渡抱着这副夹具回来，说爹扭了脚，在晾纸的地方歇着。"]
const INK:=Color("#493c30")
const CRIMSON:=Color("#965048")
const BACK:=Rect2(824,16,111,34)
const VISIT:=Rect2(763,425,177,39)

var selected:=0
var aim:=0
var holding:=false
var mouse_grip:=false
var from_pin:=false
var finger:=Vector2.INF
var spool:=-1
var words:=""

func available(g,i:int)->bool:
	match i:
		0:return true
		1:return g.notes.has("plank")
		2:return g.notes.has("tea")
		3:return g.notes.has("owner")
		4:return g.notes.has("report") or g.notes.has("mill_meet")
	return false

func placed(g,i:int)->bool:
	return g.world.get("family_map",{}).get(KEYS[i],false) and available(g,i)

func witness(g,i:int)->String:
	if i==0 and not g.notes.has("departure"):return "这结是娘刚打的。拿起来，听听爹出门前留下了什么话。"
	if i==4 and g.notes.has("mill_meet"):return "我上过晾纸架边的石阶，亲眼见到爹。他那只脚还肿着。"
	return WITNESS[i]

func menu(g,id:String)->void:
	if id=="mother" and g.room=="home":
		g.options.insert(mini(1,g.options.size()),["和娘摊开家里的河图","rivermap:open"])

func open(g)->void:
	selected=0;aim=0;finger=Vector2.INF;cancel();g.screen="family_map";g.moving=false;g.scene_walk.stop()
	words="娘把河图铺平：「你从哪儿听来的，就往哪儿摆。」"
	g.play_foley(preload("res://assets/paper_rustle.wav"))

func cancel()->void:
	holding=false;mouse_grip=false;from_pin=false;spool=-1

func grip(g,i:int)->void:
	if not available(g,i):return
	selected=i
	if i==0 and not g.notes.has("departure"):
		g.told["departure"]=true;g.fact("departure");g.persist()
	words=witness(g,i)
	holding=true;from_pin=placed(g,i)
	if from_pin:aim=SITE[i]

func site_at(p:Vector2)->int:
	for i in CENTRES.size():
		if ((p-CENTRES[i])/RADII[i]).length_squared()<1:return i
	return -1

func token_at(g,p:Vector2)->int:
	for i in KEYS.size():
		if not available(g,i):continue
		var at:Vector2=PINS[i] if placed(g,i) else TRAY[i]
		if ((p-at)/Vector2(37,32)).length_squared()<1:return i
	return -1

func lay(g,site:int)->void:
	holding=false;mouse_grip=false
	if site<0:return
	aim=site
	if SITE[selected]!=site:
		words="这儿是"+str(TITLES[site])+"。"+witness(g,selected);return
	if not g.world.has("family_map"):g.world["family_map"]={}
	g.world.family_map[KEYS[selected]]=true
	words="把"+str(NAMES[selected])+"压在"+str(TITLES[site])+"。"+witness(g,selected)
	g.play_foley(preload("res://assets/pin_bump.wav"));g.persist()

func tie(g,i:int)->void:
	mouse_grip=false;holding=false
	if not placed(g,i):spool=-1;return
	selected=i;aim=SITE[i]
	if spool<0:
		spool=i;words="牵住了红线。另一件见闻，能和它说明同一件事吗？";return
	if i==spool:spool=-1;words=witness(g,i);return
	var pair:=[mini(spool,i),maxi(spool,i)]
	spool=-1
	var id:=""
	if pair==[0,3]:id="map_lamp_thread";words="出门的话和打捞的地方对上了。灯到过西渡，可还得有人见过爹才算数。"
	elif pair==[1,2]:id="map_sound_thread";words="隔墙听到的两响，在桥脚能亲手按停。那阵动静有了来处。"
	else:
		words="娘把线放松了：「各有各的来处。这两件还接不到一处。」";return
	g.fact(id);g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func visit(g)->void:
	if not placed(g,selected):return
	var index:int=g.Guide.choices(g).find(GUIDE[SITE[selected]])
	if index<0:return
	cancel();g.chart_index=index;g.pin_selection()

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		if holding or spool>=0:cancel();words=witness(g,selected)
		else:g.screen="walk"
		return
	if k==KEY_TAB and not holding:
		for i in KEYS.size():
			selected=(selected+1)%KEYS.size()
			if available(g,selected):break
		if placed(g,selected):aim=SITE[selected]
		words=witness(g,selected);return
	if k in [KEY_LEFT,KEY_RIGHT] and holding:aim=posmod(aim+(-1 if k==KEY_LEFT else 1),CENTRES.size());return
	if k==KEY_G and not holding:visit(g);return
	if k==KEY_H and not holding:finger=Vector2.INF;tie(g,selected);return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:
		if spool>=0:tie(g,selected)
		elif holding:lay(g,aim)
		else:grip(g,selected)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if mouse_grip or spool>=0:finger=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if BACK.has_point(p):cancel();g.screen="walk";return
		if VISIT.has_point(p) and spool<0 and not holding:visit(g);return
		var i:=token_at(g,p)
		if spool>=0:
			if i>=0:tie(g,i)
			else:cancel();words=witness(g,selected)
			return
		if i<0:return
		grip(g,i);finger=p;mouse_grip=true
	elif mouse_grip:
		mouse_grip=false
		var i:=token_at(g,p)
		if from_pin:
			holding=false
			if i==selected:tie(g,selected)
			elif i>=0 and placed(g,i):spool=selected;tie(g,i)
			return
		lay(g,site_at(p))

func string_between(v,a:Vector2,b:Vector2)->void:
	var points:=PackedVector2Array()
	var sag:=clampf(a.distance_to(b)*.10,5,21)
	for j in 25:
		var t:=j/24.0;points.append(a.lerp(b,t)+Vector2(0,sag*sin(PI*t)))
	v.draw_polyline(points,Color("#6e443c98"),3.4,true)
	v.draw_polyline(points,Color("#a45143"),1.7,true)

func token(v,i:int,p:Vector2,big:bool)->void:
	var tex:Texture2D=TOKENS[i]
	var size:Vector2=tex.get_size();size*= (59.0 if big else 48.0)/maxf(size.x,size.y)
	var r:=Rect2(p-size/2,size)
	v.draw_texture_rect(tex,Rect2(r.position+Vector2(2,3),size),false,Color("#4f422d80"));v.draw_texture_rect(tex,r,false)

func draw(v,g)->void:
	v.draw_texture_rect(MAP,Rect2(0,0,960,540),false)
	if g.notes.has("map_lamp_thread"):string_between(v,PINS[0],PINS[3])
	if g.notes.has("map_sound_thread"):string_between(v,PINS[1],PINS[2])
	if spool>=0:string_between(v,PINS[spool],finger if finger.is_finite() else CENTRES[aim])
	for i in CENTRES.size():
		var label:Vector2=CENTRES[i]+Vector2(0,52 if i!=3 else 39)
		v.draw_rect(Rect2(label-Vector2(41,15),Vector2(82,23)),Color("#eee0bfcf"))
		v.center(label+Vector2(0,2),TITLES[i],15,INK,true)
	if holding:
		var hover:=site_at(finger) if mouse_grip else aim
		if hover>=0:v.draw_arc(CENTRES[hover],35,-.8,TAU-.99,50,CRIMSON,1.6,true)
	for i in KEYS.size():
		if not available(g,i):continue
		var on_paper:=placed(g,i)
		var p:Vector2=PINS[i] if on_paper else TRAY[i]
		if not on_paper:
			v.center(p+Vector2(0,45),NAMES[i],15,Color("#f8e6c7"),true)
		if holding and i==selected and not from_pin:continue
		token(v,i,p,i==selected)
		if i==selected and not holding:
			v.draw_arc(p+Vector2(0,19),20,.65,2.50,15,Color("#9e5750") if on_paper else Color("#dfb57b"),1.7,true)
	if holding and not from_pin:token(v,selected,finger if mouse_grip else CENTRES[aim],true)
	v.label_text(Vector2(27,38),"家里的河图",25,INK,true)
	v.draw_rect(BACK,Color("#34463bea"));v.center(BACK.get_center()+Vector2(0,5),"收图  Esc",15,v.CREAM)
	if placed(g,selected) and not holding and spool<0:
		v.draw_rect(VISIT,Color("#e7cca0"));v.center(VISIT.get_center()+Vector2(0,5),"去"+str(TITLES[SITE[selected]])+"  G",15,INK,true)
	v.rect(0,472,960,68,Color("#2e3f35f2"));v.label_text(Vector2(24,500),words,17,v.CREAM)
	var help:="把手边的小物摆到图上　　Tab 选物　E 拿放　← → 选地点"
	if placed(g,selected) or spool>=0:help="点图上的一件，再点另一件牵线　　Tab 选物　H 牵线　G 出门查访"
	v.label_text(Vector2(24,526),help,14,v.DIM)
