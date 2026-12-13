extends RefCounted

static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/letter_desk.webp")
static var MOTHER: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/letter_mother_hand.webp")
static var FATHER: Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/letter_father_hand.webp")
const BLOCK:=preload("res://assets/letter_block.webp")
const DISHES:=[preload("res://assets/letter_ink.webp"),preload("res://assets/letter_red.webp")]
const CARVINGS:=[preload("res://assets/letter_mark_lamp.webp"),preload("res://assets/letter_mark_rice.webp"),preload("res://assets/letter_mark_plum.webp")]
const NAMES:=["旧灯","饭碗","梅枝"]
const COLORS:=[Color("#2f3635"),Color("#a24637")]
const PAPER:=Rect2(54,77,644,325)
const COMPOSE:=Rect2(71,91,468,301)
const CLOSE:=Rect2(825,14,111,34)
const FINISH:=Rect2(752,463,183,47)
const UNDO:=Rect2(734,374,193,33)
const PADS:=[Vector2(775,292),Vector2(882,292)]
const MAX_PRINTS:=6

var impressions:Array=[]
var carving:=0
var ink:=0
var charged:=false
var stylus:=Vector2(321,241)
var tilt:=0
var pressing:=false
var pressure:=0.0
var pressed_at:=Vector2.ZERO
var pointing:=false
var reading:=false
var return_screen:="walk"
var read_by_mother:=false
var hand_time:=0.0
var caption:=""
var held:Dictionary={}

func blocks(i:int)->Rect2:return Rect2(730+i*72,130,63,67)

func menu(g,id:String)->void:
	var record:Dictionary=g.world.get("family_letter",{})
	var sealed:bool=record.get("sealed",false)
	if id=="father" and g.room=="mill" and g.world.get("met_father",false):
		if sealed:g.options.append(["翻看爹给娘的家书","letter:read"])
		else:g.options.append(["接着给娘印家书" if not record.get("prints",[]).is_empty() else "陪爹给娘印封家书","letter:make"])
	elif id=="mother" and g.room=="home" and sealed:
		g.options.append(["再陪娘看一遍家书" if record.get("delivered",false) else "把爹的家书展开给娘看","letter:home"])

func journal_entry(g)->bool:
	return g.current_note() in ["letter_print","letter_home"] and g.world.get("family_letter",{}).get("sealed",false)

func open(g,which:String)->void:
	return_screen="journal" if which=="journal" else "walk"
	var record:Dictionary=g.world.get("family_letter",{})
	impressions=record.get("prints",[]).duplicate(true)
	carving=clampi(int(record.get("carving",0)),0,2);ink=clampi(int(record.get("ink",0)),0,1)
	charged=record.get("charged",false);tilt=clampi(int(record.get("tilt",0)),-4,4)
	stylus=record.get("stylus",Vector2(321,241));stylus=fit(stylus)
	reading=record.get("sealed",false);read_by_mother=which=="home"
	caption="";hand_time=0;cancel_press();pointing=false
	if read_by_mother and reading:
		record["delivered"]=true;g.world["family_letter"]=record
		g.told["firsthand"]=true;g.told["mother"]=true;g.fact("letter_home")
	g.screen="family_letter";g.moving=false;g.scene_walk.stop();g.persist()

func keep(g)->void:
	if reading:return
	g.world["family_letter"]={"prints":impressions.duplicate(true),"carving":carving,"ink":ink,"charged":charged,"tilt":tilt,"stylus":stylus}
	g.persist()

func cancel_press()->void:
	pressing=false;pressure=0;held.clear()

func leave(g)->void:
	cancel_press();keep(g);g.screen=return_screen;g.persist()

func sign_letter(g)->void:
	if reading:leave(g);return
	if impressions.is_empty():caption="爹把纸往我这边推了推：“留个你挑的花样吧。”";return
	cancel_press();keep(g)
	g.world["family_letter"]["sealed"]=true;g.fact("letter_print")
	reading=true;read_by_mother=false;pointing=false;caption="";hand_time=0
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()

func choose(g,i:int)->void:
	cancel_press();carving=i;charged=false;stylus=fit(stylus);caption="";keep(g)

func dip(g,i:int)->void:
	cancel_press();ink=i;charged=true;caption="";keep(g)

func fit(p:Vector2)->Vector2:
	# The corners of a rotated motif must also fit the available writing area.
	var tex:Texture2D=CARVINGS[carving]
	var dim:=tex.get_size()*(111.0/maxf(tex.get_width(),tex.get_height()))
	var angle:=tilt*.13
	var half:=Vector2(absf(cos(angle))*dim.x+absf(sin(angle))*dim.y,absf(sin(angle))*dim.x+absf(cos(angle))*dim.y)*.5
	return p.clamp(COMPOSE.position+half,COMPOSE.end-half)

