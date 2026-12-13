extends "res://tests/lamplight_route.gd"

func knot(up:bool)->Vector2:
	return (g.scene_view.shed_net.tie(up)-g.cam)*g.zoom_factor

func finish()->void:
	g._process(.1);g.scene_view.shed_net._process(.48)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("hem-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("into_shed")
	walk(Vector2(707,708));finish()
	var pull=g.scene_walk.hem
	var net=g.scene_view.shed_net
	check(net.position+net.cord(1,1)==net.tie(false),"red tail starts at the visible knot")
	move_ring(knot(false))
	check(g.scene_walk.hover_id=="shed_net","point at the tail")
	await capture("hem")
	mouse(knot(false),true);move_ring(knot(false).lerp(knot(true),.53))
	check(pull.moved and not pull.caught and net.raised_amount>.43 and not g.can_stand(Vector2(766,710)),"preview leaves the original collision")
	await capture("half")
	mouse(knot(false).lerp(knot(true),.53),false);finish()
	check(not pull.net and net.raised_amount==0 and not g.notes.has("shed_line"),"early release slides back")
	mouse(knot(false),true);move_ring(knot(true));tap(KEY_ESCAPE);finish()
	check(g.screen=="walk" and not pull.net and not g.notes.has("shed_line"),"escape cancels even at the post")
	mouse(knot(false),true);move_ring(knot(true))
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);finish()
	check(not pull.net and not g.notes.has("shed_line") and net.raised_amount==0,"losing focus lets go without opening the way")
	mouse(knot(false),true);move_ring(knot(true))
	check(pull.caught and not g.world.get("shed_net_up",false),"post accepts the red knot before committing")
	await capture("post")
	mouse(knot(true),false);finish()
	check(g.world.get("shed_net_up",false) and g.notes.has("shed_line") and net.position+net.cord(1,1)==net.tie(true),"secure the wet mesh")
	await capture("tied")
	walk(Vector2(766,710));finish()
	mouse(knot(true),true);move_ring(knot(false));mouse(knot(false),false);finish()
	check(g.can_stand(g.hero) and net.raised_amount==1,"cannot lower the weights on our feet")
	walk(Vector2(814,710));finish()
	mouse(knot(true),true);move_ring(knot(false))
	await capture("lay")
	mouse(knot(false),false);finish()
	check(not g.world.get("shed_net_up",false) and net.raised_amount==0 and not g.can_stand(Vector2(766,710)),"lowered safely from the far side")
	walk(Vector2(961,719));finish()
	click_book(knot(false));arrive();finish()
	check(g.world.get("shed_net_up",false) and g.hero.x<846,"a distant click still walks over to lift")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.4).timeout
	print("HEM_PULL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
