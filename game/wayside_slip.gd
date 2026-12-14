extends RefCounted

const PAPER:=preload("res://assets/route_paper.webp")
const INK:=preload("res://assets/wayside_vignettes.webp")
const RUST:=Color("#934c38")
const PEN:=Color("#3c4132")
const HOME_WAY:=["west","east"]
const ROUTES:={"west":[0,1,2],"east":[3,4,5]}
const TITLES:={"west":"去西渡","east":"去茶铺"}
const FACTS:={"west":"walked_west_slip","east":"walked_tea_slip"}
const ROOMS:=["street","street","street","street","street","tea"]
const GROUND:=[Vector2(317,427),Vector2(449,704),Vector2(515,754),Vector2(740,520),Vector2(1390,447),Vector2(603,442)]
const SIDE_NET := Rect2(24,309,163,122)
const LOOK:=[Rect2(217,197,193,209),Rect2(268,595,166,175),Rect2(527,692,156,218),Rect2(544,459,418,109),preload("res://tea_front.gd").KETTLE,Rect2(586,253,104,109)]
const NAMES:=["挂渔网的门","白花下的瓮","系在岸边的乌篷","四根石柱的桥","篷布边的黑壶","炉膛里的火"]
const HINTS:=["回头看，哪扇门上挂着网？","贴着西岸，往白花下走。","再顺着岸边看船篷。","过柳树，看石桥的两头。","到了对岸，沿布篷找水壶。","炉火正旺，找一找那团火。"]
const Ink := preload("res://wayside_ink.gd")
const Match := preload("res://wayside_match.gd")
const REACH := 108.
var carp := preload("res://carp_knot.gd").new()
var moon := preload("res://tea_moon.gd").new()
var matching := Match.new()
var prints:=preload("res://wayside_print.gd").new()
const CARD:=Rect2(702,131,241,212)
const TAB:=Rect2(837,145,105,28)
const PAGE:=[Rect2(704,194,36,55),Rect2(905,194,36,55)]
const THRESHOLD:=Rect2(715,97,138,38)
const COMPARE:=Rect2(715,305,113,35)
const FOLD:=Rect2(838,305,94,35)
var canopy:=preload("res://canopy_echo.gd").new()
var impression:=preload("res://wayside_seal.gd").new()
var drawn_offset:=Vector2.ZERO
var selected:=-1
const POCKET:=Rect2(13,87,88,52)
var stride:=0.
var quiet:=0.
var tucked:=false

# Let a short adjustment pass without hiding the picture. Keep the sheet
# open for an active door command, a returning seal, or the riddle on its back.
func travel(g,dt:float)->void:
	var was:=tucked
	if g.room!="street" or not available(g) or not opened(g) or current(g)<0 or impression.id>=0 or g.scene_walk.slip_door:
		quiet=0.
		stride=0.
		tucked=false
	elif g.moving:
		quiet=0.
		stride+=minf(dt,.12)
		if stride>=.18:tucked=true
	else:
		stride=0.
		quiet+=dt
		if quiet>=.22:tucked=false
	if was!=tucked:g.renderer.queue_redraw()
var words:=""

func secret(g):
	return moon if route(g)=="east" else carp

func state(g)->Dictionary:return g.world.get("wayside_slips",{})
func route(g)->String:return state(g).get("route","")
func stage(g,id:String)->int:return clampi(int(state(g).get(id,0)),0,3)
func has_paper(g)->bool:return ROUTES.has(route(g))
func opened(g)->bool:return state(g).get("open",false)
func available(g)->bool:return g.screen=="walk" and not g.minimap.expanded and not g.punt.aboard(g) and has_paper(g)

func current(g) -> int:
	var which := route(g)
	var n := stage(g,which)
	return ROUTES[which][n] if ROUTES.has(which) and n<3 else -1

func menu(g,id:String)->void:
	if id=="mother" and g.room=="home":
		for name_ in HOME_WAY:
			g.options.append([("再看看娘画的" if state(g).has(name_) else "请娘画一张")+TITLES[name_]+"的路笺","wayslip:"+name_])

func take(g,name_:String)->void:
	if not ROUTES.has(name_):return
	var saved:=state(g).duplicate();saved["route"]=name_;saved["open"]=true
	if not saved.has(name_):saved[name_]=0
	g.world["wayside_slips"]=saved;words="";g.scene_walk.stop();g.screen="walk"
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist();g.renderer.queue_redraw()

func fold(g)->void:
	if g.scene_walk.slip_site>=0 or g.scene_walk.to_secret or g.scene_walk.slip_door:g.scene_walk.stop()
	var saved:=state(g).duplicate();saved["open"]=not opened(g);g.world["wayside_slips"]=saved
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist();g.renderer.queue_redraw()

