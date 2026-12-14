extends "res://tests/mothers_hand_route.gd"

class Probe extends "res://walkable_links.gd":
	var calls:=0
	func clear(g,a:Vector2,b:Vector2,people:PackedVector2Array)->bool:
		calls+=1
		return super.clear(g,a,b,people)

var probe:=Probe.new()

func stand(label_:String)->void:
	walk_time(.9)
	var trip=g.mother_walk
	var foot:Vector2=trip.foot
	var stride:float=trip.stride
	check(trip.hand.joined(g) and not trip.moving,"stand together on "+label_)
	probe.calls=0
	var start:=Time.get_ticks_usec()
	for i in 180:trip.step(g,1./60.)
	var usecs:=Time.get_ticks_usec()-start
	print("STILL ",label_," ",g.hero," ",trip.foot," ",probe.calls," ",usecs)
	check(trip.foot==foot and trip.stride==stride and not trip.moving,"no wandering while standing still")
	check(probe.calls==0,"no redundant collision probes at "+label_)
	await capture(label_)

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("standing-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);tap(KEY_ENTER);walk_time(.25)
	var hand=g.mother_walk.hand
	hand.links=probe
	approach("mother");tap(KEY_U)
	await stand("home")
	var initial:Vector2=g.mother_walk.foot
	key(KEY_S,true);walk_time(.36);key(KEY_S,false)
	check(probe.calls>0 and initial.distance_to(g.mother_walk.foot)>14.,"turn and start walking again")
	use("exit")
	await stand("street")
	tap(KEY_G);click_book(g.Guide.CHART.market);tap(KEY_O)
	for i in 650:
		g._physics_process(1./60.);g._process(1./60.)
	check(g.scene_walk.pin_id=="","reached market")
	await stand("corner")
	tap(KEY_E);check(g.room=="market","through the street door")
	await stand("market")
	tap(KEY_U);walk_time(.55)
	check(g.mother_walk.mode=="waiting","still possible to let go")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.4).timeout
	print("QUIET_PAIR ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
