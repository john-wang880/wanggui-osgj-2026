extends "res://tests/wayside_slip_route.gd"

func carry_picture(id:int,side:=false) -> Vector2:
	var s=g.wayslip
	var origin: Vector2=s.Match.PICTURE.get_center()+s.paper_offset(g)
	var site:Rect2=s.SIDE_NET if side else s.LOOK[id]
	var point: Vector2=(site.get_center()-g.cam)*g.zoom_factor
	check(Rect2(0,0,960,540).has_point(point),"the landmark is actually on screen: "+str(id))
	mouse(origin,true)
	var motion:=InputEventMouseMotion.new()
	motion.position=g.renderer.get_global_transform_with_canvas()*point
	root.push_input(motion,true)
	check(g.screen=="wayside_look" and s.matching.dragging and s.selected==id,"picture follows a real pointer")
	return point

func drop_on(id:int) -> void:
	var point:=carry_picture(id)
	mouse(point,false)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("match-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	settle()
	tap(KEY_SPACE)
	arrive()
	key(KEY_SPACE,true)
	for i in 160:
		g._process(.025)
		if g.bowl_setting.sun.aligned(g.bowl_setting):break
	key(KEY_SPACE,false)
	var s=g.wayslip
	check(not s.Match.invitation(g) and g.stub.phrase(g)!="","the first line still offers the question about the ticket")
	tap(KEY_E)
	check(s.Match.invitation(g),"the next sentence offers a drawing")
	await capture("invitation")
	var found:=false
	var card:Rect2=g.renderer.dialog_hit_box()
	for choice in g.renderer.Voice.buttons(g.renderer,g,card):
		if choice.code==KEY_P:
			click_book(choice.box.get_center())
			found=true
			break
	check(found and g.screen=="walk" and s.current(g)==0,"ask mother from the conversation")
	if not failures.is_empty(): quit(1);return
	use("exit")
	settle()
	await capture("net")
	var place:=carry_picture(0)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	mouse(place,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not s.matching.dragging and s.current(g)==0 and not g.scene_walk.destination.is_finite(),"focus loss cannot claim a drawing")
	if g.screen=="wayside_look":tap(KEY_ESCAPE)
	check(s.hit(g,(Vector2(315,463)-g.cam)*g.zoom_factor)<0,"bare paving does not count")
	place=carry_picture(0,true)
	await capture("frame")
	mouse(place,false)
	check(s.current(g)==1,"match net at the doorstep")
	drop_on(0)
	check(s.current(g)==1 and not g.scene_walk.destination.is_finite(),"the wrong painting does not direct the player")
	walk(Vector2(447,555))
	settle()
	var before: Vector2=g.hero
	drop_on(1)
	check(s.current(g)==1 and g.hero==before and g.scene_walk.slip_site==1,"matching a distant detail starts walking")
	key(KEY_A,true)
	ticks(2)
	key(KEY_A,false)
	check(g.scene_walk.slip_site<0 and s.current(g)==1,"steering away cancels")
	settle()
	drop_on(1)
	tap(KEY_P)
	check(not s.opened(g) and g.scene_walk.slip_site<0 and s.current(g)==1,"folding cancels the walk")
	tap(KEY_P)
	drop_on(1)
	arrive()
	settle()
	check(s.current(g)==2 and g.hero.distance_to(s.GROUND[1])<=s.REACH,"stamp earned on approach to pots")
	walk(Vector2(480,704))
	settle()
	place=carry_picture(2)
	await capture("boat")
	mouse(place,false)
	arrive()
	check(g.notes.count("walked_west_slip")==1 and not g.world.lamp,"no automatic salvage")
	await capture("west")
	await reenter()
	s=g.wayslip
	check(s.stage(g,"west")==3 and s.current(g)==-1,"fold marks survive reload")
	use("home")
	choose_at("mother","请娘画一张去茶铺的路笺")
	use("exit")
	settle()
	drop_on(3)
	arrive()
	settle()
	check(s.current(g)==4,"follow the bridge across the street")
	walk(Vector2(1103,478))
	settle()
	drop_on(4)
	arrive()
	settle()
	check(s.current(g)==5,"reach the outdoor kettle")
	use("tea")
	approach("kettle")
	settle()
	drop_on(5)
	arrive()
	check(g.notes.count("walked_tea_slip")==1 and s.stage(g,"west")==3,"both paths can be finished by hand")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.2).timeout
	print("WAYSIDE_MATCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
