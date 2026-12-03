extends "res://tests/route.gd"

func pointer(logical_position:Vector2,kind:String)->void:
	var pos:Vector2=g.renderer.get_global_transform_with_canvas()*logical_position
	if kind=="motion":
		var e:=InputEventMouseMotion.new();e.position=pos;e.button_mask=MOUSE_BUTTON_MASK_LEFT
		root.push_input(e,true)
	else:
		var e:=InputEventMouseButton.new();e.position=pos;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=kind=="down"
		root.push_input(e,true)
func click(pos:Vector2)->void:
	pointer(pos,"down");pointer(pos,"up")

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("paper-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit");use("south_w");approach("gauge")
	var foot:Vector2=g.hero
	tap(KEY_E);pick("贴纸拓下水尺")
	click(Vector2(271,236))
	check(g.rubbing.slot==2,"low mouse alignment")
	click(Vector2(757,416))
	check(g.rubbing.phase=="rub","click attach")
	pointer(Vector2(130,233),"down");pointer(Vector2(173,233),"motion")
	pointer(Vector2(205,410),"motion");pointer(Vector2(412,233),"motion");pointer(Vector2(412,233),"up")
	check(g.rubbing.mask==131,"leaving and re-entering paper does not mark the skipped middle")
	click(Vector2(757,416));click(Vector2(757,416))
	check(g.screen=="walk" and g.rubbing.saved(g.world)=={"slot":2,"mask":131},"keep exact partial print")
	tap(KEY_E);pick("贴纸拓下水尺")
	click(Vector2(757,416));click(Vector2(757,416));click(Vector2(757,416))
	check(g.rubbing.phase=="align" and g.rubbing.saved(g.world).mask==131,"lifting empty sheet leaves the old imprint in the book")
	click(Vector2(271,184));click(Vector2(757,416))
	pointer(Vector2(130,182),"down");pointer(Vector2(416,182),"motion");pointer(Vector2(416,182),"up")
	check(g.rubbing.mask==255 and g.rubbing.slot==1,"one real drag covers all eight bands")
	tap(KEY_ESCAPE)
	check(g.screen=="walk" and g.rubbing.saved(g.world).mask==131 and g.hero==foot,"discard paper without moving or replacing the kept one")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup()
	print("RUBBING_POINTER ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions}))
	quit(0 if failures.is_empty() else 1)
