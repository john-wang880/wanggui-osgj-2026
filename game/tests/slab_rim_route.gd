extends "res://tests/slab_steps_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("rim-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");g._process(.2)
	tap(KEY_DOWN);tap(KEY_F);tap(KEY_E);tap(KEY_D);tap(KEY_E);tap(KEY_E)
	var button:Vector2=g.prompts.song_button(g.renderer).box.get_center()
	click_book(button)
	check(not g.scene_walk.destination.is_finite(),"resting button cannot walk across the street")
	for i in 5:
		var t:=Song.Seams.time_at(i)
		until(t-.34)
		var p:Vector2=(Song.Seams.JOINTS[i]-g.cam)*g.zoom_factor
		check(g.prompts.hit(g.renderer,g,p)==KEY_SPACE and Song.aim(g,p+Vector2(21,10),i),"tap on the water "+str(i))
		check(not Song.aim(g,p+Vector2(0,30),i),"another joint stays free")
		if i in [0,1,3]:await frame("water"+str(i))
		click_book(p+Vector2(-12,-6))
		until(t+.34)
		check(Song.count(int(g.world.get(Song.STEPS,0)))==i+1,"hear "+str(i))
		if not failures.is_empty():break
	check(g.world.get(Song.SONG,0)==31,"five world taps")
	until(g.Channel.MOUTH_TIME+.17)
	check(g.notes.has("float_mouth") and Song.cue(g)==Song.OFF,"leave the stones")
	await frame("finish")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("SLAB_RIM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
