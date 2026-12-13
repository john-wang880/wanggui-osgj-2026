extends "res://tests/wayside_seal_route.gd"

const Seams:=preload("res://channel_seams.gd")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("stone-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");approach("inlet");walk_time(.5)
	await frame("inlet")
	tap(KEY_E);pick("取木片，系一条红布");tap(KEY_D);tap(KEY_E);tap(KEY_E)
	check(g.world.drift=="moving" and g.world.float_run_knot==1,"distinct piece")
	var ch=g.Channel
	var elapsed:float=ch.duration(ch.NORTH)-g.float_left
	approach("channel_slabs")
	g.hero+=Vector2(54,0)
	g.cam=g.camera_target()
	for i in Seams.JOINTS.size():
		var t:=Seams.time_at(i)
		check(t>elapsed and t<ch.MOUTH_TIME and not ch.position_at(ch.NORTH,t).is_finite(),"water travels in order under the slabs")
		var remaining:float=t-(ch.duration(ch.NORTH)-g.float_left)
		if remaining>0:walk_time(remaining)
		elapsed=t
		check(not g.notes.has("water") and not g.notes.has("float_mouth"),"a ripple cannot give the answer")
		if i==2:
			tap(KEY_ESCAPE);var saved:float=g.float_left;g._process(.67)
			check(is_equal_approx(saved,g.float_left),"pause preserves the correct joint")
			tap(KEY_ESCAPE)
		if i%2==0:await frame("stone"+str(i))
	approach("outlet")
	walk_time(.82)
	check(g.notes.has("float_mouth") and g.world.float_mouth_mark==1,"the red tail is seen at the actual mouth")
	await frame("mouth")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("CHANNEL_SEAMS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
