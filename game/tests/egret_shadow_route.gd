extends "res://tests/egret_stride_route.gd"

# Exercise the exact overlap and near-overlap poses where a shrinking
# diamond used to fail triangulation on the renderer.
class Overlap extends Node2D:
	func _draw() -> void:
		var ghost=preload("res://egret_shadow.gd").new()
		ghost.poses=PackedVector3Array([Vector3(820,460,0),Vector3(820,460,0)])
		for gap in [15.9,16.,16.0001,16.02,16.1,16.25,16.5,17.,30.,62.]:
			ghost.draw(self,Vector2(820-gap,460),0.)

func jog(r) -> void:
	key(KEY_SPACE,true)
	for i in 600:
		if r.mode==r.SCORE:break
		walk_time(.025)
	key(KEY_SPACE,false)
	check(r.mode==r.SCORE,"complete the run")

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("shadow-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	var r=g.egret_run
	prepare("west")
	check(not r.shadow.available(),"no imaginary record on the first run")
	jog(r)
	var first:float=r.time
	var size:int=g.world.egret_shadow_west.size()
	check(size==floori(first*10.+.0001)+1,"one pose every tenth of a second")
	tap(KEY_E)
	await reenter()
	prepare("west")
	r=g.egret_run
	var shadow=r.shadow
	check(shadow.available() and is_equal_approx(first,shadow.best) and shadow.poses.size()==size,"the record survives a restart")
	var original:PackedVector3Array=shadow.poses.duplicate()
	var between:Vector3=shadow.pose_at(.55)
	check(absf(between.x-(original[5].x+original[6].x)*.5)<.001,"interpolate positions, never the pose index")
	if graphics:
		var overlap:=Overlap.new()
		root.add_child(overlap)
		await RenderingServer.frame_post_draw
		overlap.free()
	await capture("rematch")
	tap(KEY_SPACE)
	walk_time(1.15)
	await capture("ahead")
	var t:float=r.time
	click_book(shadow.SWITCH.get_center())
	check(not shadow.shown and r.time==t,"hide a replay without rerouting")
	await capture("hidden")
	tap(KEY_G)
	check(shadow.shown and shadow.pose_at(t).is_equal_approx(shadow.pose_at(r.time)),"toggle back in sync")
	walk_time(.29)
	jog(r)
	check(not r.record and g.world.egret_shadow_west==original and first==r.best(g),"slow runs cannot replace the record")
	await capture("later")
	tap(KEY_R)
	line_up(r)
	tap(KEY_SPACE)
	walk_time(.8)
	tap(KEY_ESCAPE)
	check(g.world.egret_shadow_west==original,"an unfinished route cannot replace the record")
	prepare("west")
	for i in 5:
		if r.mode==r.SCORE:break
		await leg(r,false,true)
	check(r.record and r.time<first and g.world.egret_shadow_west.size()<size,"replace time and poses together")
	await capture("faster")
	tap(KEY_E)
	prepare("east")
	check(not shadow.available() and shadow.best==0.,"independent eastern start")
	jog(r)
	tap(KEY_E)
	g.world.erase("egret_shadow_west")
	prepare("west")
	check(not shadow.available() and r.best(g)>0.,"old saves without poses keep the best time")
	r.close(g)
	g.world.egret_shadow_west=PackedVector3Array([Vector3.INF])
	prepare("west")
	check(not shadow.available(),"ignore an incomplete record")
	r.close(g)
	g.hush()
	g.writer.poll(true)
	cleanup()
	await create_timer(.3).timeout
	print("EGRET_SHADOW ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
