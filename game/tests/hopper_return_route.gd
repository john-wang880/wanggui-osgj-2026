extends "res://tests/cat_pounce_route.gd"

func invite()->void:
	var c=g.cat_pounce
	choose_at("perch","用草蚱蜢逗一逗橘子")
	click_book(Vector2(505,280))
	check(phase(c.Mood.PIN),"a real catch")
	click_book(c.paw)
	check(phase(c.Mood.REST),"offer the reed a little slack")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("bounce-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);use("exit")
	var c=g.cat_pounce
	invite()
	var from:Vector2=c.paw
	await snapshot("paw")
	flow(.21)
	check(c.toy.x>from.x+28 and c.toy.y<from.y-16,"she swats the grass out from her paw")
	await snapshot("hop")
	var pos:Vector2=c.toy
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);flow(.57)
	check(c.toy==pos,"pause in mid hop")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);flow(.32)
	check(c.toy.y<c.FLOOR-1. and c.toy.y>from.y-15.,"a smaller bounce")
	await snapshot("hop2")
	flow(.74)
	pos=c.toy
	check(c.mood==c.Mood.WATCH and absf(pos.y-c.FLOOR)<.2 and pos.x>from.x+107. and c.speed.length()<.2,"the hopper comes to rest by the edge")
	await snapshot("still")
	flow(2.8)
	check(c.toy==pos and c.mood==c.Mood.WATCH,"no second chase without a second invitation")
	click_book(Vector2(580,277))
	check(phase(c.Mood.PIN),"another pounce can follow the return")
	click_book(c.paw);check(phase(c.Mood.REST),"another round")
	flow(.16)
	click_book(Vector2(744,131));flow(1.31)
	check(c.toy.distance_to(Vector2(744,131))<3 and not c.pinned,"can catch the line in the air and raise the toy")
	await snapshot("take")
	tap(KEY_ESCAPE);invite();flow(.13);tap(KEY_ESCAPE)
	choose_at("perch","用草蚱蜢逗一逗橘子");flow(.33)
	check(c.toy==Vector2(700,181) and c.speed==Vector2.ZERO,"no throw survives putting away the rod")
	for edge in [-1.,1.]:
		c.toy=Vector2(c.AREA.end.x if edge>0 else c.AREA.position.x,c.FLOOR)
		c.returning=true;c.speed=Vector2(251*edge,-224)
		for i in 90:
			if not c.returning:break
			c.bounce(1./90.)
			check(c.toy.x>=c.AREA.position.x and c.toy.x<=c.AREA.end.x,"near either edge the hopper stays in reach")
		check(not c.returning and c.toy.y==c.FLOOR,"edge throws settle too")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("HOPPER_RETURN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
