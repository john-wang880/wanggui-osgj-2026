extends "res://tests/caltrop_path_route.gd"

func bring_fruit(tag:String)->void:
	chapter_file=dest.path_join("leaf-%s-%d.cfg"%[tag,Time.get_ticks_usec()])
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	use("chestnut_yoke");tap(KEY_D);tap(KEY_D);tap(KEY_T)
	for i in 350:
		if not g.scene_walk.taking_yoke:break
		walk_time(.025)
	walk_time(.3)
	check(g.chestnuts.at_quay(g),"can deliver at the end of the path")

func release_game()->void:
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	bring_fruit("look")
	tap(KEY_J);finish_talk();walk_time(.4)
	await frame("after")
	var reply=g.greeting.reply
	check(g.notice_time<=0. and g.greeting.words==reply.LEAF_LINE,"no delivery prompt once both baskets are on the bank")
	check(reply.actions(g)==["look","net"],"the gift opens a way to investigate from the upper stones")
	if failures.is_empty():
		walk_time(7.)
		check(g.greeting.speaker.is_empty(),"the question fades while standing still")
		tap(KEY_Y);walk_time(.25)
		check(reply.opened,"recall the reply near Shen")
		await frame("replies")
		check(not reply.answers_box(g).grow(47).intersects(reply.say_box(g.renderer,g)),"answers leave the invitation visible")
		tap(KEY_1);arrive()
		check(g.screen=="landing_lamp" and g.landing.method=="look" and not g.world.lamp and not g.world.get("landing_partner",false),"look before asking Shen to hold the net")
		await frame("pool")
	await release_game()
	if failures.is_empty():
		bring_fruit("help")
		tap(KEY_J);finish_talk();walk_time(.35)
		reply=g.greeting.reply
		click_book(reply.say_box(g.renderer,g).get_center())
		click_book(reply.row(g,1).get_center());arrive()
		check(g.screen=="talk" and g.world.get("landing_partner",false) and g.landing.trip=="scoop_post" and not g.landing.phrase(g).is_empty(),"point to ask for help at the rope")
		await frame("line")
		tap(KEY_F);arrive()
		check(caltrops().state=="given" and g.notes.count("caltrop_quay")==1 and not g.world.lamp,"leave the lamp for the player")
		await release_game()
	if failures.is_empty():
		bring_fruit("skip")
		tap(KEY_J);tap(KEY_ESCAPE);walk_time(.35)
		check(g.notice_time<=0. and not g.greeting.heard.has(g.greeting.reply.LEAF_LINE) and caltrops().state=="given","skipping the thanks skips the invitation but keeps the gift")
		for flag in ["lamp","landing_partner","landing_in_net","met_father","crew","rescued","father_home","home_stub"]:
			var before=g.world.get(flag)
			g.world[flag]=true
			g.greeting.after_gift(g)
			check(not g.greeting.heard.has(g.greeting.reply.LEAF_LINE),"no stale invitation with "+flag)
			if before==null:g.world.erase(flag)
			else:g.world[flag]=before
		g.local_spots.erase("boatwoman")
		g.greeting.after_gift(g)
		check(not g.greeting.heard.has(g.greeting.reply.LEAF_LINE),"an unattended rack cannot answer")
		await release_game()
	print("CALTROP_LEAF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
