extends "res://tests/hand_to_person_route.gd"

func wait_for_foot(w:Dictionary)->void:
	for i in 180:
		if w.phase!="air" or (w.vh<0 and w.h<73):return
		g._process(1./60.)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("shuttle-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");g._process(.4)
	var j=g.jianzi
	point_world(j.PROP.get_center())
	check(g.screen=="shuttlecock" and g.room=="street","walk to the feather toy painted on the street from a fresh start")
	if g.screen!="shuttlecock":quit(1);return
	var w:Dictionary=j.work(g)
	click_book(j.RIGHT.get_center());tap(KEY_L)
	check(w.count==0 and w.phase=="air","a kick while the toy is rising misses")
	flow(2.);check(w.phase=="ground" and not g.notes.has("shuttle_ring"),"merely tossing and dropping the toy cannot score")
	click_book(Vector2(110,410));flow(1.)
	tap(KEY_E);check(w.phase=="ground","cannot pick up the shuttlecock from the other side of the lane")
	click_book(Vector2(w.x,j.GROUND-6));flow(1.)
	check(w.phase=="hand" and absf(w.player-w.x)<36,"clicking the actual fallen feather walks over and picks it up")
	tap(KEY_L);wait_for_foot(w);key(KEY_D,true);flow(.025);tap(KEY_L);key(KEY_D,false)
	check(w.count==1 and w.vh>0 and w.vx>120,"a running kick sends the feather higher and farther to the right")
	await capture("阿澄用鞋内侧踢起花毽")
	tap(KEY_ESCAPE);var saved:Dictionary=w.duplicate(true);await reenter();j=g.jianzi;approach(j.ID);tap(KEY_E);w=j.work(g)
	check(w.phase=="air" and w.count==1 and absf(w.x-saved.x)<1 and absi(w.goal-saved.goal)==0,"returning to the yard resumes the same volley and target")
	var before:Vector2=Vector2(w.x,w.h);key(KEY_D,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);flow(.8);key(KEY_D,false)
	check(Vector2(w.x,w.h)==before,"switching away freezes the airborne shuttle and releases movement")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	var wanted:float=w.x+w.vx*(w.vh+sqrt(w.vh*w.vh+2*j.GRAVITY*(w.h-72.)))/j.GRAVITY-26
	click_book(Vector2(wanted,j.GROUND));wait_for_foot(w);click_book(j.RIGHT.get_center())
	check(w.count==2 and w.vx>0 and w.vx<120,"stop under the shadow and give the second kick less forward speed")
	flow(2.)
	check(w.phase=="ground" and g.notes.has("shuttle_ring") and g.world.get("shuttle_rings",0)==1,"a real kicked arc lands in the far chalk ring, x="+str(w.x))
	await capture("花毽落在对面的粉圈里")
	click_book(Vector2(w.x,j.GROUND-3));flow(1.3);tap(KEY_J);wait_for_foot(w);tap(KEY_J)
	check(w.count==1 and w.vx<0 and w.goal==0 and g.world.shuttle_best==2,"throw back from the opposite end and kick left, keeping the best volley")
	tap(KEY_ESCAPE);use("home");question_at("mother","告诉娘毽子落进粉圈了")
	check(g.screen=="talk" and str(g.lines).contains("择菜"),"after a successful round mother remembers the family game")
	finish_talk();g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SHUTTLECOCK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
