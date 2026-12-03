extends "res://tests/landing_route.gd"

func point_event(at:Vector2,button:bool,down:=true)->void:
	var event:InputEventMouse
	if button:
		var click:=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT;click.pressed=down
		event=click
	else:event=InputEventMouseMotion.new()
	event.position=g.renderer.get_global_transform_with_canvas()*at
	root.push_input(event,true)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	restart("mouse")
	choose_at("rack","拿起借用台上的长钩");approach("lamp");tap(KEY_E)
	var pole=g.landing
	var river:Vector2=g.renderer.EDDY_FLOAT
	var ring:Vector2=g.renderer.lamp_part(2,0,river)
	var branch:Vector2=g.renderer.lamp_part(0,0,river)
	point_event(ring,true)
	check(pole.movement=="snag" and not g.world.lamp,"a blocked tray does not come ashore")
	g._process(.7);point_event(g.renderer.lamp_part(1,0,river),true)
	check(pole.movement=="glass","glass responds without bearing weight")
	g._process(.7);point_event(branch,true);point_event(branch+Vector2(-66,0),false)
	check(pole.pulling and pole.pull_amount>0 and not g.world.get("landing_branch_free",false),"the branch follows the hook before it is free")
	point_event(branch+Vector2(-66,0),true,false);g._process(.7)
	check(not g.world.get("landing_branch_free",false),"an early release leaves the branch in place")
	point_event(branch,true);point_event(branch+Vector2(-221,4),true,false);g._process(.7)
	check(g.world.get("landing_branch_free",false),"swing the branch all the way to the bank")
	point_event(ring,true);point_event(ring+Vector2(-215,15),false)
	check(pole.pulling and pole.pull_amount>.4 and not g.world.lamp,"the player directly pulls the floating tray")
	await capture("木托随长钩靠岸")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT);g._process(.7)
	check(not pole.pulling and not g.world.lamp,"focus loss releases a partial pull")
	point_event(ring,true);point_event(ring+Vector2(-483,36),true,false)
	check(g.world.lamp and g.world.get("landing_method")=="hook" and not g.world.identified,"the lamp can be recovered directly with the pointer")
	tap(KEY_ESCAPE);pause_reload()
	check(g.world.lamp and g.notes.count("dock_hook")==1,"a single recovered lamp survives reboot")
	await close_session()
	print("LAMP_PULL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
