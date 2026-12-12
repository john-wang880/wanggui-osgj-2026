extends RefCounted

static var WOOD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/piling_close.webp")
static var PRINT:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/piling_frottage.webp")
const PAPER:=preload("res://assets/piling_paper.webp")
const SHEET:=Rect2(287,163,371,208)
const FOLDED:=Rect2(42,369,175,99)
const ACTION:=Rect2(36,482,195,37)
const CLOSE:=Rect2(818,19,119,34)
const PIECES:=20
const FULL:=(1<<PIECES)-1
const DARK:=Color("#29473f")
const LIGHT:=Color("#f4ead2")
var thread := preload("res://piling_thread.gd").new()
var return_to:="walk"
var mounted:=false
var lifted:=false
var holding_paper:=false
var rubbing:=false
var row:=0
var pen:=Vector2.ZERO
var direction:=0
var message:=""

func entry(g)->bool:return g.current_note() in ["piling_print","piling_reader","piling_hemp","piling_twist"]

func groove(i:int,x:float)->float:
	var t:=clampf((x-SHEET.position.x)/SHEET.size.x,0,1)
	return 207+10*sin(PI*t)-2*t if i==0 else 310+16*sin(PI*t)-7*t

func masks(g)->Array:return g.world.get("piling_charcoal",[0,0])
func ready(g)->bool:
	var marks:=masks(g)
	return int(marks[0])==FULL and int(marks[1])==FULL

func open(g,origin:="walk")->void:
	thread.reset()
	return_to=origin
	lifted=origin=="journal"
	mounted=bool(g.world.get("piling_paper",false))
	row=0;direction=0;rubbing=false;holding_paper=false;message=""
	set_pen(SHEET.position.x+4)
	g.scene_walk.stop();g.screen="piling_rubbing"

func set_pen(x:float)->void:
	var px:=clampf(x,SHEET.position.x+2,SHEET.end.x-2)
	pen=Vector2(px,groove(row,px))

func feel(g)->void:
	g.fact("bare_piling")
	message="上头这道很细，底下那道能搁进一个指头。"

func mount(g)->void:
	feel(g);g.world["piling_paper"]=true;mounted=true;holding_paper=false;set_pen(SHEET.position.x+4)
	message="顺着两道凹处擦过去。没沾炭的地方会留下白线。"
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func touch(g,at:Vector2)->void:
	if not SHEET.has_point(at):return
	var i:=0 if absf(at.y-groove(0,at.x))<absf(at.y-groove(1,at.x)) else 1
	if absf(at.y-groove(i,at.x))>32:return
	var lo:=clampi(floori((at.x-10-SHEET.position.x)*PIECES/SHEET.size.x),0,PIECES-1)
	var hi:=clampi(floori((at.x+10-SHEET.position.x)*PIECES/SHEET.size.x),0,PIECES-1)
	var marks:=masks(g).duplicate()
	var before:=int(marks[i])
	for index in range(lo,hi+1):marks[i]=int(marks[i])|(1<<index)
	if before==marks[i]:return
	g.world["piling_charcoal"]=marks;message=""
	if ready(g):
		message="捏住右边的纸角，往左揭过半张。"
		g.play_foley(preload("res://assets/paper_rustle.wav"))
	elif int(marks[i])==FULL:
		message="这道印齐了。再拓一道。"
		g.play_foley(preload("res://assets/hemp_rough.wav"))

func stroke(g,at:Vector2)->void:
	var start:=pen
	var steps:=maxi(1,ceili(start.distance_to(at)/7))
	for step in range(1,steps+1):touch(g,start.lerp(at,float(step)/steps))
	pen=at

func rest(g)->void:
	direction=0;rubbing=false;holding_paper=false
	thread.reset()
	g.persist()

func leave(g)->void:
	rest(g);g.screen=return_to

func lift(g)->void:
	if lifted:leave(g);return
	if not mounted:mount(g);return
	if not ready(g):
		message="沿着有断口的白印，再擦一段。"
		return
	g.fact("piling_print");lifted=true;rest(g)
	message="";g.play_foley(preload("res://assets/paper_rustle.wav"))

