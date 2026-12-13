extends "res://tests/mill_walk_back_route.gd"

func person(i:int)->Vector2:
	var b=g.ferry_seats
	return b.boat_frame()*(b.BENCHES[i]-Vector2(0,29))

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("swap-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");pick("接一家人回西渡")
	choose_at("boatwoman","我来安排船上的座位")
	var b=g.ferry_seats
	var feel=b.switch
	var prior:float=b.boat_frame().get_rotation()
	await capture("start")
	mouse(person(1),true);steer(person(3));glide(.55)
	check(feel.grip==1 and feel.over==3 and feel.dragging,"hold two benches across the moving deck")
	check(b.boat_frame().get_rotation()>prior+.03 and b.seats==b.INITIAL and not g.world.has("ferry_seat_draft"),"the predicted trim never changes a draft")
	await capture("tilt")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(person(3),false);glide(1.)
	check(feel.grip<0 and b.seats==b.INITIAL and absf(prior-b.boat_frame().get_rotation())<.001,"releasing focus settles the hull without a swap")
	mouse(person(3),true);steer(person(2));mouse(Vector2(44,57),false)
	check(b.seats==b.INITIAL and b.selected<0,"open water is not a seat")
	mouse(person(1),true);mouse(person(0),false);glide(.6)
	check(b.seats==["father","chengsu","basket","douzi"] and g.world.ferry_seat_draft==b.seats,"a sparse drag commits one swap")
	mouse(person(1),true);steer(person(3));glide(.4)
	await capture("exchange")
	mouse(person(3),false);glide(.6)
	click_book(person(2));click_book(person(3));glide(.6)
	check(b.snag()=="" and b.seats==["father","douzi","chengsu","basket"],"tap pairs still work after a drag")
	await capture("seated")
	mouse(person(2),true);steer(person(1));tap(KEY_ESCAPE);mouse(person(1),false)
	check(g.screen=="ferry_seats" and feel.grip<0 and b.snag()=="","escape frees the held place")
	tap(KEY_F)
	check(g.screen=="crossing" and g.world.ferry_seating==b.seats,"only the committed seating departs")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("FERRY_SWITCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
