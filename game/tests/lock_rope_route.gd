extends "res://tests/lock_ink_route.gd"

func lead(p:Vector2)->void:
	var move:=InputEventMouseMotion.new()
	move.position=g.renderer.get_global_transform_with_canvas()*p
	move.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(move,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await lock_trip()
	var f=g.market_lock
	var knot:=Vector2(f.ROPE_X,238)
	click_book(knot);walk_time(2.)
	mouse(knot,true);lead(knot+Vector2(0,90));mouse(knot,false)
	check(f.lift==0 and f.crossing==0,"do not haul against the water")
	click_book(f.VALVE_BOX.get_center());walk_time(6.9)
	click_book(knot);walk_time(2.4)
	check(f.level==1 and f.nearby()=="hoist" and f.lift==0,"walk to the hanging rope")
	await swatch("ready")
	mouse(knot,true);lead(knot+Vector2(15,72));walk_time(.14)
	var first:float=f.lift
	check(first>.20 and first<.43,"the first stroke raises the gate by hand")
	await swatch("down")
	walk_time(.72)
	check(f.lift==first,"holding still during a pull gives no hidden progress")
	lead(knot+Vector2(0,2));walk_time(.25)
	await swatch("up")
	check(f.lift==first,"the return stroke leaves the gate latched")
	lead(knot+Vector2(-9,76));walk_time(.12)
	check(f.lift>first+.21 and f.lift<.84,"pull a second armful")
	var half:float=f.lift
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	walk_time(.18)
	check(f.paused and not f.turning,"let go when the window loses focus")
	tap(KEY_ESCAPE);lead(knot+Vector2(0,94));mouse(knot,false);walk_time(.32)
	check(f.lift==half,"a stray motion cannot resume a pull")
	await swatch("held")
	mouse(knot,true);lead(knot+Vector2(0,112));mouse(knot,false);walk_time(.32)
	check(f.lift==1 and f.crossing>0,"the pilot pushes off only after the last stroke")
	await swatch("leave")
	await done_bank()
	print("LOCK_ROPE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
