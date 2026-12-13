extends "res://tests/lamplight_route.gd"

func from_window(stair:String="up_front")->void:
	if g.room=="market":
		g.scene_walk.visit(g,stair)
		for i in 360:
			if not g.scene_walk.destination.is_finite():break
			g._physics_process(1./60.)
		check(g.room=="loft","take the stairs back up")
	use("loft_window")
	check(g.room=="loft" and g.screen=="loft_window","return to the upstairs window")

func follow_down()->void:
	for i in 1050:
		if not g.scene_walk.destination.is_finite():break
		g._physics_process(1./60.)
	g._process(.8)
	check(g.room=="market" and g.scene_walk.after_stairs=="","took the stairs into the real street")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("look-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");from_window()
	var pane=g.loft_pane
	var rack:Vector2=pane.screen(Vector2(341,248))
	var woman:Vector2=pane.screen(Vector2(274,287))
	var at:Vector2=g.hero
	mouse(rack,true);move_ring(rack+Vector2(45,0));mouse(rack,false)
	check(g.screen=="loft_window","a drag back to the cloth does not start a walk")
	move_ring(rack);await capture("rack")
	click_book(rack)
	check(g.hero==at and g.scene_walk.spot_id=="down_front" and not g.world.get("dyeturn",false),"walk to the front stairs rather than flipping from the window")
	ticks(12);tap(KEY_S)
	check(not g.scene_walk.destination.is_finite() and g.scene_walk.after_stairs=="","a manual step cancels both legs")
	from_window();click_book(rack);follow_down()
	check(g.screen=="interact" and g.source=="dyer" and not g.notes.has("cloth_vine"),"the rack still requires an action")
	await capture("below")
	tap(KEY_ESCAPE);from_window()
	move_ring(woman);check(pane.choice==1,"the prompt follows the visitor under the cursor");await capture("woman")
	click_book(woman);follow_down()
	check(g.screen=="interact" and g.source=="xiaoman","a tap on Xiao Man opens her own conversation")
	tap(KEY_ESCAPE);from_window()
	tap(KEY_F);tap(KEY_F);await capture("sample")
	tap(KEY_T);follow_down()
	check(g.screen=="swatch" and not g.notes.has("cloth_swatch"),"no observation awarded until the player actually turns the swatch")
	tap(KEY_ESCAPE);from_window();tap(KEY_D)
	await capture("back")
	click_book(pane.screen(g.Loft.BACK_STAIR));follow_down()
	check(g.screen=="walk" and g.hero.y>700 and not g.scene_walk.destination.is_finite(),"walk down the back stairs, then leave the walker in control")
	await capture("south")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("WINDOW_STAIRS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
