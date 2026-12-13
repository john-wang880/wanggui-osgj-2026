extends RefCounted

static var OPEN: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/umbrella_open.webp")
const FOLDED:=preload("res://assets/umbrella_folded.webp")
const FLOWERS:=preload("res://assets/osmanthus_packet.webp")
const PAPER:=preload("res://assets/route_paper.webp")
static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/letter_desk.webp")
const TAP:=preload("res://assets/water_dip.wav")
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const HOME_BASE:=Vector2(232,886)
const STAND:=Rect2(211,787,33,98)
const EAVES:=[Rect2(244,425,196,67),Rect2(1140,414,210,75)]
const HUD:=Rect2(707,161,235,33)
const PEEK:=Rect2(803,124,139,32)
const EXIT:=Rect2(814,20,123,38)
const OUTSIDE:=["street","market","quay","alley","marsh","mill","court","hinge"]
const NOTE:="给茶伯的字条"
const PACKET:="纸包桂花"
var clock:=0.0
var pulse:=0.0
var checked_zone:=-1
var dragging:=false
var unfocused:=false
var drag_start:=Vector2.ZERO
var start_lean:=0.0

func stage(g)->String:return str(g.world.get("flower_errand",""))
func wet(g)->int:return clampi(int(g.world.get("flower_drops",0)),0,4)
func lean(g)->float:return clampf(float(g.world.get("umbrella_lean",0.0)),-1,1)
func open_air(g)->bool:return g.active=="umbrella" and g.room in OUTSIDE and not g.punt.aboard(g)
func spread(g)->bool:return open_air(g) and not g.world.get("umbrella_shut",false)
func zone(at:Vector2)->int:
	for i in EAVES.size():
		if EAVES[i].has_point(at):return i
	return -1

func set_lean(g,amount:float)->void:
	g.world["umbrella_lean"]=clampf(amount,-1,1)
	g.scene_view.sync();g.renderer.queue_redraw()

func caught(g,i:int)->bool:
	return spread(g) and (-1.0 if i==0 else 1.0)*lean(g)>.36

func step(g,dt:float)->void:
	if g.room!="street" or unfocused:return
	clock=fmod(clock+dt,120.0)
	if stage(g)!="note":return
	var i:=zone(g.hero)
	if i!=checked_zone:
		checked_zone=i;pulse=0
	if i<0:return
	pulse+=minf(dt,.2)
	if pulse<.72:return
	pulse-=.72
	if caught(g,i):
		if not g.world.get("sheltered_ink",false):
			g.world["sheltered_ink"]=true;g.alert("水珠从伞边滑下去了。",1.45);g.persist()
		return
	if wet(g)>=4:return
	g.world["flower_drops"]=wet(g)+1;g.play_foley(TAP);g.persist()
	if wet(g)==1:g.alert("一滴水落在纸角。把伞偏向水落来的那边。",2.1)
	elif wet(g)==3:g.alert("水洇到「花」字上了。",1.6)

func menu(g,id:String)->void:
	if id=="mother":
		if stage(g)=="" and g.room=="home":g.options.append(["替娘去茶铺捎张字条","eaves:ask"])
		elif stage(g)=="note" and wet(g)>0 and g.room=="home":g.options.append(["请娘重新写张干净的","eaves:again"])
		elif stage(g)=="packet":g.options.append(["把茶伯包的桂花递给娘","eaves:home"])
	elif id=="teaman" and stage(g)=="note":g.options.push_front(["把娘的字条递给茶伯","eaves:show"])

func collect(g)->void:
	g.world["oil_umbrella"]=true;g.active="umbrella";g.world.erase("umbrella_shut")
	g.refresh_sketch_spots();g.play_foley(RUSTLE);g.persist()
	g.say("阿澄","伞骨还有点潮。出了门撑开，正好挡一挡檐水。")

