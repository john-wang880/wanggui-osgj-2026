extends "res://tests/route_base.gd"

var comparisons:=0
var expected:=13
var counts:=[]

func capture_mesh(label_:String) -> void:
	var m=g.net_mend
	g._process(.016)
	var sheet=m.sheet
	if DisplayServer.get_name()=="headless":
		check(sheet==null,"headless play needs no backing texture")
		return
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	var first:=root.get_texture().get_image()
	await RenderingServer.frame_post_draw
	var warm:=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var cached:=root.get_texture().get_image()
	check(not first.is_empty(),label_+" has a visible image")
	check(first.get_data()==cached.get_data(),"no stale or blank first frame: "+label_)
	check(Vector2i(sheet.get_texture().get_size())==cached.get_size().min(sheet.MAXIMUM),"one texel per output pixel: "+label_)
	m.sheet=null
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	var direct:=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var reference:=root.get_texture().get_image()
	check(reference.get_data()==cached.get_data(),"the yarn and grain agree: "+label_)
	check(warm<direct,"cached mesh reduces draw calls: "+label_)
	counts.append([label_,direct,warm])
	comparisons+=1
	m.sheet=sheet
	g.renderer.queue_redraw()

func run() -> void:
	dest=OS.get_cmdline_user_args()[0]
	chapter_file=dest.path_join("mending-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	g.begin(true)
	g.enter("marsh",Vector2(291,689),0)
	var m=g.net_mend
	m.open(g)
	await capture_mesh("open")
	m.thread(g,4)
	m.thread(g,3)
	m.thread(g,0)
	m.pull(g,6)
	await capture_mesh("wrong knot")
	m.undo(g)
	m.undo(g)
	await capture_mesh("undo")
	m.thread(g,2)
	m.thread(g,0)
	for n in [0,2,5,6,4]:
		m.pull(g,n)
		await capture_mesh("pull "+str(n))
	m.cinch(g)
	await capture_mesh("done")
	m.leave(g)
	check(m.sheet==null and g.screen=="walk","leave releases the backing texture")
	await process_frame
	m.open(g)
	await capture_mesh("revisit")
	if DisplayServer.get_name()!="headless":
		root.size=Vector2i(960,540)
		await process_frame
		await capture_mesh("resize")
		root.size=Vector2i(1152,648)
		await process_frame
		await capture_mesh("fractional")
		g.picture.switch(g)
		await process_frame
		await capture_mesh("low resolution")
		check(comparisons==expected,"all mesh snapshots completed")
	g.screen="walk"
	g._process(.016)
	check(m.sheet==null,"other transitions release the backing texture too")
	g.hush()
	g.writer.poll(true)
	root.remove_child(g)
	g.free()
	await create_timer(.4).timeout
	print("MENDING_SHEET ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"images":comparisons,"draws":counts}))
	quit(0 if failures.is_empty() else 1)
