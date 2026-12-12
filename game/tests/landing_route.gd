extends "res://tests/mill_route.gd"

func checkpoint(tag:String)->void:
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,chapter_file+"."+tag)==OK,"real checkpoint "+tag)

func restart(at:String)->void:
	chapter_file=dest.path_join("landing-%s-%d.cfg"%[at,Time.get_ticks_usec()])
	spawn();tap(KEY_ENTER);use("exit");approach("lamp")

func select_part(index:int)->void:
	for i in 3:
		if g.landing.pick==index:return
		tap(KEY_D)

func close_session()->void:
	g.hush()
	g.writer.poll(true)
	# Stop playback on a fresh frame. With several workers, the frame that
	# ran the inputs can already be longer than the audio drain timer.
	await process_frame
	await create_timer(.2).timeout
	cleanup()
	await process_frame
	await create_timer(.2).timeout

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	if args.size()>1 and args[1]!="graphics":
		chapter_file=dest.path_join("landing-sample.cfg")
		check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"sample supplied by the package")
		spawn();tap(KEY_ENTER);check(g.room=="street" and g.closest().id=="lamp","sample begins at the west low steps")
	else:restart("hook")
	checkpoint("west_sample");tap(KEY_R)
	check(g.screen=="landing_lamp" and g.landing.method=="look","view the floating tray without a tool")
	tap(KEY_H);tap(KEY_H);tap(KEY_H);tap(KEY_E);tap(KEY_ESCAPE)
	check(not g.world.get("landing_branch_free",false) and not g.world.lamp,"looking cannot move the branch")
	choose_at("rack","拿起借用台上的长钩");use("upper")
	check(not g.world.lamp,"hook from high bank cannot reach")
	approach("lamp");checkpoint("hook");tap(KEY_E);await capture("低阶的长钩与木托")
	select_part(2);tap(KEY_E)
	check(not g.world.lamp and g.landing.words.contains("横枝"),"blocked ring has physical feedback")
	select_part(1);tap(KEY_E);check(g.landing.words.contains("玻璃") and not g.world.lamp,"glass cannot bear weight")
	select_part(0);tap(KEY_E);g._process(.32);await capture("把横枝拨向岸桩");tap(KEY_ESCAPE)
	pause_reload();check(g.world.get("landing_branch_free",false) and not g.world.lamp,"leave during branch movement and resume")
	approach("lamp");tap(KEY_E);check(g.landing.pick==2,"return sees the cleared ring")
	tap(KEY_E);g._process(.48);await capture("长钩收回侧环")
	g._process(.8);check(g.screen=="interact" and g.source=="lamp_detail" and not g.world.identified,"on shore but identity still unknown")
	await capture("上岸后翻看旧灯");read_lamp_rope();check(g.notes.has("fiber") and not g.world.identified,"rope can be seen first")
	tap(KEY_Q);g.focus=g.menu_items().find("木托旧灯");tap(KEY_R);read_lamp_dent()
	check(g.world.identified and g.notes.has("dock_hook") and not g.notes.has("dock_scoop"),"recognize lamp only after looking")
	choose_at("boatwoman","把旧灯递给沈娘看");await close_session()

	restart("net");approach("scoop_post");checkpoint("scoop")
	tap(KEY_E);check(g.landing.method=="scoop" and g.world.get("landing_partner",false) and not g.world.hook,"direct access with no prior conversation or tool")
	select_part(2);tap(KEY_E);check(not g.world.get("landing_in_net",false),"cannot push past the branch")
	select_part(0);tap(KEY_E);select_part(2);tap(KEY_E);g._process(.4);await capture("木托进兜网")
	check(not g.world.lamp and g.world.get("landing_in_net",false),"floating in net before lift")
	tap(KEY_ESCAPE);pause_reload();approach("scoop_post");checkpoint("caught")
	tap(KEY_E);tap(KEY_R);check(g.landing.words.contains("提缆"),"return to the full net and inspect with R")
	tap(KEY_E);haul_through_posts();tap(KEY_ESCAPE);pause_reload()
	check(g.world.lamp and g.world.get("landing_method","")=="scoop" and not g.world.hook and not g.world.identified,"quit during lift keeps exactly the unexamined lamp")
	check(not g.local_spots.has("scoop_post") and g.notes.has("dock_scoop") and not g.notes.has("dock_hook"),"net emptied after the actual lift")
	tap(KEY_Q);check(g.menu_items().count("木托旧灯")==1,"one physical lamp");tap(KEY_Q)
	await close_session()

	restart("switch");choose_at("boatwoman","和沈娘一起下兜网")
	use("home");use("exit");check(g.world.get("landing_partner",false),"partner holds the line across a detour")
	approach("scoop_post");tap(KEY_E);tap(KEY_E);tap(KEY_A);tap(KEY_E);tap(KEY_ESCAPE)
	choose_at("rack","拿起借用台上的长钩");approach("lamp");tap(KEY_E);tap(KEY_E)
	check(g.landing.from_net and g.world.get("landing_method","")=="hook","hook can draw the tray from a previously filled net")
	tap(KEY_E);tap(KEY_ESCAPE);await close_session()
	print("LANDING_ROUTE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters)}));quit(0 if failures.is_empty() else 1)
