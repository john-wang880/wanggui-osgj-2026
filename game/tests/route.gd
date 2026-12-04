extends "res://tests/route_base.gd"
var graphics:=false
class DelayedWriter extends "res://save_writer.gd":
	func write(snapshot:Dictionary,keep_backup:bool)->void:
		OS.delay_msec(220)
		super.write(snapshot,keep_backup)
func capture(name:String)->void:
	if not failures.is_empty() or not graphics:return
	g._process(.5);g.renderer.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest.path_join(name+".png"))==OK,"capture "+name)
func pick(caption:String)->void:
	if not failures.is_empty():return
	var n:int=g.menu_items().find(caption)
	check(n>=0,"option "+caption+" on "+g.screen+" menu "+str(g.menu_items()))
	if n<0:return
	while g.focus!=n:tap(KEY_S)
	tap(KEY_E);finish_talk()
func lift_alley_bar()->void:
	check(g.screen=="lattice_gate","the hook reaches through the lattice")
	tap(KEY_LEFT);tap(KEY_E)
	for i in 3:tap(KEY_UP)
	tap(KEY_ESCAPE)

func haul_through_posts()->void:
	check(g.screen=="net_haul","hold the blue end opposite the ferrier")
	if g.screen!="net_haul":return
	for i in 5:tap(KEY_LEFT)
	for i in 6:tap(KEY_E)
	for i in 5:tap(KEY_RIGHT)
	tap(KEY_E)

func read_lamp_rope()->void:
	pick("摸木托和绳端")
	check(g.screen=="lamp_fiber","feel the two faces on the lamp tray")
	key(KEY_LEFT,true)
	for i in 17:g._process(.035)
	key(KEY_LEFT,false);tap(KEY_R);key(KEY_RIGHT,true)
	for i in 17:g._process(.035)
	key(KEY_RIGHT,false);finish_talk()

func read_lamp_dent()->void:
	pick("翻看灯底的补片")
	check(g.screen=="lamp_marks","the repair is on the underside")
	tap(KEY_E);tap(KEY_RIGHT);tap(KEY_E);finish_talk()

func recover_west_float()->void:
	use("drift_west")
	check(g.screen=="west_catch","kneel at the caught float")
	tap(KEY_E);tap(KEY_E);finish_talk()

func observe_first_egret()->void:
	check(g.screen=="reed_hide","watch from the shelter")
	tap(KEY_LEFT);tap(KEY_E);tap(KEY_E)
	g._process(3.0)
	tap(KEY_LEFT);tap(KEY_E);tap(KEY_E);tap(KEY_E)

func choose_at(id:String,caption:String)->void:
	if not approach(id):return
	tap(KEY_E);pick(caption)
func equip(caption:String)->void:tap(KEY_Q);pick(caption)
func cleanup()->void:
	g.hush();root.remove_child(g);g.free()
func check_slow_disk()->void:
	chapter_file=dest.path_join("slow-%d.cfg"%Time.get_ticks_usec())
	spawn();g.writer=DelayedWriter.new();g.writer.path=chapter_file
	var started:=Time.get_ticks_usec()
	tap(KEY_ENTER)
	var before:Vector2=g.hero
	key(KEY_D,true);ticks(5);key(KEY_D,false);tap(KEY_M);g._process(.016)
	var walked:Vector2=g.hero
	var elapsed_ms:=(Time.get_ticks_usec()-started)/1000.0
	check(elapsed_ms<170 and walked.x>before.x,"scene entry, walking and map control continue on delayed storage")
	cleanup();spawn();tap(KEY_ENTER)
	check(g.hero==walked and not g.show_minimap,"latest snapshot after delayed writes and immediate quit")
	cleanup()
	print("SLOW_STORAGE_TEST injected_disk_ms=220 main_actions_ms=",snappedf(elapsed_ms,.1))
