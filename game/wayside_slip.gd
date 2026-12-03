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
const LOOK:=[Rect2(217,197,193,209),Rect2(268,595,166,175),Rect2(527,692,156,218),Rect2(544,459,418,109),Rect2(1360,278,122,123),Rect2(578,174,121,204)]
const NAMES:=["挂渔网的门","白花下的瓮","系在岸边的乌篷","四根石柱的桥","篷布边的黑壶","炉膛里的火"]
const HINTS:=["先出门，回头看门楣。","贴着西岸，往白花下走。","再顺着岸边看船篷。","过柳树，看石桥的两头。","到了对岸，沿布篷找水壶。","跨进铺门，找生着火的小炉。"]
const CARD:=Rect2(734,144,208,151)
const TAB:=Rect2(837,145,105,28)
const COMPARE:=Rect2(745,263,101,26)
const FOLD:=Rect2(851,263,78,26)
var selected:=-1
var words:=""

func state(g)->Dictionary:return g.world.get("wayside_slips",{})
func route(g)->String:return state(g).get("route","")
func stage(g,id:String)->int:return clampi(int(state(g).get(id,0)),0,3)
func has_paper(g)->bool:return ROUTES.has(route(g))
func opened(g)->bool:return state(g).get("open",false)
func available(g)->bool:return g.screen=="walk" and not g.minimap.expanded and not g.punt.aboard(g) and has_paper(g)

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
	var saved:=state(g).duplicate();saved["open"]=not opened(g);g.world["wayside_slips"]=saved
	g.play_foley(preload("res://assets/paper_rustle.wav"));g.persist();g.renderer.queue_redraw()

func nearby(g)->Array:
	var options:=[]
	for i in GROUND.size():
		if g.room==ROOMS[i] and g.hero.distance_to(GROUND[i])<=205:options.append(i)
	options.sort_custom(func(a,b):return g.hero.distance_squared_to(GROUND[a])<g.hero.distance_squared_to(GROUND[b]))
	return options

func compare(g)->void:
	if not available(g) or not opened(g) or stage(g,route(g))>=3:return
	g.scene_walk.stop();g.moving=false;words="";g.screen="wayside_look"
	var list:=nearby(g);selected=-1 if list.is_empty() else int(list[0])
	g.renderer.queue_redraw()

func identify(g,i:int)->void:
	var name_:=route(g);var n:=stage(g,name_)
	if n>=3:return
	if i<0 or g.room!=ROOMS[i]:words="纸上那一笔，身边还没看见。"
	elif g.hero.distance_to(GROUND[i])>108:words="隔得远了，再走近些看看。"
	elif i!=ROUTES[name_][n]:words="眼前是"+NAMES[i]+"。和画上不一样。"
	else:
		var saved:=state(g).duplicate();saved[name_]=n+1;g.world["wayside_slips"]=saved
		g.screen="walk";g.play_foley(preload("res://assets/paper_rustle.wav"))
		if n==2:
			g.fact(FACTS[name_]);g.alert("三处都认得了，折痕上留下三个朱点。",3)
		else:g.alert("认出来了，是"+NAMES[i]+"。",2.4)
		g.persist()
	g.renderer.queue_redraw()

func hit(g,at:Vector2)->int:
	var p:Vector2=g.cam+at/g.zoom_factor
	for i in GROUND.size():
		if g.room==ROOMS[i] and LOOK[i].has_point(p):return i
	return -1

func paper_offset(g)->Vector2:
	var head:Vector2=(g.hero-g.cam)*g.zoom_factor-Vector2(0,60)
	var n:=stage(g,route(g))
	var obscures:=CARD.grow(34).has_point(head)
	if n<3:
		var id:int=ROUTES[route(g)][n]
		if g.room==ROOMS[id] and g.hero.distance_to(GROUND[id])<230:
			obscures=obscures or CARD.grow(15).has_point((LOOK[id].get_center()-g.cam)*g.zoom_factor)
	if obscures:return Vector2(-715,130 if g.Sketch.pocket_kind(g)>=0 else 0)
	return Vector2.ZERO

