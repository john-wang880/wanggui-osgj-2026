extends "res://tests/mothers_hand_route.gd"

func follow_leg(id:String)->void:
	tap(KEY_O)
	for i in 900:
		g._physics_process(1./60.);g._process(1./60.)
		if g.scene_walk.pin_id=="":break
	check(g.closest().get("id","")==id,"came to "+id)
	tap(KEY_E);walk_time(.4)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ribbon-%d.cfg"%Time.get_ticks_usec())
	spawn();pick("水街片段");tap(KEY_F);tap(KEY_E)
	for i in 3:tap(KEY_F)
	tap(KEY_T)
	follow_leg("north_w");follow_leg("home")
	check(g.room=="home" and g.mother_walk.hand.joined(g) and g.notes.has("paired_thread"),"the pair came home")
	await capture("arrival")
	approach("exit");tap(KEY_R)
	await capture("wedge")
	var d=g.door_wedge
	var silk=d.silk
	var a:Vector2=silk.rest(d)
	mouse(a,true);mouse(a+Vector2(80,25),false)
	check(not silk.tied(g) and not g.notes.has("swallow_on_ring"),"a miss leaves no tie")
	mouse(a,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);mouse(d.ring(),false)
	check(not silk.tied(g) and d.hand=="","focus loss drops the loose thread")
	mouse(a,true)
	var move:=InputEventMouseMotion.new()
	move.position=g.renderer.get_global_transform_with_canvas()*d.ring()
	root.push_input(move,true)
	await capture("ready")
	mouse(d.ring(),false)
	check(silk.tied(g) and g.notes.has("swallow_on_ring") and d.angle==0.,"knot without opening door")
	await capture("tied")
	mouse(d.ring(),true);mouse(d.ring()+Vector2(0,230),false)
	check(d.shoulder and d.angle>.28,"the tied ring can still be pulled")
	tap(KEY_TAB);tap(KEY_E);walk_time(2.)
	check(d.seated and silk.tied(g),"the wind caught the wedge with the birds attached")
	await capture("swing")
	tap(KEY_ESCAPE);await capture("inside")
	use("exit");await capture("outside");use("home")
	approach("exit");tap(KEY_R)
	var gap:float=d.angle
	check(d.seated and gap>0. and silk.tied(g),"come back through the same door with the cloth still tied")
	click_book(silk.BUTTON.get_center())
	check(not silk.tied(g) and d.seated,"untie without disturbing wedge")
	tap(KEY_B)
	check(silk.tied(g) and d.angle==gap and g.notes.count("swallow_on_ring")==1,"keyboard can retie this knot")
	tap(KEY_ESCAPE)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("SWALLOW_RING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
