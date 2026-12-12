extends RefCounted

static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/skiff_page.webp")
const DRAWINGS:=[preload("res://assets/egret_pencil_stand.webp"),preload("res://assets/egret_pencil_feed.webp"),preload("res://assets/egret_pencil_fly.webp")]
const NAMES:=["立在水边","俯身衔鱼","展开双翅"]
const KIND:=["stand","feed","fly"]
const INK:=Color("#4b463a")
const ALBUM_BUTTON:=Rect2(398,444,159,36)
const READY:=Rect2(377,16,145,36)
const CLOSE:=Rect2(816,16,118,36)
const ACTION:=Rect2(757,474,175,44)
const OTHER:=Rect2(569,474,171,44)
const NEXT:=Rect2(681,358,104,37)
const PREV:=Rect2(136,358,104,37)
const FRAME:=Rect2(235,76,490,281)
const MAG:=2.65
const RUSTLE:=preload("res://assets/paper_rustle.wav")

var mode:="look"
var source:="river_skiff"
var eye:=Vector2.ZERO
var held:Dictionary={}
var drag:=false
var drag_at:=Vector2.ZERO
var drag_eye:=Vector2.ZERO
var asleep:=false
var sheet:Dictionary={}
var ink_images:Dictionary={}
var marks:=0
var which:=0
var cursor:=Vector2.ZERO
var words:=""

func journal_entry(g)->bool:
	return g.current_note() in ["egret_drawing","egret_shown"] and not pages(g).is_empty()

func pages(g)->Dictionary:
	return g.world.get("egret_pages",{})

func open(g)->void:
	source="river_skiff";g.skiff.brake(g);g.skiff.bird.attentive=true
	eye=g.skiff.pos+Vector2(0,-30);held.clear();drag=false;asleep=false;words=""
	var draft:Dictionary=g.world.get("egret_drawing",{})
	mode="look";sheet={}
	if draft.has("pose"):
		mode="draw";sheet=draft.duplicate();marks=clampi(int(sheet.get("marks",0)),0,7);cursor=art_box().get_center()
	g.screen="skiff_fieldbook";bound(g)

func album(g,from:String)->void:
	source=from;held.clear();drag=false;asleep=false;words="";mode="album";g.screen="skiff_fieldbook"
	which=clampi(int(g.world.get("egret_last_page",0)),0,2)
	select_page(g,0)

func select_page(g,dir:int)->void:
	var book:=pages(g)
	if book.is_empty():return
	if dir!=0:which=posmod(which+dir,3)
	for i in 3:
		if book.has(KIND[which]):break
		which=posmod(which+(-1 if dir<0 else 1),3)
	sheet=book[KIND[which]].duplicate();marks=7;words=""

func rest(g)->void:
	held.clear();drag=false;asleep=true
	if source=="river_skiff":g.skiff.bird.quiet_inputs()

func leave(g)->void:
	held.clear();drag=false
	g.screen=source if source!="child" else "walk"

func bound(g)->void:
	eye=g.skiff.pos+(eye-g.skiff.pos).limit_length(154.0)
	var half:=Vector2(480,225.5)/MAG
	eye=eye.clamp(half,Vector2(960,451)-half)

func camera()->Transform2D:
	return Transform2D(0,Vector2.ONE*MAG,0,Vector2(480,225.5)-eye*MAG)

func direction()->Vector2:
	return Vector2(float(held.has(KEY_RIGHT) or held.has(KEY_D))-float(held.has(KEY_LEFT) or held.has(KEY_A)),float(held.has(KEY_DOWN) or held.has(KEY_S))-float(held.has(KEY_UP) or held.has(KEY_W))).normalized()

func tick(g,dt:float)->void:
	if asleep:return
	var t:=minf(dt,.32)
	if mode=="look":
		eye+=direction()*83*t;bound(g);g.skiff.bird.tick(g,g.skiff,t)
	elif mode=="draw" and not held.is_empty():
		cursor=(cursor+direction()*152*t).clamp(Vector2(112,70),Vector2(817,374))

func freeze_pose(g)->void:
	var bird=g.skiff.bird
	var point:Vector2=bird.subject()
	var on_screen:=camera()*point
	if not FRAME.grow(-20).has_point(on_screen) or point.distance_to(g.skiff.pos)>157:
		words="纸框里还没有完整的鸟影。挪一挪纸框，远了就放下本子把船划近。";return
	var pose:int=bird.pose()
	sheet={"pose":pose,"perch":bird.perch,"from":bird.before,"offset":(on_screen-FRAME.position)/FRAME.size,"marks":0}
	marks=0;mode="draw";drag=false;held.clear();cursor=art_box().get_center();words="轻轻走一遍铅线，把纸上的鸟影留下来。"
	g.world["egret_drawing"]=sheet.duplicate();g.play_foley(RUSTLE);g.persist()

