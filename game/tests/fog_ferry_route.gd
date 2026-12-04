extends "res://tests/hand_to_person_route.gd"

func drift(seconds:float)->void:
	for i in ceili(seconds*30.):g._process(1./30.)

func begin(again:bool=false)->void:
	question_at("boatwoman","接着给卖豆腐的小船引路" if again else "替沈娘举岸灯，引雾里的小船靠埠")
	check(g.screen=="fog_ferry","receive the lantern from the live ferrywoman")

func shove(to:float)->void:
	var f=g.fog_ferry;drag_piece(Vector2(f.lantern_x,f.RAIL_Y),Vector2(to,f.RAIL_Y))

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("fog-ferry-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");begin();var f=g.fog_ferry
	check(not g.world.lamp and not g.local_spots.has(f.ID),"the shore lamp is available on the first trip from home")
	drift(.6);check(f.boat==f.START and not f.shutter,"the boat waits while the lantern is hooded")
	click_book(f.lamp_box().get_center()+Vector2(0,9));drift(4.5)
	check(f.shutter and f.blocked and f.boat.y<204. and not g.notes.has("tofu_boat_witness"),"leaving the light straight ahead brings the boat up to the first shallow rock")
	shove(462.);drift(2.3)
	check(not f.blocked and f.boat.x<505. and f.boat.y>200.,"steer sideways into the free water")
	click_book(f.lamp_box().get_center()+Vector2(0,9));drift(.8);var waiting:Vector2=f.boat;drift(.65)
	check(waiting.distance_to(f.boat)<.1 and not f.shutter,"covering the real lantern stops the ferryman")
	tap(KEY_ESCAPE);await reenter();begin(true);f=g.fog_ferry
	check(f.boat.distance_to(waiting)<.5 and not f.shutter and absf(f.lantern_x-462.)<1,"the boat and sliding lantern wait at their saved positions")
	tap(KEY_SPACE);drift(.65)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var still:Vector2=f.boat;drift(.8)
	check(f.boat==still and not f.shutter and f.rest,"losing focus shields the light and stops the boat")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_SPACE);drift(1.1)
	await capture("雾里豆腐船顺着岸灯绕过浅石")
	shove(335.);drift(2.8)
	check(f.blocked and f.boat.y<270.,"the inner cluster of stones also catches an early turn")
	for i in 5:tap(KEY_RIGHT)
	drift(4.4);check(f.boat.y>305. and not f.docked(g),"pass the second shoal without tying up in open water")
	for i in 9:tap(KEY_LEFT)
	drift(5.5)
	check(f.docked(g) and g.notes.has("tofu_ferry_in") and not g.notes.has("tofu_boat_witness") and g.local_spots.has(f.ID),"the ferry itself is present before the player asks any questions")
	await capture("豆腐船系上西渡的空桩")
	tap(KEY_ESCAPE);await reenter();f=g.fog_ferry;approach(f.ID);g._process(.4)
	click_book((f.WORLD_BOAT.get_center()-g.cam)*g.zoom_factor);arrive()
	check(g.screen=="talk" and g.speaker=="周伯" and g.lines[0].contains("低阶") and g.notes.has("tofu_boat_witness") and not g.world.lamp and not g.notes.has("report"),"walk back to the visible tied boat; the witness only supplies the clue he observed")
	await capture("西渡船上问周伯见过什么");finish_talk()
	approach("lamp");tap(KEY_E)
	check(g.screen=="interact" and g.menu_items().has("看看桩边的木托"),"follow his clue to the original main-story lamp without a prerequisite")
	tap(KEY_ESCAPE);choose_at("rack","拿起借用台上的长钩")
	approach("lamp");tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
	read_lamp_dent();check(g.world.identified,"recover and recognize the family lamp by following the man's clue on the actual river")
	approach(f.ID);tap(KEY_E)
	check(g.screen=="talk" and g.lines[0].begins_with("是这盏"),"the same man now recognizes the lamp the player brought back")
	click_book(f.WORDS.get_center());click_book(f.WORDS.get_center())
	check(g.screen=="walk","the witness's painted dialogue card accepts the player's clicks")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("FOG_FERRY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
