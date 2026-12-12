extends RefCounted

static var TABLE: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mill_vat_table.webp")
static var SCREEN:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/mill_vat_screen.webp")
const PAPER:=preload("res://assets/piling_paper.webp")
const ID:="vat_work"
const ITEM:="自己抄的鱼纹纸"
const PROP:=Rect2(438,177,119,115)
const FRAME:=Vector2(218,151)
const WATER:=Rect2(65,88,553,349)
const FELT:=Vector2(809,235)
const FLIP:=Rect2(27,407,143,37)
const BACK:=Rect2(813,16,122,35)
var drag:=""
var offset:=Vector2.ZERO
var words:=""
var paused:=false

func owns(g)->bool:return g.world.get("vat_sheet",false)

func open(g)->void:
	if owns(g):inspect(g);return
	if not g.world.has("vat_work"):
		g.world["vat_work"]={"phase":"water","at":Vector2(326,260),"coat":[0.,0.,0.,0.],"water":1.,"roll":0.}
	g.scene_walk.stop();g.screen="paper_vat";drag="";words=""

func inspect(g)->void:
	var use_for:="沈娘的柜里正好用得上这张纸，可以带给她裁船票。"
	if not g.notes.has("paper_boat") and not g.world.get("kept_paper",false):
		use_for="可以给沈娘裁船票，或带去让豆子折纸船。"
	g.say("阿澄","这张是我从浆槽里荡出来的。纸边还有淡淡的竹帘齿，中间一尾鱼。",use_for)

func menu(g,id:String)->void:
	if not owns(g):return
	if id=="douzi" and not g.notes.has("paper_boat") and not g.world.get("kept_paper",false):
		g.options.append(["把自己抄的纸铺开，陪豆子折船","vat:boat"])
	if id=="boatwoman" and g.room=="street":g.options.append(["把自己抄的新纸送给沈娘裁船票","vat:gift"])

func give(g,boat:bool)->void:
	if not owns(g):return
	g.world.erase("vat_sheet")
	var tie:int=g.pocket.ties(g).find(ITEM)
	if tie>=0:g.pocket.bind(g,"",tie)
	if boat:
		g.world["kept_paper"]=true;g.world["folding_vat_paper"]=true;g.paper_boat.open(g)
	else:
		g.fact("vat_ferrier");g.world["ferrier_new_sheet"]=true
		g.say("沈娘","抬起来给光一照，尾巴都在！我把它搁柜里，裁成候船条时，就顺着这道帘纹下刀。")
	g.persist()

func close(g)->void:
	drag="";g.screen="walk";g.persist()

func work(g)->Dictionary:return g.world.get("vat_work",{})
func sound_sheet(w:Dictionary)->bool:
	var total:=0.
	for c:float in w.coat:
		if c<.47:return false
		total+=c
	return total>=2.72

func shift(g,to:Vector2)->void:
	var w:=work(g)
	if w.phase not in ["water","raised"]:return
	var half:=FRAME*.5
	var at:=to.clamp(WATER.position+half,WATER.end-half) if w.phase=="water" else to.clamp(Vector2(132,106),Vector2(832,366))
	var delta:Vector2=at-w.at
	if delta.length()<.01:return
	w.at=at;words=""
	if w.phase=="water":
		for i in 4:
			var edge:=Vector2(-1 if i%2==0 else 1,-1 if i<2 else 1)
			var gain:float=(maxf(0,delta.x*edge.x)*.65+maxf(0,delta.y*edge.y)*.82+delta.length()*.045)/182.
			w.coat[i]=minf(1.,w.coat[i]+gain)

func over_felt(w:Dictionary)->bool:
	return absf(w.at.x-FELT.x)<27 and absf(w.at.y-FELT.y)<35

func flip(g)->void:
	var w:=work(g);drag=""
	match w.phase:
		"water":
			w.phase="raised";w.water=1.;words="水正从帘底往下淌。";g.play_foley(preload("res://assets/wood_slide.wav"))
		"raised":
			if over_felt(w):couch(g);return
			if not WATER.has_point(w.at):words="把帘带回槽里再蘸，或放到右手边的蓝毡上。";return
			w.phase="water";shift(g,w.at);words="竹帘重新进水，露竹纹的一头还可以再荡。"
		"couch":
			if w.roll<.98:words="沿着帘子从上往下揭。上边起了，纸还贴着下边。";return
			w.phase="dry";w.water=1.;words="湿纸留在毡上了。去走走，让风吹一阵。"
		"dry":
			if w.water>0:words="纸边还贴着毡，等水色褪去再收。";return
			collect(g);return
	g.persist()