func run(g,verb:String)->void:
	match verb:
		"ask","again":
			g.world["flower_errand"]="note";g.world.erase("flower_drops");pulse=0;checked_zone=-1
			g.say("阿芸","去茶铺替我捎句话，讨一小包桂花，留着暖饭。刚写上，墨还没干。","家门西边靠着咱们的油纸伞。檐水斜着落，哪边来水，就把伞偏向哪边。")
		"show":
			if stage(g)!="note":return
			if wet(g)<3:
				g.fact("dry_tea_note");parcel(g,"字还清楚。你娘要的桂花，我给你拣一撮香的。")
			else:
				g.say("茶伯","这个字洇了一团。你娘让捎的，是桂花还是炒青？", "", "eaves_order")
		"flowers":
			if stage(g)!="note":return
			parcel(g,"桂花呀。难怪这点黄印子还粘在纸上。替我给她问个好。")
		"green":g.say("茶伯","炒青是叶子。你娘画的倒像一簇小花。你再想想，或是回去问问她。")
		"home":
			if stage(g)!="packet":return
			g.world["flower_errand"]="home";g.fact("osmanthus_home")
			g.say("阿芸","就是这个味。你拿近些，隔着纸都闻得出来。","留一撮在碗底，等饭热了，咱们三个都尝得到。")
	g.persist()

func parcel(g,line:String)->void:
	g.world["flower_errand"]="packet";g.play_foley(RUSTLE)
	g.say("茶伯",line,"阿澄接过纸包，拈紧了四个角。")

func read(g)->void:
	if stage(g) not in ["note","packet"]:return
	g.moving=false;g.scene_walk.stop();g.screen="eaves_note";g.play_foley(RUSTLE)

func tip(g)->void:
	g.world["umbrella_shut"]=spread(g)
	g.play_foley(RUSTLE);g.persist();g.renderer.queue_redraw()

func control(g,e:InputEvent)->bool:
	if e is InputEventKey and e.pressed:unfocused=false
	elif e is InputEventMouseButton and e.pressed:unfocused=false
	if g.screen=="eaves_note":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_E,KEY_Q,KEY_R]:g.screen="walk"
		elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and EXIT.has_point(g.renderer.make_input_local(e).position):g.screen="walk"
		return true
	if g.screen!="walk" or g.minimap.expanded or g.punt.aboard(g):return false
	if e is InputEventKey and e.pressed and not e.echo and open_air(g):
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k==KEY_SPACE:tip(g);return true
		if spread(g) and k in [KEY_Z,KEY_X]:set_lean(g,-1 if k==KEY_Z else 1);g.persist();return true
	if not e is InputEventMouse:return false
	var at:Vector2=g.renderer.make_input_local(e).position
	if e is InputEventMouseMotion:
		if not dragging:return false
		set_lean(g,start_lean+(at.x-drag_start.x)/44);return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if not e.pressed:
		if not dragging:return false
		set_lean(g,start_lean+(at.x-drag_start.x)/44);dragging=false;g.persist();return true
	if stage(g)=="note" and g.room=="street" and PEEK.has_point(at):read(g);return true
	if not open_air(g):return false
	if HUD.has_point(at):
		if not spread(g) or absf(at.x-HUD.get_center().x)<32:tip(g)
		else:set_lean(g,-1 if at.x<HUD.get_center().x else 1);g.persist()
		return true
	if spread(g):
		var local:Vector2=(g.cam+at/g.zoom_factor-g.drawn_hero)
		if absf(local.x-(9+lean(g)*22))<42 and absf(local.y+101)<25:
			dragging=true;drag_start=at;start_lean=lean(g);g.scene_walk.stop();return true
	return false

func visuals(v,g)->void:
	v.stand_umbrella.visible=g.room=="home" and not g.world.get("oil_umbrella",false)
	v.carried_umbrella.visible=g.active=="umbrella" and not g.punt.aboard(g)
	if not v.carried_umbrella.visible:return
	var spr:Sprite2D=v.carried_umbrella
	spr.texture=OPEN if spread(g) else FOLDED
	spr.offset=Vector2(-spr.texture.get_width()*.5,-spr.texture.get_height()*.93)
	spr.position=Vector2(10,-35)
	spr.rotation=(lean(g)*.40 if spread(g) else -.27)+(sin(g.walk_time*7)*.017 if g.moving else 0)
	spr.scale=Vector2(.25,.19) if spread(g) else Vector2(.125,.132)

