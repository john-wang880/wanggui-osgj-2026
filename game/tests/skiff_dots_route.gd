extends "res://tests/skiff_bend_route.gd"

func measure(tag:String)->int:
	if not graphics:return 0
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dest.path_join(tag+".png"))
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("dots-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");pick("循纸屑到旧纸坊")
	var b=g.skiff
	glide(.6)
	g.age=2.
	var idle:int=await measure("idle")
	warn(3)
	mouse(b.atlas.shoal,true)
	steer(Vector2(488,317))
	var bend:int=await measure("bend")
	check(b.atlas.bend.clear_path and b.course.marks.is_empty(),"preview leaves the real route alone")
	mouse(Vector2(488,317),false)
	check(b.course.marks.size()==2,"release sets exactly two marks")
	var short:int=await measure("mark")
	glide(3.)
	b.brake(g)
	b.course.tracing=true
	for i in 59:b.course.marks.append(Vector2(380+140.*sin(i*.22),313+53*cos(i*.45)))
	var points:Array=b.course.marks.duplicate()
	var dense:int=await measure("dense")
	check(points==b.course.marks and b.course.tracing,"drawing a long pencil stroke leaves each sample in place")
	if idle>0 and short>0:
		check(bend-idle<50,"turn preview is batched")
		check(dense-short<12,"a longer trail adds no per-dot calls")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("SKIFF_DOTS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"calls":[idle,bend,short,dense]}))
	quit(0 if failures.is_empty() else 1)
