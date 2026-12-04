extends "res://tests/folded_witness_route.gd"

func put_in_hand()->void:
	tap(KEY_Q)
	var i:int=g.carried_items().find(g.piling_lines.ITEM)
	check(i>=0,"the borrowed samples are in the real bag")
	for n in g.carried_items().size():
		if g.focus==i:break
		tap(KEY_S)
	tap(KEY_E);check(g.active=="piling_lines" and g.screen=="walk","select the working ends as the active item")

func lay_rope(sample:int,row:int,last:float,pull:bool)->void:
	var lines=g.piling_lines
	mouse(lines.COILS[sample],true);lift_at(Vector2(lines.LEFT,g.piling.groove(row,lines.LEFT)))
	for i in range(1,13):
		var px:=lerpf(lines.LEFT,last,i/12.)
		lift_at(Vector2(px,g.piling.groove(row,px)))
	var at:=Vector2(last,g.piling.groove(row,last))
	if pull:at.y+=49;lift_at(at)
	mouse(at,false)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("rope-grooves-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("witness_post")
	tap(KEY_Y);check(g.screen=="piling_rubbing","without a loan only the original charcoal and paper are here");tap(KEY_ESCAPE)
	question_at("boatwoman","借两段缆绳，去空桩试一试");finish_talk()
	use("witness_post");click_book(g.piling_lines.ENTRY.get_center());var lines=g.piling_lines
	check(g.screen=="piling_lines" and lines.known(g)==0,"use the real borrowed samples at the post without equipping them first")
	lay_rope(0,1,lines.RIGHT,true)
	check(lines.known(g)==0 and "宽槽" in lines.words,"thin rope shifts in the broad hollow")
	lay_rope(1,0,lines.RIGHT,true)
	check(lines.known(g)==0 and "架在" in lines.words,"thick rope rolls off the shallow ledge")
	lay_rope(0,0,462.,false);check(lines.seated and absf(lines.x-462.)<1,"retain a laid but untensioned length")
	mouse(lines.tip(g),true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	lift_at(Vector2(lines.RIGHT,380));mouse(Vector2(lines.RIGHT,380),false);g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	check(absf(lines.x-462.)<1 and lines.known(g)==0,"focus loss releases the loose end")
	tap(KEY_ESCAPE);check(g.screen=="piling_rubbing","return to the original charcoal sketch");tap(KEY_ESCAPE)
	await reenter();put_in_hand();use("witness_post");lines=g.piling_lines
	check(g.screen=="piling_lines" and absf(lines.x-462.)<1,"read the partial rope after returning from the actual title screen")
	key(KEY_RIGHT,true)
	for i in 100:g._process(.016)
	key(KEY_RIGHT,false)
	check(lines.known(g)==0 and lines.x==lines.RIGHT,"merely reaching the far side does not test the fit")
	tap(KEY_DOWN);check(lines.known(g)==1 and not g.notes.has("piling_lines_fit"),"one fitted cord still leaves the other uncertain")
	lay_rope(1,1,519.,false);mouse(lines.tip(g),true);await capture("用粗缆贴合空桩下头的槽")
	lift_at(Vector2(lines.RIGHT,g.piling.groove(1,lines.RIGHT)));lift_at(Vector2(lines.RIGHT,388));mouse(Vector2(lines.RIGHT,388),false)
	check(lines.known(g)==3 and g.notes.has("piling_lines_fit") and not g.notes.has("piling_reader"),"the two real fits do not identify the owner")
	await capture("空桩上试过的一细一粗两条缆")
	tap(KEY_ESCAPE);fold_title("piling_lines_fit");approach("boatwoman");g._process(.5);tap(KEY_E);tap(KEY_F)
	check(g.speaker=="沈娘" and g.notes.has("piling_lines_owner") and not g.notes.has("piling_print"),"ask the witness with a folded page, without fabricating a charcoal rubbing")
	finish_talk();await reenter();use("witness_post")
	check(g.screen=="piling_lines" and g.piling_lines.known(g)==3,"both physical comparisons survive another reload")
	tap(KEY_ESCAPE);question_at("boatwoman","把两段缆绳还给沈娘");finish_talk()
	check(not g.carried_items().has(lines.ITEM) and g.active=="hands" and g.notes.has("piling_lines_owner"),"give the borrowed working ends back without losing their story")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("PILING_LINES ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
