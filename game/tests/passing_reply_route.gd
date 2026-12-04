extends "res://tests/fog_ferry_route.gd"

func fresh(slot:String)->void:
	chapter_file=dest.path_join(slot+"-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);drift(.3)

func finish_slot()->void:
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);fresh("bowl");var reply=g.greeting.reply
	check(g.screen=="walk" and g.greeting.speaker=="mother" and reply.actions(g)==["bowl","ask"],"a new player can answer Ma across the room before opening a menu")
	click_book(reply.say_box(g.renderer,g).get_center());drift(8.)
	check(reply.opened and g.screen=="walk" and not g.notes.has("departure"),"the player may read the replies without a timer or receiving evidence")
	await capture("隔着饭桌，阿澄能回娘两句话")
	var origin:Vector2=g.hero
	click_book(reply.row(g,0).get_center())
	check(g.hero==origin and g.scene_walk.reply_action=="bowl" and g.Map.Supper.where(g.world)=="bench","answering queues an actual walk to the stool")
	key(KEY_D,true);g._physics_process(.08);key(KEY_D,false)
	check(g.scene_walk.reply_action=="" and g.Map.Supper.where(g.world)=="bench","turning off the path cancels the errand without collecting the bowl")
	await finish_slot();fresh("collect");reply=g.greeting.reply;drift(8.)
	check(g.greeting.speaker=="","Ma's first call fades while the player looks around")
	tap(KEY_Y);check(reply.opened,"the child can still answer after Ma's balloon fades");tap(KEY_1);arrive()
	check(g.Map.Supper.where(g.world)=="hand" and not g.notes.has("departure") and g.hero.distance_to(g.Map.Supper.BENCH)<68,"the child lifts the existing bowl only after walking there")
	await reenter();check(g.Map.Supper.where(g.world)=="hand" and not g.greeting.reply.opened,"the carried bowl survives reloading, and the answer panel is closed")
	await finish_slot();fresh("ask");reply=g.greeting.reply;tap(KEY_Y);tap(KEY_ESCAPE)
	check(not reply.opened and g.screen=="walk","dismiss the answer without pausing the game")
	tap(KEY_Y);tap(KEY_2)
	check(not g.notes.has("departure"),"asking from across the room does not record words still unheard")
	arrive();check(g.speaker=="阿芸" and g.lines[0].contains("西渡还有客") and g.notes.count("departure")==1 and g.Map.Supper.where(g.world)=="bench","Ma gives the real departure clue when the child reaches her")
	finish_talk();use("exit");approach("boatwoman");drift(.4)
	check(g.greeting.speaker=="boatwoman" and reply.actions(g)==["look","net"],"the ferryman's first remark offers two distinct ways to investigate")
	tap(KEY_Y);tap(KEY_1);arrive()
	check(g.screen=="landing_lamp" and g.landing.method=="look" and not g.world.lamp and not g.world.get("landing_partner",false),"the child goes to look at the lamp without claiming the item or borrowing the net")
	tap(KEY_ESCAPE);await reenter();approach("boatwoman");drift(.5);reply=g.greeting.reply
	click_book(reply.say_box(g.renderer,g).get_center());click_book(reply.row(g,1).get_center());arrive()
	check(g.world.get("landing_partner",false) and g.speaker=="沈娘" and not g.world.lamp,"the other answer secures the actual scoop net instead")
	await capture("沈娘在岸上绷紧了兜网的缆")
	await finish_slot()
	print("PASSING_REPLY ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
