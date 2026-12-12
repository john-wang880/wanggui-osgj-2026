extends "res://tests/hand_to_person_route.gd"

func wheel(at: Vector2, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.position = g.renderer.get_global_transform_with_canvas() * at
	event.button_index = button
	event.pressed = true
	root.push_input(event, true)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("focus-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	approach("mother")
	tap(KEY_E)
	var talk = g.Conversation
	var panel: Rect2 = talk.box(g, talk.partner(g))
	var first: Vector2 = talk.row_box(panel, 0).get_center()
	var third: Vector2 = talk.row_box(panel, 2).get_center()
	var visible: Array = g.talk_lists[0]
	check(visible.size() > talk.ROWS, "a long kitchen conversation")
	lift_at(third)
	check(g.focus == visible[2] and talk.first_row(g) == 0, "mouse points at the spoken row")
	wheel(third, MOUSE_BUTTON_WHEEL_DOWN)
	check(talk.first_row(g) == 1 and g.focus == visible[3], "scroll immediately by one, keeping focus beneath the pointer")
	lift_at(first)
	check(talk.first_row(g) == 1 and g.focus == visible[1], "hover does not snap the list back to the first question")
	tap(KEY_PAGEDOWN)
	check(g.focus == visible[1 + talk.ROWS] and talk.first_row(g) == 2, "next six choices on the keyboard")
	tap(KEY_PAGEUP)
	check(g.focus == visible[1] and talk.first_row(g) == 1, "return to the same question")
	wheel(first, MOUSE_BUTTON_WHEEL_UP)
	check(g.focus == visible[0] and talk.first_row(g) == 0, "mouse scroll can return to first row")
	tap(KEY_UP)
	check(talk.first_row(g) == visible.size() - talk.ROWS, "wrap reveals the last page")
	# The last row remains under the pointer on a boundary scroll.
	var last: Vector2 = talk.row_box(panel, talk.ROWS - 1).get_center()
	lift_at(last)
	wheel(last, MOUSE_BUTTON_WHEEL_DOWN)
	check(g.focus == g.options.size(), "goodbye stays reachable on the last page")
	tap(KEY_RIGHT)
	check(g.talk_group == 1 and talk.first_row(g) == 0, "changing groups keeps the selected row in view")
	click_book(talk.row_box(talk.box(g, talk.partner(g)), 0).get_center())
	check(g.screen == "talk" and g.speaker == "阿芸", "the drawn question and clicked question agree")
	finish_talk()
	tap(KEY_E)
	check(g.talk_group == 0 and talk.first_row(g) == 0 and talk.asked(g, g.focus), "heard marks survive reopening")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("CONVERSATION_FOCUS ", JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
