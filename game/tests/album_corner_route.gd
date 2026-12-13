extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("corner-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	var book=g.Samples
	pick("水街片段");g._process(.2)
	var box:Rect2=g.renderer.front_menu_box()
	var icon:Vector2=book.corner(box.position+Vector2(0,4*box.size.y)).get_center()
	click_book(icon)
	check(g.focus==4 and g.screen=="samples" and book.other(g,4) and not book.can_replay(g),"click a corner on another row")
	await frame("side")
	tap(KEY_RIGHT);tap(KEY_RIGHT)
	click_book(icon)
	var id:int=g.focus
	check(id==16 and book.other(g,id) and book.title(g,id)=="桥上两个人","open the bridge leaf")
	await frame("new")
	click_book(box.get_center()+Vector2(0,4*box.size.y))
	check(g.wayslip.prints.bridge.active,"the row itself still launches")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick(book.ALBUM)
	check(g.focus==id and book.can_replay(g) and not g.sample_backs[id],"the new save lights the row")
	await frame("lit")
	click_book(icon)
	check(not book.can_replay(g) and g.sample_backs[id],"switch the wick to the little sheet")
	await frame("corner")
	tap(KEY_ESCAPE);pick("水街片段")
	check(not book.other(g,id) and g.sample_backs[id] and not g.sample_saves[id],"fresh browse remembers a hidden save")
	tap(KEY_RIGHT);tap(KEY_RIGHT)
	click_book(icon)
	check(book.can_replay(g) and g.focus==id and not g.sample_backs[id],"find it without entering the other story")
	tap(KEY_F)
	check(g.sample_backs[id] and not book.can_replay(g),"keyboard and pointer agree")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("ALBUM_CORNER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
