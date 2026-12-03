extends "res://tests/mill_route.gd"

var biggest_step:=0.0
var stalled:=0
var steps:=0
var max_excess:=0.0

func drive(k:Key,frames:int,speed:float)->void:
	key(k,true)
	for i in frames:
		var before:Vector2=g.follow_foot
		var hero_before:Vector2=g.hero
		g._physics_process(1.0/60)
		var stride:float=before.distance_to(g.follow_foot)
		if g.hero.distance_to(hero_before)>.01:
			steps+=1
			biggest_step=maxf(biggest_step,stride)
			if stride<.01:stalled+=1
			max_excess=maxf(max_excess,stride-speed/60.0)
			check(g.Map.on_floor(g.room,g.follow_foot,g.world),"father remains on the walkable bridge")
	key(k,false)

func inside_corner()->float:
	var path:Array[Vector2]=[g.follow_foot]
	path.append_array(g.follow_path)
	var worst:=0.0
	for direction in [KEY_D,KEY_W,KEY_A]:
		key(direction,true)
		for i in 24:
			g._physics_process(1.0/60);path.append(g.hero)
			var nearest:=INF
			for j in range(1,path.size()):
				var on_path:=Geometry2D.get_closest_point_to_segment(g.follow_foot,path[j-1],path[j])
				nearest=minf(nearest,on_path.distance_to(g.follow_foot))
			worst=maxf(worst,nearest)
		key(direction,false)
	return worst

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("companion-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"resume an authentic rescue save")
	spawn();tap(KEY_ENTER);choose_at("boatwoman","可以接人了");tap(KEY_ESCAPE);finish_talk()
	choose_at("father","陪爹沿岸走走");walk(Vector2(590,511));drive(KEY_D,65,g.SPEED)
	key(KEY_SHIFT,true);drive(KEY_D,17,g.SPEED*1.6);key(KEY_SHIFT,false)
	var before:Vector2=g.follow_foot;var player_before:Vector2=g.hero
	pause_reload()
	var reload_error:float=g.follow_foot.distance_to(before)
	check(g.hero.distance_to(player_before)<.02,"player resumes at saved place")
	drive(KEY_A,30,g.SPEED);drive(KEY_D,32,g.SPEED)
	
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,chapter_file+".on_bridge")==OK,"preserve independent native companion fixture")
	await capture("陪爹过柳桥")
	use("tea");check(g.walking_with_father(),"both enter the teahouse");walk(Vector2(380,730))
	var corner_error:=inside_corner();check(corner_error<.05,"corners follow the exact traveled path")
	use("exit");use("home")
	check(g.world.get("father_home",false) and not g.walking_with_father(),"normal homecoming still works")
	check(max_excess<.15 and steps>100 and stalled<=2,"continuous motion at a steady pace")
	check(reload_error<.03,"companion resumes at saved place")
	g.hush();await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("COMPANION ",JSON.stringify({"passed":failures.is_empty(),"errors":failures.size(),"moving_frames":steps,"stalled_frames":stalled,"largest_step_px":biggest_step,"reload_error_px":reload_error,"corner_error_px":corner_error}))
	quit(0 if failures.is_empty() else 1)
