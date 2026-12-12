extends "res://tests/route.gd"

const Art:=preload("res://art_base.gd")
const Faces:=preload("res://speaker_portraits.gd")

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("actors-%d.cfg"%Time.get_ticks_usec())
	spawn()
	for path in Art.PEOPLE.values()+Art.SINGLE.values()+[Faces.FAMILY,Faces.GUESTS,"res://assets/route_drawings.png","res://assets/map_paintings.webp"]:
		check(not ResourceLoader.has_cached(path),"first frame defers "+path)
	check(not Art.drawing_ink and not g.minimap.map_paintings,"no gallery at startup")
	await capture("title")
	tap(KEY_ENTER)
	await capture("home")
	for id in Art.PEOPLE:
		var figure:=Art.actor_sheet(id)
		check(figure and figure.resource_path==Art.PEOPLE[id] and figure.get_size()==Vector2(768,1024),"walking sheet "+id)
		check(Art.actor_sheet(id)==figure,"sharing "+id)
	for id in Art.SINGLE:
		var portrait:=Art.actor_sheet(id)
		check(portrait and portrait.resource_path==Art.SINGLE[id] and portrait.get_width()>0,"single sheet "+id)
	check(Art.make_drawing_ink().get_size().x>=2151.,"the full illustration panel")
	for path in [Faces.FAMILY,Faces.GUESTS]:
		var people:Texture2D=load(path)
		check(people and people.get_width()>0,"portrait sheet "+path)
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("ACTOR_SHEETS ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
