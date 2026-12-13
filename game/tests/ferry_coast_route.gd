extends "res://tests/ferry_line_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("coast-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("接一家人回西渡")
	choose_at("boatwoman","我来安排船上的座位")
	var b=g.ferry_seats
	for i in [1,3]:click_book(b.boat_frame()*(b.BENCHES[i]-Vector2(0,29)))
	glide(.6);tap(KEY_T)
	var h=g.helm
	var route=h.line
	var risk:Vector2=h.frame()*Vector2(227,191)
	var safe:Vector2=h.frame()*Vector2(213,220)
	mouse(risk,true)
	check(not route.stops and route.grounding and not h.skimmed and route.coast.size()>2,"distinguish the safe row from a dangerous drift")
	await capture("risk")
	var impact:Vector2=route.coast[-1]
	steer(safe)
	check(not route.grounding and not route.stops and route.coast.size()>3,"steer away before letting go")
	var rest:Vector2=route.coast[-1]
	await capture("safe")
	tap(KEY_ESCAPE);mouse(safe,false)
	check(route.coast.is_empty() and not route.grounding and h.pos==h.START,"cancel the whole preview")
	mouse(safe,true);mouse(safe,false)
	glide(12.)
	check(not h.skimmed and h.pos.distance_to(rest)<5. and is_zero_approx(h.speed),"drift to the intended rest")
	await capture("still")
	# Replay the first gesture from the same launch and compare the stern
	# after the real collision response backs the hull away from the bank.
	h.pos=h.START;h.heading=0.;h.speed=0.
	mouse(risk,true);mouse(risk,false)
	glide(12.)
	check(h.skimmed and h.pos.distance_to(impact)<5.,"the first grounding lies on the dotted part")
	await capture("bump")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("FERRY_COAST ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
