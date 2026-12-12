extends "res://tests/hand_to_person_route.gd"

func press_label(key_: Key) -> void:
	# Let the camera catch up after a long simulated walk in headless runs.
	g._process(.5)
	var v = g.renderer
	var card: Rect2 = v.speech_rect()
	var point := Vector2.INF
	check(card.has_area() and Rect2(0, 0, 960, 540).encloses(card), "speech stays in the viewport")
	if not card.has_area(): return
	var last := Rect2()
	for action in v.Voice.buttons(v, g, card):
		var r: Rect2 = action.box
		check(card.encloses(r) and not last.intersects(r), "each caption has a distinct hit region")
		if action.code == key_: point = r.get_center()
		last = r
	check(point.is_finite(), "action is on screen " + str(key_))
	if point.is_finite(): click_book(point)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("dialogue-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	question_at("mother", "问爹几时离的家")
	var text: String = g.lines[0]
	var rows: PackedStringArray = g.renderer.Voice.spoken_rows(g.renderer, text, g.stub.PHRASE)
	check(rows.size() == 2 and rows[1].length() > 4 and "".join(rows) == text, "no one-character orphan in the opening answer")
	await capture("first")
	press_label(KEY_F)
	check(g.stub.phrase(g) == g.stub.CORNER, "pressing the follow-up asks Ma instead of skipping")
	await capture("reply")
	press_label(KEY_ESCAPE)
	check(g.screen == "walk" and g.lines.is_empty(), "clicking close dismisses both lines")
	question_at("mother", "问爹几时离的家")
	press_label(KEY_F)
	press_label(KEY_F)
	arrive()
	check(g.screen == "ticket_corner", "follow the label all the way to the table")
	tap(KEY_ESCAPE)
	use("exit")
	question_at("boatwoman", "问起西渡的木托")
	await capture("ferry")
	var size_: int = g.lines.size()
	press_label(KEY_E)
	check(g.lines.size() == size_ - 1, "the continue button advances only once")
	finish_talk()
	use("tea")
	question_at("teaman", "问桥东的响声")
	await capture("knock")
	press_label(KEY_F)
	check(g.screen == "window_knock", "the same button opens another speaker's actual clue")
	g.hush()
	g.writer.poll(true)
	await create_timer(.24).timeout
	cleanup()
	await create_timer(.24).timeout
	print("VOICE ", JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