func art_box()->Rect2:
	var pose:=int(sheet.pose)
	var tex:Texture2D=DRAWINGS[pose]
	var sz:=tex.get_size()*minf(355.0/tex.get_width(),226.0/tex.get_height())
	var uv:Vector2=sheet.get("offset",Vector2(.5,.5))
	var center:=Vector2(457,236)+(uv-Vector2(.5,.5))*Vector2(326,67)
	return Rect2(center-sz*.5,sz)

func faces_left()->bool:
	return int(sheet.pose)==2 and int(sheet.get("from",0))>int(sheet.perch)

func pencil(g,p:Vector2)->void:
	var area:=art_box()
	if not area.grow(3).has_point(p):return
	var uv:Vector2=((p-area.position)/area.size).clamp(Vector2.ZERO,Vector2.ONE)
	if faces_left():uv.x=1-uv.x
	var pose:=int(sheet.pose)
	var tex:Texture2D=DRAWINGS[pose]
	if not ink_images.has(pose):
		ink_images[pose]=tex.get_image()
	var ink:Image=ink_images[pose]
	var hit:=false
	for dx in [0.0,-.025,.025]:
		for dy in [0.0,-.025,.025]:
			var probe:Vector2=(uv+Vector2(dx,dy)).clamp(Vector2.ZERO,Vector2.ONE)
			var pt:=Vector2i(probe*(tex.get_size()-Vector2.ONE))
			if ink.get_pixel(pt.x,pt.y).a>.12:hit=true;break
		if hit:break
	if not hit:return
	var strip:=clampi(floori((uv.y if pose==0 else uv.x)*3),0,2)
	if marks & (1<<strip):return
	marks|=1<<strip;sheet["marks"]=marks;g.world["egret_drawing"]=sheet.duplicate()
	if marks==7:words="线条齐了，可以把这一张夹进手记。"
	g.persist()

func store_sheet(g)->void:
	if marks!=7:
		pencil(g,cursor);return
	var pose:=int(sheet.pose)
	var book:=pages(g).duplicate()
	book[KIND[pose]]=sheet.duplicate();g.world["egret_pages"]=book
	g.world["egret_last_page"]=pose;g.world.erase("egret_drawing")
	g.fact("egret_drawing");g.play_foley(RUSTLE);g.persist();album(g,"river_skiff")
	words="这一张已经夹好了。"

func share(g)->void:
	if source!="child":return
	var pose:=int(sheet.pose)
	g.world["egret_shown"]=pose;g.fact("egret_shown");leave(g)
	g.say("豆子",["姐，它站得好稳。两根细腿，一直插在水里呢。","嘴尖下面那点银光！我就说它抓到鱼了。","它把腿藏在翅膀后头啦！姐，你看，我的手也会飞。"][pose]);g.persist()

func action(g)->void:
	match mode:
		"look":freeze_pose(g)
		"draw":store_sheet(g)
		"album":
			if source=="child":share(g)
			elif source=="river_skiff":mode="look";words="";bound(g)
			else:leave(g)

func other(g)->void:
	if mode=="look" and not pages(g).is_empty():album(g,"river_skiff")
	elif mode=="draw":
		g.world.erase("egret_drawing");g.persist();mode="look";sheet={};held.clear();drag=false;words=""