func begin_press()->void:
	if not charged:caption="先把木印蘸一蘸右边的墨或朱砂。";return
	if impressions.size()>=MAX_PRINTS:caption="信纸上已经有六处印子。可揭去末印，或交给爹落款。";return
	pressed_at=stylus;pressing=true;pressure=0;caption=""

func lift(g)->void:
	if not pressing:return
	pressing=false
	impressions.append({"kind":carving,"ink":ink,"at":pressed_at,"tilt":tilt,"density":lerpf(.42,.98,pressure)})
	charged=false;pointing=false;g.play_foley(preload("res://assets/paper_rustle.wav"));keep(g)

func undo(g)->void:
	if pressing or impressions.is_empty():return
	var last:Dictionary=impressions.pop_back()
	carving=last.kind;ink=last.ink;tilt=last.tilt;stylus=last.at;charged=true;pointing=true
	caption="";keep(g)

func rotate(g,dir:int)->void:
	if pressing:return
	tilt=clampi(tilt+dir,-4,4);stylus=fit(stylus);pointing=true;keep(g)

func tick(dt:float)->void:
	if reading:
		hand_time=minf(1,hand_time+dt*.82);return
	var span:=minf(dt,.15)
	if pressing:
		pressure=move_toward(pressure,1,span*1.45);return
	var dir:=Vector2(int(held.has(KEY_RIGHT) or held.has(KEY_D))-int(held.has(KEY_LEFT) or held.has(KEY_A)),int(held.has(KEY_DOWN) or held.has(KEY_S))-int(held.has(KEY_UP) or held.has(KEY_W)))
	if dir!=Vector2.ZERO:stylus=fit(stylus+dir.normalized()*span*178);pointing=true

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:leave(g);return
	if reading:
		if down and k in [KEY_E,KEY_ENTER,KEY_SPACE]:leave(g)
		return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]:
		if down:held[k]=true
		else:held.erase(k)
		return
	if k in [KEY_E,KEY_SPACE]:
		if down:pointing=true;begin_press()
		else:lift(g)
		return
	if not down:return
	if k in [KEY_1,KEY_2,KEY_3]:choose(g,k-KEY_1)
	elif k==KEY_I:dip(g,0)
	elif k==KEY_V:dip(g,1)
	elif k==KEY_R:
		if tilt==4:tilt=-4;stylus=fit(stylus);pointing=true;keep(g)
		else:rotate(g,1)
	elif k==KEY_Z or k==KEY_BACKSPACE:undo(g)
	elif k==KEY_ENTER:sign_letter(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if not reading and not pressing:
			pointing=COMPOSE.has_point(p)
			if pointing:stylus=fit(p)
		return
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and not reading and PAPER.has_point(p):
		rotate(g,-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if pressing and not PAPER.has_point(p):cancel_press()
		else:lift(g)
		return
	if CLOSE.has_point(p):leave(g);return
	if FINISH.has_point(p):sign_letter(g);return
	if reading:return
	for i in 3:
		if blocks(i).has_point(p):choose(g,i);return
	for i in 2:
		if p.distance_to(PADS[i])<42:dip(g,i);return
	if UNDO.has_point(p):undo(g);return
	if COMPOSE.has_point(p):
		stylus=fit(p);pointing=true;begin_press()

func mark(v,i:int,p:Vector2,angle:float,shade:Color,span:float)->void:
	var texture:Texture2D=CARVINGS[i]
	var dim:=texture.get_size()*(span/maxf(texture.get_width(),texture.get_height()))
	v.draw_set_transform(p,angle,Vector2.ONE)
	v.draw_texture_rect(texture,Rect2(-dim*.5,dim),false,shade)
	v.draw_set_transform(Vector2.ZERO)

func column(v,x:float,y:float,words:String,n:int,tint:Color)->void:
	for i in words.length():v.center(Vector2(x,y+i*(n+4)),words[i],n,tint,true)

func mother_words()->String:
	var last:int=impressions[-1].kind if not impressions.is_empty() else 0
	return ["娘指着灯：“他那盏旧灯，我一眼就认得。”","娘指着饭碗：“他连捎封信也惦记我吃饭。”","娘指着花：“这枝梅，是咱家窗下那一枝吧。”"][last]

func words()->String:
	if reading and return_screen=="journal":return "纸上的墨已经干了，爹留的字还和河边那会儿一样。"
	if reading:return mother_words() if read_by_mother else "爹把名字写在画边：“拿给你娘。她认得我的字。”"
	if caption!="":return caption
	if pressing:return "木印贴着纸。按久些墨会实，抬手就看得见。"
	if impressions.size()>=MAX_PRINTS:return "纸上满了。可以挑掉最后一印，也可以请爹落款。"
	if charged:return "印面沾好了。在纸上挑个位置，按住再松开。"
	if impressions.is_empty():return "爹取出三块旧木印：“你挑个花样。墨和朱砂，都在这儿。”"
	return "想添一笔，就再蘸一次颜色。也可以把纸交给爹落款。"

func draw(v)->void:
	v.draw_texture_rect(DESK,Rect2(0,0,960,461),false)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,340,60),false)
	v.label_text(Vector2(26,39),"给娘的平安家书",23,v.CREAM,true)
	var black:=Color("#40423c")
	column(v,650,115,"阿芸亲启",22,black)
	for impression in impressions:
		var c:Color=COLORS[impression.ink];c.a=impression.density
		mark(v,impression.kind,impression.at,impression.tilt*.13,c,111)
	if reading:
		column(v,607,128,"我在纸坊",19,black);column(v,577,149,"脚已包好",19,black)
		column(v,544,181,"给我留口饭",18,black)
		column(v,579,289,"陈和",19,Color("#4a4436"));v.draw_rect(Rect2(566,325,27,27),Color("#af5141"),false,1.7)
		v.center(Vector2(579,346),"和",20,Color("#a64839"),true)
		if return_screen!="journal":
			var hand:Texture2D=MOTHER if read_by_mother else FATHER
			var shift:=smoothstep(0,1,hand_time)
			var x:=lerpf(759,638,shift) if read_by_mother else lerpf(585,668,shift)
			var w:=420.0
			var h:=w*hand.get_height()/hand.get_width()
			var top:=283.0 if read_by_mother else lerpf(310-h*.9,284-h*.9,shift)
			var box:=Rect2(x,top,w,h)
			v.draw_texture_rect(hand,Rect2(box.position+Vector2(1,4),box.size),false,Color("#49331e38"))
			v.draw_texture_rect(hand,box,false)
	else:
		for i in 3:
			var box:=blocks(i)
			v.draw_texture_rect(BLOCK,box,false)
			mark(v,i,box.get_center()-Vector2(0,3),0,Color("#513e2a"),43)
			v.center(box.get_center()+Vector2(0,55),NAMES[i],15,v.CREAM,true)
			if i==carving:v.draw_line(box.end+Vector2(-48,30),box.end+Vector2(-15,30),v.GOLD,2,true)
		for i in 2:
			v.draw_texture_rect(DISHES[i],Rect2(PADS[i]-Vector2(36,36),Vector2(72,72)),false)
			v.center(PADS[i]+Vector2(0,58),"墨" if i==0 else "朱砂",15,v.CREAM,true)
			if charged and ink==i:v.draw_circle(PADS[i]+Vector2(0,68),2.2,v.GOLD,true,-1,true)
		if not impressions.is_empty():v.center(UNDO.get_center()+Vector2(0,6),"揭去末印　Z",16,v.CREAM)
		if pressing:
			var wide:=lerpf(100,92,pressure)
			v.draw_set_transform(pressed_at,tilt*.13,Vector2.ONE)
			v.draw_texture_rect(BLOCK,Rect2(-wide*.5,-wide*.5,wide,wide),false)
			v.draw_set_transform(Vector2.ZERO)
			mark(v,carving,pressed_at,tilt*.13,Color("#593e28"),wide*.61)
		elif pointing and charged:
			var shade:Color=COLORS[ink];shade.a=.29
			mark(v,carving,stylus,tilt*.13,shade,111)
	v.draw_rect(CLOSE,Color("#293c32df"));v.center(CLOSE.get_center()+Vector2(0,6),"收起  Esc",15,v.CREAM)
	v.rect(0,461,960,79,Color("#304238"))
	v.label_text(Vector2(26,489),words(),17,v.CREAM)
	if reading:v.label_text(Vector2(26,520),"这封信上的图样和落款都会留下来。",15,v.DIM)
	else:v.label_text(Vector2(26,520),"1–3 选木印　 I 墨 / V 朱砂　 方向键移印　 滚轮或 R 转印　 E 按印",14,v.DIM)
	v.draw_rect(FINISH,Color("#ead6b0"))
	v.center(FINISH.get_center()+Vector2(0,6),("合上家书  E" if read_by_mother else "把信收好  E") if reading else "请爹落款  Enter",16,Color("#344339"))
