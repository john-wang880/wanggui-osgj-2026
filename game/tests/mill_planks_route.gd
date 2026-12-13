extends "res://tests/skiff_bend_route.gd"

func at_mill()->void:
	spawn();tap(KEY_ENTER)
	g.world["met_father"]=true
	g.Mill.act(g,"summon")
	finish_talk()
	glide(.7)

func aim_at_board(id:String)->Vector2:
	var rest:Array=g.Mill.Planks.rest(g.world,id)
	var at:Vector2=g.Mill.Planks.centre(rest)
	check(g.renderer.focus_point(g.local_spots[id])==at,"prompt points to the visible "+id)
	check(g.local_spots[id].p==rest[3] and g.can_stand(rest[3]),"dry approach to "+id)
	check(g.scene_walk.target_at(g,at)==id,"can touch the grain of "+id)
	return at

func shift_board(id:String,label:String)->void:
	var spot:=aim_at_board(id)
	point_world(spot)
	check(g.screen=="interact" and g.source==id,"walk over before lifting "+id)
	if g.screen!="interact":return
	pick(label)
	glide(.5)
	check(aim_at_board(id)!=spot and g.Mill.Planks.hit(g.world,spot)!=id,"the old slot no longer grabs clicks")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("boards-%d.cfg"%Time.get_ticks_usec())
	at_mill()
	await capture("before")
	var long_at:=aim_at_board("longboard")
	steer((long_at-g.cam)*g.zoom_factor)
	await capture("label")
	shift_board("longboard","把长板支在盖下")
	await capture("brace")
	shift_board("shortboard","把短板搭回侧台")
	await capture("temporary")
	equip("长钩")
	walk(Vector2(971,717))
	g.Mill.act(g,"slope")
	check(g.screen=="talk" and not g.world.slope,"never remove the only way back from the side platform")
	finish_talk()
	tap(KEY_E);pick("用长钩够铁环")
	finish_talk();glide(.6)
	check(g.world.get("clipped",false),"can still hook from the side platform")
	walk(Vector2(967,625));glide(.7)
	shift_board("longboard","把长板横搭在通路槽")
	shift_board("shortboard","把短板翻作缓坡")
	check(g.Mill.ready(g.world),"walk and restore both boards")
	await capture("ready")
	walk(Vector2(1176,706))
	g.Mill.act(g,"work")
	check(g.screen=="talk" and g.Mill.ready(g.world) and g.can_stand(g.hero),"do not remove the occupied ramp")
	finish_talk()
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("MILL_PLANKS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
