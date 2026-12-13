extends "res://tests/slab_steps_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("song-page-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");g._process(.2)
	tap(KEY_DOWN);tap(KEY_F);tap(KEY_E);tap(KEY_D);tap(KEY_E);tap(KEY_E)
	var music=g.journal_leaf.music
	tap(KEY_TAB)
	check(not music.linked(g),"no spoilers before a tune")
	tap(KEY_TAB)
	for i in 5:
		until(Song.Seams.time_at(i)-.29)
		tap(KEY_SPACE);walk_time(.64)
	until(g.Channel.MOUTH_TIME+.34)
	tap(KEY_TAB)
	var left:float=g.float_left
	var origin:String=g.current_note()
	check(music.linked(g) and origin in ["water","float_mouth"],"natural opening page after the chase")
	await frame("paper")
	click_book(music.STRIP.end-Vector2(20,19))
	check(music.entry(g) and music.lit==0 and music.can_return(g),"tap last little flower to follow the run")
	await frame("sound")
	tap(KEY_4);tap(KEY_B)
	check(g.current_note()==origin and music.lit==-1 and music.source=="","free play and back")
	tap(KEY_L);walk_time(5.7)
	click_book(music.BACK.get_center())
	check(g.current_note()==origin and is_equal_approx(g.float_left,left),"one tap after the music")
	tap(KEY_H);tap(KEY_L)
	check(g.reading_hint and not music.linked(g) and music.age<0,"do not jump from hints")
	tap(KEY_R);tap(KEY_L);tap(KEY_S)
	check(music.source=="" and music.age<0,"forget link on manual navigation")
	for name_ in music.CHANNEL_PAGES:
		if not g.notes.has(name_):g.notes.append(name_)
		g.note_scroll=g.notes.size()-1-g.notes.find(name_)
		check(music.linked(g),str(name_))
		for item in g.journal_leaf.actions(g):
			if item.key!=KEY_L:check(not item.box.intersects(music.STRIP),"no clashing controls "+name_)
	g.world[Song.SONG]=21
	g.journal_leaf.hover=music.STRIP
	await frame("gaps")
	tap(KEY_L);tap(KEY_TAB)
	g.open_book()
	check(not music.can_return(g) and music.source=="" and music.age<0,"no stale link on reopening")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("SINGING_PAGE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
