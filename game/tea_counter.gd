extends RefCounted

static var COUNTER: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/tea_counter.webp")
static var KETTLE: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/bronze_kettle.webp")
const BOWL:=preload("res://assets/celadon_bowl.webp")
const LID:=preload("res://assets/celadon_lid.webp")
const MEASURE:=Rect2(187,401,121,31)
const GREEN:=Rect2(29,307,159,87)
const GOLD:=Rect2(18,402,159,92)
const CUP:=Rect2(323,361,199,123)
const COVER:=Rect2(535,428,111,60)
const REST:=Vector2(740,324)
const AIM:=Vector2(477,289)
const ELDER:=Rect2(347,228,359,72)
const LEAVE:=Rect2(844,15,97,31)
const RINSE:=Rect2(819,460,111,29)
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const WATER_SOUND:=preload("res://assets/water_dip.wav")
const TRAY:=[Vector2(-.45,.14),Vector2(.21,-.49),Vector2(.42,.35),Vector2(-.25,-.55),Vector2(-.06,.43),Vector2(.55,-.19),Vector2(-.63,-.26),Vector2(.07,.05)]
var leaves:=0
var flowers:=false
var water:=0.0
var steep:=0.0
var grip:=REST
var aim:=REST
var angle:=0.0
var resting:=false
var lifting:=false
var tilting:=false
var flowing:=false
var finger:=Vector2.ZERO
var scoop:=""
var mark:=Vector2.ZERO
var spill:=0.0
var words:=""

func cup(g)->Dictionary:return g.world.get("lidded_tea",{})
func own(g)->bool:return not cup(g).is_empty()

func menu(g,id:String)->void:
	if id=="teaman" and g.room=="tea" and g.local_spots.teaman.person:
		g.options.append(["回炉边接着冲茶" if g.world.has("tea_counter_mix") else "借茶灶，冲一碗茶","teabrew:open"])
	if own(g) and id in ["mother","boatwoman","teaman"] and g.local_spots.get(id,{}).get("person",false):
		g.options.push_front(["揭盖，把这碗茶递过去","teabrew:give"])

func mixture()->Dictionary:return {"leaves":leaves,"flowers":flowers,"water":water,"steep":steep}
func strength(m:Dictionary)->float:return clampf(float(m.steep)*(.58+.39*int(m.leaves))/(2.8+float(m.water)*6.0),0,1)
func description(m:Dictionary)->String:
	var shade:=strength(m)
	return ("桂花" if m.flowers else "炒青")+("已出浓色" if shade>.74 else ("泡得清亮" if shade>.26 else "才透出浅色"))

func keep(g)->void:
	if leaves>0 or flowers or water>.001:g.world["tea_counter_mix"]=mixture()
	else:g.world.erase("tea_counter_mix")
	g.persist()

func open(g)->void:
	if not g.local_spots.get("teaman",{}).get("person",false):return
	var m:Dictionary=g.world.get("tea_counter_mix",{})
	leaves=clampi(int(m.get("leaves",0)),0,2);flowers=m.get("flowers",false)
	water=clampf(float(m.get("water",0)),0,1);steep=clampf(float(m.get("steep",0)),0,18)
	clear_hold();resting=false;grip=REST;angle=0;spill=0;g.source="teaman";g.scene_walk.stop();g.moving=false;g.screen="tea_counter"
	words="我喝半盏清茶，汤色透亮就好。你娘喜欢桂花，沈娘要喝浓些。"
	if g.notes.has("walked_tea_slip"):words="认得我这炉火了？来，给我半盏清茶，汤色透亮就好。"
	if not m.is_empty():words="你放下的那一碗，还在炉边。"

func clear_hold()->void:
	lifting=false;tilting=false;flowing=false;scoop="";aim=REST

func set_down(g)->void:clear_hold();keep(g)

func focus_lost(g)->void:
	set_down(g);resting=true;words="壶放稳了。回来，接着冲这一碗。"

