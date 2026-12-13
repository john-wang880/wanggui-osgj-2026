extends "res://tests/bridge_ford_route.gd"

func still(tag:String)->void:
	if not graphics:return
	g.renderer.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(tag+".png"))==OK,"capture "+tag)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("raft-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit")
	approach("ford_west")
	var f=g.ford
	var pole:Vector2=g.testimony.PROP.get_center()
	check(g.scene_walk.target_at(g,pole)=="witness_post","the old piling can still be touched")
	check(g.scene_walk.target_at(g,f.POINTS[0])=="ford_west","the tile beside the post is a separate destination")
	var clear:=true
	var near:=[false,false]
	var far:=[false,false]
	var selectable:=true
	for i in 360:
		var t:=TAU*i/360./.72
		var q:Vector2=f.stone(f.RAFT_ID,t)
		for j in 2:
			var pier:=3+j*2
			var p:Vector2=f.stone(pier,t)
			var d:=p.distance_to(q)
			if d<55:near[j]=true
			if d>115:far[j]=true
			if absf(p.x-q.x)<59. and absf(p.y-q.y)<29.:clear=false
			if f.hit(q,t)!=f.RAFT_ID or f.hit(p,t)!=pier:selectable=false
	check(clear,"the bamboo deck never slides under a stone")
	check(selectable and not near.has(false) and not far.has(false),"both passes are reachable and both have a real wait")
	tap(KEY_E);elapsed(.83)
	for i in 3:
		f.age=[PI*1.5,0.,PI*.5][i]/.72
		elapsed(.017)
		await still(["west","mid","east"][i])
	f.node=f.RAFT_ID;f.record(g);var slot:Dictionary=g.world.ford_crossing.duplicate()
	f.restore(g)
	check(f.node==4 and g.hero==f.stone(4,slot.age),"the rider loads on deck and follows the saved phase")
	elapsed(.09)
	check(g.hero==f.stone(4,f.age),"the moving deck carries the rider")
	await still("ride")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.25).timeout
	print("RAFT_CLEARANCE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