# Include details that can actually be seen across the water. A few
# pixels at the screen edge are not enough to identify a drawing.
func view_box(g,id:int)->Rect2:
	var r:Rect2=LOOK[id]
	return Rect2((r.position-g.cam)*g.zoom_factor,r.size*g.zoom_factor).intersection(Rect2(8,8,944,514))

func nearby(g)->Array:
	var options:=[]
	for i in GROUND.size():
		if g.room!=ROOMS[i]:continue
		var box:=view_box(g,i)
		if box.size.x>=32 and box.size.y>=28:options.append(i)
	options.sort_custom(func(a,b):return LOOK[a].get_center().x<LOOK[b].get_center().x)
	return options

func choose_view(g,id:int)->void:
	if id>=0 and id==current(g) and g.room==ROOMS[id] and g.hero.distance_to(GROUND[id])>REACH:
		matching.approach(self,g,id)
	else:identify(g,id)

func switch_center(g)->Vector2:
	if selected>=0 and view_box(g,selected).intersects(Rect2(288,452,384,88)):
		return Vector2(480,47)
	return Vector2(480,494)

func switch_at(g,at:Vector2)->int:
	if selected<0 or not words.is_empty():return 0
	var delta:=at-switch_center(g)
	if absf(delta.x)>75. or absf(delta.y)>19.:return 0
	var choices:=nearby(g)
	if choices.size()<=1 or not choices.has(selected):return 0
	return 1 if delta.x>=0. else -1

func cycle(g,step:int)->void:
	var list:=nearby(g)
	if list.is_empty():return
	select_detail(g,list[posmod(list.find(selected)+step,list.size())])

func select_detail(g,id:int)->void:
	if selected==id:return
	selected=id
	words=""
	g.renderer.queue_redraw()

func compare(g)->void:
	prints.leaf=-1
	if not available(g) or not opened(g) or stage(g,route(g))>=3:return
	g.scene_walk.stop();g.moving=false;words="";g.screen="wayside_look"
	selected=-1
	for i in nearby(g):
		if selected<0 or g.hero.distance_squared_to(GROUND[i])<g.hero.distance_squared_to(GROUND[selected]):selected=i
	g.renderer.queue_redraw()

func identify(g,i:int)->void:
	var name_:=route(g);var n:=stage(g,name_)
	if n>=3:return
	if i<0 or g.room!=ROOMS[i]:words="纸上那一笔，身边还没看见。"
	elif g.hero.distance_to(GROUND[i])>REACH:words="隔得远了，再走近些看看。"
	elif i!=ROUTES[name_][n]:words="眼前是"+NAMES[i]+"。和画上不一样。"
	else:
		var saved:=state(g).duplicate();saved[name_]=n+1;g.world["wayside_slips"]=saved
		g.screen="walk";g.play_foley(preload("res://assets/paper_rustle.wav"))
		impression.lift(g,self,i,n)
		if n==2:
			g.fact(FACTS[name_]);g.alert("三枚朱印齐了。点一下印，想起从前走过的路。",3)
		elif n==0:g.alert("认出了"+NAMES[i]+"。点朱印，或按逗号翻看。",3.5)
		else:g.alert("认出来了，是"+NAMES[i]+"。",2.4)
		g.persist()
	g.renderer.queue_redraw()

func hit(g,at:Vector2)->int:
	var p:Vector2=g.cam+at/g.zoom_factor
	if g.room=="street" and SIDE_NET.has_point(p):return 0
	if g.room=="tea" and Rect2(578,174,121,204).has_point(p):return 5
	for i in GROUND.size():
		if g.room==ROOMS[i] and LOOK[i].has_point(p):return i
	return -1

func paper_offset(g)->Vector2:
	var head:Vector2=(g.hero-g.cam)*g.zoom_factor-Vector2(0,60)
	var n:=stage(g,route(g))
	var obscures:=CARD.grow(34).has_point(head)
	if n<3:
		var id:int=ROUTES[route(g)][n]
		if g.room==ROOMS[id]:
			var target:=Rect2((LOOK[id].position-g.cam)*g.zoom_factor,LOOK[id].size*g.zoom_factor)
			obscures=obscures or CARD.grow(15).intersects(target)
	if obscures:return Vector2(-684,98 if g.Sketch.pocket_kind(g)>=0 else 0)
	# An untracked pencil mark keeps the minimap open above the door tag.
	if n<3 and g.minimap.cached_open and doorway(g)!="":
		return Vector2(0,maxf(0.,g.minimap.position.y+g.minimap.SIZE.y+6.-THRESHOLD.position.y))
	return Vector2.ZERO

func clue(g,id:int)->String:
	if g.room==ROOMS[id]:return HINTS[id]
	if g.room=="street":return "跨进茶铺，找生着火的小炉。"
	if g.room=="home" and id==0:return "先出门，回头看门楣。"
	return "先到水街，再找画里的景。"