func input(g,e:InputEvent)->bool:
	if g.screen!="wayside_look" and not available(g):return false
	var comparing:bool=g.screen=="wayside_look"
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		var at:Vector2=g.renderer.make_input_local(e).position
		var paper_at:=at-paper_offset(g)
		if comparing:
			if FOLD.has_point(paper_at):g.screen="walk"
			elif COMPARE.has_point(paper_at):identify(g,selected)
			else:identify(g,hit(g,at))
			return true
		if opened(g) and COMPARE.has_point(paper_at):compare(g);return true
		if (opened(g) and FOLD.has_point(paper_at)) or (not opened(g) and TAB.has_point(paper_at)):fold(g);return true
		return opened(g) and CARD.has_point(paper_at)
	if comparing and e is InputEventMouseMotion:
		var focus:=hit(g,g.renderer.make_input_local(e).position)
		if focus!=selected:selected=focus;g.renderer.queue_redraw()
		return true
	if e is InputEventKey and e.pressed and not e.echo:
		var k:Key=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if comparing:
			var choices:=nearby(g)
			if k in [KEY_ESCAPE,KEY_L,KEY_P]:g.screen="walk"
			elif k in [KEY_LEFT,KEY_RIGHT,KEY_TAB] and not choices.is_empty():
				var offset:=-1 if k==KEY_LEFT else 1
				selected=choices[posmod(choices.find(selected)+offset,choices.size())]
			elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:identify(g,selected)
			return true
		if k==KEY_P:fold(g);return true
		if k==KEY_L and opened(g):compare(g);return true
	return comparing

func vignette(v,id:int,box:Rect2)->void:
	v.draw_texture_rect_region(INK,box,Rect2((id%3)*256,(id/3)*152,256,152))

func draw(v,g)->void:
	var comparing:bool=g.screen=="wayside_look"
	if not comparing and not available(g):return
	v.draw_set_transform(paper_offset(g))
	if not opened(g):
		v.draw_texture_rect(PAPER,TAB,false)
		v.center(TAB.get_center()+Vector2(0,5),"P  展开路笺",14,PEN,true);v.draw_set_transform(Vector2.ZERO);return
	var name_:=route(g);var n:=stage(g,name_)
	v.draw_texture_rect(PAPER,Rect2(CARD.position+Vector2(1,3),CARD.size),false,Color("#352e2560"))
	v.draw_texture_rect(PAPER,CARD,false)
	v.label_text(CARD.position+Vector2(12,22),"娘画的路 · "+TITLES[name_],16,PEN,true)
	for i in 3:
		var p:=Vector2(903+10*i,161)
		if i<n:v.draw_circle(p,3,RUST,true,-1,true)
		else:v.draw_arc(p,2.7,0,TAU,14,RUST,.9,true)
	if n>=3:
		for i in 3:vignette(v,ROUTES[name_][i],Rect2(742+i*64,187,66,44))
		v.center(Vector2(839,249),"这条路我认得了。",15,PEN,true)
	else:
		var drawing:int=ROUTES[name_][n]
		vignette(v,drawing,Rect2(759,173,157,77))
		v.center(Vector2(838,257),HINTS[drawing],13,PEN,true)
		v.draw_rect(COMPARE,Color("#365047"))
		v.center(COMPARE.get_center()+Vector2(0,5),"E  认这一处" if comparing else "L  举笺对照",14,Color("#fff4d7"))
	v.center(FOLD.get_center()+Vector2(0,5),"Esc  放下" if comparing else "P  折起",13,PEN)
	v.draw_set_transform(Vector2.ZERO)
	if comparing:
		if selected>=0:
			var box:Rect2=Rect2((LOOK[selected].position-g.cam)*g.zoom_factor,LOOK[selected].size*g.zoom_factor)
			for corner in [box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)]:
				var s:Vector2=corner.direction_to(box.get_center()).sign()
				for vec in [Vector2(s.x*12,0),Vector2(0,s.y*12)]:
					v.draw_line(corner,corner+vec,Color("#463e2e"),4,true);v.draw_line(corner,corner+vec,Color("#f3d8a0"),2,true)
		var text_:String=words if words!="" else ("点眼前的景物，或用方向键挑一处、按 E 对照。" if selected>=0 else "点眼前的景物，或放下路笺再走几步。")
		var width:float=v.SANS.get_string_size(text_,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+30
		v.draw_rect(Rect2(480-width*.5,479,width,30),Color("#223e36ef"))
		v.center(Vector2(480,500),text_,15,Color("#faf0d4"))
