extends "res://tests/walk_prompt_route.gd"

func new_morning()->void:
	chapter_file=dest.path_join("first-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);g._process(.2)
	check(g.prompts.first_question(g),"offer to approach mother on a fresh morning")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	new_morning()
	await capture("first")
	tap(KEY_Y)
	check(g.greeting.reply.opened and not g.prompts.first_question(g),"the existing reply takes precedence")
	tap(KEY_ESCAPE);tap(KEY_E)
	check(g.scene_walk.reply_action=="ask" and not g.notes.has("departure"),"walk to mother before asking")
	key(KEY_A,true);g._physics_process(.08);key(KEY_A,false);arrive()
	check(g.screen=="walk" and not g.notes.has("departure") and g.scene_walk.reply_action=="","steering cancels the question")
	g.hush();g.writer.poll(true);cleanup()
	new_morning()
	for n in 110:g._process(.08)
	var at:=button(KEY_E)
	lift_at(at);await capture("later")
	click_book(at);arrive();g._process(.22)
	check(g.screen=="talk" and g.notes.has("departure") and g.source=="mother" and not g.show_first_steps,"walk and ask after the original greeting fades")
	await capture("ask")
	finish_talk();tap(KEY_E)
	check(g.screen=="interact" and g.source=="mother" and g.menu_items().has("陪娘坐一会儿"),"more topics remain on the original conversation")
	g.hush();g.writer.poll(true);cleanup()
	new_morning()
	tap(KEY_E);arrive()
	check(g.screen=="talk" and g.notes.has("departure"),"first key takes the same walk")
	g.hush();g.writer.poll(true);cleanup()
	await process_frame
	await create_timer(.4).timeout
	print("FIRST_QUESTION ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
