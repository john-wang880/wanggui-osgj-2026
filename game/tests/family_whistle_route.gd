extends "res://tests/market_lock_route.gd"

func blow(code:Key,seconds:float)->void:
	key(code,true);walk_time(seconds);key(code,false)

func family_call(length:float)->void:
	blow(KEY_Z,length);walk_time(.11);blow(KEY_X,length)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("family-whistle-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);walk_time(.3)
	var w=g.whistle
	check(g.local_spots.has("family_whistle") and g.active=="hands","father's whistle visibly waits on the bed edge in a new game")
	point_world(w.BED.get_center());finish_talk()
	check(g.active=="whistle" and g.world.get("family_whistle",false) and not g.local_spots.has("family_whistle"),"clicking the real bedside object walks to it and equips it")
	choose_at("mother","听娘吹一遍竹哨");walk_time(.27)
	check(w.listener=="mother" and w.pulses[0].pitch==0 and w.sequence==[1],"mother shows the actual two pitches in order")
	walk_time(1.75)
	blow(KEY_X,.28);blow(KEY_X,.3)
	check(w.sequence.is_empty(),"two high notes do not trigger a family reply")
	blow(KEY_Z,.28);walk_time(2.7);blow(KEY_X,.27)
	check(w.sequence.is_empty(),"unrelated single notes far apart are not assembled into a call")
	mouse(w.LOW,true);walk_time(.4);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(w.LOW,false)
	check(w.held==-1 and not w.playing and w.low_time<0,"losing focus cancels a held breath without completing a call")
	walk(Vector2(360,557));walk_time(.3)
	mouse(w.LOW,true);walk_time(.5);mouse(w.LOW,false);walk_time(.14)
	mouse(w.HIGH,true);walk_time(.46);mouse(w.HIGH,false)
	check(w.listener=="mother" and w.sequence==[1,0] and not g.scene_walk.destination.is_finite(),"both visible holes can be played by mouse and mother answers from her own position")
	walk_time(.46)
	await capture("床前跟娘学两声竹哨")
	walk_time(2);equip("空手");blow(KEY_Z,.3);check(w.held==-1 and w.low_time<0,"putting the whistle back leaves normal walking inputs intact")
	equip("爹削的竹哨")
	use("exit");family_call(1.2);walk_time(1.1)
	check(w.listener=="" and not g.notes.has("whistle_father"),"nobody answers from another room")
	use("home");choose_at("mother","陪娘去西渡问船");use("exit")
	walk(Vector2(469,548));walk_time(1.5);walk(Vector2(503,683));walk_time(3);invite_aboard()
	check(not w.available(g),"the boat controls take precedence during passage")
	var lock=g.market_lock
	click_book(lock.VALVE_BOX.get_center());walk_time(5.5)
	mouse(Vector2(lock.ROPE_X,218),true);walk_time(6);mouse(Vector2(lock.ROPE_X,218),false)
	walk_time(7);click_book(lock.STAIRS_BOX.get_center());walk_time(2)
	check(g.room=="mill" and g.hero.distance_to(g.local_spots.father.p)>190 and not g.world.get("met_father",false),"the boat lets us reach the mill before a personal meeting")
	family_call(.1);walk_time(.8)
	check(w.listener=="" and not g.notes.has("whistle_father"),"a pair of short breaths falls short from the mill ladder")
	family_call(1.05);walk_time(.65)
	check(w.listener=="father" and w.sequence==[0] and w.panner.pan<-.15,"the father answers from the actual left side of the landing")
	await capture("纸坊那头传回家里的哨音")
	walk_time(1.5)
	check(g.notes.has("whistle_father") and not g.world.get("met_father",false),"hearing the correct reply is recorded separately from meeting him")
	await reenter();w=g.whistle
	check(g.active=="whistle" and not w.playing and w.held<0 and g.notes.count("whistle_father")==1,"continuing preserves the instrument and its witness without replaying transient sounds")
	choose_at("father","刚才是爹应的哨吗？");choose_at("father","爹，脚还疼吗？")
	check(g.world.get("met_father",false) and not g.world.get("rescued",false),"follow the sound to speak to the father, still requiring a real rescue")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.25).timeout
	print("FAMILY_WHISTLE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
