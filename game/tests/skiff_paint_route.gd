extends "res://tests/cup_mend_route.gd"

var paints:=0
var measures:={}
func painted()->void:
	paints+=1

func count_draws(label:String,action:Callable)->void:
	if not graphics:return
	# Flush the initial screen transition, which must always paint once.
	g._process(0.)
	await process_frame
	await RenderingServer.frame_post_draw
	paints=0
	for i in 12:
		action.call(i)
		g._process(1./60.)
		await process_frame
		await RenderingServer.frame_post_draw
	measures[label]=paints

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("paper-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	g.renderer.draw.connect(painted)
	tap(KEY_X)
	var s=g.skiff.sight
	var hover:=func(i:int): motion(Vector2(418.+i*3,210.))
	var still:=func(_i:int):pass
	await count_draws("riddle_rest",still)
	await count_draws("riddle_pass",hover)
	mouse(s.tips[0],true)
	await count_draws("riddle_drag",func(i:int):motion(Vector2(825,217-10*i)))
	mouse(s.ROOF,false)
	check(s.tips[0]==s.ROOF,"the red post still moves")
	await capture("roof")
	tap(KEY_ESCAPE)
	await count_draws("afloat",still)
	tap(KEY_E);g.fact("moon_cup");g.fact("cup_mate")
	select_note("cup_mate");tap(KEY_R);tap(KEY_V)
	await count_draws("desk_pass",hover)
	var c=g.journal_leaf.cup
	await count_draws("desk_hover",func(i:int):motion(c.TURN.get_center()+Vector2(i,0)))
	click_book(c.START);mouse(c.START,true)
	await count_draws("desk_drag",func(i:int):motion(c.START+Vector2((i+1)*21,0)))
	mouse(c.CENTER,false)
	check(g.notes.has(c.NOTE),"the shard still lands")
	await capture("desk")
	tap(KEY_ESCAPE);tap(KEY_R);tap(KEY_TAB)
	select_note("cup_together");tap(KEY_T);arrive();tap(KEY_F)
	var m=g.cup_mend
	await count_draws("mend_pass",hover)
	await count_draws("mend_hover",func(i:int):motion(m.BACK.get_center()+Vector2(i,0)))
	mouse(m.rack(1),true)
	await count_draws("mend_drag",func(i:int):motion(m.rack(1).lerp(m.pin(g,0),float(i+1)/12.)))
	mouse(m.pin(g,0),false)
	check(m.mask(g)==1,"the brass feet still align")
	await capture("pin")
	if graphics:
		for id in ["riddle_rest","riddle_pass","desk_pass","mend_pass"]:
			check(measures[id]==0,"no idle rebuild on "+id)
		for id in ["desk_hover","mend_hover"]:
			check(measures[id]==1,"light each button once on entry "+id)
		for id in ["afloat","riddle_drag","desk_drag","mend_drag"]:
			check(measures[id]==12,"live motion in every frame on "+id)
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.23).timeout;cleanup();await create_timer(.23).timeout
	print("SKIFF_PAINT ",JSON.stringify({"draws":measures,"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