func key(g,k:Key,down:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_V,KEY_Q]:leave(g);return
	if asleep:
		if down:asleep=false;g.skiff.bird.attentive=true
		return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_S,KEY_W]:
		if not down:held.erase(k);return
		if mode=="album":
			select_page(g,-1 if k in [KEY_LEFT,KEY_A,KEY_UP,KEY_W] else 1);return
		held[k]=true
		if mode=="look":eye+=direction()*5;bound(g)
		else:cursor+=direction()*5
		return
	if not down:return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:action(g)
	elif k in [KEY_TAB,KEY_R]:other(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if not drag:return
		if mode=="look":eye=drag_eye-(p-drag_at)/MAG;bound(g)
		elif mode=="draw":
			var start:=cursor;cursor=p
			var steps:=maxi(1,ceili(start.distance_to(p)/7))
			for i in range(1,steps+1):pencil(g,start.lerp(p,i/float(steps)))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:drag=false;return
	if CLOSE.has_point(p):leave(g);return
	if asleep:asleep=false;g.skiff.bird.attentive=true;return
	if ACTION.has_point(p):action(g);return
	if OTHER.has_point(p):other(g);return
	if mode=="album":
		if PREV.has_point(p):select_page(g,-1)
		elif NEXT.has_point(p):select_page(g,1)
	elif p.y<451:
		drag=true;drag_at=p;drag_eye=eye
		if mode=="draw":cursor=p;pencil(g,p)

func button(v,box:Rect2,label:String,main:=false)->void:
	v.draw_rect(box,Color("#ded1ab") if main else Color("#324c40ed"))
	v.center(box.get_center()+Vector2(0,6),label,15,Color("#293e33") if main else v.CREAM)

func picture(v)->void:
	var pose:=int(sheet.pose);var tex:Texture2D=DRAWINGS[pose];var box:=art_box()
	if faces_left():v.draw_set_transform_matrix(Transform2D(Vector2.LEFT,Vector2.DOWN,Vector2(2*box.get_center().x,0)))
	for i in 3:
		var a:=i/3.0;var b:=(i+1)/3.0
		var uv:=Rect2(0,a,1,b-a) if pose==0 else Rect2(a,0,b-a,1)
		var dest:=Rect2(box.position+uv.position*box.size,uv.size*box.size)
		v.draw_texture_rect_region(tex,dest,Rect2(uv.position*tex.get_size(),uv.size*tex.get_size()),Color(1,1,1,1 if (marks & (1<<i)) else .29))
	if faces_left():v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	var boat=g.skiff
	if mode=="look":
		var frame:=camera()
		v.draw_set_transform_matrix(frame);v.draw_texture_rect(boat.FORK,Rect2(0,0,960,460),false)
		boat.bird.draw(v,frame);v.draw_set_transform(Vector2.ZERO)
		for d:Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
			var p:=FRAME.get_center()+d*FRAME.size*.5
			var corner:=PackedVector2Array([p-Vector2(d.x*25,0),p,p-Vector2(0,d.y*25)])
			v.draw_polyline(corner,Color("#514a36bb"),5,true);v.draw_polyline(corner,Color("#f4e6bd"),2,true)
		v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,348,67),false)
		v.label_text(Vector2(27,43),"三岔水 · 举框看白鹭",23,v.CREAM,true)
	else:
		v.draw_texture_rect(DESK,Rect2(0,0,960,451),false)
		v.label_text(Vector2(152,78),NAMES[int(sheet.pose)],26,INK,true)
		var site:String=boat.bird.PLACES[clampi(int(sheet.perch),0,3)]
		if int(sheet.pose)==2:site=str(boat.bird.PLACES[int(sheet.from)])+" → "+site
		v.label_text(Vector2(153,108),site,15,INK)
		picture(v)
		if mode=="draw" and marks<7:
			v.draw_arc(cursor,5,0,TAU,15,Color("#6a5345"),1.1,true)
		if mode=="album" and pages(g).size()>1:
			button(v,PREV,"‹ 上一张");button(v,NEXT,"下一张 ›")
	button(v,CLOSE,"放下  Esc")
	v.rect(0,451,960,89,Color("#2d4338"))
	var line:=words
	if line.is_empty():
		if mode=="look":line="把想画的一刻留在纸框里。"
		elif mode=="album":line="挑一张给豆子看。" if source=="child" else "夹在手记里的白鹭小像。"
		else:line="铅线还有些淡。顺着身影描一遍。"
	if asleep:line="本子搁在膝上。点一下，接着画。"
	v.label_text(Vector2(27,480),line,16,v.CREAM)
	var hint:="拖动画面或用方向键挪框"
	if mode=="draw":hint="按住鼠标沿铅线描　·　方向键移笔，E 落笔"
	if mode=="album":hint="← → 翻页" if pages(g).size()>1 else "白鹭小像"
	v.label_text(Vector2(27,515),hint,14,v.DIM)
	if mode=="draw":button(v,OTHER,"重新取景  R")
	elif mode=="look" and not pages(g).is_empty():button(v,OTHER,"翻看旧画  Tab")
	var title:="起稿  E"
	if mode=="draw":title="夹进手记  E" if marks==7 else "在笔尖落笔  E"
	elif mode=="album":title="给豆子看  E" if source=="child" else ("再看一眼  E" if source=="river_skiff" else "合上画夹  E")
	button(v,ACTION,title,true)
