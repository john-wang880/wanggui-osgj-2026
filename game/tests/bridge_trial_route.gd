extends "res://tests/west_pointer_route.gd"

func beats(seconds:float)->void:
	for i in ceili(seconds*60):g._process(1.0/60.0)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("bridge-trial-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit")
	point_world(Vector2(650,512))
	point_world(Vector2(742,480))
	check(g.screen=="walk" and g.knocking.listening and g.notes.has("bridge"),"lean over the visible coping to begin listening")
	await capture("柳桥上寻声")
	point_world(Vector2(918,575))
	check(g.screen=="bridge_trial","approach the sliver of wood drawn in the water")
	if g.screen=="bridge_trial":
		var trial=g.bridge_trial
		beats(2.5)
		check(g.notes.has("two_knocks") and not g.notes.has("plank"),"listening gives only the audible pair")
		mouse(trial.RING,true);beats(2.6);mouse(trial.RING,false)
		check(not g.notes.has("plank"),"holding a mooring ring cannot silence the floating wood")
		var board:Vector2=trial.wood_center()
		mouse(board,true);beats(.06);mouse(board,false);beats(2.5)
		check(not g.notes.has("plank"),"a quick touch is insufficient evidence")
		mouse(trial.wood_center(),true);beats(2.6)
		check(not g.notes.has("plank"),"release and listen for the returning pair")
		await capture("水推过来时压住木片")
		mouse(Vector2(60,460),false);beats(2.6)
		check(g.notes.has("plank") and g.world.get("tested_bridge_wood",false),"the two returning knocks confirm the cause")
		await capture("松手以后又是两下")
		click_book(trial.CLOSE.get_center())
		check(g.screen=="walk","return to the spot where the child leaned down")
		g.writer.poll(true);g.hush();await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
		spawn();row("续上次的脚步")
		check(g.notes.count("plank")==1 and g.world.get("tested_bridge_wood",false),"confirmed cause is remembered across restart")
		approach("plank");tap(KEY_R)
		check(g.screen=="bridge_trial","inspect the same scene from the keyboard")
		key(KEY_E,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(g.bridge_trial.held==-1,"focus loss releases the player's hand")
		key(KEY_E,false);tap(KEY_ESCAPE)
		use("home");approach("mother");g._process(.4);tap(KEY_E)
		check(g.menu_items().has("说起柳桥底下那两声"),"the confirmed experiment gives the child something to tell her mother")
		pick("说起柳桥底下那两声")
		check(g.told.has("asked/mother/tell_bridge_test"),"the family remembers this conversation")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.3).timeout
	print("BRIDGE_TRIAL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
