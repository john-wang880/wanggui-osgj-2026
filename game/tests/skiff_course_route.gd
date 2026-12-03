extends "res://tests/skiff_sail_route.gd"

func pen(at:Vector2,press:int)->void:
	var e:InputEventMouse
	if press<0:
		e=InputEventMouseMotion.new();e.button_mask=MOUSE_BUTTON_MASK_RIGHT
	else:
		e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_RIGHT;e.pressed=press==1
	e.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(e,true)

func title()->void:
	tap(KEY_ESCAPE);pick("存档并回标题")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("course-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);choose_at("mother","问爹几时离的家");title()
	var main:=FileAccess.get_file_as_bytes(chapter_file)
	pick("水街片段");var r=g.skiff
	for i in g.menu_items().find("循纸屑到旧纸坊"):tap(KEY_S)
	await capture("在画册里挑一段水路")
	click_book(g.Samples.START.get_center())
	check(r.inside_reach and g.screen=="river_skiff" and not g.world.get("met_father",false),"start afloat outside the shoal before finding father")
	var origin:Vector2=r.pos
	pen(origin,1);pen(Vector2(396,232),-1);pen(Vector2(505,154),-1)
	check(r.course.stopped_at_bank and r.course.marks.back().distance_to(Vector2(505,154))>60,"even a fast pen stops where it first crosses gravel")
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);pen(origin,0);glide(.5)
	check(r.course.marks.is_empty() and not r.course.tracing and r.pos==origin,"focus loss lifts the pen and holds the boat")
	pen(origin,1);pen(Vector2(301,321),-1);pen(Vector2(417,308),-1);pen(Vector2(490,280),-1);pen(r.Reach.LADDER,-1)
	check(not r.course.stopped_at_bank and r.course.marks.size()==4,"draw a continuous bend around the shoal")
	await capture("用指尖画过纸渠浅滩")
	pen(r.Reach.LADDER,0);glide(4.2)
	check(r.course.marks.size() in [1,2,3] and r.pos.distance_to(origin)>120,"the physical hull follows successive strokes")
	glide(15);check(r.course.marks.is_empty() and r.nearby()==3,"complete the plotted bends at the mill ladder")
	tap(KEY_E);choose_at("father","我找你好久了");check(g.world.get("met_father",false),"go ashore to the real father")
	title();pick("水街片段");pick("借一帆风到芦湾")
	check(not r.inside_reach and not r.sail.raised and g.world.get("skiff_sail",false) and not g.world.get("met_father",false),"start a separate chapter with the borrowed sail")
	tap(KEY_F);set_wide()
	pen(r.pos,1);pen(Vector2(460,188),-1);pen(r.BERTHS[2],0);glide(1.2)
	check(r.sail.clean_leg and r.sail.distance>45 and not r.course.marks.is_empty(),"plot a route under sail without dipping oars")
	tap(KEY_R);check(r.course.marks.is_empty() and r.anchored,"braking takes back the helm")
	var mid:Vector2=r.pos
	title();pick("水街片段");pick("循纸屑到旧纸坊")
	check(g.room=="mill" and g.world.get("met_father",false),"paper channel chapter resumes ashore")
	title();pick("水街片段");pick("借一帆风到芦湾")
	check(g.screen=="river_skiff" and r.sail.raised and r.pos.distance_to(mid)<1,"sailing chapter resumes at its own water position")
	pen(r.pos,1);pen(r.BERTHS[2],0);glide(16);tap(KEY_E)
	check(g.room=="marsh" and g.world.get("wind_to_reeds",false),"sail to the reeds and qualify for Xiaoman's return conversation")
	title();check(FileAccess.get_file_as_bytes(chapter_file)==main,"both real voyages preserve the main story")
	g.hush();g.writer.poll(true);await create_timer(.35).timeout;cleanup();await create_timer(.3).timeout
	print("SKIFF_COURSE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