func key(g,k:Key,down:bool)->void:
	if not down:
		if k in [KEY_D,KEY_RIGHT]:thread.held=false
		if (direction<0 and k in [KEY_A,KEY_LEFT]) or (direction>0 and k in [KEY_D,KEY_RIGHT]):rest(g)
		return
	if thread.grip != "":
		if k == KEY_ESCAPE: thread.reset()
		return
	if lifted and k == KEY_O:
		thread.seek(g,self)
		return
	if lifted and not thread.found(g) and k in [KEY_RIGHT,KEY_D]:
		thread.held = true
		thread.tick(g,self,.09)
		return
	if k==KEY_Y and return_to=="walk" and g.world.get("piling_lines_lent",false):
		rest(g)
		g.piling_lines.open(g,"piling_rubbing")
		return
	if k==KEY_ESCAPE:leave(g);return
	if k in [KEY_E,KEY_ENTER]:lift(g);return
	if lifted or not mounted:return
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		row=0 if k in [KEY_UP,KEY_W] else 1
		set_pen(pen.x);return
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		direction=-1 if k in [KEY_A,KEY_LEFT] else 1
		set_pen(pen.x);touch(g,pen)
		key_step(g,15)

func key_step(g,dist:float)->void:
	var x:=clampf(pen.x+direction*dist,SHEET.position.x+2,SHEET.end.x-2)
	stroke(g,Vector2(x,groove(row,x)))

func tick(g,dt:float)->void:
	thread.tick(g,self,dt)
	if direction!=0:key_step(g,dt*250)

func pointer(g,e:InputEvent,at:Vector2)->void:
	if thread.grip != "":
		if e is InputEventMouseMotion: thread.drag(g,self,at,false)
		elif e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			thread.drag(g,self,at,true)
		return
	if e is InputEventMouseMotion:
		if holding_paper:pen=at
		elif rubbing:stroke(g,at)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if holding_paper:
			if SHEET.has_point(at) or FOLDED.has_point(at):mount(g)
			else:holding_paper=false
		if rubbing:stroke(g,at);rest(g)
		return
	if g.piling_lines.ENTRY.has_point(at) and return_to=="walk" and g.world.get("piling_lines_lent",false):
		rest(g)
		g.piling_lines.open(g,"piling_rubbing")
		return
	if CLOSE.has_point(at):leave(g);return
	if ACTION.has_point(at):lift(g);return
	if thread.press(g,self,at):return
	if lifted:return
	if not mounted:
		if FOLDED.has_point(at):holding_paper=true;pen=at
		elif SHEET.has_point(at):
			if minf(absf(at.y-groove(0,at.x)),absf(at.y-groove(1,at.x)))<24:
				feel(g);g.persist()
			else:message="指下只有顺着桩身长的木纹。"
		return
	if SHEET.has_point(at) and not ready(g):direction=0;rubbing=true;pen=at;touch(g,at)

func ink(v,rect:Rect2,region:Rect2,opacity:=1.0)->void:
	var uv:=region.position/PRINT.get_size()
	var target:=Rect2(rect.position+uv*rect.size,region.size/PRINT.get_size()*rect.size)
	v.draw_texture_rect_region(PRINT,target,region,Color(1,1,1,opacity))

func impression(v,rect:Rect2,marks:Array)->void:
	v.draw_texture_rect(PAPER,rect,false)
	var half:=PRINT.get_height()*.5
	for i in 2:
		var part:=0
		while part<PIECES:
			if (int(marks[i])&(1<<part))==0:
				part+=1;continue
			var first:=part
			while part<PIECES and (int(marks[i])&(1<<part))!=0:part+=1
			var left:=roundf(float(first)*PRINT.get_width()/PIECES)
			var right:=roundf(float(part)*PRINT.get_width()/PIECES)
			var a:=left+8 if first>0 else left
			var b:=right-8 if part<PIECES else right
			ink(v,rect,Rect2(a,i*half,b-a,half))
			for feather in 4:
				if first>0:ink(v,rect,Rect2(left+feather*2,i*half,2,half),(feather+.5)/4)
				if part<PIECES:ink(v,rect,Rect2(right-(feather+1)*2,i*half,2,half),(feather+.5)/4)

