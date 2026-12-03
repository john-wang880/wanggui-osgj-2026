extends "res://tests/ferry_ticket_route.gd"

func lift_at(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at;root.push_input(e,true)

func face(id:String)->Vector2:
	g._process(.5)
	var who:Vector2=g.local_spots[id].p
	return (who-Vector2(0,33 if id=="douzi" else 56)-g.cam)*g.zoom_factor

func hold_to(id:String)->Vector2:
	var point:=face(id)
	check(Rect2(0,0,960,540).has_point(point),"the person is visible on the player's screen")
	mouse(g.pocket.quick_rect(0).get_center(),true);lift_at(point)
	check(g.handoff.dragging and g.handoff.target(g,point)==id,"the actual drawn character is under the lifted paper: "+id)
	return point

func give_to(id:String)->void:
	var point:=hold_to(id)
	mouse(point,false);arrive()

func tie_second(name_:String)->void:
	tap(KEY_Q)
	var items:Array=g.carried_items()
	var i:int=items.find(name_)
	check(i>=0,"a second loop can only be tied with a real object")
	if i<0:return
	while g.focus!=i:tap(KEY_S)
	tap(KEY_2);tap(KEY_Q)

func load_guests()->void:
	spawn();pick("水街片段");pick("豆子的归路图")
	check(g.screen=="walk" and g.world.get("rescued",false),"enter the released late-game chapter from the title screen")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("hand-to-person-%d.cfg"%Time.get_ticks_usec())
	load_guests();use("home");use(g.stub.ID)
	check(g.pocket.ties(g)==[g.stub.ITEM,""],"finding the ticket with empty loops leaves the real paper within reach")
	click_book(g.pocket.quick_rect(0).get_center());check(g.screen=="ferry_tickets" and g.stub.origin=="walk","tapping without dragging still takes the ticket out")
	tap(KEY_ESCAPE);var empty:=Vector2(570,422)
	drag_piece(g.pocket.quick_rect(0).get_center(),empty)
	check(g.screen=="walk" and not g.scene_walk.destination.is_finite() and g.carried_items().has(g.stub.ITEM),"an empty drop returns the paper and cannot start a walk")
	var point:=hold_to("mother");g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(point,false)
	check(g.screen=="walk" and not g.scene_walk.destination.is_finite(),"focus loss reliably returns the item")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	use("exit")
	var at:=hold_to("boatwoman");mouse(at,false)
	check(g.screen=="walk" and g.scene_walk.destination.is_finite(),"a distant ferrier cannot receive a paper before we walk there")
	key(KEY_A,true);ticks(2);key(KEY_A,false);arrive()
	check(g.screen=="walk" and not g.scene_walk.destination.is_finite(),"steering away cancels the offer")
	give_to("douzi");check(g.screen=="talk" and g.speaker=="豆子" and not g.told.has("stub_douzi"),"a child cannot identify the torn half with its text missing")
	finish_talk();give_to("boatwoman");var stub=g.stub
	check(g.screen=="ferry_tickets" and stub.origin=="counter","walk within reach and hand the original to the actual ferrier")
	tap(KEY_2);tap(KEY_R);drag_piece(stub.pos,stub.SEAT);tap(KEY_ESCAPE)
	check(g.notes.has("ferry_guest_pair"),"the ferrier actually used the same ticket puzzle")
	approach("chengsu");tap(KEY_E)
	check(g.screen=="interact","through the normal face-to-face conversation")
	tap(KEY_1)
	check(g.screen=="talk" and g.speaker=="程素" and g.told.get("stub_chengsu",false) and not g.notes.has("ferry_guest_names"),"one genuine witness still leaves a second account to hear")
	finish_talk();tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.25).timeout;cleanup();load_guests()
	check(g.told.get("stub_chengsu",false) and not g.told.has("stub_douzi"),"the paper and first account survive reopening the same chapter")
	walk(Vector2(410,624));var child:=hold_to("douzi")
	await capture("在西渡把渡条递到豆子手里")
	child=face("douzi");lift_at(child);mouse(child,false);arrive()
	check(g.speaker=="豆子" and g.notes.has("ferry_guest_names"),"the child corroborates whose coins were on the counter")
	await capture("豆子认得那两枚船钱")
	finish_talk();use("home");approach("mother");g._process(.5);tap(KEY_E)
	var woman:Dictionary=g.Conversation.partner(g)
	check(g.screen=="interact" and not woman.is_empty(),"meet Ma face to face at the hearth after hearing the two guests")
	var offer:Rect2=g.handoff.rect(g.Conversation.box(g,woman),0);click_book(offer.get_center())
	check(g.screen=="talk" and g.speaker=="阿芸" and g.lines[0].contains("程素和豆子"),"handing the identified ticket back to Ma now names her neighbours")
	finish_talk();choose_at("mother","替娘去茶铺捎张字条")
	tie_second(g.umbrella.NOTE)
	approach("mother");g._process(.5);tap(KEY_E);tap(KEY_2)
	check(g.screen=="talk" and g.carried_items().has(g.umbrella.NOTE) and g.umbrella.stage(g)=="note","the wrong recipient leaves the original intact")
	finish_talk();use("exit");use("tea");approach("teaman");g._process(.5);tap(KEY_E);tap(KEY_2)
	finish_talk()
	if g.screen=="interact":pick("娘说要桂花")
	check(g.umbrella.stage(g)=="packet" and not g.carried_items().has(g.umbrella.NOTE),"the right recipient takes the actual note and returns a different item")
	tie_second(g.umbrella.PACKET);use("exit");use("home");approach("mother");g._process(.5);tap(KEY_E);tap(KEY_2)
	check(g.notes.has("osmanthus_home") and not g.carried_items().has(g.umbrella.PACKET),"the returned flowers reach Ma once and disappear from her daughter's loops")
	finish_talk()
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("HAND_TO_PERSON ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
