extends "res://tests/quay_creel_route.gd"

const Tug:=preload("res://reed_tug.gd")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("reed-%d.cfg"%Time.get_ticks_usec())
	check(Tug.TUG.get_length()>.4 and Tug.TUG.get_length()<=Tug.DART-Tug.GATHER,"the note ends before the dart")
	for dt:float in [.008,.025,.1,.23,.3]:
		var age:=0.
		var calls:=0
		while age<Tug.CYCLE*8.:
			age+=dt
			if Tug.crossed(age,dt):calls+=1
		check(calls==8,"a single warning per cycle at %f"%dt)
	sit()
	var f=g.fishing
	tap_mark(f.school());walk_time(2.85)
	hold(f.float_at(),true)
	walk_time(.39)
	check(not f.about_to_run() and f.held and g.sound.stream==f.SPLASH,"give the hook sound space")
	await frame("pull")
	g._process(.24)
	check(f.about_to_run() and not f.running() and g.sound.stream==Tug.TUG,"warning survives a long frame")
	await frame("flash")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var when:float=f.age
	walk_time(2.)
	check(f.resting and f.age==when,"freeze the warning on focus loss")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	tap(KEY_E)
	walk_time(.24)
	await frame("loose")
	walk_time(.27)
	check(f.running() and f.strain<.11,"let the line go on the first light")
	await frame("dart")
	for i in 550:
		if f.phase!=f.Phase.PLAYING:break
		var take:bool=not f.running() and not f.about_to_run()
		if take!=f.held:hold(f.HAND.get_center(),take)
		walk_time(.025)
	hold(f.HAND.get_center(),false)
	check(f.phase==f.Phase.LANDED,"sufficient quiet time to reel in after each glint")
	await frame("shore")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("REED_TUG ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
