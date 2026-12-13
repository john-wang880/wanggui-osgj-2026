extends "res://tests/kite_drag_route.gd"

func prepare_pair()->void:
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.55)
	await frame("room")
	tap(KEY_E);arrive();finish_talk();walk_time(.3)
	check(g.notes.has("departure"),"hear Ma's part of the story first")
	await frame("mother")
	select_note("departure")
	tap(KEY_T);arrive();walk_time(.28)
	check(g.screen=="interact" and g.source=="boatwoman","carry Ma's words outside")
	await frame("shen")
	pick("问起西渡的木托")
	check(g.notes.has("mooring"),"hear Shen's part of the story at the quay")
	if g.screen!="walk":tap(KEY_ESCAPE)
	select_note("mooring")
	await frame("leaf")
	tap(KEY_R);walk_time(.15)
	check(g.pair_index>=0,"the two memories meet on the page")
	await frame("pair")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("quay-%d.cfg"%Time.get_ticks_usec())
	await prepare_pair()
	var before:int=g.notes.size()
	var left:=Vector2(243,259)
	var right:=Vector2(695,259)
	var link=g.journal_leaf.link
	tap(KEY_2);check(link.first==1,"start from the right with keys")
	tap(KEY_2);check(link.first==-1,"tap twice to release")
	mouse(left,true);lead(Vector2(480,251))
	await frame("pull")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	mouse(right,false)
	check(link.first<0 and link.drag<0 and g.notes.size()==before,"focus loss cannot complete a pair")
	click_book(left);walk_time(.18)
	await frame("chosen")
	click_book(Vector2(695,259));walk_time(.24)
	await frame("joined")
	check(g.notes.size()==before+1 and g.notes.has(link.NOTE),"make a connection by hand")
	check(g.current_note()=="mooring" and g.pair_index==0,"the original page stays in place")
	tap(KEY_1);tap(KEY_2);click_book(right)
	check(g.notes.size()==before+1,"two readings still give one note")
	tap(KEY_R);tap(KEY_W)
	check(g.current_note()==link.NOTE and not g.notes.has("fold_ferry_word"),"the new question is not its answer")
	await frame("new")
	tap(KEY_T);arrive();walk_time(.2)
	check(g.screen=="interact" and g.talk_fold=="fold:fare" and not g.notes.has("fold_ferry_word"),"take the new question to Shen")
	await frame("ask")
	tap(KEY_F)
	check(g.notes.has("fold_ferry_word") and not g.world.get("home_stub",false),"Shen recalls the ticket only when asked")
	await frame("answer")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	graphics=false
	for use_keys in [false,true]:
		chapter_file=dest.path_join("pair-%d.cfg"%Time.get_ticks_usec())
		await prepare_pair()
		if use_keys:
			tap(KEY_2);tap(KEY_1)
		else:
			mouse(left,true);lead(right);mouse(right,false)
		check(g.notes.size()==before+1 and g.notes.has(g.journal_leaf.link.NOTE) and g.pair_index==0,"both dragging and reverse keyboard selection tie the thread")
		g.hush();g.writer.poll(true);await create_timer(.22).timeout
		cleanup();await create_timer(.22).timeout
	print("STORY_THREAD ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
