extends "res://tests/fog_ferry_route.gd"

func ask_board(mouse_first:bool)->void:
	approach(g.fog_ferry.ID);tap(KEY_E)
	if mouse_first:click_book(g.tofu.OFFER.get_center())
	else:tap(KEY_T)
	check(g.screen=="tofu_scale","ask the actual moored tofu vendor for his cutting thread")

func cut_line(amount:float,all_way:bool)->void:
	var t=g.tofu
	var x:float=t.TABLE.position.x+amount*t.TABLE.size.x
	drag_piece(Vector2(x,t.RIM_Y),Vector2(x,t.BOTTOM if all_way else t.BOTTOM-33))

func weigh(i:int,on:bool)->void:
	var t=g.tofu
	if on:drag_piece(t.board_box(i).get_center(),t.dish().get_center())
	else:drag_piece(t.pan_box(i).get_center(),t.TABLE.get_center())

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("tofu-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");begin();shove(465.);tap(KEY_SPACE);drift(11.);shove(230.);drift(5.)
	check(g.fog_ferry.docked(g),"get the trader to the landing before he can sell tofu")
	tap(KEY_ESCAPE);ask_board(true);var t=g.tofu
	tap(KEY_F);check(t.pieces.size()==1 and not t.carrying(g),"nothing is wrapped on an empty pan")
	cut_line(.25,false);check(t.pieces.size()==1,"lifting the cotton thread early leaves the block whole")
	cut_line(.25,true);check(t.pieces.size()==2,"pull the cotton through the entire block")
	weigh(1,true);drift(.8)
	var handle:Vector2=t.weight_box().get_center()
	drag_piece(handle,handle+Vector2(55,0));drift(.8);tap(KEY_F)
	check(absf(t.mark-8.)<.01 and t.mass()>11.9 and t.words.contains("沉") and not t.carrying(g),"the real weight at the eight-liang knot shows a three-quarter slab is heavy")
	await capture("秤杆沉下去时把豆腐取回来再分")
	weigh(1,false);weigh(0,true);drift(.8);tap(KEY_F)
	check(t.mass()>3.9 and t.mass()<4.1 and t.words.contains("轻"),"the small piece alone is too light")
	cut_line(.51,false);key(KEY_C,true);drift(1.);key(KEY_C,false);check(t.pieces.size()==3,"cut one more piece from the part left on the board")
	tap(KEY_ESCAPE);await reenter();ask_board(false);t=g.tofu
	check(t.pieces.size()==3 and absf(t.mass()-4.)<.08 and t.mark==8.,"partial cuts and the loaded pan remain after reloading")
	key(KEY_C,true);drift(.2);key(KEY_C,false)
	check(t.pieces.size()==3,"the keyboard thread can also be lifted early")
	tap(KEY_LEFT);tap(KEY_E);drift(.7)
	check(t.mass()>7.8 and t.mass()<8.4 and absf(t.tilt)<.042,"add a second piece and wait for the beam to settle at the red knot")
	await capture("两角嫩豆腐把八两杆秤压平")
	click_book(t.PACK.get_center());check(t.carrying(g) and g.carried_items().has(t.ITEM) and not g.world.has("tofu_board"),"one weighed share moves from the copper pan to the bag")
	click_book(g.fog_ferry.WORDS.get_center());finish_talk();approach(g.fog_ferry.ID);tap(KEY_E);tap(KEY_T)
	check(g.screen=="talk" and t.carrying(g),"the same slab cannot produce a second gift")
	finish_talk();use("home");tie_second(t.ITEM)
	approach("mother");g._process(.5);tap(KEY_E);tap(KEY_2)
	check(g.speaker=="阿芸" and g.notes.has("tofu_home") and not g.carried_items().has(t.ITEM) and g.local_spots.has(t.HOME),"hand the filled real parcel from a pocket loop to Ma")
	finish_talk();await reenter();approach(t.HOME);g._process(.4)
	click_book((t.HOME_BOX.get_center()-g.cam)*g.zoom_factor);arrive()
	check(g.screen=="talk" and g.lines[0].contains("棉线") and g.notes.count("tofu_home")==1,"find the same parcel on the stove after reopening the walk")
	g.hush();g.writer.poll(true);await create_timer(.22).timeout;cleanup();await create_timer(.22).timeout
	print("TOFU_SCALE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
