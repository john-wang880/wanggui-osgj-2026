extends RefCounted

# Keyboard focus and pointing are separate. Passing the pointer over
# "close" should never change the default action of Enter.
var focus:=KEY_NONE
var hover:=KEY_NONE

func clear()->void:
	focus=KEY_NONE
	hover=KEY_NONE

func hot(code:Key)->bool:
	return code==(hover if hover!=KEY_NONE else focus)

func control(g,e:InputEvent)->bool:
	var motion:=e is InputEventMouseMotion
	var k:=KEY_NONE
	if not motion:
		if not (e is InputEventKey and e.pressed and not e.echo):return false
		k=e.physical_keycode if e.physical_keycode!=KEY_NONE else e.keycode
		if k not in [KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_KP_ENTER]:return false
	if g.source==g.fog_ferry.ID and g.speaker=="周伯":return false
	var v=g.renderer
	var card:Rect2=v.speech_rect()
	if not card.has_area():return false
	if motion:
		var at:Vector2=v.make_input_local(e).position
		var next:Key=v.Voice.key_at(v,g,card,at,KEY_NONE) if card.has_point(at) else v.Voice.quay_key(g,card,at)
		if hover!=next or focus!=KEY_NONE:
			focus=KEY_NONE
			hover=next
			v.queue_redraw()
		return true
	var keys:Array[Key]=[]
	for item in v.Voice.buttons(v,g,card):keys.append(item.code)
	if k in [KEY_ENTER,KEY_KP_ENTER]:
		g.dialogue_key(focus if keys.has(focus) else KEY_E)
	else:
		var current:=keys.find(focus if keys.has(focus) else KEY_E)
		focus=keys[posmod(current+(-1 if k==KEY_LEFT else 1),keys.size())]
		hover=KEY_NONE
	v.queue_redraw()
	return true
