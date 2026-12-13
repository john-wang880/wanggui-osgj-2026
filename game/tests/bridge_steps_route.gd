extends "res://tests/mothers_hand_route.gd"

const Boards:=preload("res://bridge_steps.gd")

func frame(tag:String)->void:
	if not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func cross(west:bool)->void:
	var tag:="west" if west else "east"
	chapter_file=dest.path_join("%s-%d.cfg"%[tag,Time.get_ticks_usec()])
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.42)
	approach("mother");tap(KEY_U);walk_time(.5)
	if west:g.enter("tea",Vector2(383,858),3)
	use("exit");walk_time(.4)
	check(g.mother_walk.hand.joined(g),"both walkers come through the same door")
	if west:
		stroll(Vector2(1056,517));stroll(Vector2(895,514))
	else:
		stroll(Vector2(423,508));stroll(Vector2(610,518))
	walk_time(.2);stroll(Vector2(732,519));walk_time(.2)
	check(g.notes.has("hand_bridge") and g.screen=="talk" and not g.notes.has(Boards.NOTE),"the story opens the trail without finishing it")
	finish_talk();walk_time(.35)
	var path:Array=Boards.WEST if west else Boards.EAST
	check(Boards.trail(g)==path and Boards.number(g)==0 and Boards.available(g),"stones lead toward the far bank")
	await frame(tag)
	for i in path.size():
		if not failures.is_empty():break
		check(g.can_stand(path[i]),"playable slab "+str(i))
		stroll(path[i]);walk_time(.18)
		check(g.screen=="walk" and g.world[Boards.KEY].count==i+1,"tap slab "+str(i)+" from "+tag+" at "+str(g.hero))
		await frame(tag+str(i))
		if i==1 and not west:
			tap(KEY_U);walk_time(.16)
			check(not Boards.available(g) and not Boards.target(g,path[2]).is_finite(),"leave the stones to explore alone")
			tap(KEY_U);walk_time(.16);await reenter();g.set_process(false);walk_time(.26)
			check(g.greeting.words=="" and g.Guide.cue(g).contains("二"),"do not ask the way again during the count")
			check(g.mother_walk.hand.joined(g) and Boards.number(g)==2 and Boards.trail(g)==path,"resume the count on the same bank")
	check(g.notes.count(Boards.NOTE)==1 and not Boards.available(g) and g.greeting.words.begins_with("四"),"hear Ma at the fourth stone")
	if failures.is_empty() and not west:
		await reenter();g.set_process(false);walk_time(.3)
		check(g.notes.count(Boards.NOTE)==1 and not Boards.available(g),"a completed path stays in the notebook")
		select_note(Boards.NOTE)
		await frame("page")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	await cross(false)
	if failures.is_empty():await cross(true)
	print("BRIDGE_STEPS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
