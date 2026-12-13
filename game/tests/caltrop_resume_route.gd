extends "res://tests/caltrop_leaf_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("resume-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	use("chestnut_yoke");tap(KEY_D);tap(KEY_D);tap(KEY_T);walk_time(.33)
	tap(KEY_E);walk_time(.23)
	check(g.screen=="walk" and g.room=="home" and not g.scene_walk.taking_yoke,"stop by the door")
	await frame("rest")
	tap(KEY_T)
	check(g.scene_walk.taking_yoke and g.scene_walk.spot_id=="exit","head out again without having to unload")
	if failures.is_empty():
		for i in 180:
			if g.room=="street":break
			walk_time(.025)
		walk_time(.23)
		tap(KEY_T);walk_time(.13)
		check(g.room=="street" and not g.scene_walk.taking_yoke and not g.chestnuts.at_quay(g),"stop on the near side of the street")
		await frame("street")
		await reenter();g.set_process(false);walk_time(.3)
		var y=g.chestnuts
		check(y.road_label(g)=="沿石路去西渡","continue from a saved rest on the same bank")
		click_book(y.AGAIN.get_center());walk_time(.15)
		check(g.scene_walk.taking_yoke and y.road_label(g)=="先停下","the walking button can stop the trip too")
		await frame("going")
		click_book(y.AGAIN.get_center())
		check(not g.scene_walk.taking_yoke and g.screen=="walk","take a second break")
		click_book(y.AGAIN.get_center())
		for i in 220:
			if not g.scene_walk.taking_yoke:break
			walk_time(.025)
		walk_time(.32)
		check(y.at_quay(g) and not caltrops().has("loose") and y.road_label(g).is_empty(),"the delivery action stands alone at the bank")
		await frame("ready")
		tap(KEY_T)
		check(caltrops().state=="carried" and not g.scene_walk.taking_yoke,"the road shortcut cannot hand over the fruit")
		tap(KEY_J);finish_talk()
		check(caltrops().received==8 and y.road_label(g).is_empty(),"still need J to give the full load")
	await release_game()
	print("CALTROP_RESUME ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
