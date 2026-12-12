extends "res://tests/wayside_match_route.gd"

func go(room:String)->void:
	for i in 400:
		if g.room==room:break
		walk_time(.025)
	settle()
	check(g.room==room and g.screen=="walk" and not g.scene_walk.slip_door,"reach the real doorway to "+room)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("door-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	choose_at("mother","请娘画一张去西渡的路笺")
	settle()
	var s=g.wayslip
	var m=g.minimap
	check(s.doorway(g)=="exit" and m.first_fold and not m.cached_open,"home has a compass and door but no answer")
	await capture("home")
	click_book(m.position+m.fold.FIRST.get_center())
	check(m.expanded and m.cached_expanded and not s.available(g),"compass still unfolds the full map")
	tap(KEY_ESCAPE)
	settle()
	var at:Vector2=g.hero
	click_book(s.THRESHOLD.get_center()+s.paper_offset(g))
	check(g.scene_walk.slip_door and g.scene_walk.spot_id=="exit" and g.hero==at,"click starts a walk, not a teleport")
	walk_time(.4)
	check(g.hero!=at and g.room=="home","walk across the room")
	tap(KEY_O)
	check(not g.scene_walk.destination.is_finite(),"O cancels a walk")
	tap(KEY_O)
	tap(KEY_P)
	check(not g.scene_walk.slip_door and not s.opened(g),"putting away the paper stops the trip")
	tap(KEY_P)
	tap(KEY_O)
	go("street")
	check(s.current(g)==0 and s.doorway(g)=="" and m.first_fold and not m.cached_open,"no exterior mark is filled in")
	check(s.clue(g,0).contains("挂着网"),"the hint changes once outside")
	await capture("paving")
	var aim:Vector2=g.local_spots.tea.p
	g.map_mark=g.Mark.at_point(g,aim,true)
	g.guide_target=g.Mark.ID
	settle()
	check(m.cached_open and not m.first_fold and m.pin.visible,"a pinned trail takes priority")
	await capture("pin")
	g.map_mark={}
	g.guide_target=""
	drop_on(0)
	check(s.current(g)==1,"drag the drawing in the real scene as before")
	use("home")
	choose_at("mother","请娘画一张去茶铺的路笺")
	tap(KEY_O)
	go("street")
	walk(Vector2(743,516))
	settle()
	tap(KEY_L)
	point_out(3)
	walk(Vector2(1370,461))
	settle()
	tap(KEY_L)
	point_out(4)
	settle()
	check(s.current(g)==5 and s.doorway(g)=="tea","only the last drawing needs the tea door")
	check(s.clue(g,5).contains("跨进"),"the fire is still inside")
	await capture("tea")
	click_book(s.THRESHOLD.get_center()+s.paper_offset(g))
	go("tea")
	check(s.clue(g,5).contains("炉火正旺"),"a new hint inside the shop")
	check(s.current(g)==5 and not g.notes.has("walked_tea_slip"),"still need to recognise the fire")
	approach("kettle")
	settle()
	tap(KEY_L)
	tap(KEY_E)
	check(s.stage(g,"east")==3 and s.stage(g,"west")==1 and s.doorway(g)=="","both sets of stamps are preserved")
	g.hush()
	g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	await create_timer(.25).timeout
	print("SLIP_DOOR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
