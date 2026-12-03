extends "res://tests/west_pointer_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("reed-hide-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit");use("south_w");use("reed_e")
	choose_at("blind","看看棚下的苇丛");g._process(9)
	check(not g.notes.has("egret"),"a distant glimpse is not a recorded sighting")
	approach("blind");g._process(.5);point_world(Vector2(1402,395))
	check(g.screen=="reed_hide","painted shelter opens its actual view")
	if g.screen=="reed_hide":
		var h=g.reed_hide
		g._process(42);check(not g.notes.has("egret"),"waiting alone cannot finish either observation")
		click_book(h.BANKS[1]);click_book(h.camera()*Vector2(h.BANKS[1]))
		check(h.close_up and h.phase==h.Phase.FEEDING and not g.world.has("egret_follow"),"quiet log stays a quiet log")
		click_book(h.BACK.get_center())
		click_book(h.BANKS[0])
		await capture("芦花下点水的尖嘴")
		click_book(h.camera()*(Vector2(h.BANKS[0])-Vector2(3,12)))
		g._process(.8);check(h.phase==h.Phase.FLYING and not g.notes.has("egret"),"looking lifts the bird, still without a landing")
		await capture("一道白影飞过整片水面")
		click_book(h.EXIT.get_center());g.writer.poll(true);g.hush()
		await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout;spawn();row("续上次的脚步")
		point_world(Vector2(1402,395));h=g.reed_hide
		check(h.phase==h.Phase.LANDED and not g.notes.has("egret"),"the bird stays on its new bank after reopening the game")
		click_book(h.BANKS[0]);click_book(h.camera()*Vector2(h.BANKS[0]))
		check(not g.notes.has("egret"),"the abandoned feeding place is empty")
		click_book(h.BACK.get_center());click_book(h.BANKS[2]);click_book(h.camera()*(Vector2(h.BANKS[2])-Vector2(0,31)))
		await capture("青石边收起的翅膀")
		check(g.notes.has("egret") and not g.world.has("egret_follow") and "青石边" in g.Notebook.text_for(g,"egret"),"record the bank actually witnessed")
		click_book(h.BACK.get_center());point_world(Vector2(1402,395));check(h.origin==2 and g.notes.count("egret")==1,"return visit starts on the bank where she last perched")
		tap(KEY_ESCAPE)
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("REED_HIDE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