func resume_legacy(path:String)->void:
	chapter_file=dest.path_join("legacy-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(path,chapter_file+".bak")==OK,"copy v0.3.0 backup")
	var broken:=FileAccess.open(chapter_file,FileAccess.WRITE)
	broken.store_string("[episode]\ndata={}\n");broken.close()
	var source_cfg:=ConfigFile.new();check(source_cfg.load(path)==OK,"read v0.3.0 fixture")
	var legacy:Dictionary=source_cfg.get_value("episode","data",{})
	check(not legacy.has("show_minimap"),"fixture came from previous release")
	spawn();tap(KEY_ENTER);g._process(.1)
	check(g.show_minimap and g.room==legacy.room and g.hero==legacy.pos,"old backup restored without moving hero")
	g.writer.poll(true)
	check(FileAccess.get_sha256(chapter_file+".bak")==FileAccess.get_sha256(path),"recovery kept known-good backup")
	for i in 17:tap(KEY_M)
	cleanup();spawn();tap(KEY_ENTER)
	check(not g.show_minimap and g.world==legacy.world,"queued changes and story survived immediate close")
	cleanup()
func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("route-%d.cfg"%Time.get_ticks_usec())
	spawn()
	await capture("01-title")
	tap(KEY_ENTER);check(g.room=="home" and g.screen=="walk","normal startup")
	g._process(.1)
	check(g.minimap.visible and g.minimap.pointer.visible and g.minimap.room=="home","local map on first entry")
	await capture("06-home-map")
	tap(KEY_M);g._process(.1)
	check(not g.minimap.pointer.visible,"M folds local map")
	tap(KEY_M);tap(KEY_TAB);g._process(.1)
	check(not g.minimap.visible,"journal clears local map");tap(KEY_TAB)
	choose_at("mother","问爹几时离的家")
	use("exit")
	choose_at("lamp","伸手够一够");check(not g.world.lamp,"too far by hand")
	choose_at("rack","拿起借用台上的长钩");use("upper")
	check(g.active=="hook" and not g.world.lamp,"high ground fails and tool retained")
	if approach("lamp"):
		await capture("02-west")
		tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
		read_lamp_dent()
	check(g.world.identified and not g.notes.has("report"),"identification does not reveal father's location")
	choose_at("boatwoman","把旧灯递给沈娘看");choose_at("rack","擦干灯把，借火点灯")
	check(g.screen=="lamp_bench","put the recovered lamp down at the lending bench")
	for i in 7:tap(KEY_E)
	check(g.screen=="walk" and g.world.lit,"dry and light once")
	tap(KEY_Q)
	var lamp_slot:int=g.menu_items().find("木托旧灯")
	while g.focus!=lamp_slot:tap(KEY_S)
	tap(KEY_R);read_lamp_rope();check(g.notes.has("fiber"),"inspect carried lamp anywhere")
	if walk(Vector2(743,516)):
		key(KEY_D,true);g._physics_process(1.0/60);key(KEY_D,false);g._process(.3)
		check(g.minimap.room=="street" and absf(g.minimap.pointer.rotation-PI*.5)<.02,"street position and east bearing")
		check(g.minimap.pointer.position.distance_to(g.minimap.map_point(g.hero))<1,"marker follows actual bridge crossing")
		await capture("07-bridge-map")
	use("bridge")
	if approach("plank"):
		key(KEY_E,true);check(g.hold and not g.knocking.playing,"plank pinned and audio stopped")
		await capture("03-plank")
		key(KEY_E,false);check(not g.hold and g.notes.has("plank"),"knock released")
	choose_at("ditch","放一块备用木片");check(not g.notes.has("water"),"side ditch is not verification")
	choose_at("inlet","取木片，系一条红布");tap(KEY_E);choose_at("outlet","观察墙脚石嘴");check(not g.notes.has("water"),"downstream negative")
	use("inlet");check(g.world.drift=="moving","launch at upstream")
	tap(KEY_M)
	cleanup();spawn();tap(KEY_ENTER)
	check(g.world.drift=="moving" and g.world.rag and g.float_left>0,"mid-drift autosave resumes")
	check(not g.show_minimap,"folded preference survived pending writes and reload")
	tap(KEY_M)
	use("tea");g._process(.1);check(g.minimap.room=="tea","tea floor replaces street map")
	choose_at("teaman","问桥东的响声")
	g._process(18);check(g.world.drift=="caught","delayed float retained offscreen")
	use("backdoor");check(g.room=="tea","shortcut closed from tea side")
	use("exit");recover_west_float();check(not g.notes.has("float_mouth"),"offscreen travel did not invent an eyewitness")
	check(g.notes.has("water") and not g.world.gate_open and not g.notes.has("report"),"experiment only reveals water connection")
	tap(KEY_Q);pick("长钩");use("gateface");check(not g.world.gate_open,"solid panel blocks hook")
	if approach("gate"):
		var flash:Vector2=g.hero
		tap(KEY_ESCAPE);key(KEY_D,true);g._physics_process(.1);key(KEY_D,false);tap(KEY_ESCAPE)
		check(g.hero==flash,"pause blocks movement")
		check(not g.can_stand(Vector2(1454,404)),"closed gate blocks feet")
		tap(KEY_E);lift_alley_bar();check(g.can_stand(Vector2(1454,404)),"open gate changes collision")
		choose_at("gate","穿过格门")
	g._process(.1)
	check(g.room=="alley" and g.minimap.room=="alley" and g.minimap.gate_open,"enter backyard and update local gate")
	choose_at("adu","问他从哪儿来")
	check(g.notes.has("report") and not g.told.has("mother"),"news local to witness")
	await capture("04-alley")
	choose_at("bolt","从巷侧解开挂钩");choose_at("bolt","进茶铺");use("backdoor")
	g._process(.1)
	check(g.room=="alley" and g.minimap.shortcut,"unlocked shortcut both directions and map")
	tap(KEY_TAB);tap(KEY_H);await capture("05-journal");tap(KEY_TAB)
	choose_at("landing","沿脚印走到检修道口")
	check(g.seen_end and g.room=="mill","walked from the narrow lane to the paper mill")
	tap(KEY_ESCAPE);pick("存档并回标题");cleanup();spawn()
	tap(KEY_ENTER);check(g.world.shortcut and g.world.gate_open and g.notes.has("water") and g.room=="mill" and g.seen_end,"reload preserved independent fields")
	choose_at("mill_exit","沿窄阶回后巷");use("gateback");use("home");choose_at("mother","告诉娘阿渡捎来的消息");check(g.told.has("mother"),"local report delivered")
	cleanup();chapter_file=dest.path_join("direct-%d.cfg"%Time.get_ticks_usec());spawn();tap(KEY_ENTER)
	use("exit");choose_at("rack","拿起借用台上的长钩");use("gate");lift_alley_bar()
	choose_at("gate","穿过格门");choose_at("adu","问他从哪儿来")
	check(g.room=="alley" and g.notes.has("report") and not g.world.rag and not g.notes.has("water") and not g.world.identified,"direct solution without lamp, experiment, or testimony gate")
	choose_at("landing","沿脚印走到检修道口")
	check(g.seen_end,"direct-route endpoint")
	cleanup()
	for arg in args:
		if arg.begins_with("legacy="):resume_legacy(arg.trim_prefix("legacy="))
	check_slow_disk()
	print("ROUTE_RESULT ",JSON.stringify({"passed":failures.is_empty(),"failures":failures,"keyboard_actions":actions,"distance_px":roundi(meters)}))
	await create_timer(.36).timeout
	quit(0 if failures.is_empty() else 1)

