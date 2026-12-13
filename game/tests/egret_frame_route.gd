extends "res://tests/egret_fieldbook_route.gd"

# A feeding pose lasts one second. Taking a screenshot must not
# advance the bird's clock or change the action being tested.
func instant(name:String)->void:
	if not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name+".png"))==OK,name)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("framing-%d.cfg"%Time.get_ticks_usec())
	spawn()
	pick("水街片段")
	pick("循纸屑到旧纸坊")
	g.set_process(false)
	var b=g.skiff
	var pad=g.fieldbook
	var lens=pad.Lens
	paddle_to(b.gate())
	tap(KEY_E)
	tap(KEY_V)
	await instant("far")
	tap(KEY_E)
	var foot:Vector2=b.pos
	check(pad.mode=="look" and not lens.near(b),"a distant bird cannot be filed")
	click_book(lens.SEEK.get_center())
	check(g.screen=="river_skiff" and b.pos==foot and b.aim.is_finite(),"lower the frame and follow the egret by boat")
	until_feeding()
	tap(KEY_V)
	check(lens.near(b) and b.bird.pose()==1,"arrive quietly in time to see the fish")
	key(KEY_RIGHT,true);glide(.63);key(KEY_RIGHT,false)
	await instant("outside")
	tap(KEY_F)
	var saved:Vector2=pad.eye
	pad.eye.x+=85
	check(pad.FRAME.has_point(pad.camera()*b.bird.subject()) and not lens.framed(pad,b),"the beak itself must clear the edge")
	pad.eye=saved
	check(lens.framed(pad,b),"F centers a nearby bird")
	await instant("inside")
	var p:Vector2=pad.camera()*b.bird.subject()
	mouse(p,true)
	motion(p+Vector2(0,18))
	motion(p)
	mouse(p,false)
	check(pad.mode=="look","a drag returning to the bird is not a tap")
	click_book(p)
	check(pad.mode=="draw" and pad.sheet.pose==1 and not pad.drag,"a tap takes the feeding pose straight to the page")
	if pad.mode=="draw":
		await instant("outline")
		fill_sheet()
		check(pad.pages(g).has("feed"),"the real observed pose remains in the album")
	g.hush()
	g.writer.poll(true)
	cleanup()
	await create_timer(.5).timeout
	print("EGRET_FRAME ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
