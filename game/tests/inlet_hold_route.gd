extends "res://tests/inlet_ink_route.gd"

func point_to(p:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	e.position=g.renderer.get_global_transform_with_canvas()*p
	root.push_input(e,true)

func settle_on(p:Vector2,tag:String,dt:float)->void:
	point_to(p)
	var inlet=g.bamboo_inlet
	for i in range(ceili(7./dt)):
		g._process(dt)
		if inlet.bow.distance_to(p)<7. and absf(inlet.speed)<.01:break
	var angle:float=inlet.heading
	var stop:Vector2=inlet.bow
	await snap(tag)
	for i in range(ceili(4./dt)):g._process(dt)
	print("DRIFT ",tag," ",stop," ",inlet.bow," ",angle," ",inlet.heading," ",inlet.touch_age)
	check(stop.distance_to(p)<8. and inlet.bow.distance_to(stop)<.12,"ease to a stop under a held finger")
	check(absf(angle_difference(angle,inlet.heading))<.015 and inlet.touch_age==0.,"no turn or bump when the hand is still")
	await snap(tag+"still")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await in_canal()
	var inlet=g.bamboo_inlet
	var at:=Vector2(214,165)
	mouse(at,true);walk_time(.45)
	await snap("reach")
	await settle_on(at,"bow",.025)
	if failures.is_empty():
		await settle_on(Vector2(281,256),"south",.05)
		await settle_on(Vector2(437,274),"under",.1)
		await settle_on(Vector2(490,210),"across",1./60.)
		mouse(Vector2(490,210),false);walk_time(.23)
		check(not inlet.aim.is_finite() and inlet.touch_age<=0. and not inlet.ready(),"leave the boat in the canal")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("INLET_HOLD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
