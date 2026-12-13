extends "res://tests/cord_turn_route.gd"
const Tray=preload("res://net_haul.gd")
const OUTLINE=Tray.OUTLINE
const POSTS=Tray.POSTS
var n=Tray.new()
func old(y:float,degrees:float)->int:
	var inverse:=n.frame(y,degrees).affine_inverse()
	for post in POSTS.size():
		var local:Vector2=inverse*POSTS[post]
		if Geometry2D.is_point_in_polygon(local,PackedVector2Array(OUTLINE)):return post
		for i in OUTLINE.size():
			var nearest:=Geometry2D.get_closest_point_to_segment(local,OUTLINE[i],OUTLINE[(i+1)%OUTLINE.size()])
			if local.distance_squared_to(nearest)<24*24:return post
	return -1

func run()->void:
	var pts:=PackedVector2Array()
	for i in range(99,351):
		for a in range(-78,79):pts.append(Vector2(i,a))
	var rng:=RandomNumberGenerator.new()
	rng.seed=358
	for i in 12000:pts.append(Vector2(rng.randf_range(99,350),rng.randf_range(-78,78)))
	for v in pts:
		if n.touching(v.x,v.y)!=old(v.x,v.y):
			check(false,"post mismatch at "+str(v))
			break
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("gap-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var t=g.net_haul
	walk_time(.27)
	tap(KEY_E);tap(KEY_E);walk_time(.38)
	check(t.foul==0 and not t.blocked(t.depth,t.angle),"a real initial stop")
	await frame("stop")
	tap(KEY_S);tap(KEY_S);walk_time(.52)
	hold(t.near_hand(),true)
	var at:=draw_to(t,102.,-82.)
	drag_hand(at)
	hold(at,false)
	tap(KEY_E);walk_time(.42);tap(KEY_E);walk_time(.42)
	check(t.foul<0 and t.depth<231 and not t.blocked(t.depth,t.angle),"slide through the gap")
	await frame("steer")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("HAUL_CLEARANCE ",JSON.stringify({"passed":failures.is_empty(),"checks":pts.size(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
