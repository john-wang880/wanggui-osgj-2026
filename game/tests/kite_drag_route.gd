extends "res://tests/wayside_seal_route.gd"

func lead(p:Vector2)->void:
	var move:=InputEventMouseMotion.new()
	move.position=g.renderer.get_global_transform_with_canvas()*p
	move.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(move,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("tail-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");pick("放飞纸燕");settle()
	var k=g.kite
	var base:Vector2=g.hero
	check(g.screen=="walk" and k.can_take(g),"ready at the rail")
	await frame("still")
	var at:Vector2=k.on_screen(g)
	mouse(at,true);lead(at+Vector2(8,4));walk_time(.24)
	check(k.steering() and g.hero==base and k.cord==k.SHORT,"stay put while finding the grip")
	lead(at+Vector2(106,-7));walk_time(.24)
	check(k.cord==k.SHORT and g.hero.x>base.x+40 and k.height>1.,"pull east first")
	await frame("lift")
	lead(at+Vector2(147,-104));walk_time(.99)
	check(k.cord>130 and k.height>105 and g.notes.has("kite_span"),"a single drag earns the same sighting")
	await frame("high")
	lead(at+Vector2(0,63));var stop:Vector2=g.hero;walk_time(.25)
	check(g.hero==stop and k.cord<124,"lower the hand to reel in")
	mouse(Vector2(951,438),false);walk_time(.23)
	check(g.hero==stop and not k.steering() and k.winding==0 and not g.scene_walk.destination.is_finite(),"release away from the kite")
	at=k.on_screen(g);mouse(at,true);lead(at+Vector2(-140,80));walk_time(.32)
	check(g.hero.x<stop.x-48 and k.steering(),"turn into the wind again")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	stop=g.hero;walk_time(.35)
	check(not k.steering() and k.winding==0 and g.hero==stop,"focus loss releases the walk")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	at=k.on_screen(g);mouse(at,true);lead(at+Vector2(-126,0));walk_time(2.)
	check(k.steering() and g.hero.x>=539 and g.hero.x<=557,"remain on the bridge")
	tap(KEY_TAB);walk_time(.1)
	check(g.screen=="journal" and not k.steering(),"opening the journal stops a drag without winding")
	tap(KEY_TAB);settle()
	key(KEY_D,true);walk_time(.4);key(KEY_D,false)
	check(g.hero.x>base.x and not k.steering(),"keyboard is usable immediately")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("KITE_DRAG ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
