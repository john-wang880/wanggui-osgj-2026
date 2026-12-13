extends "res://tests/eddy_wave_route.gd"

func still(tag:String)->void:
	if not graphics or not failures.is_empty():return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func dab(p:Vector2)->void:
	point_event(p,true)
	point_event(p,true,false)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	restart("tap")
	g.set_process(false)
	tap(KEY_R);g._process(.3)
	var wave=g.landing.wave
	check(g.screen=="landing_lamp" and wave.available(g),"reach the low step empty-handed")
	await still("shore")
	dab(wave.STEP+Vector2(21,-8))
	g._process(.2)
	await still("water")
	point_event(wave.FORK,false)
	await still("aim")
	dab(wave.FORK)
	check(wave.flight<1 and wave.struck and not g.world.get("landing_branch_free",false),"a tap near the rim, then one on the fork, casts the splash")
	if failures.is_empty():
		g._process(.22)
		await still("throw")
		g._process(.25);g._process(.84)
		check(g.world.get("landing_branch_free",false) and not g.world.lamp and not g.world.hook,"the splash only frees the branch")
		await still("clear")
	await close_session()
	if failures.is_empty():
		restart("change")
		g.set_process(false)
		tap(KEY_R);g._process(.3)
		wave=g.landing.wave
		dab(wave.STEP);dab(wave.STEP)
		check(not wave.aiming and not wave.waiting and wave.flight==1,"put the water down without a splash")
		dab(wave.STEP);point_event(wave.FORK,true,false)
		check(wave.waiting and wave.flight==1,"a stray release cannot throw")
		g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not wave.waiting and not wave.aiming,"focus loss empties the hand")
		g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		dab(wave.STEP);key(KEY_SPACE,true)
		check(wave.keyboard and not wave.waiting,"the keyboard can take over")
		key(KEY_SPACE,false);g._process(.7)
		dab(wave.STEP);tap(KEY_F)
		check(g.screen=="walk" and g.scene_walk.spot_id=="rack" and not wave.aiming,"walk away to borrow a hook without throwing")
		await close_session()
	print("EDDY_TAP ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
