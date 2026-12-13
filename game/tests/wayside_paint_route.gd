extends "res://tests/slip_focus_route.gd"

var painted:=0
var draws:={}

func paint()->void:painted+=1

func point(at:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(e,true)

func sample(label:String,at:Vector2)->void:
	if not graphics:return
	g._process(0.)
	await process_frame
	await RenderingServer.frame_post_draw
	painted=0
	for i in 12:
		point(at+Vector2(i,0))
		g._process(1./60.)
		await process_frame
		await RenderingServer.frame_post_draw
	draws[label]=painted

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("painting-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	choose_at("mother","请娘画一张去西渡的路笺")
	use("exit");settle()
	var s=g.wayslip
	var net:Vector2=(s.LOOK[0].get_center()-g.cam)*g.zoom_factor
	g.renderer.draw.connect(paint)
	tap(KEY_L);select_scene(s,0)
	await sample("sky",Vector2(464,35))
	await sample("door",net)
	await capture("net")
	select_scene(s,3)
	point(net)
	check(s.selected==0,"move the focus back to the net")
	select_scene(s,3)
	await sample("change",net)
	if graphics:check(s.selected==0,"the cursor still changes the selection")
	tap(KEY_ESCAPE)
	var p:Vector2=s.Match.PICTURE.get_center()+s.paper_offset(g)
	mouse(p,true);point(net)
	await sample("drag",net)
	check(s.matching.dragging,"the drawing follows the hand")
	await capture("lift")
	mouse(net,false)
	check(s.stage(g,"west")==1,"the drag still leaves a print")
	tap(KEY_COMMA);settle()
	await sample("memory",Vector2(374,257))
	check(s.prints.leaf==0 and g.screen=="wayside_look","the memory stays open")
	await capture("memory")
	if graphics:
		check(draws.sky==0 and draws.door==0 and draws.memory==0,"idle views do not repaint while pointing")
		check(draws.change==1 and draws.drag==12,"one changed target and a live drag")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout
	cleanup();await create_timer(.25).timeout
	print("WAYSIDE_PAINT ",JSON.stringify({"draws":draws,"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
