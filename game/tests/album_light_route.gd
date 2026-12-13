extends "res://tests/quay_creel_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("illuminated-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	var book=g.Samples
	pick("水街片段");walk_time(.28)
	await frame("first")
	var box:Rect2=g.renderer.front_menu_box()
	# Mark both sides without writing simulated saves to disk.
	g.sample_saves.fill(true)
	for i in book.SEEDS.size():
		if book.double_page(i):g.sample_backs[i]=true
	for i in book.SEEDS.size():
		var y:float=box.size.y*(i%book.PAGE_SIZE)
		var row:=box.position+Vector2(45,y+25)
		var corner:Vector2=book.corner(box.position+Vector2(0,y)).get_center()
		check(g.focus==i and book.row_at(g,row,box)==i,"lit number points to the current chapter")
		check(g.renderer.front_row(book.START.get_center())==i,"start opens the current side")
		check(g.renderer.front_row(book.REPLAY.get_center())==-1,"replay takes priority over the painting")
		if i in [4,7,12,20]:await frame("leaf"+str(i))
		if book.double_page(i):
			tap_mark(corner)
			check(book.other(g,i) and g.sample_saves[i] and g.sample_backs[i],"lit back corner turns its own page")
			check(g.renderer.front_row(book.EARLIER.get_center())==-1,"turn before entering")
			if i==3:await frame("saved")
			tap_mark(book.EARLIER.get_center())
			check(not book.other(g,i),"the text turns back")
		tap(KEY_DOWN)
	tap(KEY_UP)
	g.picture.switch(g,true)
	for i in 3:tap(KEY_LEFT)
	check(g.focus==5 and g.picture.compact,"return to the last row of the first page")
	drag_hand(box.position+Vector2(80,3*box.size.y+30))
	check(g.focus==3,"hover still lands on the number in low resolution")
	await frame("small")
	tap_mark(book.EARLIER.get_center())
	tap_mark(book.REPLAY.get_center())
	check(g.sample_replay and g.screen=="quay_fishing","replay the chapter under the other leaf")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("ALBUM_LIGHT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
