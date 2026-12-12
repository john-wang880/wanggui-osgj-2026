extends "res://tests/notebook_route.gd"

func click_row(i:int) -> void:
	var box:Rect2=g.renderer.front_menu_box()
	click_book(box.get_center()+Vector2(0,box.size.y*i))

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("dusk-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g._process(.1)
	var light=g.dusk_lamp
	check(light.visible and g.known_save.is_empty(),"fresh title")
	for glyph in "望归柳桥雨歇一":
		check(g.renderer.Dusk.Brush.has_char(glyph.unicode_at(0)),"brush includes "+glyph)
	await capture("title")
	click_book(Vector2(751,312))
	check(light.ripple==0 and light.touch.distance_to(Vector2(751,312))<.2 and g.focus==0,"a ripple on the river doesn't choose a menu row")
	await capture("tap")
	click_book(light.float_at()-Vector2(0,28))
	check(light.surge>1. and g.screen=="title","light the float")
	await capture("lit")
	click_row(1)
	g._process(.2)
	check(g.screen=="samples" and not light.visible,"start a chapter instead")
	var age:float=light.age
	tap(KEY_ESCAPE)
	tap(KEY_ENTER)
	g._process(.2)
	check(g.screen=="walk" and not light.visible and light.age==age,"title animation stops on the street")
	tap(KEY_ESCAPE)
	check(g.screen=="pause","pause from home")
	await capture("pause")
	click_row(3)
	g.writer.poll(true)
	g._process(.2)
	check(g.screen=="title" and light.visible and not g.known_save.is_empty(),"return to save")
	await capture("resume")
	click_row(1)
	g._process(.1)
	check(g.screen=="overwrite" and g.focus==0 and not light.visible,"default is to keep the original save")
	await capture("overwrite")
	click_row(0)
	check(g.screen=="title" and not g.known_save.is_empty(),"back out of overwrite")
	click_row(0)
	check(g.screen=="walk" and g.room=="home","resume by clicking")
	g.hush()
	g.writer.poll(true)
	await create_timer(.2).timeout
	cleanup()
	await create_timer(.2).timeout
	print("DUSK_TITLE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
