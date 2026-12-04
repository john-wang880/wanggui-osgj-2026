extends "res://tests/rail_sieve_route.gd"

func visit_mother()->void:
	use("home");approach("mother");tap(KEY_E);pick("跟娘摊开红布木浮的行水画")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("trip-drawings-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");bridge_basket();var sieve=g.rail_sieve;var book=g.float_sketchbook
	drag_piece(sieve.HOME,sieve.drift(.67));release_marked(1)
	tap(KEY_TAB);tap(KEY_V)
	check(g.screen=="float_sketchbook" and book.row(g).order==[0],"open a real launch sketch from the first fresh notebook note")
	tap(KEY_E);check(not g.notes.has("float_sketch_filed"),"a launch by itself is not a complete journey")
	tap(KEY_ESCAPE);tap(KEY_TAB);g._process(22.)
	check(sieve.caught(g) and book.sheets(g)[0].order==[0],"an unattended catch makes no drawing of the mouth or the sieve")
	approach("bridge");g._process(.3);point_world(sieve.PROP.get_center());tap(KEY_E);tap(KEY_E);tap(KEY_ESCAPE);g._process(22.)
	recover_west_float();visit_mother();book=g.float_sketchbook
	check(g.screen=="float_sketchbook" and book.row(g).order==[3,2,0] and book.row(g).knot==1,"only the double tail's three firsthand locations are placed on Ma's desk")
	tap(KEY_E);check(not book.row(g).filed and book.words.contains("先放"),"Ma lets an out-of-order account be revised")
	var last:Rect2=book.card(g,2)
	mouse(last.get_center(),true);pointer_move(book.card(g,0).get_center());g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(book.card(g,0).get_center(),false)
	check(book.grip<0 and book.row(g).order==[3,2,0],"switching windows puts the loose drawing back")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);drag_piece(last.get_center(),book.card(g,0).get_center())
	check(book.row(g).order==[0,3,2],"move a real illustration instead of selecting an answer")
	await capture("娘的桌上摊开了这一次的红布行水画")
	tap(KEY_ESCAPE);await reenter();approach("mother");tap(KEY_E);pick("跟娘摊开红布木浮的行水画");book=g.float_sketchbook
	check(book.row(g).order==[0,3,2],"the partially arranged page survives a proper application restart")
	tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_SPACE);tap(KEY_LEFT);tap(KEY_SPACE);tap(KEY_E)
	check(book.row(g).filed and book.row(g).order==[0,2,3] and g.notes.has("float_sketch_filed"),"a full keyboard route files just the witnessed stages in chronological order")
	await capture("北渠、柳桥和西渡的三幅画夹进了手记")
	tap(KEY_ESCAPE);use("exit");approach("inlet");tap(KEY_R);tap(KEY_LEFT);tap(KEY_E);tap(KEY_E)
	approach("outlet");tap(KEY_E);pick("蹲在石嘴边等一眼");g._process(.48);g._process(22.)
	recover_west_float();visit_mother();book=g.float_sketchbook
	check(book.row(g).knot==0 and book.row(g).order==[3,1,0],"a different trip draws the witnessed outlet without borrowing the old bridge picture")
	tap(KEY_UP);check(book.row(g).filed and book.row(g).knot==1 and book.row(g).order==[0,2,3],"turn back to the filed double tail without disturbing either trip")
	tap(KEY_ESCAPE);tap(KEY_TAB)
	for i in g.notes.size():
		if g.current_note()=="float_sketch_filed":break
		tap(KEY_S)
	check(g.current_note()=="float_sketch_filed","find the actual filed drawing note")
	click_book(g.fieldbook.ALBUM_BUTTON.get_center());check(g.screen=="float_sketchbook" and book.row(g).filed and book.row(g).knot==1,"the journal entry opens the filed trip using the mouse, even when a newer draft exists")
	g.hush();g.writer.poll(true);await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("FLOAT_SKETCHBOOK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
