extends "res://tests/hand_to_person_route.gd"

func cycle_to(id:String)->bool:
	for i in g.glance.points.size()+1:
		var at:int=g.glance.nearest()
		if at>=0 and g.glance.points[at].id==id:return true
		tap(KEY_F)
	check(false,"visible inspection point "+id);return false

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("glance-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);g._process(.6)
	var look=g.glance
	var foot:Vector2=g.hero;var notes:Array=g.notes.duplicate()
	click_book(look.BUTTON.get_center())
	check(g.screen=="scene_glance" and look.visible and g.hero==foot,"open the scene itself for a closer look directly from first spawn")
	if g.screen!="scene_glance":quit(1);return
	check(look.nearest() >= 0, "opening the glance already has a visible detail to read")
	var start: int = look.nearest()
	var origin: Vector2 = look.eye
	var dir := Vector2.RIGHT
	var step := KEY_RIGHT
	if look.next_detail(origin, dir, start) < 0:
		dir = Vector2.LEFT
		step = KEY_LEFT
	tap(step)
	check(look.nearest() != start and (look.eye - origin).dot(dir) > 0, "arrow key selects a real detail on that side of the room")
	var selected: int = look.inspected
	lift_at(Vector2(480, 300))
	if look.nearest() < 0:
		check(look.inspected == selected, "crossing empty space keeps the current reading card")
	if not cycle_to(g.stub.ID):quit(1);return
	check(look.points[look.nearest()].title=="碗边的半张纸" and not g.world.get("home_stub",false),"a fresh eye only sees a torn edge and red ink")
	tap(KEY_RIGHT);tap(KEY_LEFT);check(g.hero==foot and g.notes==notes,"moving one's gaze takes no steps and awards no evidence")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);check(g.screen=="walk" and not look.visible,"losing focus puts the camera back without picking anything up")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	question_at("mother","问爹几时离的家");var cards:Array=g.stub.boxes(g.renderer,g,g.renderer.speech_rect())
	click_book(cards[0].get_center());finish_talk()
	walk(Vector2(372,596));g._process(.5)
	tap(KEY_X);var paper:Vector2=(g.stub.PROP.get_center()-g.cam)*g.zoom_factor;lift_at(paper)
	var index:int=look.nearest()
	check(index>=0 and look.points[index].id==g.stub.ID and look.points[index].title.contains("娘说"),"the exact same paper now recalls Ma's testimony")
	await capture("听娘提过桌角再看那半张纸")
	lift_at(Vector2(470, 300))
	var approach_button: Vector2 = look.walk_button().get_center()
	lift_at(approach_button)
	click_book(approach_button)
	check(g.screen=="walk" and g.scene_walk.spot_id==g.stub.ID and not g.world.get("home_stub",false),"accepting a faraway detail starts a walk through the kitchen")
	key(KEY_A,true);ticks(2);key(KEY_A,false)
	check(not g.scene_walk.destination.is_finite() and not g.world.get("home_stub",false),"turn away midway and the ticket stays on the table")
	tap(KEY_X);cycle_to(g.stub.ID);tap(KEY_E);arrive();finish_talk()
	check(g.notes.has("ferry_guest_stub") and g.world.get("home_stub",false),"arrive within arm's reach to physically pick up the actual ticket")
	tap(KEY_X)
	check(look.points.all(func(p):return p.id!=g.stub.ID),"lifting the ticket removes its detail from the visible table")
	tap(KEY_ESCAPE);use("exit");await reenter();look=g.glance
	tap(KEY_X);cycle_to("boatwoman")
	check(look.points[look.nearest()].words.contains("渡条"),"on the street the same carried clue gives the ferrier a different observation")
	await capture("带着渡条在人群里认出沈娘")
	tap(KEY_ENTER);arrive()
	check(g.screen=="interact" and g.source=="boatwoman","the real path ends at the real ferrier conversation")
	tap(KEY_ESCAPE);walk(Vector2(470,652));g._process(.55);tap(KEY_X);cycle_to("lamp")
	var before:int=g.notes.size();tap(KEY_X)
	check(g.screen=="walk" and g.notes.size()==before and not g.world.lamp,"merely noticing a floating tray leaves the lamp in the water")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("SCENE_GLANCE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
