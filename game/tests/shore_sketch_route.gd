extends "res://tests/float_sketchbook_route.gd"

func look_at(id:String)->Vector2:
	for i in g.glance.points.size()+1:
		var at:int=g.glance.nearest()
		if at>=0 and g.glance.points[at].id==id:return g.glance.points[at].at
		tap(KEY_F)
	check(false,"visible world detail "+id+" in "+g.room+"/"+g.screen+" at "+str(g.hero)+" points "+str(g.glance.points.map(func(p):return [p.id,p.at])));return Vector2.ZERO

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("shore-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");choose_at("inlet","取木片，系一条红布");tap(KEY_RIGHT);tap(KEY_E);tap(KEY_E)
	check(g.screen=="walk" and g.world.drift=="moving","launch the ribbon from the channel at the start of a new game")
	approach("outlet");tap(KEY_E);pick("蹲在石嘴边等一眼");g._process(.48);g._process(22.)
	recover_west_float();visit_mother()
	var book=g.float_sketchbook
	check(book.row(g).order==[3,1,0] and book.row(g).knot==1,"a real north launch leaves three distinct illustrations")
	click_book(book.TAKE.get_center())
	check(g.screen=="walk" and g.room=="home" and g.world.shore_sketch_site==3,"take a loose page from Ma's table without moving the player")
	tap(KEY_X);look_at("mother")
	if not failures.is_empty():quit(1);return
	tap(KEY_E)
	check(g.glance.reply.contains("低柳") and not book.carried(g).has("checked"),"a real person in the kitchen cannot match the west bank")
	tap(KEY_X);use("exit");approach("drift_west");g._process(.3);tap(KEY_X)
	var willow:=look_at("drift_west");await capture("举起手里的小画，在西渡岸边找那枝低柳")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);check(g.screen=="walk" and not book.carried(g).has("checked"),"looking then leaving the window marks nothing")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);click_book(g.glance.BUTTON.get_center());willow=look_at("drift_west");click_book(willow)
	check(g.screen=="scene_glance" and book.carried(g).checked==[3] and g.world.shore_sketch_site==1,"clicking the actual willow marks only that picture and unfolds the outlet")
	tap(KEY_ESCAPE);await reenter();book=g.float_sketchbook
	check(book.carried(g).checked==[3] and g.world.shore_sketch_site==1,"restart keeps a particular paper in hand and its previous shore")
	approach("outlet");g._process(.4);tap(KEY_X);look_at("outlet");tap(KEY_ENTER)
	check(book.carried(g).checked==[3,1] and g.world.shore_sketch_site==0,"the keyboard compares the true stone mouth")
	tap(KEY_Q);check(g.screen=="walk" and book.carried(g).is_empty(),"stow the sketch without losing completed comparisons")
	tap(KEY_TAB);tap(KEY_V);tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_R)
	approach("inlet");g._process(.5);tap(KEY_X);look_at("inlet");tap(KEY_ENTER)
	check(g.screen=="walk" and book.carried(g).is_empty() and book.sheets(g)[0].checked==[3,1,0],"recognize each of three shores on foot")
	tap(KEY_TAB);tap(KEY_V);check(not book.row(g).filed,"comparing actual shores does not file an out-of-order drawing")
	await capture("走过的三处水岸在画角留下三枚小印")
	tap(KEY_ESCAPE);tap(KEY_TAB);approach("inlet");tap(KEY_R);tap(KEY_LEFT);tap(KEY_E);tap(KEY_E)
	tap(KEY_TAB);tap(KEY_V)
	check(book.sheets(g).size()==2 and not book.row(g).has("checked") and book.row(g).knot==0,"another trip does not inherit earlier recognition marks")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SHORE_SKETCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
