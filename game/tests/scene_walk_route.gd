extends "res://tests/notebook_route.gd"

func ground(point:Vector2)->void:
	click_book((point-g.cam)*g.zoom_factor)

func arrive()->void:
	for i in 700:
		if not g.scene_walk.destination.is_finite():return
		g._physics_process(1.0/60)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("walk-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	var home:Vector2=g.hero
	var foot:=home+Vector2(-65,58)
	ground(foot)
	g._physics_process(.016)
	check(g.hero!=home and g.scene_walk.destination.is_finite(),"a floor click starts an ordinary walk")
	await capture("点石板走过去")
	arrive()
	check(g.hero.distance_to(foot)<.3 and not g.moving,"arrive at the precise foot position")
	var dest2:=foot+Vector2(55,18)
	ground(dest2);key(KEY_A,true);g._physics_process(.016);key(KEY_A,false)
	check(not g.scene_walk.destination.is_finite() and g.hero.x<foot.x,"manual steps interrupt pointer movement")
	ground(g.local_spots.mother.p-Vector2(0,45))
	arrive()
	check(g.screen=="interact" and g.source=="mother" and g.hero.distance_to(g.local_spots.mother.p)<78,"click the visible resident to approach and talk")
	tap(KEY_ESCAPE)
	var old:Vector2=g.hero
	ground(Vector2(90,420))
	check(g.hero==old and not g.scene_walk.destination.is_finite(),"an inaccessible floor does not teleport the player")
	ground(foot);tap(KEY_TAB);tap(KEY_TAB)
	check(not g.scene_walk.destination.is_finite(),"reading does not leave an active walk")
	use("exit")
	var dest3:=Vector2(365,474)
	ground(dest3);arrive()
	check(g.room=="street" and g.hero.distance_to(dest3)<.3,"world clicks respect outdoor zoom and camera")
	ground(Vector2(410,492));tap(KEY_M)
	check(not g.scene_walk.destination.is_finite() and g.map_mark.is_empty(),"map controls do not create, overwrite or resume a scene path")
	g.world.board_locked=false
	g.enter("hinge",Vector2(615,514),0)
	ground(Vector2(1056,516));arrive()
	check(g.hero.distance_to(Vector2(615,514))<1 and not g.scene_walk.destination.is_finite(),"raised bridge refuses a walk to the separated far bank")
	g.world.board_locked=true;g.refresh_sketch_spots()
	ground(Vector2(1056,516));arrive()
	check(g.hero.distance_to(Vector2(1056,516))<.3,"the same crossing opens when the real bridge is down")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("SCENE_WALK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
