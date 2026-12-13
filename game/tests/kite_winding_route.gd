extends "res://tests/kite_focus_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wind-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("放飞纸燕");settle();walk_time(.65)
	var k=g.kite
	var map=g.minimap
	var base:Vector2=g.hero
	var hidden:=[]
	await frame("idle")
	mouse(k.PAY.get_center(),true);walk_time(.48)
	hidden.append(not map.visible)
	await frame("pay")
	mouse(k.PAY.get_center(),false);walk_time(.28)
	check(map.visible and g.show_minimap,"let go of winding without changing map preference")
	await frame("pause")
	mouse(Vector2(483,478),true);walk_time(.74)
	hidden.append(not map.visible)
	await frame("tied")
	lead(Vector2(880,46));walk_time(.25);mouse(Vector2(880,46),false);walk_time(.12)
	check(map.visible and not map.expanded and g.hero==base and not k.mouse_hold,"release above the hidden map")
	mouse(k.REEL_IN.get_center(),true);walk_time(.38)
	hidden.append(not map.visible)
	await frame("reel")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);walk_time(.14)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);walk_time(.14)
	mouse(k.REEL_IN.get_center(),false)
	check(map.visible and not k.mouse_hold and k.winding==0 and g.show_minimap,"lost focus lets the map return")
	key(KEY_SPACE,true);walk_time(.43)
	hidden.append(not map.visible)
	await frame("key")
	mouse(Vector2(880,46),true);mouse(Vector2(880,46),false)
	check(not map.expanded and g.hero==base and k.winding==0,"no tap through to a hidden map")
	key(KEY_SPACE,false);walk_time(.18)
	check(map.visible and k.winding==0,"Space up reopens the view")
	g.show_minimap=false
	key(KEY_Z,true);walk_time(.54);key(KEY_Z,false);walk_time(.22)
	await frame("back")
	check(not g.show_minimap and not map.cached_open,"closed map stays folded")
	check(not hidden.has(false),"the river stays quiet for each winding method")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout
	cleanup();await create_timer(.24).timeout
	print("KITE_WINDING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"hidden":hidden}))
	quit(0 if failures.is_empty() else 1)
