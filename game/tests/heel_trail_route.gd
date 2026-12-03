extends "res://tests/west_pointer_route.gd"

func slide(from:Vector2,to:Vector2)->void:
	mouse(from,true);mouse(to,false)

func match_print(where:Vector2,radians:float)->void:
	var h=g.heel_trail
	var wanted:float=radians-h.ink_angle(g)
	var corner:Vector2=h.at+h.FOLD.rotated(h.angle)
	slide(corner,h.at+h.FOLD.rotated(wanted))
	slide(h.at,where-h.offset(g).rotated(wanted))
	click_book(h.ACTION.get_center())

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("heel-%d.cfg"%Time.get_ticks_usec())
	spawn();row("开始行走");use("exit")
	var h=g.heel_trail
	point_world(h.WEST_FOOT)
	check(g.screen=="heel_trail","either doorway of this puzzle can be reached on a first walk")
	click_book(h.ACTION.get_center());check(not g.notes.has("heel_quay"),"bare stone is insufficient to identify a trail")
	click_book(h.BACK.get_center());use("home")
	approach(h.HOME_ID);point_world(h.HOME_FOOT)
	check(g.screen=="heel_trail","crouch over the painted mud just inside the house")
	tap(KEY_E);check(not g.notes.has("heel_tracing") and h.words.contains("盖"),"paper cannot pick up a print at a distance")
	mouse(h.at,true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);mouse(h.HOME_PRINT,false)
	check(h.at.distance_to(h.HOME_PRINT)>60,"interrupted drag leaves the sheet in place")
	slide(h.at,h.HOME_PRINT+Vector2(10,8));tap(KEY_Q)
	click_book(h.ACTION.get_center())
	check(g.notes.count("heel_tracing")==1 and h.offset(g).length()>7,"take a single impression, remembering where it sits on the sheet")
	await capture("把门槛里的泥印带走")
	click_book(h.BACK.get_center());use("exit")
	tap(KEY_ESCAPE);pick("存档并回标题");g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();spawn();tap(KEY_ENTER)
	h=g.heel_trail
	approach(h.WEST_ID);tap(KEY_E);check(g.screen=="heel_trail" and h.offset(g).length()>7,"reload with the same tracing and reach the stones on foot")
	match_print(h.BRIDGE_PRINT,h.BRIDGE_ANGLE)
	check(not g.notes.has("heel_quay") and h.words.contains("斜纹"),"a fitted outline with an unmatched sole is a different walker")
	match_print(h.QUAY_PRINT,h.QUAY_ANGLE-PI)
	check(not g.notes.has("heel_quay") and h.words.contains("脚尖"),"a heel facing the opposite way does not count")
	match_print(h.QUAY_PRINT,h.QUAY_ANGLE)
	check(g.notes.count("heel_quay")==1 and not g.notes.has("heel_witness"),"match the two heel bindings before asking who made them")
	await capture("在西渡岔路合上鞋印")
	tap(KEY_ESCAPE);choose_at("boatwoman","问沈娘这行鞋印是谁的")
	check(g.notes.has("heel_witness") and g.world.get("landing_partner",false) and not g.world.lamp,"the witness identifies the owner and readies the net without retrieving the lamp")
	approach("scoop_post");tap(KEY_E)
	check(g.screen=="landing_lamp","follow the evidence into the original playable retrieval")
	g.hush();g.writer.poll(true);await create_timer(.3).timeout;cleanup();await create_timer(.25).timeout
	print("HEEL_TRAIL ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
