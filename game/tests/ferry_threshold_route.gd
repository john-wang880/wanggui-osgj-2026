extends "res://tests/ferry_home_route.gd"

func accompany()->void:
	land_at_quay();tap(KEY_Y);tap(KEY_1);arrive();finish_talk()
	approach("home");glide(.6)
	check(g.room=="street" and g.walking_with_father() and g.closest().get("id","")=="home","walk up to the family door")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	accompany()
	if not failures.is_empty():quit(1);return
	await frame_at(g.crossing_time,"door")
	tap(KEY_R)
	var d=g.threshold
	check(g.screen=="hold_door" and d.angle==0 and g.scene_view.covered(),"open a close view of the latch")
	await frame_at(g.crossing_time,"ring")
	var from:Vector2=d.ring()
	mouse(from,true);steer(from+Vector2(1,83));glide(.9)
	check(d.walked==0 and d.angle>0,"a narrow opening is not enough")
	steer(from+Vector2(-38,248));glide(1.1)
	check(d.walked==1 and d.angle>d.STRIDE,"the first foot lands once the door is wide enough")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);glide(4.)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);glide(1.)
	check(d.paused and d.walked==1 and not is_finite(d.grip),"pause rather than letting the door close on a foot")
	key(KEY_E,true);glide(.93)
	await frame_at(g.crossing_time,"prints")
	key(KEY_E,false);glide(2.)
	check(g.screen=="hold_door" and d.angle<d.STRIDE and d.walked>1 and d.walked<4,"a gust halts progress without taking a step back")
	tap(KEY_ESCAPE)
	check(not g.notes.has("held_door") and g.room=="street" and g.walking_with_father(),"back away without completing the walk")
	tap(KEY_R);key(KEY_E,true);glide(4.2);key(KEY_E,false)
	check(g.room=="home" and g.world.father_home and g.notes.has("held_door") and not g.notes.has("door_came_home"),"hold until both footsteps are indoors")
	await frame_at(g.crossing_time,"warm")
	g.hush();g.writer.poll(true);cleanup()
	accompany()
	g.world.door_wedge_gap=.27;g.fact("door_left_ajar")
	click_book(g.prompts.layout(g.renderer,g,g.closest())[1].box.get_center())
	d=g.threshold
	check(g.screen=="hold_door" and is_equal_approx(d.angle,.27),"an earlier wedge still holds the door")
	click_book(d.ring());glide(2.21)
	await frame_at(g.crossing_time,"wedge")
	glide(1.5)
	check(g.room=="home" and g.notes.has("door_came_home") and g.notes.has("held_door"),"the wedge holds the opening hands-free")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("FERRY_THRESHOLD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
