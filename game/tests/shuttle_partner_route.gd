extends "res://tests/shuttlecock_route.gd"

func walk_to_feathers()->void:
	approach(g.jianzi.ID);walk_time(.65);g._process(.15);point_world(g.jianzi.PROP.get_center())

func wait_return(w:Dictionary)->void:
	for i in 160:
		if w.phase!="air" or w.leg=="child":return
		g._process(1./60.)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("family-shuttle-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	choose_at("mother",g.jianzi.partner.HOME);walk_time(.4)
	check(g.mother_walk.hand.joined(g) and g.world.get("shuttle_invited",false),"mother takes the player's hand at home before reaching the game")
	use("exit");walk_time(.4);walk_to_feathers()
	var j=g.jianzi;var m=j.partner;var w:Dictionary=j.work(g)
	check(g.screen=="shuttlecock" and j.duet and g.mother_walk.location=="street" and g.mother_walk.mode=="waiting","walk in from the street with the real waiting mother")
	if g.screen!="shuttlecock" or not j.duet:quit(1);return
	var initial_mother:float=w.mother
	tap(KEY_J);wait_for_foot(w);tap(KEY_J);flow(2.1)
	check(w.phase=="ground" and w.met==0 and not g.notes.has("shuttle_duet"),"a feather kicked away from her lands normally without a scripted reply")
	click_book(Vector2(w.x,j.GROUND));flow(1.2);click_book(Vector2(292,j.GROUND));flow(1.4)
	tap(KEY_L);wait_for_foot(w);tap(KEY_L);wait_return(w)
	check(w.leg=="child" and w.vx<0 and w.met==1 and absf(w.mother-initial_mother)>8 and not g.notes.has("shuttle_duet"),"she steps to a reachable falling pass and kicks toward the child's current side")
	await capture("娘抬脚把花毽送回来")
	tap(KEY_ESCAPE);var saved:Dictionary=w.duplicate(true);await reenter();j=g.jianzi;m=j.partner
	approach(j.ID);tap(KEY_E);w=j.work(g)
	check(w.leg=="child" and w.met==1 and absf(w.x-saved.x)<2,"rejoin the same volley with mother on her real street spot")
	var aim:float=w.x+w.vx*(w.vh+sqrt(w.vh*w.vh+2*j.GRAVITY*(w.h-64.)))/j.GRAVITY-24.
	click_book(Vector2(aim,j.GROUND));wait_for_foot(w);click_book(j.RIGHT.get_center())
	check(w.leg=="mother" and w.passes==1 and g.notes.has("shuttle_duet") and not g.notes.has("shuttle_ring"),"returning her actual kick records one exchange and keeps solo achievements separate")
	wait_return(w)
	check(w.leg=="child" and w.met==2 and w.vh>300,"her second return has a different arc")
	flow(2.2);check(w.phase=="ground" and w.passes==1,"missing the reply ends the shared rally")
	tap(KEY_ESCAPE);choose_at("mother",m.STOP);walk_to_feathers()
	check(g.screen=="shuttlecock" and not g.jianzi.duet and g.jianzi.work(g).count==0,"mother can watch while the player starts the independent chalk-ring game")
	tap(KEY_ESCAPE);await reenter()
	check(g.world.get("shuttle_duet_best",0)==1 and g.notes.count("shuttle_duet")==1 and not g.world.get("shuttle_invited",false),"a saved round remains in the family notebook after resting")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("SHUTTLE_PARTNER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
