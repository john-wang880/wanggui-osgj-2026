extends "res://tests/pocket_roll_route.gd"

func ask_and_take()->void:
	choose_at("mother","替娘去茶铺捎张字条")
	check(g.umbrella.stage(g)=="note" and not g.world.get("oil_umbrella",false),"mother gives only her fresh, legible note")
	walk(Vector2(320,802));walk_time(.4)
	point_world(g.umbrella.STAND.get_center());finish_talk()
	check(g.active=="umbrella" and not g.local_spots.has("home_umbrella"),"take the real folded umbrella by the west doorpost")
	tap(KEY_Q);drag_item(item_at("给茶伯的字条"),g.pocket.KEEPERS[0]);tap(KEY_Q)
	use("exit");walk(Vector2(322,463))

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("eaves-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);ask_and_take();var u=g.umbrella
	tap(KEY_Z);walk_time(2.4)
	check(u.spread(g) and u.wet(g)==0 and g.world.get("sheltered_ink",false),"the umbrella leans into west-eave runoff and keeps the actual note dry")
	await capture("家门口迎着檐水偏伞")
	walk(Vector2(492,515));tap(KEY_X);walk(Vector2(1218,468));walk_time(2.8)
	check(u.zone(g.hero)==1 and u.wet(g)==0 and u.lean(g)>.8,"cross onto the east stones and shelter against the opposite slant")
	tap(KEY_1);check(g.screen=="eaves_note","read mother's real note from the cloth tie")
	await capture("在桥东展看没洇的字条");tap(KEY_ESCAPE)
	use("tea");choose_at("teaman","把娘的字条递给茶伯")
	check(u.stage(g)=="packet" and g.notes.has("dry_tea_note") and not g.carried_items().has(u.NOTE),"a legible order is exchanged for a real osmanthus packet")
	use("exit");await reenter();u=g.umbrella
	check(u.stage(g)=="packet" and g.carried_items().has(u.PACKET),"the fresh flowers survive a restart in transit")
	use("home");choose_at("mother","把茶伯包的桂花递给娘")
	check(u.stage(g)=="home" and g.notes.has("osmanthus_home") and not g.carried_items().has(u.PACKET),"hand the actual flowers to mother once")
	g.hush();g.writer.poll(true);await create_timer(.26).timeout;cleanup()
	chapter_file=dest.path_join("eaves-rain-%d.cfg"%Time.get_ticks_usec());spawn();tap(KEY_ENTER);ask_and_take();u=g.umbrella
	tap(KEY_SPACE);walk_time(1.53);check(not u.spread(g) and u.wet(g)>=2,"a folded umbrella lets the note catch drops")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var held_wet:int=u.wet(g);walk_time(2.0)
	check(u.wet(g)==held_wet,"no new ink damage while the game is unfocused")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_SPACE);tap(KEY_X);walk_time(1.65)
	check(u.wet(g)>=3,"leaning the wrong way lets wind-driven water reach the ink")
	tap(KEY_1);await capture("被檐水洇开的花字");tap(KEY_ESCAPE);await reenter();u=g.umbrella
	var cap:Vector2=(g.hero+Vector2(9+u.lean(g)*22,-101)-g.cam)*g.zoom_factor
	mouse(cap,true);move_hand(cap-Vector2(100,0));mouse(cap-Vector2(100,0),false)
	check(u.lean(g)<-.7 and u.wet(g)>=3,"a mouse drag tilts the real canopy; existing marks stay in the paper")
	use("tea");choose_at("teaman","把娘的字条递给茶伯")
	check(g.screen=="interact" and g.source=="eaves_order","the keeper asks rather than reading destroyed writing")
	pick("是炒青茶叶吧");check(u.stage(g)=="note","an incorrect recollection yields no parcel")
	choose_at("teaman","把娘的字条递给茶伯");pick("娘说要桂花")
	check(u.stage(g)=="packet" and not g.notes.has("dry_tea_note"),"the smudged route can be completed by remembering mother's order")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("EAVES_NOTE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