func couch(g)->void:
	var w:=work(g)
	if not over_felt(w):return
	if not sound_sheet(w):
		words="纸浆薄厚不匀，还有地方露着竹纹。放回槽里，换个方向再荡。";return
	if w.water>.26:words="还在滴水。托稳帘子，等水沥一沥。";return
	w.phase="couch";w.at=FELT;w.roll=0.;drag="";words="从竹帘的上沿揭下来，纸就贴到毡上。";g.persist()

func row_y(w:Dictionary)->float:return FELT.y-FRAME.y*.5+float(w.roll)*FRAME.y

func peel(g,y:float)->void:
	var w:=work(g);var p:=clampf((y-FELT.y+FRAME.y*.5)/FRAME.y,0.,1.)
	w.roll=maxf(w.roll,p);words=""
	if w.roll>=.98:flip(g)

func collect(g)->void:
	g.world.erase("vat_work");g.world["vat_sheet"]=true;g.fact("vat_made")
	if not g.pocket.ties(g).has(ITEM) and g.pocket.ties(g).has(""):g.pocket.bind(g,ITEM,g.pocket.ties(g).find(""))
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.say("阿澄","纸边从毡上翘起来了。我顺着揭下整张，连最后那点鱼尾也留下来了。");g.persist()

func advance(g,dt:float)->void:
	if paused or not g.world.has("vat_work") or g.screen not in ["walk","talk","interact","paper_vat"]:return
	var w:=work(g)
	if w.phase not in ["raised","dry"] or w.water<=0:return
	w.water=maxf(0.,float(w.water)-dt*(.45 if w.phase=="raised" else .095))
	if w.water==0:
		if g.screen=="paper_vat":words=""
		g.persist()
	if g.screen=="paper_vat":g.renderer.queue_redraw()

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	var w:=work(g)
	if e is InputEventMouseMotion:
		if drag=="move":shift(g,at-offset)
		elif drag=="peel":peel(g,at.y)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		var old:=drag;drag=""
		if old=="move":
			shift(g,at-offset)
			if w.phase=="raised" and over_felt(w):couch(g)
		elif old=="peel":peel(g,at.y)
		if old!="":g.persist()
		return
	if BACK.has_point(at):close(g);return
	if FLIP.has_point(at):flip(g);return
	if w.phase=="dry":
		if Rect2(FELT-FRAME*.48,FRAME*.96).has_point(at):flip(g)
	elif w.phase=="couch":
		if absf(at.y-row_y(w))<26 and absf(at.x-FELT.x)<FRAME.x*.5:drag="peel"
	elif Rect2(w.at-FRAME*.5,FRAME).has_point(at):
		drag="move";offset=at-w.at;words=""

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:close(g);return
	if k in [KEY_ENTER,KEY_E,KEY_SPACE]:flip(g);return
	var w:=work(g)
	if w.phase=="couch":
		if k in [KEY_DOWN,KEY_S]:peel(g,row_y(w)+17);g.persist()
		return
	if w.phase not in ["water","raised"]:return
	var motion:=Vector2.ZERO
	match k:
		KEY_LEFT,KEY_A:motion=Vector2.LEFT
		KEY_RIGHT,KEY_D:motion=Vector2.RIGHT
		KEY_UP,KEY_W:motion=Vector2.UP
		KEY_DOWN,KEY_S:motion=Vector2.DOWN
	if motion!=Vector2.ZERO:shift(g,w.at+motion*19);g.persist()

func picture(v,at:Vector2,wet:float)->void:
	var size_:=FRAME*Vector2(.9,.85)
	v.draw_texture_rect(PAPER,Rect2(at-size_*.5,size_),false,Color("#b9ba9e").lerp(Color("#fff8dc"),1.-wet))
	v.draw_set_transform(at,.03,Vector2(.72,.68))
	v.fish_watermark(Color(.52,.46,.29,.16+wet*.15))
	v.draw_set_transform(Vector2.ZERO)

