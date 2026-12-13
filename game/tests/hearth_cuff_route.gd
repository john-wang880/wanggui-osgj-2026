extends "res://tests/stone_skip_route.gd"

func drag_wrist(to:Vector2)->void:
	var cuff=g.hearth_cuff
	mouse(cuff.wrist,true);pointer_move(to);mouse(to,false)

func sit()->void:
	choose_at("mother","陪娘坐一会儿")
	check(g.screen=="hearth_cuff","sit beside Ma after the original spoken invitation")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("cuffs-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);sit()
	var cuff=g.hearth_cuff
	flow(1.);check(cuff.dry==Vector2.ZERO and not g.notes.has("warm_cuff"),"a distant sleeve stays wet")
	drag_wrist(cuff.COALS);flow(.48)
	check(cuff.heat()>.55 and cuff.said_left>0 and not g.notes.has("warm_cuff"),"too close to the charcoal, the child's hand physically draws back")
	drag_wrist(cuff.REST);flow(2.8)
	drag_wrist(Vector2(453,316));flow(.86)
	check(cuff.dry.x>.15 and cuff.dry.x<.8 and cuff.dry.y==0,"outer cloth dries while the folded seam stays damp")
	await capture("一缕水汽从深色布面上升起")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);var at:Vector2=cuff.dry;flow(2)
	check(cuff.dry==at and not cuff.held,"unfocused hearth cannot advance a sleeve")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);tap(KEY_ESCAPE);await reenter();sit();cuff=g.hearth_cuff
	check(cuff.dry.distance_to(at)<.01,"a partly dry cuff keeps its real condition after restarting")
	key(KEY_RIGHT,true);flow(.99);key(KEY_RIGHT,false);flow(3.5)
	check(cuff.dry.x==1 and cuff.dry.y==0 and not g.notes.has("warm_cuff"),"keyboard positioning can finish one face without drying the reverse")
	click_book(cuff.TURN.get_center());flow(.95)
	check(cuff.palm and cuff.dry.y>0,"the visible button turns the actual wrist to reveal the damp seam")
	await capture("翻手腕，烘贴腕的湿针脚")
	flow(3.6);check(g.notes.has("warm_cuff") and not g.notes.has("warm_palms"),"two dry faces leave a note; warmth still needs to be shared")
	tap(KEY_ESCAPE);await reenter();sit();cuff=g.hearth_cuff
	check(cuff.done() and g.notes.count("warm_cuff")==1 and cuff.palm,"dry fabric and the last side shown survive a second visit")
	mouse(cuff.wrist,true)
	for i in 5:pointer_move(cuff.wrist+cuff.MA-cuff.fingertips())
	mouse(cuff.wrist,false);flow(.7)
	check(cuff.joined and g.notes.has("warm_palms"),"bring the drawn fingertips to Ma's actual hands")
	await capture("娘把我的手拢在一起")
	click_book(cuff.TURN.get_center());check(g.room=="home" and g.screen=="walk","stand from the hearth where we sat down")
	approach("mother");tap(KEY_U)
	check(g.mother_walk.hand.joined(g) and g.told.has("warm_hand_walk") and g.greeting.words.contains("还是热的"),"Ma recognizes the warmed hands when setting out on the regular walk")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("HEARTH_CUFF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
