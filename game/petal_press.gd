extends RefCounted

const Paper := preload("res://petal_print.gd")
const Ink := preload("res://glance_ink.gd")
const EXIT := Rect2(793,17,155,42)
const UNDO := Rect2(577,408,111,42)
const ACTION := Rect2(340,404,218,47)
const BELL := preload("res://assets/little_bell.wav")
const RUSTLE := preload("res://assets/paper_rustle.wav")
const NOTE := "petal_boat"

var art := Paper.new()
var slots := [-1,-1,-1]
var held := -1
var point := Vector2.ZERO
var pick := 0
var target := 0
var keyboard := false
var sealed := false
var ink_age := 2.

func entry(g) -> bool:
	return g.screen=="journal" and g.current_note()==NOTE and g.notes.has(NOTE) and not g.reading_hint and g.pair_index<0 and g.journal_page==0

func restore(g) -> Array:
	var saved: Variant = g.world.get("petal_slots")
	var empty := [-1,-1,-1]
	if not saved is Array or saved.size()!=3: return empty
	for id in saved:
		if not id is int or id< -1 or id>2 or (id>=0 and saved.count(id)>1): return empty
	return saved.duplicate()

func open(g) -> void:
	if not entry(g): return
	slots = restore(g)
	sealed = not slots.has(-1) and g.world.get("petal_ink",false)==true
	held = -1
	ink_age = 2.
	pick = 0
	if slots.has(0): cycle(1)
	target = maxi(0,slots.find(-1))
	keyboard = false
	g.screen = "petal_press"
	g.play_foley(RUSTLE)

func save(g) -> void:
	g.world["petal_slots"] = slots.duplicate()
	g.world["petal_ink"] = sealed
	g.persist()

func cycle(step: int) -> void:
	for i in 3:
		pick = posmod(pick+step,3)
		if not slots.has(pick): return

func cancel() -> void:
	held = -1
	keyboard = false

func place(g, id:int, to:int) -> void:
	if sealed or to<0 or id<0: return
	var old := slots.find(id)
	if old>=0: slots[old] = slots[to]
	slots[to] = id
	pick = id
	cycle(1)
	target = maxi(0,slots.find(-1))
	g.play_foley(RUSTLE)
	save(g)

func dot(g) -> void:
	if sealed or slots.has(-1): return
	sealed = true
	ink_age = 0.
	g.play_foley(BELL)
	save(g)

func tick(g,dt:float) -> void:
	if not sealed or ink_age>=1.5: return
	ink_age = minf(1.5,ink_age+dt)
	g.renderer.queue_redraw()

func close(g) -> void:
	cancel()
	g.screen = "journal"
	g.play_foley(RUSTLE)

func reset(g) -> void:
	if sealed: return
	cancel()
	pick = 0
	target = 0
	slots.fill(-1)
	g.play_foley(RUSTLE)
	save(g)

func nearest(at:Vector2) -> int:
	var best := -1
	var d := 1.
	for i in 3:
		var q := (at-Paper.anchor(i)).rotated(-Paper.ANGLES[i])
		var ratio:float = (q/(Paper.SCALE[i]*.54+Vector2.ONE*15)).length_squared()
		if ratio<d:
			best = i
			d = ratio
	return best

func pointer(g, e:InputEventMouse, at:Vector2) -> bool:
	if e is InputEventMouseMotion:
		if held<0: return false
		point = at
		return true
	if not e is InputEventMouseButton: return false
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
		if held>=0: cancel()
		else: close(g)
		return true
	if e.button_index!=MOUSE_BUTTON_LEFT: return false
	if not e.pressed:
		if held<0: return false
		place(g,held,nearest(at))
		cancel()
		return true
	if EXIT.has_point(at):
		close(g)
		return true
	if sealed:
		if nearest(at)>=0:
			ink_age = 0.
			return true
		return false
	cancel()
	if UNDO.has_point(at):
		reset(g)
	elif not slots.has(-1) and (ACTION.has_point(at) or at.distance_to(Paper.STEM+Vector2(-156,6))<25):
		dot(g)
	else:
		point = at
		for i in 3:
			var q:Vector2 = (at-Paper.TRAY[i]).rotated(-Paper.SLOPE[i])
			if not slots.has(i) and (q/(Paper.SIZE[i]*.55+Vector2.ONE*9)).length_squared()<=1.:
				held = i
				pick = i
				return true
		var slot := nearest(at)
		if slot>=0: held = slots[slot]
	return true

