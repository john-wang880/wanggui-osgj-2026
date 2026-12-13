extends "res://tests/returned_bite_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("bites-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(g_seed(),chapter_file)==OK,"begin at the family table")
	spawn();tap(KEY_ENTER);choose_at("mother","把爹的碗翻过来")
	var ink=g.renderer.supper_ink
	var saved:int=g.focus
	check(g.screen=="ending" and g.menu_items()[saved]=="坐下夹一筷菜","offer a seat while bowls are empty")
	await capture("supper")
	click_book(ink.GLOW)
	check(ink.clear,"meet under the lamp without words")
	await capture("picture")
	click_book(g.renderer.front_menu_box().get_center())
	check(g.screen=="ending" and not ink.clear and g.focus==saved,"clicking where a menu was only brings it back")
	tap(KEY_X);tap(KEY_ESCAPE)
	check(g.screen=="ending" and not ink.clear and g.focus==saved,"a key returns to the same line")
	tap(KEY_E);tap(KEY_E);tap(KEY_E);tap(KEY_ESCAPE)
	check(g.screen=="ending" and ink.lines(g)[1]=="是笋片。","the first serving is remembered")
	await capture("father")
	pick("坐下夹一筷菜");tap(KEY_1)
	var r=g.returned_bite
	check(g.screen=="returned_bite","father can offer a bite")
	mouse(r.bowl,true);lift_at(r.tip()+Vector2(0,47));mouse(r.bowl,false);flow(.55)
	tap(KEY_E);tap(KEY_ESCAPE)
	check(r.tasted(g,0)!="" and ink.lines(g)[1].contains(r.tasted(g,0)),"show the morsel actually received")
	await capture("both")
	pick("再沿河走走")
	check(g.screen=="walk" and not ink.clear,"walk from the table")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("SUPPER_INK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
