extends "res://tests/lamp_hemp_route.gd"

func shen()->void:
	check(walk(g.local_spots.boatwoman.p,"boatwoman"),"walk over to Shen")
	for i in g.hotspots.size():
		if g.closest().get("id","")=="boatwoman":break
		tap(KEY_F)
	tap(KEY_E);tap(KEY_R)
	check(g.screen=="talk" and g.speaker=="沈娘" and not g.lines[0].contains("湿透"),"Shen notices the dry handle")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("ringing-%d.cfg"%Time.get_ticks_usec())
	from_water()
	var b=g.lamp_bench
	key(KEY_E,true);g._process(1.4);key(KEY_E,false)
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);shen()
	check(g.lines[0].contains("擦干了"),"nothing left to wipe")
	tap(KEY_E)
	check(b.next_place(g)==b.PLACE,"go to the same fire")
	tap(KEY_F);arrive();tap(KEY_E);tap(KEY_E);g._process(.9);tap(KEY_E)
	check(g.world.lit and g.screen=="walk","return with a flame")
	shen();tap(KEY_E)
	check(b.next_place(g)==b.BRIDGE and g.renderer.Voice.clue(g)==b.BRIDGE,"now listen to the stone rail")
	await capture("invitation")
	tap(KEY_F)
	check(g.screen=="walk" and g.scene_walk.reply_action=="rail","follow the sound on foot")
	key(KEY_D,true);g._physics_process(.06);key(KEY_D,false);arrive()
	check(g.screen=="walk" and not g.notes.has("rail_pair"),"an interrupted walk records nothing")
	shen();tap(KEY_E)
	var v=g.renderer
	var spots:Array=v.Voice.phrase_boxes(v,v.speech_rect(),g.lines[0],b.BRIDGE)
	check(spots.size()==1,"one way to the bridge")
	if spots.size()==1:click_book(spots[0].get_center())
	for i in 60:g._physics_process(.016);g._process(.016)
	await capture("walk")
	arrive()
	check(g.screen=="bridge_listen" and g.hero.distance_to(g.local_spots.bridge.p)<78 and g.world.lit,"reach the stone rail without losing the light")
	await capture("rail")
	check(not g.notes.has("rail_pair") and not g.notes.has("plank"),"a suggestion is not proof")
	tap(KEY_ESCAPE);shen();tap(KEY_ESCAPE);g.fact("rail_pair")
	shen()
	check(g.lines.size()==1 and not b.invited(g),"do not prompt for a sound we have heard")
	await close_bench_session()
	print("LAMP_LISTEN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
