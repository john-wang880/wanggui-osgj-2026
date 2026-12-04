extends "res://tests/hand_to_person_route.gd"

func read_site(i:int)->void:
	var route=g.heel_walk
	if not walk(route.PLACES[i]):return
	tap(KEY_Z)
	check(g.screen=="heel_walk" and route.site==i,"crouch at the footprint physically beside the player: "+str(i))

func wipe_heel()->void:
	var h=g.heel_walk
	drag_piece(h.heel()-Vector2(57,0),h.heel()+Vector2(57,0))
	check(h.can_read(),"one broad sweep clears the water from the actual heel")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("heel-walk-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	use("exit");walk(Vector2(416,551));tap(KEY_Z)
	check(g.screen=="walk","walking past a footprint cannot create a tracing")
	use("home");use(g.heel_trail.HOME_ID)
	var heel=g.heel_trail
	drag_piece(heel.at,heel.HOME_PRINT+Vector2(-8,10));tap(KEY_E)
	check(g.notes.has("heel_tracing") and heel.offset(g).length()>6,"the actual sheet preserves the offset of the door print")
	tap(KEY_ESCAPE);use("exit");var h=g.heel_walk
	click_book(h.tab(g).get_center());check(not h.unfolded(g),"fold the paper out of the street view")
	tap(KEY_Z);check(h.unfolded(g) and g.screen=="walk","take it back out with the keyboard")
	g._process(.35)
	var p:Vector2=(h.PLACES[0]-g.cam)*g.zoom_factor
	click_book(p);check(g.screen=="walk" and g.scene_walk.destination.is_finite(),"a distant impression requires walking to the matching flagstone")
	arrive();g._process(.45)
	click_book((h.PLACES[0]-g.cam)*g.zoom_factor)
	check(g.screen=="heel_walk" and h.site==0,"touch the actual track to look down")
	await capture("低头看石板上还没抹开的水")
	tap(KEY_E);check(not h.noted(g,0),"guessing without uncovering the heel cannot record a match")
	drag_piece(h.STONE-Vector2(50,79),h.STONE+Vector2(50,-79))
	check(not h.can_read(),"wiping only the toe leaves the binding under water")
	mouse(h.heel(),true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);lift_at(h.heel()+Vector2(54,0));mouse(h.heel(),false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);check(not h.rubbing and not h.can_read(),"losing focus never finishes a stroke")
	wipe_heel();tap(KEY_R)
	check(g.screen=="heel_walk" and not h.noted(g,0),"the player must compare rather than flag every wet mark")
	await capture("石板鞋跟与手里那张拓印")
	click_book(h.SAME.get_center());check(h.noted(g,0) and not g.notes.has("heel_walk_west"),"a single physical match cannot identify the whole route")
	read_site(3)
	for i in 5:tap(KEY_RIGHT)
	check(h.can_read(),"there is a keyboard sweep across the heel")
	tap(KEY_E);check(g.screen=="heel_walk" and not h.noted(g,3),"a similar woven toe is not the owner's mended heel")
	click_book(h.OTHER.get_center());read_site(4);wipe_heel();tap(KEY_R)
	check(g.notes.has("heel_walk_bridge") and not g.notes.has("heel_walk_west"),"the optional branch establishes a different pair of shoes on the bridge")
	await reenter();h=g.heel_walk
	check(h.noted(g,0) and h.noted(g,4) and not h.noted(g,2),"keep the exact inspected impressions across saves")
	read_site(2);wipe_heel();tap(KEY_E)
	check(not g.notes.has("heel_walk_west"),"finding the last mark alone does not prove continuous passage")
	read_site(1);wipe_heel();tap(KEY_E)
	check(g.notes.has("heel_walk_west") and not g.notes.has("heel_quay") and not g.notes.has("heel_witness"),"the three traced stones establish a route without inventing an eyewitness")
	g._process(.5);await capture("拿着拓印沿西岸找脚步")
	question_at("boatwoman","问沈娘这行鞋印是谁的")
	check(g.notes.has("heel_witness") and g.world.get("landing_partner",false) and not g.world.lamp,"only the ferrier can name the person and offer her net")
	finish_talk();use("scoop_post")
	check(g.screen=="landing_lamp","the investigation leads into the original recovery of the father's lamp")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("HEEL_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
