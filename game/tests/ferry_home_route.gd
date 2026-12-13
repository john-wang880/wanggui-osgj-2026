extends "res://tests/ferry_passage_route.gd"

func land_at_quay()->void:
	chapter_file=dest.path_join("walk-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("接一家人回西渡")
	choose_at("boatwoman","可以接人了")
	glide(10.7);finish_talk();glide(.33)
	check(g.room=="street" and g.screen=="walk" and g.greeting.speaker=="father" and g.greeting.words==g.greeting.reply.QUAY_LINE,"father calls after Shen finishes speaking")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	land_at_quay()
	var reply=g.greeting.reply
	await capture("call")
	click_book(reply.say_box(g.renderer,g).get_center())
	check(reply.opened and not g.walking_with_father(),"open the invitation without choosing")
	await capture("choose")
	tap(KEY_ESCAPE);glide(9.)
	check(not g.walking_with_father() and g.room=="street","the family waits for an answer")
	glide(5.);tap(KEY_Y)
	check(reply.opened and reply.actions(g)==["stroll","straight"],"recall the missed invitation on the steps")
	tap(KEY_1);arrive()
	check(g.screen=="talk" and g.walking_with_father(),"father follows the normal walking route")
	finish_talk();glide(.2)
	var start:Vector2=g.follow_foot
	key(KEY_W,true)
	for i in 44:
		g._physics_process(.016);g._process(.016)
	key(KEY_W,false);glide(.3)
	check(g.follow_foot.distance_to(start)>10 and not reply.at_quay(g),"two sets of footsteps leave the dock")
	await capture("pair")
	approach("home")
	check(g.chosen_spot=="" and g.closest().get("id","")=="home","the companion cannot keep the front door out of focus")
	g.hush();g.writer.poll(true);cleanup()
	land_at_quay()
	reply=g.greeting.reply
	tap(KEY_Y);click_book(reply.row(g,1).get_center());arrive()
	check(g.room=="home" and g.world.father_home and not g.walking_with_father(),"take the shorter route with the second answer")
	await capture("home")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("FERRY_HOME ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
