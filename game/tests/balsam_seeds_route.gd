extends "res://tests/eaves_garden_route.gd"

func hover(at:Vector2)->void:
	var motion:=InputEventMouseMotion.new()
	motion.position=g.renderer.get_global_transform_with_canvas()*at;root.push_input(motion,true)

func pod()->void:
	approach("eaves_flower");tap(KEY_E);tap(KEY_F)
	check(g.screen=="balsam_pod","enter the ripe pod on a first trip outside")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("seed-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod()
	var p=g.seeds
	check(not g.notes.has("balsam_eaves") and p.stock(g.world)==0,"a ripe pod exists independently of watering the plant")
	hover(Vector2(605,355));flow(.35);click_book(p.POD_RECT.get_center());flow(.38)
	check(p.marks.count(p.FLYING)==5 and p.stock(g.world)==0,"five physical seeds leave the pod before the kerchief can catch any")
	await capture("荚皮卷起时五粒凤仙籽弹开")
	flow(2.4)
	var caught:int=p.stock(g.world)
	check(caught>0 and caught<5 and p.marks.count(p.STONE)==5-caught,"only the seeds over the moving fabric are caught")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);await reenter();pod();p=g.seeds
	check(p.stock(g.world)==caught and p.marks.count(p.STONE)==5-caught,"the dropped seeds remain on their own stones after restart")
	var left:int=p.nearest_stone(0)
	click_book(p.ground(left));check(p.stock(g.world)==caught+1,"pick one distinct missed seed from the pavement")
	var next:int=p.nearest_stone(960);hover(Vector2(p.ground(next).x,355));flow(1.5);tap(KEY_E)
	check(p.stock(g.world)==caught+2,"keyboard can retrieve a particular seed from beside the kerchief")
	for i in 5:
		if p.marks[i]==p.STONE:click_book(p.ground(i))
	check(p.stock(g.world)==5 and g.carried_items().has(p.POCKET),"all five original seeds fit in the handkerchief")
	tap(KEY_E);check(p.stock(g.world)==5 and g.screen=="eaves_garden","closing an already opened pod cannot create any extra seed")
	tap(KEY_F);check(p.stock(g.world)==5 and g.screen=="balsam_pod","reopening the pod still has exactly five seeds")
	await capture("帕里收好了枝头那五粒籽")
	tap(KEY_ESCAPE);tap(KEY_ESCAPE);approach(p.PLACES[1]);tap(KEY_E)
	check(g.screen=="balsam_sow","carry the collected cloth across the bridge to the tea shop")
	mouse(p.SOW_CLOTH.get_center(),true);hover(Vector2(95,180));mouse(Vector2(95,180),false)
	check(p.picked and p.stock(g.world)==5,"missing the real crack leaves that seed in hand")
	hover(p.plant_pos(g));await capture("茶铺门前把指尖的籽放进石缝")
	click_book(p.plant_pos(g))
	check(g.screen=="walk" and p.stock(g.world)==4 and g.notes.has(p.PLACES[1]),"one seed now belongs to the tea-side patch")
	approach(p.PLACES[1]);tap(KEY_E);finish_talk();check(p.stock(g.world)==4,"a planted site cannot spend another seed")
	approach(p.PLACES[0]);tap(KEY_E);tap(KEY_E);tap(KEY_ESCAPE)
	check(p.stock(g.world)==4 and not g.notes.has(p.PLACES[0]),"the player can change their mind with a seed in hand")
	approach(p.PLACES[0]);tap(KEY_E);tap(KEY_E);tap(KEY_E)
	await reenter();p=g.seeds
	check(p.stock(g.world)==3 and g.world.get("balsam_sown",[]).size()==2 and g.local_spots.has(p.PLACES[0]) and g.local_spots.has(p.PLACES[1]),"both real plantings and three remaining seeds survive restart")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	chapter_file=dest.path_join("leave-pod-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");pod();p=g.seeds;tap(KEY_E);flow(.22);tap(KEY_ESCAPE);tap(KEY_F)
	check(p.marks.count(p.STONE)==5 and p.stock(g.world)==0,"walking away mid-flight sets the uncaught seeds onto the stones")
	g.hush();g.writer.poll(true);await create_timer(.24).timeout;cleanup();await create_timer(.24).timeout
	print("BALSAM_SEEDS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
