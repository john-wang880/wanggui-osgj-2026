extends "res://tests/mill_route.gd"

const FIT:="把木托放回去试试"

func enter_from_gate()->void:
	use("gate");lift_alley_bar()
	choose_at("gate","穿过格门")
	choose_at("landing","沿脚印走到检修道口")

func snapshot(name:String)->String:
	g.persist()
	g.writer.poll(true)
	var path:=dest.path_join(name+".cfg")
	check(DirAccess.copy_absolute(chapter_file,path)==OK,"stored walked checkpoint "+name)
	return path

func reload_copy(path:String)->void:
	g.hush();g.writer.poll(true)
	await create_timer(.12).timeout
	cleanup()
	await create_timer(.12).timeout
	chapter_file=dest.path_join("fit-copy-%d.cfg"%Time.get_ticks_usec())
	check(DirAccess.copy_absolute(path,chapter_file)==OK,"restored walked checkpoint")
	spawn();tap(KEY_ENTER)

func line_up_rope()->void:
	tap(KEY_F)
	for j in 3:tap(KEY_R)
	for j in 14:tap(KEY_RIGHT)
	for j in 4:tap(KEY_UP)
	tap(KEY_E)

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("fit-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);use("exit")
	choose_at("rack","拿起借用台上的长钩")
	approach("lamp");tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1)
	tap(KEY_ESCAPE)
	check(g.world.lamp and not g.world.lit,"walked from home and collected the unlit lamp")
	equip("长钩")
	enter_from_gate()
	choose_at("frame","把空框立到墙根干印处")
	approach("iron")
	var dark:=snapshot("未点灯的断钩旁")
	choose_at("iron",FIT)
	var foot:Vector2=g.hero
	tap(KEY_H);tap(KEY_H);tap(KEY_H)
	check(g.fit.hint_level==3 and not g.notes.has("lamp_imprint"),"optional clues do not verify the lamp")
	check(g.screen=="lamp_fit" and g.fit.placed==-1 and g.fit.cursor==0,"the recovered lamp enters the fitting in hand")
	tap(KEY_D);tap(KEY_E)
	check(g.fit.placed==1 and not g.notes.has("lamp_imprint") and not g.world.get("mill_fit_lit",false),"unlit high hook cannot verify the seat")
	tap(KEY_A);tap(KEY_E);check(g.fit.placed==1,"other end cannot take a second lamp")
	tap(KEY_D);tap(KEY_E);tap(KEY_A);tap(KEY_E)
	check(g.notes.has("lamp_imprint") and not g.world.get("mill_fit_lit",false),"unlit wood matches the imprint without casting light")
	check(not g.notes.has("lamp_account") and not g.notes.has("mill_iron"),"no father's testimony or hook inspection implied by fitting")
	check(not g.Notebook.text_for(g,"lamp_imprint").contains("灯光"),"unlit journal records the wood only")
	# Simulate restarting during a temporary dry fitting, without closing the close-up first.
	var during:=snapshot("熄灯临放中")
	await reload_copy(during)
	check(g.screen=="walk" and g.hero==foot and g.active=="hook","restart returns to the same floor and previous equipment")
	tap(KEY_Q);check(g.menu_items().count("木托旧灯")==1,"restarting with a temporarily placed lamp restores one carried item");tap(KEY_Q)
	choose_at("iron",FIT);tap(KEY_R)
	check(g.screen=="mill_rope_match" and not g.notes.has("mill_iron"),"the player first raises the cord beside the real iron")
	line_up_rope()
	check(g.fit.comparing and g.world.get("mill_fit_rope",false) and g.Notebook.source_for(g,"mill_iron")=="亲手查验","compare real cord to the broken iron in hand")
	tap(KEY_ESCAPE);choose_at("father","问起那盏旧灯")
	check(g.notes.count("lamp_imprint")==1 and g.notes.has("lamp_account") and g.Notebook.source_for(g,"lamp_account")=="陈和口述","fitting before speaking with father")
	# Use the original, untouched position to approach the same incident in a different order.
	await reload_copy(dark)
	choose_at("father","问起那盏旧灯")
	check(g.notes.has("lamp_account") and not g.notes.has("mill_iron") and not g.notes.has("lamp_imprint"),"oral account alone does not create either first-hand fact")
	choose_at("mill_exit","沿窄阶回后巷");use("gateback")
	choose_at("boatwoman","请沈娘从外河接人")
	approach("iron");snapshot("携灯到纸坊门槽")
	check(g.world.lit and not g.notes.has("lamp_imprint") and g.closest().get("id","")=="iron","playable lit fixture from walking and boat return")
	choose_at("iron",FIT);tap(KEY_D);tap(KEY_E)
	check(g.fit.placed==1 and g.fit.feedback.contains("墙") and not g.notes.has("lamp_imprint"),"high hanging light hits the wall")
	await capture("01_高钩的光照着木梁")
	tap(KEY_E);tap(KEY_A);tap(KEY_E)
	check(g.fit.placed==0 and g.world.get("mill_fit_lit",false) and not g.notes.has("mill_iron"),"lamp in its original lit seat is an independent discovery")
	await capture("02_木托照亮旧门槽")
	tap(KEY_E);tap(KEY_R);line_up_rope()
	check(g.fit.comparing and g.world.get("mill_fit_rope",false) and g.notes.count("lamp_imprint")==1,"lift the same lamp to compare the worn cord")
	await capture("03_绳头贴住断铁口")
	tap(KEY_ESCAPE);choose_at("iron",FIT);tap(KEY_E);tap(KEY_ESCAPE)
	check(g.world.get("lamp_seat","bag")=="bag" and g.fit.placed==-1,"escape returns the lamp automatically")
	choose_at("lightstand","把灯挪到矮柱上")
	approach("iron");tap(KEY_E)
	check(not g.menu_items().has(FIT) and g.menu_items().has("察看断钩上的麻丝"),"no duplicate fitting lamp when it lights the boarding ramp")
	tap(KEY_ESCAPE);choose_at("lightstand","把旧灯取回手里")
	choose_at("iron",FIT);tap(KEY_ESCAPE)
	check(g.active=="lamp" and g.notes.count("lamp_imprint")==1,"the same lamp can return from the boarding ramp")
	g.hush();g.writer.poll(true);await create_timer(.2).timeout;cleanup();await create_timer(.2).timeout
	print("MILL_FIT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions,"walk_px":roundi(meters)}))
	quit(0 if failures.is_empty() else 1)
