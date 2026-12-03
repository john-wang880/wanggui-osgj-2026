extends "res://tests/eaves_garden_route.gd"

func counter()->void:
	question_at("boatwoman","拿半张渡条找沈娘合存根")
	check(g.screen=="ferry_tickets","the live ferrier lays three stubs on her counter")

func inspect_pocket()->void:
	tap(KEY_Q)
	var i:int=g.carried_items().find(g.stub.ITEM)
	check(i>=0,"the same physical ticket is in the player's pocket")
	if i<0:return
	while g.focus!=i:tap(KEY_S)
	tap(KEY_E);check(g.screen=="ferry_tickets" and g.stub.origin=="bag","examine the carried piece away from the ferrier")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("ticket-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);question_at("mother","问爹几时离的家")
	var stub=g.stub
	var boxes:Array=stub.boxes(g.renderer,g,g.renderer.speech_rect())
	check(boxes.size()>0,"the actual characters in Ma's spoken line can be questioned")
	await capture("在娘的原话里追问西渡还有客")
	boxes=stub.boxes(g.renderer,g,g.renderer.speech_rect())
	click_book(boxes[0].get_center())
	check(g.screen=="talk" and g.lines[0].contains("放在桌角") and not g.world.get("home_stub",false),"asking for details reveals where to look without taking an object")
	finish_talk();approach(stub.ID);tap(KEY_E);finish_talk()
	check(g.notes.has("ferry_guest_stub") and not g.local_spots.has(stub.ID),"take the visible half ticket from the corner of the actual dinner table")
	inspect_pocket();tap(KEY_2);tap(KEY_E)
	check(not g.notes.has("ferry_guest_pair"),"holding only the home half cannot identify the number of guests")
	if g.screen=="bag":tap(KEY_Q)
	use("exit");counter()
	drag_piece(stub.TRAY[0],stub.SEAT);check(stub.words.contains("红印岔开") and not g.notes.has("ferry_guest_pair"),"wrong ticket can be held against the original and its seal disagrees")
	tap(KEY_2);drag_piece(stub.pos,stub.SEAT)
	check(stub.words.contains("正一倒") and not g.notes.has("ferry_guest_pair"),"correct piece upside down still cannot be read across the join")
	tap(KEY_ESCAPE);await reenter();counter();stub=g.stub
	check(stub.selected==1 and stub.upside[1] and stub.pos.distance_to(stub.SEAT)<1,"return to exactly the same unfinished pairing")
	tap(KEY_R);tap(KEY_LEFT);tap(KEY_LEFT);tap(KEY_E)
	check(not g.notes.has("ferry_guest_pair"),"the correct rotation alone is insufficient")
	tap(KEY_RIGHT);tap(KEY_RIGHT);tap(KEY_E)
	check(g.notes.has("ferry_guest_pair") and not g.world.has("ticket_work"),"the notch, paper fibres and red stamp finally form a single ticket")
	await capture("两边的红印合成西渡候船二客")
	tap(KEY_ESCAPE);inspect_pocket();check(g.notes.has("ferry_guest_pair"),"the joined ticket can be examined from the bag")
	tap(KEY_ESCAPE);tap(KEY_Q);use("home")
	question_at("mother","把合好的候船条给娘看")
	check(g.speaker=="阿芸" and g.lines[0].contains("两位"),"bring the corroborated reservation home without inferring that anyone boarded")
	finish_talk();await reenter();check(g.notes.has("ferry_guest_pair") and not g.local_spots.has(stub.ID),"no duplicate paper after reloading in the kitchen")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	chapter_file=dest.path_join("stub-first-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use(g.stub.ID);question_at("mother","问娘桌边那半张渡条")
	check(g.lines[0].contains("你手里") and not g.notes.has("departure"),"finding the paper before questioning Ma has its own conversation")
	finish_talk();question_at("mother","问爹几时离的家");tap(KEY_F)
	check(g.lines[0].contains("你手里"),"a keyboard player can follow up the underlined words too")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("FERRY_TICKET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
