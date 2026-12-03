extends "res://tests/mothers_hand_route.gd"

func wait_phase(name_:String,limit:float)->void:
	for i in ceili(limit*40):
		if g.hoop.volley.phase(g)==name_:return
		walk_time(.025)
	check(false,"mother and child reach "+name_+" through ordinary play")

func roll_right()->void:
	key(KEY_D,true);tap(KEY_K);walk_time(.025);key(KEY_D,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("hoop-pass-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","牵娘的手，我来带路");use("exit")
	walk(Vector2(384,533));walk_time(.5)
	click_book((g.mother_walk.foot-Vector2(0,43)-g.cam)*g.zoom_factor);pick("娘，咱俩对着滚铁环吧")
	var game=g.hoop.volley;var toy=g.hoop
	check(game.active(g) and game.phase(g)=="walk","invite mother only beside the existing iron hoop")
	var start:Vector2=g.mother_walk.foot
	for i in 130:
		if start.distance_to(g.mother_walk.foot)>15:break
		walk_time(.025)
	check(start.distance_to(g.mother_walk.foot)>15 and game.phase(g)=="walk","she steps away from the child rather than appearing at the far end")
	wait_phase(game.READY,6)
	walk(toy.foot-Vector2(26,0));walk_time(.2);tap(KEY_K);roll_right()
	wait_phase(game.HOLDING,2.6)
	check(toy.foot.distance_to(game.hand(g))<1 and toy.velocity.is_zero_approx(),"her open hand intercepts the moving rim")
	await capture("娘在柳桥西头弯腰接住铁环")
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true)
	await create_timer(.32).timeout;cleanup();spawn();tap(KEY_ENTER);game=g.hoop.volley;toy=g.hoop
	check(game.phase(g)==game.HOLDING and toy.upright and not g.notes.has("caught_mothers_hoop"),"the same hoop is still held by mother after continuing")
	wait_phase(game.INBOUND,2.4)
	var bearing:Vector2=toy.bearing
	var start_x:float=g.hero.x;tap(KEY_K)
	check(game.phase(g)==game.INBOUND,"a hand cannot catch from the other end of the bridge")
	key(KEY_S,true);walk_time(.48);key(KEY_S,false);walk_time(.15)
	check(toy.bearing.is_equal_approx(bearing) and absf(g.hero.x-start_x)<1,"the return roll follows the original aim if the player steps out of its way")
	walk_time(3)
	check(not toy.upright and game.phase(g)==game.READY and not g.notes.has("caught_mothers_hoop"),"missing the return leaves the real iron hoop on the ground")
	# Aim from behind the actual landing spot. Return to the launch line by
	# walking the hoop east and giving it a second shove within rod's reach.
	walk(toy.foot-Vector2(22,0));walk_time(.15);tap(KEY_K)
	key(KEY_D,true);tap(KEY_K);walk_time(.68);tap(KEY_K);walk_time(.10);key(KEY_D,false)
	wait_phase(game.HOLDING,4)
	key(KEY_A,true);walk_time(.43);key(KEY_A,false);wait_phase(game.INBOUND,2.5)
	for i in 120:
		if toy.foot.distance_to(g.hero)<42:break
		walk_time(.025)
	await capture("娘回推的圈沿滚进手边")
	click_book((toy.prop_box().get_center()-g.cam)*g.zoom_factor)
	check(g.notes.has("caught_mothers_hoop") and int(game.match_state(g).rally)==1 and toy.upright and toy.velocity.is_zero_approx(),"catch the returned red binding by clicking its moving body")
	choose_at("mother","把铁环放下，咱们歇歇")
	check(not game.active(g) and g.local_spots.has("mother"),"finish playing without dismissing her from the bridge")
	approach("mother");tap(KEY_U);check(g.mother_walk.hand.joined(g),"take her hand again to continue the walk")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.23).timeout
	print("HOOP_PASS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
