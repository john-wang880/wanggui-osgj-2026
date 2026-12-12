extends "res://tests/bowl_setting_route.gd"

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	for attempt in 2:
		chapter_file=dest.path_join("offer-%d-%d.cfg"%[attempt,Time.get_ticks_usec()])
		spawn()
		tap(KEY_ENTER)
		g._process(.55)
		var map=g.minimap
		var b=g.bowl_setting
		var card:Vector2=b.First.tag(g).get_center()
		var seat:Vector2=eye(b.PLACE_FACE.get_center())
		check(map.first_fold and map.pointer.visible and map.pointer.position==map.fold.COMPASS and not map.cached_open and g.show_minimap,"first room keeps the location on a folded map")
		if attempt==0:
			await capture("opening")
			click_book(map.position+map.fold.FIRST.get_center())
			check(map.expanded and map.fold.latched,"tap the place name")
			click_book(card)
			check(not map.expanded and not b.drag_from_room and not g.scene_walk.destination.is_finite(),"clicking away folds the map without operating the bowl")
			g._process(.05)
			tap(KEY_M)
			g._process(.05)
			check(not g.show_minimap and not map.first_fold,"map preference can still be hidden")
			tap(KEY_M)
			g._process(.05)
			check(g.show_minimap and map.first_fold,"restore location label")
			lift_at(card)
			check(g.scene_walk.hover_id=="rice_bench","pointing at the text lights the same bowl")
			await capture("hint")
			mouse(card,true)
			lift_at(seat)
			check(b.dragging_bowl(),"lift from the word mark")
			await capture("hand")
			mouse(seat,false)
		else:
			click_book(card)
		check(g.scene_walk.spot_id=="rice_bench" and g.Map.Supper.where(g.world)=="bench","the journey begins at the bench")
		arrive()
		check(g.screen=="bowl_setting" and g.Map.Supper.where(g.world)=="hand","the same bowl reaches the table")
		tap(KEY_ESCAPE)
		g._process(.25)
		check(not map.first_fold and map.cached_open,"walking restores full map")
		await capture("table")
		g.hush()
		g.writer.poll(true)
		await create_timer(.25).timeout
		cleanup()
		await create_timer(.3).timeout
	print("FIRST_BOWL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
