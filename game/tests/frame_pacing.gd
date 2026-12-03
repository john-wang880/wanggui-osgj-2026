extends "res://tests/route.gd"

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("display-%d.cfg"%Time.get_ticks_usec())
	spawn()
	check(g.sync_to_display==g.DEFAULT_DISPLAY_SYNC,"fresh slot uses the default frame pacing")
	tap(KEY_ENTER)
	var at:Vector2=g.hero
	var previous:bool=g.sync_to_display
	tap(KEY_ESCAPE)
	for i in 4:tap(KEY_S)
	tap(KEY_E)
	check(g.screen=="pause" and g.sync_to_display!=previous,"pause toggles frame pacing without moving")
	g.writer.poll(true)
	cleanup()
	await create_timer(.15).timeout
	spawn()
	check(g.sync_to_display!=previous,"saved frame mode loaded from the real slot")
	tap(KEY_ENTER)
	check(g.hero==at,"frame choice preserves the saved position")
	tap(KEY_ESCAPE)
	for i in 4:tap(KEY_S)
	tap(KEY_E)
	check(g.sync_to_display==previous,"restore initial frame mode")
	g.writer.poll(true)
	cleanup()
	await create_timer(.20).timeout
	print("FRAME_PACING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
