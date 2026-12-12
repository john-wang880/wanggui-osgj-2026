extends RefCounted

static var PANELS: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/water_journey_panels.webp")
const PAPER:=preload("res://assets/piling_paper.webp")
static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/letter_desk.webp")
const NAMES:=["北渠木沿","墙根石嘴","柳桥竹筛","西渡拦枝"]
const LINES:=["松手时，红布还湿着。","结先出石嘴，木片才翻身。","提起竹筛，在筛底认出了结。","柳枝勾住了红布的尾巴。"]
const POS:=[Vector2(.39,.72),Vector2(.51,.80),Vector2(.73,.66),Vector2(.63,.70)]
const NOTE_IDS:=["float_sketch_begin","float_sketch_filed","sieve_mark","float_mouth","float_west","water"]
const SITES:=["inlet","outlet","bridge","drift_west"]
const DETAILS:=["画里，窄水贴着木沿钻进墙底。","画里，那圈水纹是从石嘴往外散的。","画里，竹筛是从两岸中间的栏边提上来的。","画里，伸过岸桩的是一枝低柳。"]
const TAKE:=Rect2(53,453,179,42)
const CLOSE:=Rect2(825,22,100,35)
const EARLIER:=Rect2(54,92,83,34)
const LATER:=Rect2(145,92,83,34)
const FILE:=Rect2(749,453,171,45)
const INK:=Color("#394736")
const RED:=Color("#9b493a")
var page:=0
var selected:=0
var grip:=-1
var finger:=Vector2.ZERO
var offset:=Vector2.ZERO
var keyboard:=false
var return_to:="walk"
var words:=""

func sheets(g)->Array:return g.world.get("float_sketch_runs",[])
func record(g,site:int,knot:int)->bool:
	var id:=int(g.world.get("float_trip",0))
	if id<=0:return false
	var pages:=sheets(g)
	var index:=pages.find_custom(func(p):return int(p.trip)==id)
	var fresh:=index<0
	if fresh:
		# A north trip number is assigned at the actual upstream launch, including in older saves.
		pages.append({"trip":id,"knot":knot,"order":[0],"filed":false})
		var drafts:=pages.filter(func(p):return not p.filed and p.trip!=g.world.get("shore_sketch_trip",-1))
		if pages.filter(func(p):return not p.filed).size()>6 and not drafts.is_empty():pages.erase(drafts[0])
		index=pages.size()-1
	var sheet:Dictionary=pages[index]
	if int(sheet.knot)!=knot or (not fresh and sheet.order.has(site)):return false
	if not sheet.order.has(site):sheet.order.push_front(site)
	g.world["float_sketch_runs"]=pages
	return true

func carry(g)->void:
	if grip>=0:return
	var sheet:=row(g)
	g.world["shore_sketch_trip"]=int(sheet.trip)
	g.world["shore_sketch_site"]=int(sheet.order[selected])
	g.glance.reply="";g.screen="walk";g.focus=0;g.scene_walk.stop();g.moving=false
	g.alert("揣上了「"+NAMES[sheet.order[selected]]+"」。走到河边，按 X 举画认景。",3.5)
	g.persist()

func carried(g)->Dictionary:
	if not g.world.has("shore_sketch_trip"):return {}
	for sheet in sheets(g):
		if sheet.trip==g.world.shore_sketch_trip and sheet.order.has(g.world.get("shore_sketch_site",-1)):return sheet
	return {}

func put_away(g)->void:
	g.world.erase("shore_sketch_trip");g.world.erase("shore_sketch_site");g.persist()

func compare(g,spot:String)->String:
	var sheet:=carried(g)
	if sheet.is_empty():return ""
	var site:=int(g.world.shore_sketch_site)
	if g.room!="street" or spot!=SITES[site]:return "再看看。"+DETAILS[site]
	var checked:Array=sheet.get("checked",[])
	if not checked.has(site):checked.append(site)
	sheet["checked"]=checked
	var rest:Array=sheet.order.filter(func(i):return not checked.has(i))
	if rest.is_empty():
		g.play_foley(preload("res://assets/paper_rustle.wav"))
		put_away(g)
		return "认出来了。这趟画过的 %d 处河岸，都跟眼前的景对上了。"%checked.size()
	g.world["shore_sketch_site"]=int(rest[0]);g.persist()
	return "认出来了。翻过这张，再找「"+NAMES[rest[0]]+"」。"

