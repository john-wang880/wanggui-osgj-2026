extends "res://tests/notebook_route.gd"

var travelled := 0.0

func tick_walk() -> void:
	var before: Vector2 = g.hero
	g._physics_process(1.0/60)
	g._process(1.0/60)
	var delta: float = before.distance_to(g.hero)
	if delta > 0:
		check(delta < 4 and g.can_stand(g.hero), "every step lands on reachable ground")
		travelled += delta

func finish_leg(room: String, id: String) -> void:
	for n in 1600:
		if g.scene_walk.pin_id.is_empty(): break
		tick_walk()
	check(g.screen == "walk" and g.room == room, "the route waits at " + room + "/" + id)
	check(g.closest().get("id", "") == id, "E can now select " + id + " at " + str(g.hero))
	check(not g.scene_walk.destination.is_finite() and not g.scene_view.pin_steps.visible, "no remaining guidance at " + id)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("steps-%d.cfg" % Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	tap(KEY_O)
	check(not g.scene_walk.destination.is_finite(), "no pin means no automatic walk")
	pick_place("tea")
	tap(KEY_O)
	check(g.scene_walk.pin_id == "exit", "O before the first map frame starts a guided leg")
	for n in 600:
		tick_walk()
		if travelled > 15: break
	check(travelled > 15 and g.scene_view.pin_steps.visible, "on the way to the door")
	tap(KEY_O)
	var here_before: Vector2 = g.hero
	tick_walk()
	check(g.hero == here_before and g.scene_walk.pin_id.is_empty(), "O stops")
	tap(KEY_M)
	tick_walk()
	check(not g.scene_view.pin_steps.visible and not g.scene_walk.can_follow(g), "M hides guidance")
	tap(KEY_M)
	tick_walk()
	click_book(g.scene_walk.FOLLOW.get_center())
	check(g.scene_walk.pin_id == "exit", "mouse starts a leg")
	finish_leg("home", "exit")
	check("E" in g.Hints.pin_step(g), "threshold cue changes from compass to action")
	tap(KEY_E)
	tick_walk()
	check(g.scene_view.pin_steps.visible, "the bridge route is visible on the first frame")
	tap(KEY_O)
	for n in 900:
		tick_walk()
		if g.hero.x > 340: break
	check(g.room == "street" and g.hero.x > 340, "leaving the west bank")
	key(KEY_A, true)
	tick_walk()
	key(KEY_A, false)
	check(not g.scene_walk.destination.is_finite(), "manual input takes over")
	tap(KEY_O)
	tap(KEY_X)
	check(g.screen == "scene_glance" and not g.scene_walk.destination.is_finite(), "looking around stops the walk")
	tap(KEY_ESCAPE)
	tap(KEY_O)
	finish_leg("street", "tea")
	tap(KEY_E)
	tap(KEY_O)
	finish_leg("tea", "teaman")
	check(g.guide_target.is_empty() and g.screen == "walk", "no automatic conversation")
	g.enter("marsh", Vector2(398,479), 2)
	pick_place("hide")
	var start: float = travelled
	tap(KEY_O)
	finish_leg("marsh", "blind")
	var long_way := travelled - start
	choose_at("winch","收绳，放下浮桥跳板")
	g.enter("marsh", Vector2(398,479), 2)
	pick_place("hide")
	start = travelled
	tap(KEY_O)
	finish_leg("marsh", "blind")
	check(long_way > travelled - start + 180, "lowered ramp shortens the real walk")
	g.enter("home", g.Map.SPAWN.home, 0)
	var mark: Vector2 = g.hero + Vector2(0, 98)
	g.map_mark = {"room":"home", "p":mark, "from_map":true}
	g.guide_target = g.Mark.ID
	tap(KEY_O)
	for n in 600:
		tick_walk()
		if g.scene_walk.pin_id.is_empty(): break
	check(g.hero.distance_to(mark) < g.Mark.ARRIVAL and g.guide_target.is_empty(), "short hand-drawn route ends at its actual mark")
	var final_foot: Vector2 = g.hero
	g.map_mark = {"room":"home", "p":Vector2(80, 80), "from_map":true}
	g.guide_target = g.Mark.ID
	tap(KEY_O)
	for n in 800:
		tick_walk()
		if g.scene_walk.pin_id.is_empty(): break
	check(not g.scene_walk.destination.is_finite() and g.hero == final_foot and not g.scene_view.pin_steps.visible, "unreachable mark never moves the player")
	print("PIN_WALK ", JSON.stringify({"passed":failures.is_empty(),"errors":failures,"distance":roundi(travelled)}))
	g.hush()
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.2).timeout
	quit(0 if failures.is_empty() else 1)
