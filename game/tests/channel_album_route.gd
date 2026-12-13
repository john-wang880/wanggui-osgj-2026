extends "res://tests/slab_steps_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("seams-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	var book=g.Samples
	pick("水街片段");g._process(.2)
	tap(KEY_DOWN);tap(KEY_F)
	check(g.focus==1 and book.other(g,1) and book.title(g,1)=="鞋底下的曲子","turn the tea leaf")
	await frame("page")
	click_book(book.IMAGE.get_center())
	check(g.screen=="float_knot" and g.sample_index==1 and not g.sample_replay,"open at the ribbon")
	await frame("knot")
	tap(KEY_D);tap(KEY_E);tap(KEY_E)
	check(Song.chasing(g),"start on the north course")
	for i in 5:
		until(Song.Seams.time_at(i)-.25)
		tap(KEY_SPACE);walk_time(.61)
		if i==2:
			tap(KEY_TAB)
			check(g.current_note()==Song.NOTE,"hear the third note")
			await frame("page3")
			tap(KEY_TAB)
	await frame("song")
	check(g.world.get(Song.SONG,0)==31,"earn all five blossoms")
	tap(KEY_ESCAPE);pick(book.ALBUM)
	check(book.can_replay(g) and g.focus==1,"return to the north inlet")
	tap(KEY_F)
	check(not book.can_replay(g) and not book.other(g,1),"tea prints have their own slot")
	tap(KEY_F);tap(KEY_R)
	check(g.sample_replay and g.screen=="float_knot" and not g.notes.has(Song.NOTE),"start again on a clean sheet")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick(book.CLOSE_REPLAY)
	tap(KEY_E)
	check(g.screen=="walk" and g.world.get(Song.SONG,0)==31 and g.notes.has(Song.NOTE),"reopen the saved tune")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CHANNEL_ALBUM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
