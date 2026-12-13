extends "res://tests/warm_departure_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("warm-voice-%d.cfg"%Time.get_ticks_usec())
	by_fire();tap(KEY_U);flow(.4)
	await frame("first")
	check(g.greeting.speaker=="mother" and g.greeting.words.contains("还是热的") and g.notice_time<=0.,"one voice for the warmth")
	flow(2.15)
	check(g.greeting.words.contains("还是热的"),"leave the first line readable")
	flow(1.3)
	await frame("lead")
	check(g.greeting.speaker=="" and g.Guide.cue(g).contains("门口"),"let the door cue take over without another sentence")
	tap(KEY_U);flow(.45)
	await frame("rest")
	check(not g.mother_walk.hand.joined(g) and g.greeting.speaker=="mother" and g.greeting.words.contains("等") and g.notice_time<=0,"a single farewell")
	tap(KEY_U);flow(.27)
	await frame("again")
	check(g.mother_walk.hand.joined(g) and g.greeting.speaker=="mother" and not g.greeting.words.contains("还是热的") and g.notice_time<=0.,"no second warmth greeting")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("WARM_VOICE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