func mould(v,w:Dictionary)->void:
	var box:=Rect2(w.at-FRAME*.5,FRAME)
	if w.phase=="couch":
		picture(v,FELT,1.)
		var rest:=1.-float(w.roll)
		var t:=Rect2(box.position+Vector2(0,FRAME.y*w.roll),Vector2(FRAME.x,FRAME.y*rest))
		if rest>0:v.draw_texture_rect_region(SCREEN,t,Rect2(0,SCREEN.get_height()*w.roll,SCREEN.get_width(),SCREEN.get_height()*rest))
		v.draw_line(t.position+Vector2(1,2),Vector2(t.end.x-1,t.position.y+2),Color("#e6c68c"),5,true)
		return
	var underwater:bool=w.phase=="water"
	v.draw_texture_rect(SCREEN,Rect2(box.position+Vector2(4,7),FRAME),false,Color("#392e245c"))
	v.draw_texture_rect(SCREEN,box,false,Color("#bcb395bf") if underwater else Color.WHITE)
	v.draw_set_transform(w.at,.03,Vector2(.72,.68));v.fish_watermark(Color("#705031"));v.draw_set_transform(Vector2.ZERO)
	var sheet_size:=FRAME*Vector2(.905,.85)
	var base:Vector2=w.at-sheet_size*.5
	for y in 10:
		for x in 16:
			var u:=(x+.5)/16.;var t:=(y+.5)/10.
			var q:=lerpf(lerpf(w.coat[0],w.coat[1],u),lerpf(w.coat[2],w.coat[3],u),t)
			var r:=Rect2(base+Vector2(x/16.,y/10.)*sheet_size,sheet_size/Vector2(16,10))
			var sample:=Rect2(Vector2(x/16.,y/10.)*PAPER.get_size(),PAPER.get_size()/Vector2(16,10))
			v.draw_texture_rect_region(PAPER,r,sample,Color(.96,.95,.82,clampf((q-.07)*1.25,0.,.96)))
	if underwater:
		for i in 3:
			v.draw_arc(w.at+Vector2(-22+i*31,0),FRAME.x*.51+i*6,.3,2.55,48,Color("#edf0ca72"),1.3,true)
	elif w.water>.03:
		for i in 9:
			var length_:float=(3+fmod(i*7.,14.))*w.water
			var p:=box.position+Vector2(12+i*23,FRAME.y+1)
			v.draw_line(p,p+Vector2(-1,length_),Color("#dbe8da"),1.7,true)

func draw(v,g)->void:
	var w:=work(g)
	v.draw_texture_rect(TABLE,Rect2(0,0,960,540),false)
	if w.phase=="dry":
		v.draw_texture_rect(SCREEN,Rect2(Vector2(170,179),FRAME),false)
		picture(v,FELT,w.water)
	else:mould(v,w)
	g.testimony.button(v,BACK,"Esc  离槽")
	var label:String={"water":"E  提帘沥水","raised":"E  伏到毡上" if over_felt(w) else "E  重新入水","couch":"揭起竹帘","dry":"E  收起新纸"}[w.phase]
	g.testimony.button(v,FLIP,label)
	var text:=words
	if text=="":
		match w.phase:
			"water":text="两手托住竹帘，在浆水里来回荡。露出竹纹的那半边，还缺一层浆。" if not sound_sheet(w) else "薄薄的浆已经铺开。把竹帘平稳提起来沥水。"
			"raised":text="等水从竹帘下沥尽，再把整张帘移到右边的蓝毡上。" if sound_sheet(w) else "还有些地方透着竹丝。把帘放回水里，换个方向再荡。"
			"couch":text="从上沿缓缓朝自己揭帘。湿纸会贴在吸水的毡上。"
			"dry":text="纸边翘起来了，可以收进袖口。" if w.water<=0 else "湿纸在毡上慢慢透白。可以先离开，回来再揭。"
	v.draw_rect(Rect2(0,471,960,69),Color("#26372fed"));v.label_text(Vector2(28,500),text,18,Color("#fff2d7"))
	var keys:="鼠标拖帘，或方向键挪动　·　E 提帘 / 回水 / 伏毡" if w.phase in ["water","raised"] else ("捏上沿向下揭，或按 ↓　·　Esc 可以稍后回来" if w.phase=="couch" else "点毡上的纸或按 E 收起　·　Esc 离开")
	v.label_text(Vector2(29,526),keys,14,Color("#d7d4ba"))
