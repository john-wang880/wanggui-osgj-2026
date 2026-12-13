extends "res://tests/kite_leaf_route.gd"

func leaf()->Vector2:
	var k=g.kite
	return (k.ribbon_tip(k.center_of(g),k.willow.ribbon)-g.cam)*g.zoom_factor

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tassel-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("放飞纸燕");settle();fly(.8)
	var k=g.kite
	var p:Vector2=k.on_screen(g)
	mouse(p,true);lead(p+Vector2(130,-100));fly(1.55)
	await frame("caught")
	mouse(p,false);fly(.24)
	await frame("wait")
	var feet:Vector2=g.hero
	var start:int=k.knot()
	var tip:=leaf()
	mouse(tip,true);fly(.35)
	await frame("tug")
	mouse(tip,false);fly(.21)
	await frame("rest")
	check(k.willow.ribbon!=0 and k.knot()<start-24 and not k.steering() and g.hero==feet,"take up a little line by pinching the gold leaf")
	if failures.is_empty():
		g.picture.switch(g,true);fly(.17)
		tip=leaf()
		mouse(tip,true);fly(.2)
		check(g.picture.compact and k.winding<0,"touch the moving tail at the smaller scale")
		g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		mouse(tip,false)
		g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);fly(.25)
		check(not k.mouse_hold and k.winding==0 and k.willow.ribbon!=0 and not g.notes.has("kite_willow"),"leaf stays on when a finger lets go")
		await frame("small")
		tip=leaf()
		mouse(tip,true);fly(1.22);mouse(tip,false);fly(.22)
		await frame("home")
		check(g.notes.has("kite_willow") and k.willow.ribbon==0 and g.hero==feet and not k.mouse_hold,"hold to bring it back, no walk or stuck grip")
		g.picture.switch(g,true)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("KITE_TASSEL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
