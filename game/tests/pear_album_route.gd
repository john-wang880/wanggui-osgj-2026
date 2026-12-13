extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("spring-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	var book=g.Samples
	var id:int=book.SEEDS.find("egret_race")
	pick("水街片段");g._process(.2)
	tap(KEY_RIGHT);tap(KEY_RIGHT)
	var box:Rect2=g.renderer.front_menu_box()
	var icon:Vector2=book.corner(box.position+Vector2(0,5*box.size.y)).get_center()
	click_book(icon)
	check(g.focus==id and book.other(g,id) and book.title(g,id)=="一瓢春天","turn the last row")
	check(book.seed_path(id)==book.seed_path(id,true) and book.slot(chapter_file,id)!=book.slot(chapter_file,id,true),"same shore, independent slots")
	await frame("page")
	click_book(book.IMAGE.get_center())
	var dip=g.wayslip.prints.pear
	check(dip.active and g.wayslip.prints.leaf==1 and not g.egret_run.active(),"open the flower, not the race")
	walk_time(1.5)
	await frame("fall")
	for xpos in [313,708,486]:
		click_book(Vector2(xpos,215))
		walk_time(2.38 if xpos==313 else 3.52)
	check(dip.finished(),"catch three from the album")
	await frame("spring")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick(book.ALBUM)
	check(g.focus==id and book.can_replay(g) and book.other(g,id),"save the visit at the flower seal")
	tap(KEY_F)
	check(not book.can_replay(g),"race has its own empty save")
	tap(KEY_F);tap(KEY_R)
	check(g.sample_replay and dip.active and dip.caught==0,"try a new scoop")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick(book.CLOSE_REPLAY)
	tap(KEY_E)
	check(g.screen=="walk" and not g.egret_run.active(),"continue where the player left, away from the memory")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEAR_ALBUM ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
