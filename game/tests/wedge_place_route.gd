extends "res://tests/wayside_seal_route.gd"

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("wind-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER)
	choose_at("mother","问爹几时离的家");approach("exit");settle();tap(KEY_R)
	var d=g.door_wedge
	check(g.screen=="door_wedge","start at the family door")
	await frame("shut")
	mouse(d.ring(),true);mouse(d.ring()+Vector2(0,251),false);walk_time(.4)
	await frame("open")
	check(not d.insertable() and d.chip==d.REST,"the leaf cannot seat the untouched wedge")
	tap(KEY_E);walk_time(2.)
	check(not d.seated and not g.notes.has("door_left_ajar"),"pulling the ring alone does not solve the door")
	mouse(d.ring(),true);mouse(d.ring()+Vector2(0,83),false);walk_time(.22)
	check(d.rest_at(d.KEY_PLACES[0])==0 and d.rest_at(d.KEY_PLACES[1])==-1,"a small opening offers just one stop")
	click_book(d.KEY_PLACES[2])
	check(d.chip==d.REST,"hidden stops are not clickable")
	await frame("narrow")
	mouse(d.ring(),true);mouse(d.ring()+Vector2(0,253),false)
	for i in [0,2,1]:
		click_book(d.KEY_PLACES[i]-Vector2(51 if i!=2 else 0,0));walk_time(.27)
		check(d.key_place==i and d.chip==d.KEY_PLACES[i] and d.shoulder and d.insertable() and not g.notes.has("door_left_ajar"),"preview a width without letting go")
		await frame("pick"+str(i))
	tap(KEY_E);walk_time(1.9)
	check(d.seated and d.breadth(d.angle)=="一掌宽" and g.notes.has("door_left_ajar"),"the wind closes onto the chosen point")
	await frame("light")
	click_book(d.RELEASE.get_center())
	var from:Vector2=d.chip+Vector2(34,17)
	mouse(from,true);mouse(from+Vector2(35,-26),false)
	check(d.chip.distance_to(d.KEY_PLACES[1]+Vector2(35,-26))<1 and not d.keys_on_wood,"direct placement is still continuous")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("WEDGE_PLACE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
