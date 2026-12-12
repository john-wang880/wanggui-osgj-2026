extends RefCounted

# When the player chose a particular interview on the map, let the child
# ask it aloud. E still opens the regular menu at that very same topic.
const LINES := ["娘，爹几时出的门？","沈娘，木托从哪儿来的？","茶伯，桥东是什么响声？"]
const SIZE := Vector2(288,42)
var hover := false

func here(g) -> bool:
	var page=g.testimony
	if page.pending<0 or g.screen!="walk":return false
	return g.closest().get("id","")==page.PEOPLE[page.pending] and page.can_visit(g,page.pending)

func available(g) -> bool:
	return here(g) and not (g.hold or g.minimap.expanded or g.handoff.slot>=0 or g.bowl_setting.drag_from_room \
		or g.pocket.edge.opened() or g.scene_walk.destination.is_finite() or g.greeting.reply.opened or g.egret_run.active())

func box(g) -> Rect2:
	var foot:Vector2=(g.hero-g.cam)*g.zoom_factor
	var who:Vector2=(g.local_spots[g.testimony.PEOPLE[g.testimony.pending]].p-g.cam)*g.zoom_factor
	var top:float=minf(foot.y,who.y)-(132. if g.room in g.Map.OUTDOORS else 145.)*g.zoom_factor-SIZE.y
	var x:=clampf(foot.x-SIZE.x*.5,20,940-SIZE.x)
	if g.show_minimap and top<138.:x=minf(x,735-SIZE.x)
	return Rect2(Vector2(roundf(x),clampf(roundf(top),76.,348.)),SIZE)

func ask(g) -> void:
	var page=g.testimony
	var i:int=page.pending
	var who:String=page.PEOPLE[i]
	hover=false
	g.greeting.clear()
	g.scene_walk.stop()
	g.scene_walk.hover_id=""
	g.moving=false
	g.choices(who)
	if g.screen=="interact" and g.focus<g.options.size() and g.options[g.focus][1]==page.TOPICS[i]:
		g.select()

func input(g,e:InputEvent) -> bool:
	if not available(g):return false
	if e is InputEventKey:
		if not e.pressed or e.echo or KEY_Y not in [e.keycode,e.physical_keycode]:return false
	elif e is InputEventMouse:
		var hit:=box(g).has_point(g.renderer.make_input_local(e).position)
		if e is InputEventMouseMotion:
			if hit!=hover:
				hover=hit
				g.renderer.queue_redraw()
			if hit:g.scene_walk.hover_id=""
			return hit
		if not hit or not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return false
	else:return false
	ask(g)
	return true

func draw(v,g) -> void:
	var r:=box(g)
	var pin:Vector2=(g.hero-g.cam)*g.zoom_factor
	v.Voice.callout(v,g,r,pin.x)
	v.center(r.position+Vector2(116,26),LINES[g.testimony.pending],18,v.CREAM,true)
	v.draw_line(r.position+Vector2(224,11),r.position+Vector2(224,31),Color("#ddba716e"),1.)
	var key:=r.position+Vector2(251,21)
	v.draw_circle(key,12.,v.GOLD if hover else Color("#132d2c"),true,-1,true)
	v.draw_arc(key,12.,0.,TAU,40,v.GOLD,1.45,true)
	v.center(key+Vector2(0,5),"Y",16,Color("#132d2c") if hover else v.GOLD,true)
	if hover:v.Hud.underline(v,r.position+Vector2(49,33),126)
