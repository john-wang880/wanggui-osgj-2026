extends "res://tests/tide_shop_route.gd"

func click_copy() -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = g.renderer.get_global_transform_with_canvas() * g.rubbing.Art.COPY_COMPARISON.get_center()
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	dest = args[0]
	graphics = args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file = dest.path_join("tea-letter-%d.cfg" % Time.get_ticks_usec())
	var sample := ProjectSettings.globalize_path("res://").path_join("../release/samples/tea_prints.cfg").simplify_path()
	check(DirAccess.copy_absolute(sample, chapter_file)==OK, "start from the released v0.8.6 counter save")
	spawn();tap(KEY_ENTER)
	check(g.rubbing.tide_letter(g.world).is_empty() and not g.notes.has("tide_letter"), "old saves start without a letter")
	var first := cabinet().duplicate()
	var second := bag().duplicate()
	choose_at("tea_paper","把两张拓片并排看");tap(KEY_R);tap(KEY_R);tap(KEY_E)
	check(g.rubbing.matches_letter(g.world) and g.notes.count("tide_letter")==1, "the key copies both exact sheets once")
	check(first==cabinet() and second==bag(), "copying leaves both originals in place")
	choose_at("tea_paper","用手记里的拓片来换")
	await reopen_shop_save(chapter_file)
	var letter:Dictionary = g.rubbing.tide_letter(g.world)
	check(letter.get("cabinet")==first and letter.get("book")==second and cabinet()==second and bag()==first, "the independent copy survives a swap and reload")
	use("exit");walk(Vector2(488,598),"boatwoman");tap(KEY_E)
	var row:int = g.menu_items().find("把水尺笺摊给沈娘看")
	check(row>=0, "the boatwoman can read the copied sheet")
	for i in row:tap(KEY_S)
	tap(KEY_E)
	check(g.screen=="talk" and g.speaker=="沈娘" and str(g.lines[0]).contains("船帮"), "both marks prompt a firsthand account")
	await capture("沈娘在西渡读笺");finish_talk()
	await reopen_shop_save(chapter_file)
	select_note("tide_letter")
	check(g.Notebook.text_for(g,"tide_letter").contains("船帮"), "the spoken account survives a restart")
	await capture("手记里的水尺笺");tap(KEY_TAB)
	use("tea");choose_at("tea_paper","把两张拓片并排看")
	click_copy();tap(KEY_ESCAPE)
	letter = g.rubbing.tide_letter(g.world)
	check(letter.get("cabinet")==second and letter.get("book")==first and not letter.get("reviewed",false), "new sheets replace just the copy and its previous reading")
	check(g.notes.count("tide_letter")==1, "recopying keeps a single journal page")
	for variant in [[0,24,"低处"],[2,3,"毛边"],[0,1,"石头"]]:
		var slip := {"slot":variant[0], "mask":variant[1]}
		check(g.rubbing.boatwoman_reading({"book":slip,"cabinet":slip}).contains(variant[2]), "incomplete sheets only describe visible evidence")
	for broken in [null, [], {"cabinet":first}, {"cabinet":first, "book":{"slot":3,"mask":1}}]:
		check(g.rubbing.tide_letter({"tide_letter":broken}).is_empty(), "invalid stored letters cannot open a dialogue")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup()
	print("TIDE_LETTER ", JSON.stringify({"passed":failures.is_empty(),"errors":failures,"keys":actions}))
	quit(0 if failures.is_empty() else 1)
