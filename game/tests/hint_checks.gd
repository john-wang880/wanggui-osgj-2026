extends "res://tests/route.gd"

var checkpoints:=0

func beside(area:String,id:String)->void:
	g.enter(area,g.Map.SPAWN[area],0)
	g.hero=g.local_spots[id].p+Vector2(0,24)
	g.previous_hero=g.hero;g.drawn_hero=g.hero;g.cam=g.camera_target()
	check(g.closest().get("id","")==id,"focused "+id)

func expect_topic(topic:String)->void:
	check(g.Hints.topic(g)==topic,"expected "+topic+", got "+g.Hints.topic(g))
	checkpoints+=1

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("hints-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER)
	expect_topic("home")
	check(g.present_label("mother")=="","no dead-end R prompt before finding evidence")
	tap(KEY_G);tap(KEY_H)
	check(g.screen=="journal" and g.journal_page==0 and g.hint_level==1,"H opens visible hint from map")
	tap(KEY_H);tap(KEY_H);tap(KEY_H);check(g.hint_level==3,"third hint stays on actual input")
	tap(KEY_ESCAPE);tap(KEY_H);check(g.hint_level==3,"reopening preserves chosen level")
	tap(KEY_ESCAPE)
	choose_at("mother","问爹几时离的家");expect_topic("west")
	g.guide_target="gauge";tap(KEY_H)
	check(g.hint_topic=="pin/gauge/home/exit" and g.hint_level==1,"pin before default story hint")
	tap(KEY_H);check("南" in g.Hints.hint(g,g.hint_topic,2),"home doorway is south of the player")
	tap(KEY_ESCAPE);g.guide_target=""

	beside("street","plank");tap(KEY_H)
	check(g.hint_topic=="plank" and g.hint_level==1,"new context starts with observation")
	await capture("木片·第一层")
	tap(KEY_H);tap(KEY_H)
	await capture("木片·具体按法")
	tap(KEY_ESCAPE)
	check(g.renderer.nearby_caption(g.closest()).begins_with("按住 E"),"hold label")
	key(KEY_E,true);check(g.renderer.nearby_caption(g.closest()).begins_with("松开 E"),"release label")
	key(KEY_E,false);check(g.notes.has("plank") and g.Hints.topic(g)!="plank","no repeated solved plank")
	beside("street","inlet");expect_topic("float");tap(KEY_E);pick("取木片，系一条红布");tap(KEY_E);expect_topic("launch")
	tap(KEY_E);finish_talk();expect_topic("drifting")
	g._process(18);beside("street","outlet");expect_topic("westcatch");recover_west_float();beside("street","outlet");expect_topic("gate")
	beside("street","rack");tap(KEY_E);pick("拿起借用台上的长钩")
	check(approach("lamp"), "walk from the rack to the low step");expect_topic("low");equip("空手");expect_topic("equip_hook")
	equip("长钩");tap(KEY_E);tap(KEY_E);g._process(.7);tap(KEY_A);tap(KEY_E);g._process(1.1);tap(KEY_ESCAPE);expect_topic("lamp")
	tap(KEY_Q);tap(KEY_S);tap(KEY_S);tap(KEY_R);read_lamp_dent()
	check(g.world.identified,"final lamp hint uses actual bag input")
	beside("marsh","blind");expect_topic("bird");tap(KEY_H)
	check(g.hint_topic=="bird" and g.hint_level==1,"shelter starts with local clue")
	await capture("听鸟棚·手记")
	tap(KEY_ESCAPE);tap(KEY_E);pick("靠着棚柱静静看水面");expect_topic("watching")
	observe_first_egret();check(g.notes.has("egret") and g.Hints.topic(g)!="bird","completed birdwatch")
	beside("marsh","reeds");tap(KEY_E);pick("拨开芦根看水痕");expect_topic("gauge")
	beside("market","gauge");tap(KEY_E);pick("蹲下比一比水线")
	beside("tea","teaman");expect_topic("tide");tap(KEY_E);pick("说起两处水痕")
	check(g.Hints.topic(g)!="tide","retire shared tide line")
	beside("marsh","wallgate");expect_topic("wall");tap(KEY_E);pick("解下绳扣，推开堡门");expect_topic("pass_wall")
	tap(KEY_E);pick("穿过沿墙小门");expect_topic("adu")
	beside("alley","adu");tap(KEY_E);pick("问他从哪儿来");expect_topic("landing")
	beside("home","mother");expect_topic("news")
	tap(KEY_E);pick("告诉娘阿渡捎来的消息");expect_topic("landing")
	check(g.present_label("mother")=="","no repeat report command")
	beside("alley","landing");tap(KEY_E);pick("沿脚印走到检修道口");expect_topic("frame")
	beside("home","mother");expect_topic("landing")
	g.hush();await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("HINT_RESULT ",JSON.stringify({"passed":failures.is_empty(),"errors":failures,"topics_checked":checkpoints,"keys":actions}))
	quit(0 if failures.is_empty() else 1)
