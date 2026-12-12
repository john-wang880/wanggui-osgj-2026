extends "res://tests/ferry_chapters_route.gd"

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("book-%d.cfg"%Time.get_ticks_usec())
	spawn()
	var book = g.Samples
	var cache = preload("res://painting_cache.gd")
	check(not cache.plates.has(book.PLATES), "no album art before opening the book")
	pick("水街片段")
	check(g.sample_saves.size() == book.SEEDS.size() and not g.sample_saves.has(true), "no false lights")
	for i in book.SEEDS.size():
		var chapter: Array = book.CHAPTERS[book.SEEDS[i]]
		var cover = cache.fetch(chapter[2])
		check(cover != null, "cover loads: " + book.SEEDS[i])
		if cover and chapter[3] >= 0:
			check(cover.get_width() == 1200 and cover.get_height() >= (floori(chapter[3]/2.0)+1)*345, "valid crop")
		var rows = g.renderer.Voice.spoken_rows(g.renderer, chapter[1], "",354.,17)
		check(rows.size() <= 3 and "".join(rows) == chapter[1], "all lines visible: " + book.SEEDS[i])
		for row in rows:
			check(not row.left(1) in "。，！？、", "punctuation remains with its sentence: " + book.SEEDS[i])
		check(g.renderer.front_row(book.IMAGE.get_center()) == i, "preview belongs to current chapter")
		tap(KEY_DOWN)
	check(g.renderer.front_row(book.IMAGE.get_center()) == -1, "no launch when leaving")
	tap(KEY_DOWN)
	tap(KEY_DOWN)
	click(book.IMAGE.get_center())
	check(g.room == "tea" and g.save_path == book.slot(chapter_file,1), "launch from the picture")
	back_to_title()
	pick("水街片段")
	check(g.sample_saves[1] and g.sample_saves.count(true) == 1, "only the visited fragment is lit")
	tap(KEY_DOWN)
	await capture("saved")
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	check(g.focus == 13,"last page retains row")
	click(book.BACK.get_center())
	check(g.screen == "title" and not FileAccess.file_exists(chapter_file), "return from the last spread")
	pick("水街片段")
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	click(book.BACK.get_center())
	check(g.screen == "title", "return from the middle spread")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("ALBUM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