func drops(v,g)->void:
	if not g.world.get("oil_umbrella",false) and stage(g)!="note":return
	for i in 2:
		var bank:Rect2=EAVES[i]
		var dx:=55.0 if i==0 else -55.0
		for j in 28:
			var t:=fposmod(clock*(.94+.047*(j%5))+j*.328,1)
			var floor_:=Vector2(bank.position.x+fposmod(j*47.3,bank.size.x),bank.position.y+fposmod(j*15.2,bank.size.y))
			var from:=floor_+Vector2(-dx,-129)
			var p:=from.lerp(floor_,t*t)
			if spread(g) and i==zone(g.hero) and caught(g,i) and absf(p.x-g.hero.x-lean(g)*22)<38 and p.y>g.hero.y-99 and p.y<g.hero.y:continue
			if t<.91:v.draw_line(p,p+Vector2(dx*.043,(5+t*6)),Color(.75,.90,.88,.30+t*.39),1.45,true)
			else:v.draw_arc(floor_,2+(t-.91)*42,0,PI,7,Color(.84,.95,.91,.45),1.1,true)

func hud(v,g)->void:
	if stage(g)=="note" and g.room=="street":
		v.draw_rect(PEEK,Color("#eee0c8f2"));v.label_text(PEEK.position+Vector2(11,24),"娘的字条 · "+["干","纸角湿","水印","墨洇","墨洇"][wet(g)],14,Color("#4c4636"))
	if not open_air(g):return
	v.draw_rect(HUD,Color("#36473bef"))
	if spread(g):v.center(HUD.get_center()+Vector2(0,5),"Z 偏左　 空格收伞　 X 偏右",14,v.CREAM)
	else:v.center(HUD.get_center()+Vector2(0,5),"空格　撑开油纸伞",15,v.CREAM)

func page(v,g)->void:
	v.draw_texture_rect(DESK,Rect2(0,0,960,540),false)
	if stage(g)=="packet":
		v.draw_texture_rect(FLOWERS,Rect2(292,81,371,357),false)
		v.center(Vector2(477,476),"茶伯包好的桂花，纸角还扎得牢牢的。",18,v.CREAM)
	else:
		v.draw_texture_rect(PAPER,Rect2(170,59,620,424),false)
		var ink:=Color("#4a4132")
		v.label_text(Vector2(251,164),"茶伯，",29,ink,true)
		v.label_text(Vector2(269,234),"留一撮",36,ink,true)
		v.label_text(Vector2(449,234),"，",36,ink,true)
		for j in 2:
			var at:=Vector2(377+j*36,234)
			var glyph:String=["桂","花"][j]
			if wet(g)<3:v.label_text(at,glyph,36,ink,true)
			else:
				var radius:=3.1 if wet(g)==3 else 5.8
				for trail in 20:
					var shift:=Vector2.from_angle(trail*2.4)*sqrt(float(trail)/20)*radius
					shift.y+=maxf(0.0,shift.y)*.8
					v.label_text(at+shift,glyph,36,Color(.22,.23,.18,.105),true)
				v.label_text(at+Vector2(1,2),glyph,36,Color(.31,.30,.23,.24),true)
		v.label_text(Vector2(269,302),"回家暖饭。",36,ink,true)
		v.label_text(Vector2(589,386),"阿芸",24,ink,true)
		var stains:=[Vector2(701,403),Vector2(653,331),Vector2(403,222),Vector2(443,217)]
		for i in wet(g):
			var spot:Vector2=stains[i]
			var rim:=PackedVector2Array()
			var size_:=Vector2(19+i,13+i)
			for j in 65:
				var a:=TAU*j/64
				var rough:=1.0+.08*sin(a*3+i)+.06*sin(a*7+i*2.8)+.025*cos(a*15)
				rim.append(spot+Vector2.from_angle(a)*size_*rough)
			v.draw_colored_polygon(rim,Color("#907d5113"))
			v.draw_polyline(rim,Color("#8a775529"),1.1,true)
			preload("res://room_light.gd").wash(v,spot,size_*.97,-.09,Color("#8f86642e"))
	v.draw_rect(EXIT,Color("#2b4034ee"));v.center(EXIT.get_center()+Vector2(0,5),"Esc  收起",16,v.CREAM)
