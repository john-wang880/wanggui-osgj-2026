extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("jar-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");settle()
	var dip=g.wayslip.prints.pear
	var slip=g.wayslip
	var notes:Array=g.notes.duplicate()
	check(g.can_stand(dip.FOOT),"can stand beside the jar")
	check(not slip.has_paper(g),"plain first walk")
	check(g.scene_walk.target_at(g,dip.LIP)==dip.JAR,"tap the painted rim")
	walk(Vector2(349,563));settle()
	g.age=2.39;g.scene_view.effects.queue_redraw()
	var jar:Vector2=(dip.LIP-g.cam)*g.zoom_factor
	check(Rect2(0,0,960,540).has_point(jar),"see the whole jar from the road")
	await frame("fall")
	var hand:=InputEventMouseMotion.new()
	hand.position=g.renderer.get_global_transform_with_canvas()*jar
	root.push_input(hand,true)
	check(g.scene_walk.hover_id==dip.JAR,"flower responds like the other landmarks")
	await frame("rim")
	click_book(jar);arrive();walk_time(.36)
	check(g.screen=="pear_bank" and dip.active and not g.scene_view.visible,"the street gives way to a memory")
	check(g.hero.distance_to(dip.FOOT)<78.,"walk within reach before entering")
	await frame("water")
	click_book(dip.BACK.get_center());walk_time(.25)
	check(g.screen=="walk" and g.scene_view.visible and not dip.active,"one tap back to the street")
	check(not slip.has_paper(g) and g.notes==notes,"no invented progress")
	approach(dip.JAR)
	g.age=3.86;g.scene_view.effects.queue_redraw()
	await frame("jar")
	tap(KEY_E)
	check(dip.active and g.screen=="pear_bank","keyboard entry")
	tap(KEY_ESCAPE)
	slip.take(g,"west")
	walk_time(.86)
	var stage_:int=slip.stage(g,"west")
	approach(dip.JAR);tap(KEY_E)
	check(g.screen=="pear_bank" and dip.active,"the same memory when carrying the drawing")
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and slip.opened(g) and slip.stage(g,"west")==stage_,"do not bypass the drawing")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PEAR_BANK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
