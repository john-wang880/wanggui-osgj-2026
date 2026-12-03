extends "res://tests/hand_to_person_route.gd"

func reach_vat()->void:
	use("exit");use("south_w");use("reed_e");choose_at("wallgate","解下绳扣，推开堡门");choose_at("wallgate","穿过沿墙小门")
	choose_at("landing","沿脚印走到检修道口");choose_at("frame","把空框立到墙根干印处")
	approach(g.vat.ID);g._process(.5);point_world(g.vat.PROP.get_center())

func sweep(vat,to:Vector2)->void:drag_piece(vat.work(g).at,to)

func hands_to(vat,p:Vector2)->void:
	for i in 60:
		var delta:Vector2=p-vat.work(g).at
		if absf(delta.x)<=10 and absf(delta.y)<=10:return
		if absf(delta.x)>10:tap(KEY_RIGHT if delta.x>0 else KEY_LEFT)
		if absf(delta.y)>10:tap(KEY_DOWN if delta.y>0 else KEY_UP)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("vat-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);reach_vat()
	var vat=g.vat
	check(g.screen=="paper_vat","walk to the actual pictured old-mill vat from a new chapter")
	if g.screen!="paper_vat":quit(1);return
	var w:Dictionary=vat.work(g)
	flow(3.);check(not vat.sound_sheet(w),"standing idle in pulp makes no sheet")
	sweep(vat,Vector2(505,324));tap(KEY_E);flow(2.8)
	sweep(vat,vat.FELT)
	check(w.phase=="raised" and not vat.sound_sheet(w) and not vat.owns(g),"a one-direction dip still exposes bamboo and cannot couch a sheet")
	sweep(vat,Vector2(481,324));tap(KEY_E)
	check(w.phase=="water","lower a thin sheet back into the original water")
	sweep(vat,Vector2(180,167));sweep(vat,Vector2(504,350));sweep(vat,Vector2(192,170))
	check(vat.sound_sheet(w),"reversing the flow coats the opposite edges")
	await capture("竹帘上荡出一层薄浆")
	tap(KEY_E);sweep(vat,vat.FELT)
	check(w.phase=="raised" and w.water>.26 and not vat.owns(g),"a newly raised dripping mould cannot transfer even at the correct felt")
	var coat:Array=w.coat.duplicate()
	tap(KEY_ESCAPE);await reenter();vat=g.vat;approach(vat.ID);tap(KEY_E);w=vat.work(g)
	check(w.phase=="raised" and w.coat==coat and w.at==vat.FELT,"reopen with the real sheet intact and the raised mould at the felt")
	flow(3.);tap(KEY_E);check(w.phase=="couch","a properly drained sheet comes to rest against the felt")
	var first:=Vector2(vat.FELT.x,vat.row_y(w));drag_piece(first,first+Vector2(0,56))
	check(w.roll>.27 and w.roll<.53 and not vat.owns(g),"peeling the upper edge leaves the lower half on the bamboo")
	await capture("在蓝毡上揭起半边竹帘")
	tap(KEY_ESCAPE);await reenter();vat=g.vat;approach(vat.ID);tap(KEY_E);w=vat.work(g)
	check(w.roll>.27 and w.phase=="couch","the partly peeled wet paper remains where the hands left it")
	for i in 9:tap(KEY_DOWN)
	check(w.phase=="dry" and not vat.owns(g),"the fresh sheet rests on the felt")
	tap(KEY_E);check(not vat.owns(g),"lifting wet corners is too soon")
	tap(KEY_ESCAPE);flow(11.);choose_at("sheet","把竹帘放进纸槽学抄纸")
	check(g.screen=="paper_vat" and vat.work(g).water==0,"the sheet dried on the felt while we went away")
	await capture("鱼纹纸在毡上透白")
	click_book(vat.FELT);finish_talk()
	check(vat.owns(g) and not g.world.get("kept_paper",false) and g.notes.count("vat_made")==1,"collect one tangible sheet without taking the pre-existing scrap")
	if g.local_spots.has("douzi"):
		question_at("douzi","把自己抄的纸铺开，陪豆子折船")
		check(g.screen=="paper_boat" and not vat.owns(g) and g.world.get("folding_vat_paper",false),"the handmade material enters the child's real fold")
		if g.screen=="paper_boat":
			drag_piece(g.paper_boat.LEFT,g.paper_boat.LEFT-Vector2(157,0));click_book(g.paper_boat.POCKET.get_center());finish_talk()
			check(g.notes.has("vat_boat") and g.notes.has("paper_boat") and not g.world.has("kept_paper"),"this floating boat really came from our own vat")
	else:check(false,"the real boy is in the mill for the family handover")
	approach(vat.ID);tap(KEY_E)
	hands_to(vat,Vector2(493,340));hands_to(vat,Vector2(185,172));hands_to(vat,Vector2(493,340))
	tap(KEY_E);flow(2.7);hands_to(vat,vat.FELT);tap(KEY_E)
	for i in 10:tap(KEY_DOWN)
	flow(11.);tap(KEY_E);finish_talk()
	check(vat.owns(g) and g.notes.count("vat_made")==1,"make a second fresh sheet from the empty vat with keyboard alone")
	choose_at("mill_exit","沿窄阶回后巷");use("gateback")
	if g.room=="alley":use("gateback")
	approach("boatwoman");give_to("boatwoman")
	check(g.screen=="talk" and g.speaker=="沈娘" and g.notes.has("vat_ferrier") and not vat.owns(g) and g.world.get("ferrier_new_sheet",false),"a separate sheet reaches the living ferrier and stays in her wooden counter")
	finish_talk();await reenter()
	check(g.notes.count("vat_boat")==1 and g.world.get("ferrier_new_sheet",false),"both finished sheets keep their distinct destinations after leaving and loading")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("PAPER_VAT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
