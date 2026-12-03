extends "res://tests/mill_route.gd"

func click_pocket()->void:
	var pos:Vector2=g.renderer.get_global_transform_with_canvas()*g.Sketch.POCKET_CARD.get_center()
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=pos;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down
		root.push_input(e,true)

func view_at(id:String,expected:String,correct:bool)->void:
	if not approach(id):return
	tap(KEY_R)
	check(g.screen=="sketch" and g.sketch_subject==id,"stand at "+id)
	tap(KEY_R)
	check(g.notes.has(expected)==correct,"compare only from the matching viewpoint "+id)
	tap(KEY_ESCAPE)

func go_paper_yard()->void:
	choose_at("gate","穿过格门");choose_at("landing","沿脚印走到检修道口")
	check(g.room=="mill","reach the working paper yard from the water street")

func go_west()->void:
	choose_at("mill_exit","沿窄阶回后巷");use("gateback")
	check(g.room=="street","walk back through the inside gate")

func face_board()->void:
	choose_at("douzi","再摊开归路图")
	check(g.screen=="sketch" and g.sketch_mode=="arrange","return to the child's plank")

func save_copy(suffix:String)->void:
	g.persist();g.writer.poll(true)
	check(DirAccess.copy_absolute(chapter_file,chapter_file+suffix)==OK,"captured "+suffix)

func layout_and_hang(site:String,street_style:bool)->void:
	face_board()
	tap(KEY_ENTER)
	check(not g.world.get("sketch_sorted",false) and g.sketch_line.contains("豆子"),"bad order receives a child's geographical explanation")
	tap(KEY_H);tap(KEY_H);tap(KEY_H);check(g.sketch_hint_level==3 and not g.world.get("sketch_sorted",false),"hints do not arrange the cards")
	tap(KEY_R);await capture("三张纸的背面");tap(KEY_R)
	# The original order is stairs, pier, bridge. Lift the stairs and insert them last.
	tap(KEY_E);tap(KEY_D);tap(KEY_D);tap(KEY_E)
	check(g.Sketch.order(g)=="012" and g.sketch_lift==-1,"physical card placement stores the route")
	tap(KEY_ESCAPE);pause_reload();face_board()
	check(g.Sketch.order(g)=="012","card arrangement survives a real reload")
	tap(KEY_ENTER);check(g.sketch_mode=="style","child can read the assembled order")
	if street_style:tap(KEY_D)
	await capture("选画法")
	tap(KEY_E);finish_talk()
	check(g.world.get("sketch_ready",false) and g.world.get("sketch_site","")=="","chart can be carried to either display")
	if site=="board_tea":use("tea")
	approach(site);tap(KEY_R);tap(KEY_ESCAPE)
	check(g.world.get("sketch_site","")=="","preview leaves the site choice open")
	approach(site);tap(KEY_E);tap(KEY_E)
	check(g.sketch_mode=="read" and g.world.get("sketch_site","")==site,"clip the chart onto the physical wall")
	tap(KEY_D);await capture("豆子领着读归路图_"+site);tap(KEY_ESCAPE)
	check(g.world.get("sketch_style",0)==int(street_style) and g.local_spots.has("chengsu") and g.local_spots.has("douzi"),"the chosen treatment and readers appear at the accepted site")
	check(g.local_spots.douzi.p.distance_to(g.local_spots[site].p)<95,"child is within reach of the actual chart")
	await capture("有人来看归路图_"+site);pause_reload()
	approach(site);tap(KEY_R);check(g.sketch_mode=="read","the installed chart can still be read")
	tap(KEY_ESCAPE)
	if site=="board_tea":
		use("exit");check(not g.local_spots.has("douzi") and not g.local_spots.has("board_west"),"no duplicate child or board in the street")
	else:
		use("tea");check(not g.local_spots.has("douzi") and not g.local_spots.has("board_tea"),"no ghost exhibit in the teahouse")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics");DirAccess.make_dir_recursive_absolute(dest)
	for branch in 2:
		chapter_file=dest.path_join("sketch-%s-%d.cfg"%[branch,Time.get_ticks_usec()])
		check(DirAccess.copy_absolute(args[1],chapter_file)==OK,"real rescue crossing fixture")
		spawn();tap(KEY_ENTER);finish_talk()
		check(g.room=="street" and g.world.get("rescued",false) and not g.world.get("supper",false),"side story starts before the ending")
		tap(KEY_V);check(g.Sketch.pocket_kind(g)==-1 and not g.world.has("pocket_sketch"),"undiscovered drawings stay hidden")
		check(not g.local_spots.has("fish_low"),"no unasked-for sketch markers")
		approach("douzi")
		if branch==0:save_copy(".west_sample")
		choose_at("douzi","看看膝上的小图")
		pick("让豆子画出他看过去的方向")
		check(g.sketch_mode=="draft" and g.notes.has("sketch_fish") and g.notes.has("sketch_pole"),"two sketches live in the journal")
		tap(KEY_D);await capture("一根没有叶的树杈");tap(KEY_V)
		check(g.screen=="walk" and g.Sketch.pocket_kind(g)==0,"carry the very sheet selected in the child's draft")
		click_pocket();check(g.Sketch.pocket_kind(g)==-1,"click folds away the last drawing")
		tap(KEY_V);check(g.Sketch.pocket_kind(g)==1,"take the fish sketch back out while walking")
		var foot:Vector2=g.hero
		approach("fish_high")
		check(g.hero.distance_to(foot)>40 and g.Sketch.pocket_kind(g)==1 and not g.notes.has("fish_seen"),"walking with the sketch does not reveal a solution")
		await capture("拿着鱼图走到柳桥")
		pause_reload();check(g.Sketch.pocket_kind(g)==1,"a carried drawing remains at hand after reload")
		click_pocket();check(g.Sketch.pocket_kind(g)==0,"click switches to the second sketch")
		tap(KEY_V);check(not g.world.has("pocket_sketch"),"putting the sketch away clears the saved state")

		if branch==0:
			view_at("fish_high","fish_seen",false)
			view_at("fish_low","fish_seen",true)
			approach("fish_low");tap(KEY_R);tap(KEY_R);await capture("低阶上看扁扁鱼");tap(KEY_ESCAPE)
			pause_reload()
			check(g.notes.has("fish_seen") and not g.notes.has("pole_seen"),"one observation survives interruption")
		go_paper_yard()
		view_at("pole_deck","pole_seen",false)
		view_at("pole_aisle","pole_seen",true)
		approach("pole_aisle");tap(KEY_R);await capture("晒纸架间看独杈树");tap(KEY_R);await capture("让开晒纸看杆座");tap(KEY_ESCAPE);go_west()
		if branch==1:
			check(not g.notes.has("fish_seen"),"the pole can be discovered first")
			view_at("fish_low","fish_seen",true)
		choose_at("chengsu","聊聊坐船回来的路")
		choose_at("father","聊聊坐船回来的路")
		if branch==1:
			choose_at("father","扶爹回家");choose_at("mother","把爹的碗翻过来")
			check(g.screen=="ending","family supper remains available halfway through the side story")
			pick("再沿河走走");use("exit")
		if branch==0:approach("douzi");save_copy(".before_board")
		await layout_and_hang("board_tea" if branch==0 else "board_west",branch==1)
		if not failures.is_empty():break
		g.hush();await create_timer(.15).timeout;cleanup()
	if is_instance_valid(g) and g.is_inside_tree():g.hush();cleanup()
	await create_timer(.25).timeout
	print("SKETCH_ROUTE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keyboard_actions":actions,"distance_px":roundi(meters)}))
	quit(0 if failures.is_empty() else 1)
