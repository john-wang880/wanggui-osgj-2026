extends "res://tests/pear_bank_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("banks-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");settle()
	var paper=g.minimap
	var p=g.prompts
	walk(Vector2(349,563));settle()
	walk_time(3.9)
	var scenery=g.scene_view
	scenery.sync_room()
	scenery.street_print.capture(scenery.fixtures)
	paper.sync()
	check(p.quiet(g) and paper.bank=="西渡木埠","names move to the small map")
	await frame("quay")
	var lamp:Vector2=g.glance.BUTTON.get_center()
	lift_at(lamp)
	check(p.corner==KEY_X,"name the lamp")
	await frame("lamp")
	click_book(lamp)
	check(g.screen=="scene_glance","lamp opens the scene")
	tap(KEY_ESCAPE)
	var purse:Vector2=g.pocket.BAG_BUTTON.get_center()
	lift_at(purse)
	check(p.corner==KEY_Q,"name the bag")
	await frame("purse")
	click_book(purse)
	check(g.screen=="bag","original purse hit area")
	tap(KEY_Q)
	lift_at(Vector2(350,315))
	walk(Vector2(693,518));settle();walk_time(3.6)
	check(paper.bank=="柳桥" and p.corner==KEY_NONE,"crossing a boundary replaces the printed title")
	await frame("bridge")
	tap(KEY_M);walk_time(.3)
	check(not g.show_minimap and paper.bank.is_empty(),"turning off the map restores the full heading")
	await frame("closed")
	g.guide_from_note("night");walk_time(.4)
	check(not p.quiet(g) and paper.bank=="柳桥" and g.scene_walk.can_follow(g),"track a real destination")
	await frame("home")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("BANK_LABEL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
func lift_at(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at;root.push_input(e,true)