func journal(g)->bool:return g.current_note() in NOTE_IDS and not sheets(g).is_empty()
func open(g,from:String)->void:
	if sheets(g).is_empty():return
	page=sheets(g).size()-1
	if from=="journal" and g.current_note()=="float_sketch_filed":
		for i in range(page,-1,-1):
			if sheets(g)[i].filed:page=i;break
	selected=0;grip=-1;keyboard=false;words="";return_to=from;g.screen="float_sketchbook"
func close(g)->void:
	grip=-1;g.screen=return_to;g.persist()

func row(g)->Dictionary:return sheets(g)[page]
func card(g,i:int)->Rect2:
	var count:int=row(g).order.size()
	var w:=minf(261.,(868.-float(count-1)*13.)/count)
	return Rect2((960-w*count-(count-1)*13.)*.5+i*(w+13.),166.,w,224.)
func at_card(g,p:Vector2)->int:
	for i in row(g).order.size():
		if card(g,i).has_point(p):return i
	return -1
func turn(g,step:int)->void:
	page=clampi(page+step,0,sheets(g).size()-1);selected=0;grip=-1;words=""
func swap_to(g,i:int)->void:
	var order:Array=row(g).order
	if i>=0 and i!=grip:
		var from:int=grip;var place=order.pop_at(from);order.insert(i,place);selected=i;g.persist()
	grip=-1;words=""
