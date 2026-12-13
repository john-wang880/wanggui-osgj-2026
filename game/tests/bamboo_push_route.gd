extends "res://tests/eddy_tap_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	restart("push")
	g.set_process(false)
	tap(KEY_R);g._process(.4)
	var lamp=g.landing
	var wave=lamp.wave
	dab(wave.STEP);dab(wave.FORK);g._process(.48);g._process(.8)
	tap(KEY_O);arrive();g._process(.35)
	var edge:Vector2=g.renderer.lamp_part(2,1,g.renderer.EDDY_FLOAT)
	var drift:Vector2=g.renderer.NET_MOUTH-g.renderer.EDDY_FLOAT
	var halfway:=edge+drift*.5
	await still("edge")
	point_event(edge,true);point_event(halfway,false)
	await still("half")
	check(lamp.pulling and is_equal_approx(lamp.pull_amount,.5) and not g.world.get("landing_in_net",false),"half a push leaves the lamp on the water")
	if failures.is_empty():
		point_event(halfway,true,false)
		check(lamp.movement=="return_tray" and not g.world.get("landing_in_net",false),"let go early")
		g._process(.83)
		await still("retry")
		point_event(edge,true);point_event(halfway,false);point_event(edge,true,false)
		check(not lamp.pulling and not g.world.get("landing_in_net",false),"reversing the stroke is not a tap")
		g._process(.83)
		point_event(edge,true);point_event(edge+drift,false)
		g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		g._process(.83)
		check(not lamp.pulling and not g.world.get("landing_in_net",false),"focus loss puts the pole down")
		var ready:=edge+drift*.91
		point_event(edge,true);point_event(ready,false)
		await still("ready")
		check(not g.world.get("landing_in_net",false),"resting over the net is reversible")
		point_event(ready,true,false)
		check(g.world.get("landing_in_net",false) and not g.world.lamp,"release into the hoop")
		g._process(.8)
		await still("caught")
		dab(g.renderer.hoop_at(1.3,g.renderer.NET_MOUTH))
		check(g.screen=="net_haul","can still take the line")
	await close_session()
	if failures.is_empty():
		restart("tap")
		g.set_process(false)
		tap(KEY_R);g._process(.4)
		wave=g.landing.wave
		dab(wave.STEP);dab(wave.FORK);g._process(.48);g._process(.8)
		tap(KEY_O);arrive();g._process(.35)
		point_event(edge,true);point_event(edge+Vector2(-4,2),true,false)
		check(g.world.get("landing_in_net",false),"a slightly unsteady tap still sends the tray")
		await close_session()
	print("BAMBOO_PUSH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