func add(g,id:String)->void:
	if id=="measure":
		if not g.lost_scoop.returned(g):return
		if leaves>0:words="碗底已有茶。要试一平则的量，就换一碗再来。";return
		leaves=2;words="一平则炒青顺着竹口落进碗里。正好两撮。"
	elif id=="leaves":
		if leaves>=2:words="两撮已经够浓了。";return
		leaves+=1;words="茶叶落进碗底。"
	else:
		if flowers:words="碗里已经有桂花了。";return
		flowers=true;words="一小撮桂花，香得很。"
	g.play_foley(RUSTLE);keep(g)

func rinse(g)->void:
	clear_hold();leaves=0;flowers=false;water=0;steep=0;spill=0
	words="换了清水，碗里可以重新下茶。";keep(g)

func ready()->bool:return leaves>0 and water>.22

func taste(g,id:String,m:Dictionary)->void:
	var depth:=strength(m)
	var text_:String
	match id:
		"mother":
			text_="你记得我爱桂花。你爹以前也爱在碗沿搁两朵。" if m.flowers else "一口炒青，倒把我手脚都喝暖了。"
			g.fact("tea_for_mother")
		"boatwoman":
			text_="好浓的茶！我收完这趟缆，喝这一碗正好。" if depth>.72 else "这碗轻，正好一口喝了再上船。"
			g.fact("tea_for_ferrier")
		_:
			if m.flowers:text_="有桂花香。下回留一碗给你娘，她准爱喝。"
			elif m.water>.80:text_="满碗都是心意。我先搁一搁，免得烫了手。"
			elif depth<.26:text_="有点淡。再看一会儿，等叶底舒开，汤自然就有颜色。"
			elif depth>.74:text_="这一口有劲。沈娘收过缆，就爱喝这么浓的。"
			else:
				text_="半盏清亮，合我心意。你爹也是这样，总留一边碗沿，好让我端。"
				g.fact("tea_at_counter")
	var who:String={"mother":"阿芸","boatwoman":"沈娘","teaman":"茶伯"}[id]
	g.say(who,text_);g.persist()

func give(g,id:String)->void:
	if not own(g) or not g.local_spots.get(id,{}).get("person",false):return
	var m:=cup(g);g.world.erase("lidded_tea");taste(g,id,m)

func finish(g,carry:bool)->void:
	if not ready():words="先放茶叶，注水没过叶底，再端起来。";return
	if carry and own(g):words="手里还带着一碗，先把它送到。";return
	var made:=mixture();clear_hold();leaves=0;flowers=false;water=0;steep=0
	g.world.erase("tea_counter_mix");g.source="teaman"
	if carry:
		g.world["lidded_tea"]=made;g.say("茶伯","我替你滤了叶底，扣上盖。拿稳，出了门也别洒。");g.persist()
	else:taste(g,"teaman",made)

func tip()->Vector2:return grip+Vector2(-82,20).rotated(angle)
func surface()->Vector2:return Vector2(CUP.get_center().x,CUP.position.y+44-11*water)
func hits_bowl()->bool:
	var spout:=tip()
	return absf(spout.x-surface().x)<85 and spout.y<surface().y-2

func tick(g,dt:float)->void:
	if resting:return
	var t:=minf(dt,.15)
	grip=grip.move_toward(aim,t*850)
	angle=move_toward(angle,-.59 if tilting else 0,t*3.4)
	var running:bool=lifting and tilting and angle<-.26
	if running:
		if not flowing:g.play_foley(WATER_SOUND)
		if hits_bowl() and water<1:water=minf(1,water+t*.33)
		else:spill=minf(1,spill+t*.63);mark=Vector2(clampf(tip().x,205,892),clampf(tip().y+60,360,459))
	flowing=running
	if water>.12 and leaves>0:steep=minf(18,steep+t)

