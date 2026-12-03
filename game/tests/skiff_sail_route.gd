extends "res://tests/river_skiff_route.gd"

func start_boat()->void:
	approach("river_skiff");tap(KEY_E)
	check(g.screen=="river_skiff","board the borrowed skiff")

func set_wide()->void:
	var r:Rect2=g.skiff.sail.SHEET
	mouse(r.position+Vector2(20,18),true);mouse(r.end-Vector2(13,18),false)
	check(g.skiff.sail.sheet>76,"slide the sheet out at the actual rope")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("dye-sail-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	tap(KEY_F);check(not g.skiff.sail.raised,"a skiff without a sail has only oars")
	paddle_to(g.skiff.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	check(g.world.get("skiff_sail",false) and not g.notes.has("skiff_swallow"),"Xiaoman lends cloth before hearing any proof")
	start_boat();tap(KEY_F)
	click_book(g.skiff.BERTHS[2]);glide(.9)
	var flat:float=g.skiff.sail.fullness(g.skiff)
	set_wide();glide(.65)
	check(flat<.35 and g.skiff.sail.fullness(g.skiff)>.6,"the downwind sail fills when the sheet is eased")
	tap(KEY_F);key(KEY_UP,true);glide(.3);key(KEY_UP,false)
	click_book(g.skiff.BERTHS[2]);glide(11);tap(KEY_E)
	check(g.room=="marsh" and not g.world.get("wind_to_reeds",false),"rowing part of a trial still reaches the shelter without claiming a wind-only run")
	start_boat();paddle_to(g.skiff.BERTHS[1]);tap(KEY_E)
	start_boat();click_book(g.skiff.sail.TOGGLE.get_center());set_wide()
	click_book(g.skiff.BERTHS[2]);glide(1.09)
	await capture("一角靛蓝兜住风")
	var at:Vector2=g.skiff.pos
	var distance:float=g.skiff.sail.distance
	check(distance>55 and g.skiff.sail.clean_leg and g.skiff.sail.raised,"wind alone drives the hull")
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();spawn();tap(KEY_ENTER)
	check(g.skiff.sail.raised and g.skiff.sail.sheet>76 and g.skiff.sail.clean_leg and g.skiff.sail.distance>=distance-.1 and g.skiff.pos.distance_to(at)<1,"save keeps sail, trim and uninterrupted sea trial")
	paddle_to(g.skiff.BERTHS[2]);click_book(g.skiff.LAND.get_center())
	check(g.room=="marsh" and g.world.get("wind_to_reeds",false) and not g.notes.has("skiff_swallow"),"a complete wind-only crossing supplies the observation")
	start_boat();tap(KEY_F);set_wide();click_book(g.skiff.BERTHS[1]);glide(1.5)
	check(g.skiff.sail.from_bow(g.skiff)<32 and g.skiff.sail.fullness(g.skiff)<.1,"the sail cannot drive directly into the prevailing wind")
	tap(KEY_F);paddle_to(g.skiff.BERTHS[1]);tap(KEY_E)
	choose_at("xiaoman","告诉小满，风把船送到了芦湾")
	check(g.notes.count("skiff_swallow")==1 and g.Notebook.text_for(g,"skiff_swallow").contains("白线"),"the sailmaker sews her bird only after the actual round trip")
	start_boat();tap(KEY_F);set_wide();click_book(g.skiff.BERTHS[2]);glide(.8)
	await capture("小满补的白燕")
	g.hush();g.writer.poll(true);await create_timer(.28).timeout;cleanup();await create_timer(.3).timeout
	print("SKIFF_SAIL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
