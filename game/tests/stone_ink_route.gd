extends "res://tests/river_count_route.gd"

var deltas:=[]
func ground_only(tag:String)->void:
	if not graphics:return
	var p:Vector2=(Boards.trail(g)[Boards.number(g)]-g.cam)*g.zoom_factor
	var factor:=Vector2(root.get_texture().get_image().get_size())/Vector2(960,540)
	var area:=Rect2i((p-Vector2(24,12))*factor,Vector2(48,24)*factor)
	await frame(tag)
	var normal:=root.get_texture().get_image().get_region(area)
	g.renderer.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	var plain:=root.get_texture().get_image().get_region(area)
	g.renderer.show()
	var layer=g.scene_view.bridge_ink
	check(layer.visible and layer.get_index()<g.scene_view.crowd.get_index(),"the stamp belongs to the stone under the actors")
	layer.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	var clean:=root.get_texture().get_image().get_region(area)
	check(normal.get_data()!=clean.get_data(),"a visible print remains at "+tag)
	layer.show()
	var different:=0
	for x in plain.get_width():
		for y in plain.get_height():
			if plain.get_pixel(x,y)!=normal.get_pixel(x,y):different+=1
	deltas.append(different)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ink-board-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.4)
	approach("mother");tap(KEY_U);walk_time(.5);use("exit");walk_time(.4)
	stroll(Vector2(423,508));stroll(Vector2(610,518));stroll(Vector2(732,519));finish_talk();walk_time(.32)
	for i in 4:
		check(Boards.available(g) and Boards.number(g)==i,"left to right, one mark at a time")
		await ground_only("stone"+str(i))
		stroll(Boards.EAST[i]);walk_time(.21)
		if i==1:
			g.picture.switch(g,true)
			walk_time(.46)
	check(g.notes.has(Boards.NOTE) and not g.scene_view.bridge_ink.visible,"same four real steps, leave the bridge clear")
	await frame("across")
	if graphics:check(deltas==[0,0,0,0],"disabling the HUD cannot erase the print or the glow from the bridge")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("STONE_INK ",JSON.stringify({"passed":failures.is_empty(),"pixels":deltas,"errors":failures}))
	quit(0 if failures.is_empty() else 1)
