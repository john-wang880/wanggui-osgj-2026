extends RefCounted

# A glimpse into the same inventory from the walk HUD. No copied items,
# bindings, or selection are written to the save.
const Ink := preload("res://glance_ink.gd")
const PAGE := 7
const STEP := 65.0
const PAPER := Color("#ffefd1")
const HONEY := Color("#ffda8f")
const JADE := Color("#addbca")
var items := []
var first := 0
var hover := -1

func opened() -> bool:
	return not items.is_empty()

func close() -> void:
	items = []
	first = 0
	hover = -1

func unfold(g) -> void:
	items = g.carried_items()
	if g.active=="hands": items.erase("空手")
	if not opened(): return
	var hand: String = g.Story.ITEMS.get(g.active,"")
	first = maxi(0, items.find(hand)) / PAGE * PAGE
	g.scene_walk.hover_id = ""
	g.handoff.hover_slot = -1
	g.handoff.over_offer = false
	g.renderer.queue_redraw()

func bounds() -> Rect2:
	var width := maxf(290., STEP*mini(PAGE,items.size())+74.)
	return Rect2(945.-width,365, width,123)

func cell(i: int) -> Rect2:
	var n := mini(PAGE, items.size()-first)
	var center := Vector2(bounds().get_center().x + STEP*(i-first-(n-1)*.5),438)
	return Rect2(center-Vector2(STEP*.5,40),Vector2(STEP,80))

func hit(at: Vector2) -> int:
	for i in range(first,mini(first+PAGE,items.size())):
		if cell(i).has_point(at): return i
	return -1

func turn(delta: int, at: Vector2) -> void:
	first = PAGE * posmod(first/PAGE + delta, ceili(float(items.size())/PAGE))
	hover = hit(at)

func control(g, event: InputEvent) -> bool:
	if not opened() and not event is InputEventMouseMotion: return false
	if g.screen!="walk" or g.handoff.slot>=0 or g.minimap.expanded or g.hold or g.punt.aboard(g) \
			or g.umbrella.dragging or g.bowl_setting.drag_from_room or g.greeting.reply.opened:
		if opened(): close()
		return false
	if event is InputEventKey and event.pressed and opened():
		close()
		g.renderer.queue_redraw()
		return event.keycode==KEY_ESCAPE or event.physical_keycode==KEY_ESCAPE
	if not event is InputEventMouse: return false
	var at: Vector2 = g.renderer.make_input_local(event).position
	var at_bag: bool = g.pocket.BAG_BUTTON.has_point(at)
	if not opened():
		if not at_bag or event.button_mask!=0: return false
		unfold(g)
		return opened()
	var box := bounds()
	var on_edge := box.has_point(at)
	if event is InputEventMouseMotion:
		if not at_bag and not on_edge and not g.pocket.BAG_BUTTON.grow(9).has_point(at):
			close()
			g.renderer.queue_redraw()
			return false
		var next := hit(at)
		if next!=hover:
			hover=next
			g.renderer.queue_redraw()
		return true
	if not event is InputEventMouseButton or not event.pressed: return on_edge
	if event.button_index==MOUSE_BUTTON_RIGHT:
		close()
		g.renderer.queue_redraw()
		return true
	if (on_edge or at_bag) and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		turn(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1,at)
		g.renderer.queue_redraw()
		return true
	if not on_edge:
		close()
		g.renderer.queue_redraw()
		return false
	if event.button_index!=MOUSE_BUTTON_LEFT: return true
	var index := hit(at)
	if index>=0:
		var item: String = items[index]
		close()
		if g.carried_items().has(item):
			g.handoff.take(g, item, at, g.handoff.FROM_BAG)
	elif items.size()>PAGE and at.y>=398:
		turn(-1 if at.x<box.get_center().x else 1,at)
	g.renderer.queue_redraw()
	return true

func draw(v,g) -> void:
	var box := bounds()
	var mid := box.get_center()
	v.draw_texture_rect(g.piling.PAPER,box,false,Color("#0b2728ff"))
	var selected: String = items[hover] if hover>=0 else "随身行囊"
	var tip := "点按取用"
	if hover>=0 and g.handoff.ACTIONS.has(selected): tip="拖给人看"
	elif hover<0 and items.size()>PAGE: tip="滚轮翻页"
	Ink.drop(v,box.position+Vector2(20,20),HONEY,5.)
	v.label_text(box.position+Vector2(34,26),selected,17,PAPER,true)
	v.label_text(Vector2(box.end.x-83,box.position.y+25),tip,14,JADE)
	v.draw_line(Vector2(box.position.x+19,401),Vector2(box.end.x-19,401),Color("#e8c88f50"),1.)
	for i in range(first,mini(first+PAGE,items.size())):
		var hot := hover==i
		var at := cell(i).get_center()
		var size := 57. if hot else 49.
		var light := Color("#ffdc95cb") if hot else Color("#eacd8763")
		Ink.Light.wash(v,at,Vector2(39,35),0.,light)
		g.pocket.symbol(v,items[i],at+Vector2(0,-3 if hot else 0),Vector2(size,size))
		if hot: v.wick_cursor(at+Vector2(0,33))
		elif g.Story.ITEMS.get(g.active,"")==items[i]: Ink.drop(v,at+Vector2(0,32),JADE,4.)
	if items.size()>PAGE:
		for side in [-1,1]:
			var tip_at := Vector2(mid.x+side*(box.size.x*.5-16),438)
			var offset := Vector2(-side*7,8)
			v.draw_polyline(PackedVector2Array([tip_at+offset,tip_at,tip_at+Vector2(offset.x,-8)]),HONEY,2,true)
		for n in ceili(float(items.size())/PAGE):
			Ink.drop(v,Vector2(mid.x+58+n*12,385),HONEY if n*PAGE==first else JADE,4 if n*PAGE==first else 2)
