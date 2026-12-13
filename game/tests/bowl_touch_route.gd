extends "res://tests/bowl_sun_route.gd"

func wait_for_bowl()->void:
	for n in 17:g._process(.062)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	by_window("touch")
	g.set_process(false)
	var b=g.bowl_setting
	lift_at(b.RING)
	check(b.touch.hover==b.touch.MARK,"the worn circle is touchable")
	await capture("table")
	click_book(b.RING);g._process(.105)
	check(b.center.x>b.START.x and b.center.x<b.RING.x,"the bowl travels across the wood")
	tap(KEY_LEFT);var interrupted:Vector2=b.center
	wait_for_bowl()
	check(interrupted==b.center and b.touch.motion==b.touch.NONE,"a key takes control immediately")
	click_book(b.RING);wait_for_bowl()
	check(b.center.distance_to(b.RING)<.05 and not g.notes.has("departure"),"tapping the mark moves the bowl without deciding its angle")
	await capture("rim")
	click_book(b.RING+Vector2(0,59));wait_for_bowl()
	check(absf(b.angle-PI/2)<.02 and not b.sun.aligned(b),"a wrong side of the rim still points away")
	click_book(b.WINDOW);g._process(.06);b.cancel(g)
	var stopped:float=b.angle
	wait_for_bowl()
	check(stopped==b.angle and not b.sun.aligned(b),"losing focus does not finish the turn")
	lift_at(b.WINDOW);await capture("light")
	click_book(b.WINDOW);wait_for_bowl()
	check(b.sun.aligned(b) and g.screen=="bowl_setting","the window brings the actual repair into the light")
	drag_piece(b.center,b.center+Vector2(13,0))
	check(g.screen=="bowl_setting" and not g.notes.has("departure"),"moving the base is not a tap")
	lift_at(b.center);await capture("shine")
	click_book(b.center);g._process(.45)
	await capture("answer")
	await done()
	print("BOWL_TOUCH ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
