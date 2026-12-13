extends "res://tests/skiff_sail_route.gd"

# A screenshot must not advance the boat between clicks.
func turn_frame(label:String)->void:
	if not graphics:return
	g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(label+".png"))==OK,"turn frame "+label)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("turn-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	paddle_to(g.skiff.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F)
	var b=g.skiff
	var r=b.reeds
	click_book(r.PATCHES[0]);glide(.5);set_wide()
	for i in 3:
		if i>0:
			var entry:Vector2=b.velocity
			click_book(r.PATCHES[i])
			check(entry.length()>45. and b.velocity==entry,"new heading preserves speed on entry")
		for frame in 160:
			glide(.025)
			if r.count_mask(g) & (1<<i):break
		check(r.count_mask(g)==(2<<i)-1,"reach tuft %s without stopping or rowing"%i)
		await turn_frame("turn%d"%i)
	glide(2.)
	check(b.anchored and b.pos.distance_to(r.PATCHES[2])<=10.,"make the final mark and come to rest")
	click_book(b.BERTHS[2]);glide(5.)
	check(b.nearby()==2 and b.sail.clean_leg,"wind still takes the boat to the right bank")
	await capture("bank")
	click_book(b.BERTHS[1]);glide(2.)
	check(b.sail.fullness(b)<.1 and b.pos.x>700.,"the sail still stalls into the wind")
	tap(KEY_R)
	var at:Vector2=b.pos;glide(1.)
	check(b.pos==at and b.velocity==Vector2.ZERO,"holding at anchor still wins")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("SKIFF_TURN ",JSON.stringify({"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