func pointer(g,e:InputEvent,at:Vector2)->void:
	if e is InputEventMouseMotion:
		finger=at
		if lifting:
			if CUP.grow(20).has_point(at):
				aim=AIM+Vector2(clampf(at.x-surface().x,-72,72)*.7,0);tilting=true
			else:
				aim=at.clamp(Vector2(217,264),Vector2(836,360));tilting=at.distance_to(REST)>45
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	finger=at
	if e.pressed:resting=false
	if not e.pressed:
		if lifting:set_down(g)
		elif scoop!="":
			var held:=scoop;scoop=""
			if CUP.grow(9).has_point(at):
				if held=="lid":finish(g,true)
				else:add(g,held)
		return
	if LEAVE.has_point(at):set_down(g);g.screen="walk";return
	if RINSE.has_point(at):rinse(g);return
	if g.lost_scoop.returned(g) and MEASURE.grow(6).has_point(at):scoop="measure";words="把一平则炒青送到碗口。";return
	if GREEN.has_point(at):scoop="leaves";words="把这一撮炒青放进碗里。";return
	if GOLD.has_point(at):scoop="flowers";words="捻着花，放到碗口。";return
	if COVER.has_point(at):scoop="lid";words="盖到碗上，就能带出去。";return
	if Rect2(grip-Vector2(88,42),Vector2(183,165)).has_point(at):
		lifting=true;aim=grip;words="提住壶梁，挪到碗边注水。";return
	if ELDER.has_point(at):finish(g,false)

func key(g,k:Key,down:bool)->void:
	if down:resting=false
	if k==KEY_W:
		if down:lifting=true;tilting=true;aim=AIM
		elif lifting:set_down(g)
		return
	if not down:return
	match k:
		KEY_1:add(g,"leaves")
		KEY_2:add(g,"flowers")
		KEY_3:add(g,"measure")
		KEY_R:rinse(g)
		KEY_F:finish(g,false)
		KEY_C:finish(g,true)
		KEY_ESCAPE:set_down(g);g.screen="walk"

func oval(v,at:Vector2,radius:Vector2,ink:Color)->void:
	v.draw_set_transform(at,0,radius)
	v.draw_circle(Vector2.ZERO,1,ink,true,-1,true)
	v.draw_set_transform(Vector2.ZERO)

func leaf(v,at:Vector2,flower:bool,opened:float)->void:
	if flower:
		for i in 4:
			var petal:=Vector2.from_angle(i*PI*.5+.55)
			v.draw_circle(at+petal*1.7,1.8,Color("#e6ad4b"),true,-1,true)
		v.draw_circle(at,1.0,Color("#a47935"))
	else:
		var size_:=Vector2(3+opened*4,1.5+opened*.5)
		v.draw_set_transform(at,-.48,size_)
		v.draw_circle(Vector2.ZERO,1,Color("#505638"),true,-1,true)
		v.draw_set_transform(Vector2.ZERO)

func draught(v,at:Vector2,age:float,amount:float)->void:
	for j in 3:
		var line:=PackedVector2Array()
		for i in 10:
			var t:=i/9.0
			line.append(at+Vector2((j-1)*14+sin(age*1.6+t*4+j)*5*t,-t*(25+10*j)))
		v.draw_polyline(line,Color(.98,.95,.84,amount*(.16+.04*sin(age+j))),2,true)

func tag(v,place:Vector2,caption:String)->void:
	var w:float=v.SANS.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14
	v.draw_rect(Rect2(place-Vector2(w*.5,15),Vector2(w,21)),Color("#29382ef2"))
	v.center(place,caption,14,Color("#fff0d5"))

