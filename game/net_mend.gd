extends RefCounted

static var BOARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mending_board.webp")
const SHUTTLE:=preload("res://assets/netting_needle.webp")
const HEMP:=Color("#bfa071")
const RED:=Color("#b94e37")
const CELLS:=[Vector2i(3,2),Vector2i(2,3),Vector2i(3,3),Vector2i(4,3),Vector2i(4,2)]
const EXIT:=Rect2(828,14,110,37)
const UNDO:=Rect2(712,485,112,38)
const TIE:=Rect2(835,485,104,38)

const Sheet := preload("res://mending_sheet.gd")
var sheet: Sheet
var stitches:Array[int]=[]
var tension:=0
var focus:=0
var by_key:=false
var held:=false
var grabbed_at:=0.0
var grabbed_tension:=0
var hint:=""

func open(g)->void:
	g.screen="net_mend";g.source="net";g.moving=false
	stitches.clear()
	for value in g.world.get("net_stitches",[]):
		var n:=int(value)
		if n not in range(CELLS.size()) or n in stitches or stitches.size()==3:break
		stitches.append(n)
	tension=clampi(int(g.world.get("net_pull",0)),0,6)
	focus=0;by_key=false;held=false;hint=""
	if DisplayServer.get_name()!="headless" and not is_instance_valid(sheet):
		sheet=Sheet.new()
		sheet.attach(g,self)

func sync(g) -> void:
	if not is_instance_valid(sheet):return
	if g.screen!="net_mend":
		sheet.queue_free()
		sheet=null
	else:sheet.refresh(g,self)

func keep(g)->void:
	g.world["net_stitches"]=stitches.duplicate()
	g.world["net_pull"]=tension
	g.persist()

func leave(g)->void:
	held=false;g.screen="walk";sync(g);g.scene_view.effects.queue_redraw()

func undo(g)->void:
	if stitches.is_empty() or g.notes.has("mended_net"):return
	stitches.pop_back();tension=0;hint="";held=false;keep(g)

func thread(g,n:int)->void:
	if stitches.size()>=3 or g.notes.has("mended_net"):return
	var end:bool=n in [0,4]
	if (stitches.size()!=1)!=end or n in stitches:
		hint="先找一处起毛的断头。" if stitches.is_empty() else ("把线兜过下排的旧结。" if stitches.size()==1 else "另一处断头还露着。")
		return
	stitches.append(n);focus=n;hint=""
	g.play_foley(g.punt.TIE);keep(g)

func cinch(g)->void:
	if g.notes.has("mended_net"):leave(g);return
	if stitches.size()!=3:return
	if stitches[1]!=2:hint="梭线压过了旁边的旧网眼。退回下排，换一个结。";return
	if tension<3:hint="线兜垂得低，水一冲就会翻。往右抽一点。";return
	if tension>4:hint="连旁边的结都拽歪了。往左送回一点。";return
	held=false;g.world.erase("net_stitches");g.world.erase("net_pull")
	g.fact("mended_net");g.notice_time=0;g.play_foley(g.punt.TIE);g.persist()

func pull(g,amount:int)->void:
	var next:=clampi(amount,0,6)
	if next==tension:return
	tension=next;hint="";keep(g)

func node(c:Vector2i)->Vector2:
	var at:=Vector2(-52+c.x*146+posmod(c.y,2)*73,15+c.y*73)
	at+=Vector2(5*sin(c.x*2.8+c.y),4*cos(c.y*1.5+c.x*.7))
	if stitches.size()==3 and CELLS[stitches[1]]==c and tension>4:
		at.y-=(tension-4)*10
	return at

func key(g,k:Key)->void:
	by_key=true
	if k==KEY_ESCAPE:leave(g);return
	if g.notes.has("mended_net"):
		if k in [KEY_ENTER,KEY_SPACE,KEY_E]:leave(g)
		return
	if k in [KEY_BACKSPACE,KEY_R]:undo(g);return
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		var dir:=-1 if k in [KEY_LEFT,KEY_A] else 1
		if stitches.size()<3:focus=posmod(focus+dir,CELLS.size())
		else:pull(g,tension+dir)
	elif k in [KEY_ENTER,KEY_E,KEY_SPACE]:
		if stitches.size()==3:cinch(g)
		else:thread(g,focus)

func shuttle_box()->Rect2:
	return Rect2(646+tension*18,361,143,29)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	by_key=false
	if held and (e is InputEventMouseMotion or e is InputEventMouseButton and not e.pressed):
		pull(g,grabbed_tension+roundi((p.x-grabbed_at)/17))
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:held=false;return
	if EXIT.has_point(p):leave(g);return
	if TIE.has_point(p):cinch(g);return
	if g.notes.has("mended_net"):return
	if UNDO.has_point(p):undo(g);return
	if stitches.size()==3:
		if shuttle_box().grow(14).has_point(p):held=true;grabbed_at=p.x;grabbed_tension=tension
		return
	for i in CELLS.size():
		if node(CELLS[i]).distance_to(p)<31:
			thread(g,i);return