func key(g, k:Key) -> void:
	if held>=0:
		if k==KEY_ESCAPE: cancel()
		return
	if k in [KEY_ESCAPE,KEY_TAB,KEY_V]:
		close(g)
		return
	if sealed:
		if k in [KEY_E,KEY_ENTER,KEY_SPACE]: ink_age = 0.
		return
	keyboard = true
	if k==KEY_R: reset(g)
	elif k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]: cycle(-1 if k in [KEY_UP,KEY_W] else 1)
	elif k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]: target = posmod(target+(-1 if k in [KEY_LEFT,KEY_A] else 1),3)
	elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:
		if slots.has(-1): place(g,pick,target)
		else: dot(g)

func draw(v,g) -> void:
	v.draw_texture_rect(g.family_letter.DESK,Rect2(0,0,960,540),false)
	art.pond(v)
	v.journal_label(Vector2(95,139),"落 花 游 鱼",26,Paper.INK,true)
	v.draw_line(Vector2(95,153),Vector2(240,153),Color("#87543599"),1.1,true)
	Ink.wash(v,Vector2(866,25),Vector2(156,57),.64)
	Ink.action(v,EXIT,"Esc","回手记",false,Paper.LIGHT)
	if sealed:
		art.fish(v,slots,ink_age)
		v.draw_texture_rect(Paper.PAPER,Rect2(617,360,35,35),false,Color("#ae4134"))
		v.journal_label(Vector2(623,386),"澄",23,Paper.LIGHT,true)
		v.journal_label(Vector2(111,444),"豆子说，尾巴翘着的那条是往家游的。",19,Paper.INK,true)
		for i in 5:
			v.journal_label(Vector2(807,180+i*36),"花落鱼归家"[i],24,Paper.LIGHT,true)
		return
	var full := not slots.has(-1)
	var focus := nearest(point) if held>=0 else (target if not full else -1)
	for i in [1,2,0]:
		art.place(v,i,-1 if slots[i]==held else slots[i],focus==i)
	for i in 3:
		if slots.has(i) or held==i: continue
		var p:Vector2 = Paper.TRAY[i]
		var rot:float = Paper.SLOPE[i]
		var size:Vector2 = Paper.SIZE[i]
		if not full and pick==i and held<0:
			Ink.Light.wash(v,p,Vector2(128,79),rot,Color("#ffc55b76"))
			for side in [-1.,1.]:Ink.drop(v,p+Vector2(side*96,0),Paper.LIGHT,5.)
		art.draw_piece(v,i,p-Vector2(size.x*.5,0).rotated(rot),rot,size)
	if held>=0:
		var where := point.clamp(Vector2(36,29),Vector2(927,511))
		var rot := float(Paper.SLOPE[held]) if focus<0 else float(Paper.ANGLES[focus])
		var size:Vector2 = Paper.SIZE[held] if focus<0 else Paper.SCALE[focus]
		art.draw_piece(v,held,where-Vector2(size.x*.5,0).rotated(rot),rot,size,true)
	if full and held<0:
		v.draw_arc(Paper.STEM+Vector2(-156,6),11.,0.,TAU,24,Color("#732b29c5"),1.6,true)
		v.journal_label(Vector2(99,436),"最后，点一粒墨。",18,Paper.INK,true)
		v.journal_label(ACTION.position+Vector2(18,32),"E    点睛收好",21,Color("#9d3927"),true)
	else:
		var guide := "W S 挑花瓣　A D 选位置　E 放下" if keyboard else "把花瓣拖到浅浅的鱼影上。"
		v.journal_label(Vector2(100,436),guide,19,Paper.INK,true)
		if not keyboard and held<0:
			v.journal_label(Vector2(100,465),"W S 挑花瓣　A D 选位置　E 放下",14,Color("#725649"))
	v.journal_label(UNDO.position+Vector2(2,28),"R  重摆",17,Paper.INK,true)
