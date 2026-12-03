extends "res://tests/tide_window_route.gd"

func drag_item(a:Vector2,b:Vector2)->void:
	pointer(a,true,true);pointer(b,false,true);pointer(b,true,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("cat-stool-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	approach("perch")
	click_book((g.Wharf.PERCH-Vector2(0,15)-g.cam)*g.zoom_factor)
	var cats=g.cat_stool
	check(g.screen=="cat_stool","open the net shed by approaching the real cat")
	tap(KEY_TAB);tap(KEY_LEFT);tap(KEY_E)
	check(not g.world.has("stool_at") and cats.feedback.contains("卡在"),"the basket traps a stool leg")
	var grip:=Vector2(0,-26)
	drag_item(cats.basket+grip,cats.basket+grip+Vector2(-110,0))
	check(not g.world.get("basket_aside",false),"a wet landing is rejected")
	drag_item(cats.basket+grip,cats.on_stones(g.Wharf.BASKET_DRY)+grip)
	check(g.world.get("basket_aside",false) and cats.selected=="stool","move the rope basket onto its woven mat")
	await capture("绳篓底下的四处磨痕")
	drag_item(cats.stool+grip,cats.on_stones(g.Wharf.FAR_STOOL)+grip)
	check(g.world.get("stool_at")=="far" and not g.world.get("cat_home",false),"the far side is a possible but insufficient landing")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);pick("存档并回标题");tap(KEY_ENTER)
	choose_at("perch","蹲下给橘子挪地方")
	check(cats.stool==cats.on_stones(g.Wharf.FAR_STOOL),"real furniture positions survive a reload")
	for i in 8:tap(KEY_RIGHT)
	tap(KEY_E)
	check(g.world.get("stool_at")=="marks" and not g.world.get("cat_home",false),"keyboard places the stool on its worn patches")
	tap(KEY_ESCAPE);walk(Vector2(237,531))
	check(g.world.get("cat_home",false) and g.can_stand(Vector2(103,459)),"stepping back lets the cat jump and opens the alley")
	choose_at("net_pass","穿过网棚小路")
	check(g.room=="market","the shortcut is usable after arranging props by hand")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("CAT_STOOL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
