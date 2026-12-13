extends "res://tests/skiff_bend_route.gd"

func meet_at_ladder()->void:
	pick("水街片段")
	pick("循纸屑到旧纸坊")
	warn(3)
	click_book(Vector2(488,317))
	glide(16.)
	tap(KEY_E)
	glide(.5)
	tap(KEY_Y)
	tap(KEY_1)
	arrive()
	tap(KEY_O)
	check(g.screen=="talk" and g.lines.size()==2,"wait for Dad to finish speaking")
	tap(KEY_E)
	check(g.skiff.can_fetch_shen(g),"the skiff waits at the mill ladder")

func return_to_west()->void:
	var b=g.skiff
	var map=b.atlas
	arrive()
	glide(.6)
	check(g.screen=="river_skiff" and b.anchored and map.showing and map.focus==map.PASS,"board on foot and see the way back without leaving the berth")
	await capture("channel")
	tap(KEY_E)
	check(map.shoal.is_finite() and b.anchored,"choose how to clear the shoal on the way back")
	click_book(Vector2(263,153))
	glide(18.)
	check(b.at_gate() and b.inside_reach and b.anchored,"pause at mouth")
	tap(KEY_E)
	glide(.4)
	check(not b.inside_reach and b.anchored and map.showing and map.focus==0,"the red post is lit when we emerge")
	await capture("west")
	click_book(map.tag(b,0).get_center())
	glide(15.)
	check(b.nearby()==0 and b.anchored and g.screen=="river_skiff","take the boat back to the red post")
	tap(KEY_E)
	glide(.6)
	tied_at(0)
	check(not g.world.get("crew",false) and not g.world.get("rescued",false),"we still need to ask Shen")
	await capture("shore")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("skiff-west-%d.cfg"%Time.get_ticks_usec())
	spawn()
	meet_at_ladder()
	await capture("offer")
	var v=g.renderer
	var buttons:Array=v.Voice.buttons(v,g,v.speech_rect())
	check(buttons[0].code==KEY_O,"the spoken invitation can be clicked")
	click_book(buttons[0].box.get_center())
	check(g.screen=="walk" and g.scene_walk.fetching_shen,"the walk is interruptible")
	key(KEY_A,true);g._physics_process(.04);key(KEY_A,false)
	check(not g.scene_walk.fetching_shen and not g.world.has("skiff_afloat"),"cancel on foot, never board remotely")
	g.source="father"
	g.Mill.act(g,"stay")
	g.world["crew"]=true
	check(not g.skiff.can_fetch_shen(g),"no errand after Shen arrives")
	g.world.erase("crew")
	g.world["skiff_dock"]=0
	check(not g.skiff.can_fetch_shen(g),"no errand without the skiff")
	g.world["skiff_dock"]=3
	tap(KEY_O)
	await return_to_west()
	g.hush();g.writer.poll(true);cleanup()
	await create_timer(.4).timeout
	print("MILL_SKIFF ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
