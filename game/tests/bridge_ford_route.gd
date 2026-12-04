extends "res://tests/west_pointer_route.gd"

func elapsed(seconds:float)->void:
	for i in ceili(seconds*60):g._process(1.0/60)

func on_screen(p:Vector2)->Vector2:
	return (p-g.cam)*g.zoom_factor

func jump_to(i:int,pointer:=true)->void:
	var ford=g.ford
	var wait:=0.0
	while wait<15:
		var d:float=ford.stone(i,ford.age).distance_to(ford.stone(ford.node,ford.age))
		if d<(55 if i==4 or ford.node==4 else 78) and not ford.swamped(i,ford.age+.85):break
		elapsed(.08);wait+=.08
	var length:float=ford.stone(i,ford.age).distance_to(ford.stone(ford.node,ford.age))
	var duration:=clampf((length-19)/72*.67,0,.67)
	for correction in 3:
		length=ford.stone(i,ford.age+duration+ford.FLIGHT).distance_to(ford.stone(ford.node,ford.age+duration))
		duration=clampf((length-19)/72*.67,0,.67)
	var point:=on_screen(ford.stone(i,ford.age))
	if pointer:mouse(point,true)
	else:
		check(ford.target==i,"keyboard chooses the intended next stepping stone")
		key(KEY_SPACE,true)
	elapsed(duration)
	if pointer:mouse(point,false)
	else:key(KEY_SPACE,false)
	elapsed(.56)
	check(ford.node==i,"land on the stone or moving raft "+str(i)+" got "+str(ford.node)+" "+ford.note)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("bridge-ford-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");approach("ford_west")
	var ford=g.ford
	check(ford.hit(ford.POINTS[5],PI/(2.*.72))==5,"a raft overlapping the pier cannot steal a click on the pier centre")
	var at:Vector2=ford.POINTS[1]
	check(g.scene_walk.target_at(g,at)=="ford_west","the first stone in the actual water can be clicked from the west")
	point_world(at)
	check(g.screen=="ford" and g.hero==ford.POINTS[0],"the street remains in view when stepping onto the river path")
	elapsed(.7)
	await capture("在石桥下看两岸的汀步")
	key(KEY_SPACE,true);elapsed(.35);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);key(KEY_SPACE,false)
	check(ford.flight<0 and ford.charge<0,"focus loss cannot launch a jump")
	tap(KEY_SPACE);elapsed(1.1)
	check(ford.node==0 and not g.notes.has("old_ford"),"a short jump splashes and returns the girl to her footing")
	jump_to(1,false);tap(KEY_DOWN);jump_to(9,false);jump_to(3)
	var bad:=0
	while ford.stone(4,ford.age).distance_to(ford.stone(3,ford.age))<115 and bad<800:elapsed(.025);bad+=1
	mouse(on_screen(ford.stone(4,ford.age)),true);elapsed(.74);mouse(on_screen(ford.stone(4,ford.age)),false);elapsed(1.2)
	check(ford.node==3,"the girl cannot jump the full channel while the raft is far away")
	jump_to(4);var first:Vector2=g.hero;elapsed(.4)
	check(g.hero.distance_to(first)>1,"the girl's actual position travels with the bamboo raft")
	await capture("乘着红结竹排荡向另一头")
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.23).timeout;cleanup();spawn();tap(KEY_ENTER);ford=g.ford
	check(g.screen=="ford" and ford.node==4 and g.hero.distance_to(ford.stone(4,ford.age))<1,"return to the moving raft after a title save")
	jump_to(5);jump_to(10);jump_to(7);jump_to(8)
	check(g.screen=="walk" and g.can_stand(g.hero) and g.hero.x>950 and g.notes.has("old_ford"),"step off on walkable paving on the east side")
	use("tea");check(g.room=="tea","walk from the far bank to the existing tea shop")
	tap(KEY_TAB);tap(KEY_E)
	check(g.guide_note=="old_ford" and g.guided_spot().get("id","")=="exit","revisit the ford from inside the teahouse")
	g.hush();g.writer.poll(true)
	var legacy:=ConfigFile.new()
	check(legacy.load(chapter_file)==OK,"read the player's saved route")
	var visit:Dictionary=legacy.get_value("episode","data")
	visit["guide_target"]="street"
	legacy.set_value("episode","data",visit)
	cleanup();check(legacy.save(chapter_file)==OK,"open the same route in the older save format")
	spawn();tap(KEY_ENTER);ford=g.ford
	check(g.guide_note=="old_ford" and g.guide_target=="west" and g.guided_spot().get("id","")=="exit","a legacy street pin survives loading")
	use("exit");check(g.guided_spot().get("id","")=="ford_west","the restored route reaches the exact west stepping stone")
	approach("ford_east");tap(KEY_E);jump_to(7,false);jump_to(6);jump_to(5);jump_to(4);jump_to(3);jump_to(2);jump_to(1);jump_to(0)
	check(g.screen=="walk" and g.hero.x<550 and not g.world.has("ford_crossing"),"both routes lead back to the real west bank")
	approach("ford_west");tap(KEY_E);jump_to(1);tap(KEY_ESCAPE);pick("回到出发的岸边")
	check(g.screen=="walk" and g.hero==ford.POINTS[0],"retreating from a stone only returns to the starting bank")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.25).timeout
	print("BRIDGE_FORD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
