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
const FRAME:=Rect2(222,76,516,281)
const Mount:=preload("res://egret_scroll.gd")
const Lens:=preload("res://egret_frame.gd")
var hover:=Vector2.INF
var still:=false
var bank:=preload("res://egret_bank.gd").new()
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
	bank.cancel()
	hover=Vector2.INF;still=false
	source="river_skiff";g.skiff.brake(g);g.skiff.bird.attentive=true
	eye=g.skiff.pos+Vector2(0,-30);held.clear();drag=false;asleep=false;words=""
	var draft:Dictionary=g.world.get("egret_drawing",{})
	mode="look";sheet={}
	if draft.has("pose"):
		mode="draw";sheet=draft.duplicate();marks=clampi(int(sheet.get("marks",0)),0,7);cursor=art_box().get_center()
	g.screen="skiff_fieldbook";bound(g)

func album(g,from:String)->void:
	bank.cancel()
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
	bank.cancel()
	held.clear();drag=false;asleep=true
	if source=="river_skiff":g.skiff.bird.quiet_inputs()

func leave(g)->void:
	bank.cancel()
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

# Pointer and key events already request a redraw. An open sheet
# needs another one only while the player is moving the pencil.
func animating()->bool:
	return not asleep and (mode=="look" or (mode=="draw" and not held.is_empty()))

func tick(g,dt:float)->void:
	if asleep:return
	var t:=minf(dt,.32)
	if mode=="look":
		eye+=direction()*83*t;bound(g);g.skiff.bird.tick(g,g.skiff,t)
	elif mode=="draw" and not held.is_empty():
		cursor=(cursor+direction()*152*t).clamp(Vector2(112,70),Vector2(817,374))
		if bank.ready(self):cursor=cursor.clamp(bank.PAPER.position,bank.PAPER.end-Vector2.ONE)

func freeze_pose(g)->void:
	var bird=g.skiff.bird
	var point:Vector2=bird.subject()
	var on_screen:=camera()*point
	if not Lens.framed(self,g.skiff):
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
	if mode=="scroll":
		if asleep and down:asleep=false
		Mount.key(self,g,k,down)
		return
	if down and k in [KEY_ESCAPE,KEY_V,KEY_Q]:leave(g);return
	if asleep:
		if down:asleep=false;g.skiff.bird.attentive=true
		return
	if mode=="album" and k==KEY_P and down:
		mode="scroll"
		return
	if bank.key(g,self,k,down):return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_S,KEY_W]:
		if not down:held.erase(k);return
		if mode=="album":
			select_page(g,-1 if k in [KEY_LEFT,KEY_A,KEY_UP,KEY_W] else 1);return
		held[k]=true
		if mode=="look":eye+=direction()*5;bound(g)
		else:
			cursor+=direction()*5
			if bank.ready(self):cursor=cursor.clamp(bank.PAPER.position,bank.PAPER.end-Vector2.ONE)
		return
	if not down:return
	if mode=="look" and k==KEY_F:Lens.seek(self,g);return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:action(g)
	elif k in [KEY_TAB,KEY_R]:other(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	hover=p
	if mode=="scroll":
		if asleep and e is InputEventMouseButton:asleep=false
		Mount.pointer(self,g,e)
		return
	if not asleep and bank.pointer(g,self,e,p):return
	if e is InputEventMouseMotion:
		if not drag:return
		if still and p.distance_to(drag_at)>4:still=false
		if mode=="look":eye=drag_eye-(p-drag_at)/MAG;bound(g)
		elif mode=="draw":
			var start:=cursor;cursor=p
			var steps:=maxi(1,ceili(start.distance_to(p)/7))
			for i in range(1,steps+1):pencil(g,start.lerp(p,i/float(steps)))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		var tap:=drag and still and drag_at.distance_to(p)<=4.
		drag=false;still=false
		if tap and mode=="look" and Lens.framed(self,g.skiff) and Lens.outline(self,g.skiff).grow(9).has_point(p):
			freeze_pose(g)
		return
	if CLOSE.has_point(p):leave(g);return
	if asleep:asleep=false;g.skiff.bird.attentive=true;return
	if mode=="look" and Lens.SEEK.has_point(p):Lens.seek(self,g);return
	if ACTION.has_point(p):action(g);return
	if mode=="album" and Mount.OPEN.has_point(p):
		mode="scroll"
		return
	if OTHER.has_point(p):other(g);return
	if mode=="album":
		if PREV.has_point(p):select_page(g,-1)
		elif NEXT.has_point(p):select_page(g,1)
	elif p.y<451:
		drag=true;drag_at=p;drag_eye=eye;still=true
		if mode=="draw":cursor=p;pencil(g,p)

func picture(v,offset:=Vector2.ZERO)->void:
	var pose:=int(sheet.pose);var tex:Texture2D=DRAWINGS[pose];var box:=art_box()
	box.position+=offset
	if faces_left():v.draw_set_transform_matrix(Transform2D(Vector2.LEFT,Vector2.DOWN,Vector2(2*box.get_center().x,0)))
	for i in 3:
		var a:=i/3.0;var b:=(i+1)/3.0
		var uv:=Rect2(0,a,1,b-a) if pose==0 else Rect2(a,0,b-a,1)
		var dest:=Rect2(box.position+uv.position*box.size,uv.size*box.size)
		v.draw_texture_rect_region(tex,dest,Rect2(uv.position*tex.get_size(),uv.size*tex.get_size()),Color(1,1,1,1 if (marks & (1<<i)) else .29))
	if faces_left():v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	if mode=="scroll":Mount.scroll(v,g,self);return
	var boat=g.skiff
	if mode=="look":
		var frame:=camera()
		v.draw_set_transform_matrix(frame);v.draw_texture_rect(boat.FORK,Rect2(0,0,960,460),false)
		boat.bird.draw(v,frame);v.draw_set_transform(Vector2.ZERO)
		Lens.draw(v,g,self)
		return
	v.draw_texture_rect(DESK,Rect2(0,0,960,451),false)
	v.label_text(Vector2(152,78),NAMES[int(sheet.pose)],26,INK,true)
	var site:String=boat.bird.PLACES[clampi(int(sheet.perch),0,3)]
	if int(sheet.pose)==2:site=str(boat.bird.PLACES[int(sheet.from)])+" → "+site
	v.label_text(Vector2(153,108),site,15,INK)
	bank.paint(v,self)
	picture(v)
	if mode=="draw" and marks<7:
		v.draw_arc(cursor,5,0,TAU,15,Color("#6a5345"),1.1,true)
	bank.controls(v,g,self)