func paper_creases(v)->void:
	for i in 2:
		var edge:=PackedVector2Array()
		for j in 33:
			var x:=SHEET.position.x+6+(SHEET.size.x-12)*j/32.0
			edge.append(Vector2(x,groove(i,x)))
		v.draw_polyline(edge,Color("#756b582e"),2 if i==0 else 5,true)
		for j in edge.size():edge[j].y+=2 if i==0 else 4
		v.draw_polyline(edge,Color("#fff8e360"),1.4,true)

func charcoal(v,at:Vector2)->void:
	v.draw_line(at+Vector2(0,2),at+Vector2(31,-18),Color("#56473581"),12,true)
	v.draw_line(at,at+Vector2(31,-21),Color("#302e29"),9,true)
	v.draw_line(at+Vector2(6,-5),at+Vector2(29,-21),Color("#777064"),2,true)

func draw(v,g)->void:
	v.draw_texture_rect(WOOD,Rect2(0,0,960,540),false)
	if lifted:
		v.draw_rect(Rect2(0,0,960,540),Color("#182d28b8"))
		impression(v,thread.PRINT,masks(g))
		thread.exhibit(v,g)
		v.center(Vector2(480,92),"西渡的缆痕拓片",28,LIGHT,true)
		v.center(Vector2(480,451),"西渡木桩　　阿澄拓",16,LIGHT)
	else:
		v.draw_texture_rect(PAPER,Rect2(17,17,219,91),false)
		v.label_text(Vector2(37,56),"西渡空桩",28,DARK,true)
		v.label_text(Vector2(39,85),"石阶边 · 缆绳磨过的地方",15,DARK)
		if mounted:
			if ready(g):
				thread.fold(v,self)
			else:
				impression(v,SHEET,masks(g));paper_creases(v);charcoal(v,pen)
		else:
			var rect:=FOLDED if not holding_paper else Rect2(pen-Vector2(68,28),Vector2(136,64))
			v.draw_texture_rect(PAPER,rect,false)
			v.draw_line(rect.position+Vector2(9,rect.size.y*.76),rect.position+rect.size*Vector2(.88,.21),Color("#b6a98c"),1.3,true)
			if not holding_paper:v.center(rect.get_center()+Vector2(0,5),"薄纸",19,DARK,true)
	thread.Ink.mist(v,Rect2(0,449,960,38),Color(thread.SHADE,0),thread.SHADE)
	v.draw_rect(Rect2(0,487,960,53),thread.SHADE)
	var cmd:="E  收好拓片" if lifted else ("E  揭下拓片" if mounted else "E  把纸贴上木桩")
	if lifted and return_to=="journal":cmd="E  合上拓片"
	v.draw_texture_rect(PAPER,ACTION.grow(3),false,Color("#f6dca8"))
	v.center(ACTION.get_center()+Vector2(0,6),cmd,16,DARK,true)
	if return_to=="walk" and g.world.get("piling_lines_lent",false):g.testimony.button(v,g.piling_lines.ENTRY,"Y　拿绳样试槽")
	g.testimony.button(v,CLOSE,"Esc  "+("合起" if lifted else "离开"))
	var help := message
	if lifted:
		if thread.may_ask(g):
			g.testimony.button(v,thread.ASK,"O  拿给沈娘看")
		if help == "":
			if g.notes.has("piling_twist"): help = "反捻的红丝，原来是爹给自家粗缆留的记号。"
			elif thread.found(g): help = "两股麻反着捻，缝里夹着一根细细的红丝。"
			else: help = "捏住翘起的麻头往右抽，或按住 D。"
	elif mounted and ready(g): help = "拖住右边的纸角往左揭，或按 E。"
	elif help == "":
		help="按住鼠标擦印　·　W / S 换缆槽，按住 A / D 横擦" if mounted else "摸摸旧缆槽，或把薄纸拖到桩上。"
	v.label_text(Vector2(250,508),help,16,LIGHT)
