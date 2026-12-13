extends "res://tests/quay_ink_route.gd"

var paints:=0
var counts:={}
func painted()->void:
	paints+=1

func probe(label:String,start:Vector2,delta:Vector2,expected:int)->void:
	if graphics:
		await process_frame
		await RenderingServer.frame_post_draw
	paints=0
	for i in 12:
		drag_hand(start+delta*i)
		g._process(1./60.)
		if graphics:
			await process_frame
			await RenderingServer.frame_post_draw
	if graphics:
		counts[label]=paints
		check(paints==expected,label+" redrew %d times, expected %d"%[paints,expected])

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("line-paint-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);pick("水街片段");pick("两股缆过桩");use("scoop_post");tap(KEY_E)
	var n=g.net_haul
	walk_time(1.)
	g.renderer.draw.connect(painted)
	await frame("start")
	await probe("water",Vector2(94,199),Vector2(8,1),0)
	await probe("end",n.knot(),Vector2(.8,1),1)
	await probe("cord",Vector2(690,361),Vector2(3,0),1)
	await frame("cord")
	await probe("palm",n.near_hand(),Vector2(1,.6),0)
	await probe("pull",n.PULL.get_center(),Vector2(1,0),1)
	await probe("give",n.GIVE.get_center(),Vector2(-1,.6),1)
	await probe("leave",n.EXIT.get_center(),Vector2(-1,.6),1)
	await probe("back",Vector2(910,166),Vector2(-3,1),1)
	var hand:Vector2=n.near_hand()
	hold(hand,true)
	await probe("drag",hand+n.along*17.,n.along*4.,12)
	check(n.hauling and n.depth<n.START-31,"keep every moving stroke")
	await frame("stroke")
	hold(hand+n.along*61.,false)
	check(not n.hauling and not g.world.lamp,"release counted once")
	walk_time(1.8)
	press_mark(n.PULL)
	check(n.foul>=0,"the highlighted button still hauls into the post")
	g.renderer.draw.disconnect(painted)
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("LINE_PAINT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"draws":counts}))
	quit(0 if failures.is_empty() else 1)
