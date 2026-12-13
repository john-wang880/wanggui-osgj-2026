extends "res://tests/slab_steps_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tempo-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");g._process(.2)
	tap(KEY_DOWN);tap(KEY_F);tap(KEY_E);tap(KEY_D);tap(KEY_E);tap(KEY_E)
	for i in [0,1,3,4]:
		until(Song.Seams.time_at(i)-.28 if i%2==0 else Song.Seams.time_at(i)+.04)
		tap(KEY_SPACE);walk_time(.61)
	check(g.world.get(Song.SONG,0)==27,"leave a space between the flowers")
	tap(KEY_ESCAPE);pick(g.Samples.ALBUM);tap(KEY_E)
	var old:float=g.float_left
	var music=g.journal_leaf.music
	tap(KEY_TAB)
	if g.current_note()!=Song.NOTE:tap(KEY_S)
	check(music.entry(g),"open the page")
	await frame("rest")
	click_book(music.HEAR.get_center())
	if music.score.size()==4:
		var times:Array=g.world[Song.TEMPO]
		check(is_equal_approx(music.score[1][0],times[1]-times[0]),"remember the player's interval")
		check(music.lit==0 and music.score[2][0]-music.score[1][0]>1.55,"keep the missed beat silent")
		walk_time(music.score[1][0]+.1)
		check(music.lit==1,"light the second blossom")
		await frame("glow")
		walk_time(.76)
		check(music.lit==-1 and music.next==2,"rest on the third")
	else:check(false,"score survives loading")
	click_book(music.box(2).get_center())
	check(music.lit==2 and music.age<0. and g.world.get(Song.SONG,0)==27,"free strike preserves the run")
	tap(KEY_5)
	check(music.lit==4 and is_equal_approx(g.skipping.bells.sound.pitch_scale,Song.SCALE[4]),"free keyboard")
	await frame("hand")
	tap(KEY_L);walk_time(.2);tap(KEY_S)
	check(music.age<0 and music.lit<0 and g.current_note()!=Song.NOTE,"another leaf stops playing")
	tap(KEY_W);tap(KEY_L)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(music.age<0 and music.lit<0,"silence on losing focus")
	g.world.erase(Song.TEMPO)
	tap(KEY_L)
	check(music.score.size()==4,"earlier saves use the water clock")
	walk_time(5.8)
	check(music.age<0 and music.lit<0 and is_equal_approx(old,g.float_left),"reading does not move the red cloth")
	tap(KEY_TAB)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("JOURNAL_SONG ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