# Slack follows the same sag as the old hemp once the eye is set.
func strand(v,a:Vector2,b:Vector2,slack:float,col:Color)->void:
	var line:=PackedVector2Array()
	var shade:=PackedVector2Array()
	var gleam:=PackedVector2Array()
	for i in 13:
		var t:=i/12.0
		var p:=a.lerp(b,t)+Vector2.DOWN*sin(PI*t)*slack
		line.append(p);shade.append(p+Vector2(2,4));gleam.append(p-Vector2(.4,1.3))
	v.draw_polyline(shade,Color("#1e342f99"),5.8,true)
	v.draw_polyline(line,col.darkened(.34),5.4,true)
	v.draw_polyline(line,col,3.8,true)
	v.draw_polyline(gleam,col.lightened(.30),1.05,true)
	for i in range(1,12):
		var p:=line[i]
		v.draw_line(p-Vector2(1.3,1.7),p+Vector2(1.1,1.6),col.darkened(.31),1.2,true)

func knot(v,p:Vector2,col:Color)->void:
	v.draw_line(p+Vector2(-3,4),p+Vector2(6,-1),col.darkened(.48),8,true)
	v.draw_line(p+Vector2(-4,1),p+Vector2(4,-3),col,6,true)
	v.draw_line(p+Vector2(-3,0),p+Vector2(2,-3),col.lightened(.36),1.5,true)

func fray(v,at:Vector2,toward:Vector2)->void:
	var dir:=at.direction_to(toward)
	strand(v,at,at+dir*15,1.5,HEMP)
	for i in 5:
		var tip:=at+dir*15
		v.draw_line(tip,tip+dir.rotated((i-2)*.19)*(6+2*abs(i-2)),HEMP.lightened(i*.07),1,true)

func mesh(v)->void:
	for y in range(-1,6):
		for x in range(-1,8):
			var c:=Vector2i(x,y)
			for dx in [0,1]:
				var below:=Vector2i(x+int(dx)-(1 if posmod(y,2)==0 else 0),y+1)
				if below==CELLS[2] and c in [CELLS[0],CELLS[4]]:
					fray(v,node(c),node(below));continue
				strand(v,node(c),node(below),5+2*sin(x*2.1+y),HEMP)
			knot(v,node(c),HEMP)

func draw(v,g)->void:
	var done:bool=g.notes.has("mended_net")
	if is_instance_valid(sheet):
		v.draw_texture_rect(sheet.get_texture(),Sheet.FIELD,false)
	else:
		v.draw_texture_rect(BOARD,Sheet.FIELD,false)
		mesh(v)
	var path:Array=([0,2,4] if done else stitches)
	var slack:=5.0 if done else maxf(0,30-tension*7)
	for i in range(1,path.size()):
		strand(v,node(CELLS[path[i-1]]),node(CELLS[path[i]]),slack,RED)
	for n in path:knot(v,node(CELLS[n]),RED)
	if not done:
		var tip:=Vector2(700+tension*18,374)
		var anchor:Vector2=node(CELLS[0]) if path.is_empty() else node(CELLS[path.back()])
		if not path.is_empty():strand(v,anchor,tip+Vector2(10,8),42-tension*5,RED)
		v.draw_texture_rect(SHUTTLE,shuttle_box(),false)
		if by_key and stitches.size()<3:
			v.draw_arc(node(CELLS[focus]),14,-2.8,2.45,26,Color("#fff0bd"),2,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,360,66),false)
	v.label_text(Vector2(27,43),"南堤 · 晒网架",24,v.CREAM,true)
	v.draw_rect(EXIT,Color("#253d38ed"));v.center(EXIT.get_center()+Vector2(0,5),"起身  Esc",15,v.CREAM)
	v.rect(0,431,960,109,Color("#233932"))
	var line:=hint
	if done:line="两指把网一撑，新补的一眼和旁边的一样宽。"
	elif line=="":line=["两处断头起了毛。挑一头，把朱线系上。","邻眼有多宽，这一眼也该有多宽。兜过下面一个旧结。","把梭子穿回另一处断头。","拖着木梭收放余线，比着旧网眼的弧度，再收结。"][stitches.size()]
	v.label_text(Vector2(30,469),line,19,v.CREAM)
	if done:
		v.label_text(Vector2(30,510),"朱线会留在这张网上。",15,v.DIM)
	else:
		v.label_text(Vector2(30,510),"点绳结穿线    ·    ← → 选位置，E 穿线" if stitches.size()<3 else "拖梭子左右收放    ·    ← → 微调，E 收结",15,v.DIM)
		if not stitches.is_empty():
			v.draw_rect(UNDO,Color("#364e43"));v.center(UNDO.get_center()+Vector2(0,5),"退一针  R",15,v.CREAM)
	if done or stitches.size()==3:
		v.draw_rect(TIE,Color("#dfbe8d"));v.center(TIE.get_center()+Vector2(0,5),"起身" if done else "收结",16,Color("#253931"))