# The drawing can lead to the next room, never to the answer itself.
func doorway(g)->String:
	if not available(g) or not opened(g) or not g.guide_target.is_empty():return ""
	var id:=current(g)
	if id<0 or ROOMS[id]==g.room:return ""
	if g.walking_with_father() or g.mother_walk.hand.joined(g) or g.chestnuts.carrying(g):return ""
	if g.hold or g.handoff.dragging or g.umbrella.dragging or g.bowl_setting.drag_from_room:return ""
	if g.room=="home" and g.Map.Supper.where(g.world)=="hand":return ""
	if g.room in ["home","tea"]:return "exit"
	if g.room=="street" and ROOMS[id]=="tea":return "tea"
	return ""

func drag_tab(g)->bool:
	var id:=current(g)
	return opened(g) and id>=0 and g.room==ROOMS[id] and not g.minimap.cached_open

func walk_door(g,id:String)->void:
	if g.scene_walk.slip_door:
		g.scene_walk.stop()
		return
	g.scene_walk.visit(g,id)
	g.scene_walk.slip_door=g.scene_walk.spot_id==id

func study(g)->void:
	if current(g)<0:g.egret_run.open(g)
	else:compare(g)

func input(g,e:InputEvent)->bool:
	if matching.control(self,g,e):return true
	if g.screen!="wayside_look" and not available(g):return canopy.input(g,self,e)
	var comparing:bool=g.screen=="wayside_look"
	if not comparing and tucked and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		var where:Vector2=g.renderer.make_input_local(e).position
		if not POCKET.has_point(where):
			return canopy.input(g,self,e) or carp.thread_input(g,self,e)
		matching.begin(self,g,where)
		return true
	if prints.input(g,e):return true
	if not comparing and secret(g).card_input(g,e):return true
	if not comparing and canopy.input(g,self,e):return true
	if not comparing and carp.thread_input(g,self,e):return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		var at:Vector2=g.renderer.make_input_local(e).position
		var paper_at:=at-paper_offset(g)
		if not comparing and THRESHOLD.has_point(paper_at):
			var door:=doorway(g)
			if door!="":
				walk_door(g,door)
				return true
			if drag_tab(g):
				matching.begin(self,g,at)
				return true
		if opened(g) and current(g)>=0 and Match.PICTURE.has_point(paper_at) and not comparing:
			matching.begin(self,g,at)
			return true
		if comparing:
			var step:=switch_at(g,at)
			if step!=0:cycle(g,step)
			elif FOLD.has_point(paper_at):g.screen="walk"
			elif COMPARE.has_point(paper_at):choose_view(g,selected)
			elif PAGE[0].has_point(paper_at):cycle(g,-1)
			elif PAGE[1].has_point(paper_at):cycle(g,1)
			elif not CARD.has_point(paper_at):choose_view(g,hit(g,at))
			return true
		if opened(g) and COMPARE.has_point(paper_at):study(g);return true
		if (opened(g) and FOLD.has_point(paper_at)) or (not opened(g) and TAB.has_point(paper_at)):fold(g);return true
		return opened(g) and CARD.has_point(paper_at)
	if comparing and e is InputEventMouseMotion:
		var at:Vector2=g.renderer.make_input_local(e).position
		if switch_at(g,at)==0 and not CARD.has_point(at-paper_offset(g)):
			var focus:=hit(g,at)
			if focus>=0:select_detail(g,focus)
		return true
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if comparing:
			if k in [KEY_ESCAPE,KEY_L,KEY_P]:g.screen="walk"
			elif k in [KEY_LEFT,KEY_RIGHT,KEY_TAB]:cycle(g,-1 if k==KEY_LEFT else 1)
			elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:choose_view(g,selected)
			return true
		if k==KEY_O:
			var door:=doorway(g)
			if door!="":
				walk_door(g,door)
				return true
		if k==KEY_P:fold(g);return true
		if k==KEY_L and opened(g):study(g);return true
	return comparing

func vignette(v,id:int,box:Rect2)->void:
	v.draw_texture_rect_region(INK,box,Rect2((id%3)*256,(id/3)*152,256,152))

func draw(v,g)->void:
	var comparing:bool=g.screen=="wayside_look"
	if not comparing and not available(g):
		if canopy.available(g,self):canopy.draw(v,g)
		return
	if comparing and prints.leaf>=0:
		prints.draw(v,g)
		return
	if comparing:Ink.frame(v,g,self)
	elif canopy.available(g,self):canopy.draw(v,g)
	elif carp.thread_visible(g,self):carp.hang(v,g)
	if not comparing and tucked:
		Ink.pocket(v,self,current(g))
		return
	if not matching.dragging:
		drawn_offset=paper_offset(g)
		Ink.card(v,g,self,comparing)
	if comparing: Ink.compare(v,g,self)
	elif impression.id>=0:impression.draw(v,g,self)
