extends "res://tests/ferry_cast_route.gd"
const Walker := preload("res://resident.gd")

func frame_at(t:float,label_:String)->void:
	g.crossing_time=t
	g._process(0.)
	if not graphics:return
	g.renderer.queue_redraw()
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(label_+".png"))==OK,"capture crossing")

func actor(id:String):
	for who in g.scene_view.crowd.get_children():
		if who is Walker and who.kind==id and not who.is_queued_for_deletion():return who
	return null

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("bank-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false)
	pick("水街片段");pick("接一家人回西渡")
	choose_at("boatwoman","我来安排船上的座位")
	var b=g.ferry_seats
	for i in [1,3]:click_book(b.boat_frame()*(b.BENCHES[i]-Vector2(0,29)))
	glide(.6);tap(KEY_F)
	var order:Array=g.world.ferry_seating
	var player=g.scene_view.hero_actor
	var foot:Vector2=g.hero
	await frame_at(5.,"aboard")
	var left:Vector2=player.position
	check(foot==g.hero and player.position.distance_to(g.Passage.DEPART)<117.,"step aboard without writing the deck as a walking location")
	check(not actor("father").visible and actor("father").position.x>actor("douzi").position.x,"the seated family uses the chosen order")
	click_book(Vector2(50,492))
	check(g.screen=="crossing","a tap on the caption does not skip the crossing")
	await frame_at(6.2,"clear")
	check((player.position-left).distance_to(g.scene_view.departure_offset(6.2))<.05 and player.frame==0,"ride with the hull without walking in place")
	g._process(.4)
	await frame_at(.22,"quay")
	check(g.screen=="arriving" and player.position.x>580 and not actor("douzi").visible,"the child is still seated at the stone steps")
	await frame_at(.8,"wait")
	check(player.position.distance_to(g.scene_view.quay_boat(.8)+g.Passage.stand(order,"acheng"))<.01,"wait until the bow has stopped")
	await frame_at(1.28,"guide")
	check(actor("father").visible and not actor("chengsu").visible and player.position.x<actor("father").position.x,"the daughter goes first")
	await frame_at(2.05,"ashore")
	await frame_at(3.7,"family")
	check(player.position==g.hero and player.frame==0,"stand at the playable position")
	for id in ["father","chengsu","douzi","boatwoman"]:
		check(actor(id).visible and actor(id).position.distance_to(g.local_spots[id].p)<.1,"back at the right steps "+id)
	click_book(g.Passage.NEXT.get_center())
	check(g.screen=="talk" and g.source=="boatwoman","the painted prompt works with a mouse")
	finish_talk();glide(.1)
	check(is_equal_approx(g.scene_view.scale.x,g.zoom_factor) and g.scene_view.position.is_equal_approx(-g.cam*g.zoom_factor),"no residual pan or zoom")
	check(g.room=="street" and g.world.rescued and player.position==g.hero and order==g.world.ferry_seating,"return to normal exploration")
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("FERRY_PASSAGE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
