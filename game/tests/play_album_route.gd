extends "res://tests/shuttle_step_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("play-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	var book=g.Samples
	var first:int=book.SEEDS.find("yard_feather")
	tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_RIGHT)
	check(g.focus==first,"page four starts at the chalk ring")
	var list:=["yard_feather","yard_duet","water_stones","swallow_tail","hoop_run","eaves_rain"]
	for n in list.size():
		var id:String=list[n]
		var j=g.jianzi
		check(g.screen=="samples" and book.SEEDS[g.focus]==id and not book.can_replay(g),"enter "+id)
		await capture(id)
		click_book(book.IMAGE.get_center())
		check(g.room=="street" and g.sample_index==first+n and g.save_path==book.slot(chapter_file,first+n),"independent seed "+id)
		if not failures.is_empty():quit(1);return
		await capture(id+"_start")
		match id:
			"yard_feather","yard_duet":
				check(g.screen=="shuttlecock" and j.duet==(n==1),"the right partner")
				var w:Dictionary=j.work(g)
				key(KEY_L,true)
				wait_ring(j,w,30)
				key(KEY_L,false)
				check(w.count==1,"a real kick")
				if j.duet:
					wait_return(w)
					check(w.met==1 and w.leg=="child","mother returns it from her own side")
				tap(KEY_ESCAPE)
			"water_stones":
				check(g.screen=="stone_skip","water surface")
				tap(KEY_ESCAPE)
			"swallow_tail":
				check(g.screen=="talk" and g.kite.held(g),"thread in hand")
				finish_talk()
			"hoop_run":
				check(g.hoop.upright and g.hoop.reachable(g),"push the hoop from here")
			"eaves_rain":
				check(g.screen=="eaves_garden" and g.world.get("tried_eaves",false),"rain garden")
				tap(KEY_ESCAPE)
		check(g.screen=="walk","walk after "+id)
		if not failures.is_empty():quit(1);return
		tap(KEY_ESCAPE)
		pick(book.ALBUM)
		check(g.focus==first+n and g.sample_saves.count(true)==n+1 and book.can_replay(g),"only visited stories light up")
		if n<5:tap(KEY_DOWN)
	while g.focus>first:tap(KEY_UP)
	tap(KEY_R)
	check(g.sample_replay and g.screen=="shuttlecock" and g.jianzi.work(g).count==0,"practice from the start")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE)
	pick(book.CLOSE_REPLAY)
	tap(KEY_E)
	check(not g.sample_replay and g.screen=="shuttlecock" and g.jianzi.work(g).count==1,"the original rally survives replay")
	check(not FileAccess.file_exists(chapter_file),"no main save created")
	g.hush()
	g.writer.poll(true)
	await create_timer(.35).timeout
	cleanup()
	await create_timer(.25).timeout
	print("PLAY_ALBUM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
