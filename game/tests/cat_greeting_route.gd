extends "res://tests/mother_walk_route.gd"

func aim(at:Vector2)->void:
	var event:=InputEventMouseMotion.new()
	event.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(event,true)

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("cat-hand-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");approach("perch")
	click_book((g.Wharf.PERCH-Vector2(0,15)-g.cam)*g.zoom_factor)
	check(g.screen=="cat_stool","the painted cat opens the shelf from a fresh title")
	click_book(g.cat_stool.GREET.get_center())
	var cat=g.cat_greeting
	check(g.screen=="cat_greeting" and cat.previous_screen=="cat_stool","come to eye level directly from the stool")
	await capture("网棚里橘子望着我的手")
	aim(cat.nose()-Vector2(12,0));walk_time(.94)
	check(cat.state=="shy" and not g.world.has("cat_trust"),"poking the nose makes the animal pull back")
	aim(Vector2(698,221));walk_time(.9)
	check(cat.state=="watch","pulling the hand back leaves room")
	aim(cat.nose()+Vector2(43,1));walk_time(2.6)
	check(cat.state=="touch" and not g.notes.has("cat_hand"),"waiting in front of the animal lets its nose reach the fingertip")
	key(KEY_LEFT,true);walk_time(.30);key(KEY_LEFT,false)
	check(cat.state=="content" and cat.touch=="stroke" and g.notes.has("cat_hand"),"slowly stroke the cheek after being invited")
	await capture("橘子眯起眼让我抚过腮边")
	click_book(cat.BACK.get_center())
	check(g.screen=="cat_stool" and not g.world.get("cat_home",false) and not g.world.get("bell",false),"return to the same shelf puzzle, still unsolved")
	tap(KEY_ESCAPE);await reenter()
	choose_at("perch","伸手让它闻闻");cat=g.cat_greeting
	check(cat.familiar and g.notes.count("cat_hand")==1 and g.world.cat_trust=="stroke","the same animal remembers the gesture on restart")
	key(KEY_UP,true);walk_time(.68);key(KEY_UP,false)
	key(KEY_LEFT,true);walk_time(1.61);key(KEY_LEFT,false);walk_time(4.3)
	check(cat.state=="content" and cat.touch=="rub","using keys alone and keeping still lets the animal rub first")
	await capture("我停住手等它来蹭")
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and g.notes.count("cat_hand")==1,"a second meeting adds no duplicate notebook page")
	g.hush();g.writer.poll(true);await create_timer(.32).timeout;cleanup();await create_timer(.25).timeout
	print("CAT_GREETING ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