func file(g)->void:
	var sheet:=row(g);var order:Array=sheet.order
	grip=-1
	if sheet.filed:return
	if order.size()<3 or not order.has(3):
		words="还缺一幅路上的画。去看看石嘴、柳桥或西渡，再来摊这一趟。";return
	var expected:=order.duplicate();expected.sort()
	if expected!=order:
		words="娘问：「你在哪儿先放的手，又是在哪儿收回的？」" if return_to=="walk" else "放下和取回之间，我是先在哪儿见到它的？";return
	sheet.filed=true;g.fact("float_sketch_filed");g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist()
	words="娘把这趟行水画夹在手记里：「如今我也能跟着你的眼睛走了。」" if return_to=="walk" else "这一趟红布木浮的行水画，夹进手记了。"

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q]:
		if grip>=0:grip=-1
		else:close(g)
		return
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		selected=clampi(selected+(-1 if k in [KEY_A,KEY_LEFT] else 1),0,row(g).order.size()-1);keyboard=true;return
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:turn(g,-1 if k in [KEY_UP,KEY_W] else 1);return
	if k==KEY_R:carry(g);return
	if k==KEY_SPACE and not row(g).filed:
		keyboard=true
		if grip<0:grip=selected
		else:swap_to(g,selected)
	elif k in [KEY_E,KEY_ENTER]:file(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip>=0 and not keyboard:finger=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip>=0 and not keyboard:swap_to(g,at_card(g,p))
		return
	if CLOSE.has_point(p):close(g);return
	if EARLIER.has_point(p):turn(g,-1);return
	if LATER.has_point(p):turn(g,1);return
	if TAKE.has_point(p):carry(g);return
	if not row(g).filed and FILE.has_point(p):file(g);return
	var i:=at_card(g,p)
	if i>=0:
		selected=i;keyboard=false
		if not row(g).filed:grip=i;finger=p;offset=card(g,i).position-p

func illustration(v,art:Rect2,site:int,knot:int)->void:
	var half:=PANELS.get_size()*.5
	v.draw_texture_rect_region(PANELS,art,Rect2(Vector2(site%2,site/2)*half,half))
	v.channel_piece(art.position+art.size*POS[site],minf(art.size.x*.23,55.),knot)

func paint_card(v,g,i:int,rect:Rect2,lifted:bool)->void:
	var sheet:=row(g);var site:int=sheet.order[i]
	var shadow:=Vector2(3,7) if lifted else Vector2(1,3)
	v.draw_rect(Rect2(rect.position+shadow,rect.size),Color("#574b342b"))
	v.draw_rect(rect,Color("#faf4e6"))
	var art:=Rect2(rect.position+Vector2(6,7),Vector2(rect.size.x-12,rect.size.y-87))
	illustration(v,art,site,int(sheet.knot))
	if sheet.get("checked",[]).has(site):
		var stamp:=Rect2(art.end-Vector2(60,23),Vector2(56,20))
		v.draw_rect(stamp,Color("#f7eed6"));v.draw_rect(stamp,RED,false,1.2)
		v.center(stamp.get_center()+Vector2(0,4),"认过岸",13,RED,true)
	v.label_text(rect.position+Vector2(12,rect.size.y-53),NAMES[site],21,INK,true)
	v.wrapped_text(rect.position+Vector2(12,rect.size.y-28),LINES[site],rect.size.x-22,14,Color("#635d49"),17)
	if selected==i:
		var a:=rect.position+Vector2(10,0);v.draw_line(a,a+Vector2(40,0),RED,3.,true)

func draw(v,g)->void:
	v.draw_texture_rect(DESK,Rect2(0,0,960,540),false)
	v.draw_texture_rect(PAPER,Rect2(15,9,930,524),false)
	var sheet:=row(g);var pages:=sheets(g)
	v.label_text(Vector2(49,65),"红布行水画",37,INK,true)
	v.label_text(Vector2(271,62),"第 %d 趟　·　%s"%[int(sheet.trip),g.Channel.knot_name(sheet.knot)],19,RED,true)
	v.draw_rect(CLOSE,Color("#415548"));v.center(CLOSE.get_center()+Vector2(0,5),"Esc　收起",15,v.CREAM)
	if pages.size()>1:
		if page>0:v.center(EARLIER.get_center()+Vector2(0,5),"‹ 上一趟",15,INK,true)
		if page<pages.size()-1:v.center(LATER.get_center()+Vector2(0,5),"下一趟 ›",15,INK,true)
	var subtitle:="红布走到哪里，我就画在哪里。" if not sheet.filed else "那天我认过的地方，都在这几张画里。"
	v.label_text(Vector2(315,114) if pages.size()>1 else Vector2(52,114),subtitle,16,Color("#655e4e"))
	v.draw_line(Vector2(51,138),Vector2(908,138),Color("#ab9a7c"),1.2)
	for i in sheet.order.size():
		if i==grip:continue
		paint_card(v,g,i,card(g,i),false)
	if grip>=0:
		var rect:=card(g,grip)
		rect.position=card(g,selected).position-Vector2(0,14) if keyboard else (finger+offset).clamp(Vector2(18,108),Vector2(939-rect.size.x,275))
		paint_card(v,g,grip,rect,true)
	if sheet.filed:
		v.draw_line(Vector2(87,402),Vector2(864,402),Color("#a75e4c"),1.5,true)
		v.label_text(Vector2(60,446),words if words!="" else "这一趟画好了。",17,INK,true)
	else:
		v.label_text(Vector2(55,438),words if words!="" else "从松手到取回，把亲眼见过的地方排在一起。",17,INK,true)
		v.draw_rect(FILE,Color("#405747"));v.center(FILE.get_center()+Vector2(0,6),"E　夹进手记",17,v.CREAM,true)
	v.draw_rect(TAKE,Color("#e4d7b9"));v.draw_rect(TAKE,Color("#a7906b"),false,1)
	v.center(TAKE.get_center()+Vector2(0,6),"R　带这幅去河边",16,INK,true)
	var help:="← → 选画" if sheet.filed else "拖动换位　·　← → 选画，空格拿放"
	if pages.size()>1:help+="　·　↑ ↓ 换一趟"
	v.label_text(Vector2(251,481),help,15,Color("#625d49"))
