extends "res://tests/carp_knot_route.gd"

func turn_by(amount:float) -> void:
	var m=g.wayslip.moon
	var hand:=Vector2(217,0)
	mouse(m.HUB+hand,true)
	for i in range(1,13):
		pull_to(m.HUB+hand.rotated(amount*i/12.))
	mouse(m.HUB+hand.rotated(amount),false)

func by_key(code:Key,seconds:float) -> void:
	key(code,true)
	walk_time(seconds)
	key(code,false)
	walk_time(1.1)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("bamboo-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	choose_at("mother","请娘画一张去茶铺的路笺")
	var s=g.wayslip
	var m=s.moon
	tap(KEY_PAGEUP)
	check(not m.back(g),"first find all three pictures")
	use("exit")
	walk(Vector2(743,516))
	settle()
	tap(KEY_L)
	point_out(3)
	walk(Vector2(1370,461))
	settle()
	tap(KEY_L)
	point_out(4)
	use("tea")
	approach("kettle")
	settle()
	tap(KEY_L)
	tap(KEY_E)
	await capture("front")
	click_book(m.PAGE.get_center()+s.paper_offset(g))
	check(m.back(g) and not s.carp.back(g),"the stove completes the east clue")
	settle()
	await capture("riddle")
	var sieve:Vector2=(m.SIEVE.get_center()-g.cam)*g.zoom_factor
	check(sieve.y>66 and Rect2(0,0,960,540).has_point(sieve),"can see the sieve from the stove "+str(sieve))
	click_book(sieve)
	check(g.screen=="tea_moon","touch the real bamboo sieve, got "+str(g.screen))
	if not failures.is_empty():quit(1);return
	await capture("start")
	key(KEY_LEFT,true)
	walk_time(.75)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	key(KEY_LEFT,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	walk_time(1.)
	check(m.stage==0 and not m.direction,"miss the gap and release on focus loss")
	mouse(m.HUB+Vector2(172,0),true)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(m.HUB,false)
	check(not m.dragging,"release mouse after focus loss")
	turn_by(-m.offset())
	walk_time(1.1)
	check(m.stage==1,"pearl settles through the first gap "+str(m.rotation))
	await capture("next")
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and not m.found(g),"leave without a prize")
	await reenter()
	s=g.wayslip
	m=s.moon
	check(m.back(g) and not s.carp.back(g),"east side stays turned after a reload")
	tap(KEY_L)
	check(g.screen=="tea_moon" and m.stage==1,"resume the second track")
	by_key(KEY_LEFT,1.325)
	check(m.stage==2,"second gap using the keyboard "+str(m.rotation))
	turn_by(2.04)
	walk_time(1.1)
	check(g.notes.count(m.NOTE)==1 and m.found(g),"one rabbit after the last gap")
	if not failures.is_empty():quit(1);return
	await capture("reward")
	click_book(m.TAKE.get_center())
	check(g.screen=="journal" and g.current_note()==m.NOTE,"open the rabbit sketch")
	await capture("note")
	tap(KEY_T)
	for i in 430:
		if g.screen!="walk":break
		walk_time(.025)
	check(g.screen=="interact" and g.talk_fold=="fold:moon","ask the tea seller about the tooth mark")
	tap(KEY_F)
	check(g.screen=="talk" and g.lines[0].contains("牙印"),"his side of the story")
	await capture("story")
	finish_talk()
	await reenter()
	tap(KEY_L)
	check(g.current_note()=="moon_hare" and g.notes.count("moon_hare")==1,"reopen the old reward")
	tap(KEY_ESCAPE)
	g.hush()
	g.writer.poll(true)
	cleanup()
	chapter_file=dest.path_join("key-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	s=g.wayslip
	m=s.moon
	g.world.wayside_slips={"west":3,"east":3,"route":"east","riddle":true,"open":true}
	check(not m.back(g),"old west riddle cannot activate the tea clue")
	tap(KEY_PAGEDOWN)
	tap(KEY_L)
	check(g.screen=="walk" and not m.found(g),"a hint from home")
	s.take(g,"west")
	check(s.carp.back(g) and not m.back(g),"the fish still remembers its own side")
	s.take(g,"east")
	g.enter("tea",Vector2(402,534),3)
	settle()
	var at:Vector2=(m.SIEVE.get_center()-g.cam)*g.zoom_factor
	click_book(at)
	check(g.scene_walk.to_secret,"guided walk from across the shop "+str(at))
	tap(KEY_P)
	check(not g.scene_walk.to_secret,"folding cancels the walk")
	tap(KEY_P)
	click_book(at)
	for i in 330:
		if g.screen!="walk":break
		walk_time(.025)
	check(g.screen=="tea_moon","walk to the warm stove")
	g.folded_note="night"
	by_key(KEY_RIGHT,.575)
	by_key(KEY_LEFT,1.325)
	by_key(KEY_RIGHT,1.05)
	check(m.found(g) and g.folded_note=="night","keyboard only, keep the old bookmark")
	tap(KEY_E)
	check(g.screen=="journal" and g.current_note()==m.NOTE,"keyboard reward")
	g.hush()
	g.writer.poll(true)
	await create_timer(.24).timeout
	cleanup()
	await create_timer(.25).timeout
	print("TEA_MOON ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