func draw(v,g)->void:
	v.draw_texture_rect(COUNTER,Rect2(0,0,960,540),false)
	if spill>.02:oval(v,mark,Vector2(9+29*spill,2+7*spill),Color("#473a275b"))
	oval(v,CUP.get_center()+Vector2(3,52),Vector2(79,12),Color("#38281966"))
	v.draw_texture_rect(BOWL,CUP,false)
	var depth:=strength(mixture())
	if water>.015:
		var edge:=Vector2(56+36*water,15+10*water)
		var tint:=Color("#d2c294").lerp(Color("#aa762d") if flowers else Color("#8d812e"),depth)
		oval(v,surface(),edge,Color("#76673d"));oval(v,surface(),edge-Vector2(1.4,1),tint)
		var glint:=PackedVector2Array()
		for j in 18:
			var a:=lerpf(-2.87,-1.97,j/17.0)
			glint.append(surface()+Vector2(cos(a)*(edge.x-3),sin(a)*(edge.y-3)))
		v.draw_polyline(glint,Color("#f1dfab"),1.6,true)
	for j in leaves*4:
		var p:=surface()+Vector2(TRAY[j].x*62,TRAY[j].y*21)
		if water>.08:p+=Vector2(sin(g.age*.8+j)*2,cos(g.age*.6+j)*1.3)
		leaf(v,p,false,depth)
	if flowers:
		for j in 6:leaf(v,surface()+Vector2(TRAY[7-j].x*48+3,TRAY[j].y*14-2),true,0)
	if water>.1:draught(v,surface()-Vector2(0,9),g.age,.95)
	if scoop!="lid":v.draw_texture_rect(LID,COVER,false)
	# The stream leaves the painted spout, even when the player misses the rim.
	if flowing:
		var spout:=tip();var end:=Vector2(spout.x+2,surface().y if hits_bowl() else mark.y)
		var mid:=(spout+end)*.5+Vector2(3,0)
		var line:=PackedVector2Array([spout,mid,end])
		v.draw_polyline(line,Color("#809c94"),4.6,true);v.draw_polyline(line,Color("#e1e7cc"),2.0,true)
		if hits_bowl():oval(v,end,Vector2(4+sin(g.age*17)*2,1.4),Color("#f2e8bf"))
	v.draw_set_transform(grip,angle,Vector2.ONE)
	v.draw_texture_rect(KETTLE,Rect2(-86,-38,172,156),false);v.draw_set_transform(Vector2.ZERO)
	if g.lost_scoop.returned(g):
		var scale_box:=Rect2(finger-Vector2(53,18),MEASURE.size) if scoop=="measure" else MEASURE
		v.draw_texture_rect(g.lost_scoop.SPOON,scale_box,false)
		if scoop!="measure":tag(v,MEASURE.get_center()+Vector2(0,34),"3  一平则")
	if scoop=="lid":v.draw_texture_rect(LID,Rect2(finger-Vector2(42,22),Vector2(84,45)),false)
	elif scoop!="":
		for i in 4:leaf(v,finger+TRAY[i]*8,scoop=="flowers",0)
	tag(v,Vector2(99,397),"1  炒青");tag(v,Vector2(95,497),"2  桂花")
	if not lifting:tag(v,REST+Vector2(0,124),"W  提壶")
	tag(v,COVER.get_center()+Vector2(1,37),"C  扣盖带走")
	tag(v,ELDER.get_center()+Vector2(3,33),"F  端给茶伯")
	v.draw_rect(RINSE,Color("#37463ce6"));v.center(RINSE.get_center()+Vector2(0,5),"R  换碗重泡",14,v.CREAM)
	v.draw_rect(LEAVE,Color("#34483eeb"));v.center(LEAVE.get_center()+Vector2(0,5),"Esc  离座",15,v.CREAM)
	v.draw_rect(Rect2(0,506,960,34),Color("#273b32f5"))
	if words!="":v.label_text(Vector2(18,528),words,15,v.CREAM)
	if water>.1:
		var color_words:=description(mixture()) if leaves>0 else "一碗清水"
		v.label_text(Vector2(781,528),color_words,15,Color("#ddce9d"),true)
