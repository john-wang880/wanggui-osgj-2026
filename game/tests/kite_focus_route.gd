extends "res://tests/kite_drag_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wind-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");pick("放飞纸燕");settle()
	var k=g.kite
	var map=g.minimap
	check(g.screen=="walk" and map.visible and g.show_minimap,"map on the bridge")
	var at:Vector2=k.on_screen(g)
	mouse(at,true);walk_time(.15)
	check(k.steering() and k.knot()==0 and not map.visible and g.show_minimap,"no saved map change")
	await frame("hand")
	lead(at+Vector2(125,-97));walk_time(.68)
	check(k.knot()>61 and k.knot()<91 and not map.visible,"knot follows the reel")
	await frame("line")
	walk_time(.68)
	check(g.notes.has("kite_span") and g.notice==k.SIGHT and not map.visible,"notice in the open view")
	await frame("open")
	walk_time(.39)
	check(not k.changed_grip(),"full reel idle")
	mouse(at,false);walk_time(.3)
	check(not k.steering() and map.visible and g.show_minimap,"raise the map on release")
	await frame("release")
	at=k.on_screen(g);mouse(at,true);lead(at+Vector2(-120,80));walk_time(.3)
	check(k.knot()<144 and not map.visible,"reel back west")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);walk_time(.24)
	check(not k.steering() and map.visible,"restore after losing focus")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	g.show_minimap=false
	at=k.on_screen(g);mouse(at,true);walk_time(.14)
	check(k.steering() and not map.visible,"grip with player map off")
	mouse(at,false);walk_time(.2)
	check(not g.show_minimap and not map.cached_open,"keep player map off")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("KITE_FOCUS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
