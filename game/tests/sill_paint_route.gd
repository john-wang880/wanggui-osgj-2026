extends "res://tests/lamplight_route.gd"

var paints:=0
var moving:=0

func ripple()->void:
	moving+=1

func painted()->void:
	paints+=1

func rest(label_:String)->int:
	if not graphics:return 0
	await process_frame
	await RenderingServer.frame_post_draw
	await capture(label_+"1")
	paints=0;moving=0
	var river=g.home_window.river
	river.draw.connect(ripple)
	for i in 18:
		g._process(1./30.)
		await process_frame
		await RenderingServer.frame_post_draw
	river.draw.disconnect(ripple)
	check(moving==18,"keep drawing the river behind the still frame")
	var total:=paints
	await capture(label_+"2")
	return total

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("sill-paint-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);g._process(.2)
	var h=g.home_window
	h.open(g);wait_water(8)
	g.renderer.draw.connect(painted)
	tap(KEY_LEFT);tap(KEY_E)
	var near:=await rest("woman")
	check(h.can_call(g) and g.notes.has("sill_woman"),"see Shen")
	g.picture.switch(g,true)
	tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_E)
	var far:=await rest("lamp")
	check(g.notes.has("sill_float"),"recognise the board after moving the frame")
	tap(KEY_LEFT);tap(KEY_LEFT);tap(KEY_R);wait_water(10)
	await capture("cloth")
	click_book(h.place(g,h.Site.FLOAT))
	wait_water(29)
	await capture("casting")
	wait_water(110)
	check(h.rigged(g) and not h.signalling,"cast the net on the right layer")
	await capture("rig")
	tap(KEY_N);wait_water(2)
	await capture("study")
	tap(KEY_ESCAPE);wait_water(2)
	check(g.screen=="home_window","return to the sill")
	await capture("again")
	tap(KEY_ESCAPE);wait_water(10)
	await capture("room")
	check(g.screen=="walk" and (not graphics or h.river==null),"return to the room without keeping the river canvas")
	g.picture.switch(g,true)
	g.renderer.draw.disconnect(painted)
	if graphics:check(near==0 and far==0,"rest the wooden frame while the water moves")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout
	cleanup();await create_timer(.22).timeout
	print("SILL_PAINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"frame":[near,far]}))
	quit(0 if failures.is_empty() else 1)
