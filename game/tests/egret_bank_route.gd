extends "res://tests/egret_fieldbook_route.gd"

func sketch(a:Vector2,z:Vector2)->void:
	mouse(a,true)
	motion(z)
	mouse(z,false)

var redraws:=0
var counts:={}
func count_frame()->void:
	redraws+=1

func idle(name:String)->void:
	if not graphics:return
	for i in 3:await RenderingServer.frame_post_draw
	g.renderer.draw.connect(count_frame)
	redraws=0
	for i in 12:await RenderingServer.frame_post_draw
	counts[name]=redraws
	g.renderer.draw.disconnect(count_frame)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("egret-bank-%d.cfg"%Time.get_ticks_usec())
	spawn()
	tap(KEY_ENTER)
	use("exit")
	choose_at("boatwoman","借小划子认水路")
	tap(KEY_V)
	tap(KEY_F)
	tap(KEY_E)
	var pad=g.fieldbook
	var bank=pad.bank
	check(pad.mode=="draw" and pad.sheet.pose==0,"near the trunk a standing egret can be framed")
	click_book(Vector2(222,296))
	check(bank.strokes(pad).is_empty(),"finish the outline before adding a bank")
	for i in 3:click_book(pencil_point(i))
	check(pad.marks==7 and bank.ready(pad),"edges of the page can now be drawn on")
	await capture("bare")
	var foot:=Vector2(236,346)
	mouse(foot,true)
	motion(foot-Vector2(26,136))
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	mouse(foot,false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	click_book(foot)
	check(not pad.asleep and bank.strokes(pad).is_empty(),"no accidental stroke across a focus change")
	sketch(foot,Vector2(427,469))
	check(bank.strokes(pad).is_empty(),"a release off the paper leaves no mark")
	for z in [Vector2(156,222),Vector2(209,145),Vector2(245,243),Vector2(314,191),Vector2(290,298)]:
		sketch(foot,z)
	sketch(Vector2(245,348),Vector2(312,348))
	click_book(Vector2(483,351))
	var other:=Vector2(677,321)
	sketch(other,Vector2(613,244))
	sketch(other,Vector2(701,144))
	mouse(other,true);motion(Vector2(748,251))
	check(bank.strokes(pad).size()==9 and bank.anchor==other,"preview stays out of the draft")
	await capture("growing")
	mouse(Vector2(748,251),false)
	sketch(Vector2(686,323),Vector2(746,323))
	tap(KEY_Z)
	check(bank.strokes(pad).size()==10,"undo just the last stroke")
	key(KEY_F,true)
	key(KEY_UP,true)
	glide(.55)
	key(KEY_UP,false)
	key(KEY_F,false)
	var a:Array=bank.strokes(pad).duplicate(true)
	check(a.size()==11 and bank.reed(a.back()[0],a.back()[1]),"hold the pencil while moving from the keyboard")
	click_book(bank.UNDO.get_center())
	check(bank.strokes(pad).size()==10,"click to undo")
	a=bank.strokes(pad).duplicate(true)
	await capture("bank")
	await idle("drawing")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	pick("存档并回标题")
	g.hush();g.writer.poll(true)
	await create_timer(.3).timeout
	cleanup()
	spawn();tap(KEY_ENTER);tap(KEY_V)
	pad=g.fieldbook
	check(pad.mode=="draw" and pad.bank.strokes(pad)==a,"the whole arrangement survived a save and reload")
	tap(KEY_E)
	check(pad.mode=="album" and pad.bank.strokes(pad)==a,"the album keeps the marks")
	click_book(foot)
	tap(KEY_Z)
	check(pad.bank.strokes(pad)==a,"a bound sheet stays intact")
	await capture("filed")
	await idle("album")
	print("IDLE ",counts)
	if graphics:
		check(counts.drawing==0 and counts.album==0,"no idle drawing while looking at a finished page")
	g.hush()
	g.writer.poll(true)
	cleanup()
	await create_timer(.5).timeout
	print("EGRET_BANK ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
