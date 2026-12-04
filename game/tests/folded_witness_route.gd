extends "res://tests/hand_to_person_route.gd"

func talk_panel()->Rect2:
	return g.Conversation.box(g,g.Conversation.partner(g))

func fold_title(id:String)->void:
	tap(KEY_TAB)
	var i:int=g.notes.find(id)
	check(g.screen=="journal" and i>=0,"the page must exist before it can be carried")
	if i<0:return
	for n in g.notes.size():
		if g.current_note()==id:break
		tap(KEY_S)
	tap(KEY_F);check(g.folded_note==id,"fold the page through the notebook")
	tap(KEY_ESCAPE)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("folded-word-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);approach("mother");tap(KEY_E)
	var c=g.Conversation
	check(g.talk_fold=="" and g.talk_group==0,"new kitchen opens with the household's full conversation")
	click_book(c.tab_box(talk_panel(),2).get_center())
	check(g.talk_group==2 and g.options[g.focus][1]!="asktime","mouse reaches the things Ma can do")
	var ids:Array=g.talk_lists[2]
	for i in ids.size():
		check(ids.has(g.focus),"keyboard navigation stays within the selected group")
		tap(KEY_DOWN)
	var target:int=g.menu_items().find("跟娘学补草鞋的两道横绳")
	for i in ids.size():
		if g.focus==target:break
		tap(KEY_DOWN)
	await capture("灶前选一件能和娘动手做的事")
	tap(KEY_E);check(g.screen=="sandal_mend","the selected paper row opens the actual mending bench");tap(KEY_ESCAPE)
	approach("mother");tap(KEY_E);tap(KEY_RIGHT)
	check(g.talk_group==1 and g.options[g.focus][1]=="asktime","right selects the first real spoken question")
	tap(KEY_ENTER);finish_talk();fold_title("departure");await reenter()
	check(g.folded_note=="departure","the child's folded corner survives a real title-screen reload")
	approach("mother");g._process(.5);tap(KEY_E);tap(KEY_F)
	check(g.screen=="interact" and g.talk_fold=="" and not g.notes.has("fold_ferry_word"),"the other person's memory is not awarded at home")
	click_book(c.exit_box(talk_panel()).get_center());use("exit");approach("boatwoman");tap(KEY_E)
	check(g.talk_fold=="fold:fare" and not g.world.get("home_stub",false),"the spoken lead can reach the ferrier before finding the physical ticket")
	await capture("把娘的原话带到西渡")
	click_book(c.folded_box(g,talk_panel()).get_center())
	check(g.speaker=="沈娘" and g.notes.has("fold_ferry_word") and not g.notes.has("ferry_guest_pair"),"the ferrier recalls the ticket but cannot prove who booked the boat from speech")
	finish_talk();fold_title("fold_ferry_word");use("home");approach("mother");g._process(.5);tap(KEY_E);tap(KEY_F)
	check(g.speaker=="阿芸" and "桌角" in g.lines[0] and not g.world.get("home_stub",false),"Ma can point to the family half without putting it in the player's pocket")
	finish_talk();use(g.stub.ID);fold_title("ferry_guest_stub");use("exit");approach("boatwoman");g._process(.5);tap(KEY_E);tap(KEY_F)
	check(g.screen=="ferry_tickets" and not g.notes.has("ferry_guest_pair"),"the actual half-ticket now reaches the original match puzzle, still unsolved")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("FOLDED_WITNESS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
