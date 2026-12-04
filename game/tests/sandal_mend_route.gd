extends "res://tests/hand_to_person_route.gd"

const LESSON := "跟娘学补草鞋的两道横绳"
const MEND := "替爹收紧左脚草鞋的跟绳"

func lace(i:int)->void:
	var s=g.sandal
	drag_piece(s.loose_end(),s.hole_at(i))

func keyboard_stitch(i:int)->void:
	while g.sandal.cursor!=i:tap(KEY_RIGHT)
	tap(KEY_E)

func meet_father()->void:
	use("exit");use("south_w");use("reed_e")
	choose_at("wallgate","解下绳扣，推开堡门");choose_at("wallgate","穿过沿墙小门")
	choose_at("landing","沿脚印走到检修道口")
	choose_at("frame","把空框立到墙根干印处")
	choose_at("father","我找你好久了")

func run()->void:
	var args:=OS.get_cmdline_user_args();dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest);chapter_file=dest.path_join("shoe-%d.cfg"%Time.get_ticks_usec())
	spawn();tap(KEY_ENTER);question_at("mother",LESSON)
	var s=g.sandal
	check(g.screen=="sandal_mend" and s.stitches==[0] and not s.parent,"sit with mother at the starting hearth")
	drag_piece(s.LOOSE,Vector2(868,171));check(s.stitches==[0],"a loose end dropped off the shoe misses all four holes")
	lace(2);lace(1);check(s.stitches==[0,2],"a cord pulled through cannot be used from the old side")
	tap(KEY_F);lace(1);tap(KEY_F);lace(3);tap(KEY_F)
	key(KEY_E,true);flow(1.8);key(KEY_E,false)
	check(not s.finished and not g.notes.has("sandal_lesson"),"a crossed outsole cannot be cinched tight")
	tap(KEY_R);tap(KEY_R);tap(KEY_R);check(s.stitches==[0] and s.face==0,"withdraw each real stitch in reverse")
	lace(1);tap(KEY_F);lace(2);tap(KEY_ESCAPE)
	await reenter();question_at("mother",LESSON);s=g.sandal
	check(s.stitches==[0,1,2] and s.face==1,"the partly threaded practice shoe keeps its exact path and facing")
	tap(KEY_F);lace(3);tap(KEY_F)
	drag_piece(s.loose_end(),s.LOOSE+Vector2(72,0))
	check(s.tension>.44 and s.tension<.55 and not s.finished,"a short pull only takes up part of the slack")
	mouse(s.loose_end(),true);g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT);lift_at(s.LOOSE+Vector2(161,0));mouse(s.LOOSE+Vector2(161,0),false)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_IN);check(not s.finished,"letting go during a focus switch does not tie the practice shoe")
	drag_piece(s.loose_end(),s.LOOSE+Vector2(157,0))
	check(s.finished and g.notes.has("sandal_lesson") and not g.notes.has("sandal_father"),"taking up both ends finishes the sample, not a distant father's sandal")
	tap(KEY_F);await capture("娘教的两道横绳")
	tap(KEY_ESCAPE);meet_father()
	check(g.room=="mill" and g.world.get("met_father",false),"walk from the home lesson to the real encounter in the paper mill")
	question_at("father",MEND);s=g.sandal
	check(s.parent and s.stitches==[0] and s.words.contains("娘在家"),"father brings his own shoe and recognizes the lesson")
	keyboard_stitch(1);tap(KEY_F);keyboard_stitch(2);tap(KEY_F)
	mouse(s.LOOSE,true);lift_at(s.hole_at(3)+Vector2(51,-26))
	await capture("在纸坊给爹补左鞋")
	mouse(s.hole_at(3),false);check(s.stitches==[0,1,2,3],"put the moving loose tip through the final hole")
	tap(KEY_F);key(KEY_E,true);flow(.41);key(KEY_E,false)
	check(not s.finished and s.tension>.35,"the keyboard tightens continuously and can stop midway")
	tap(KEY_ESCAPE);await reenter();question_at("father",MEND);s=g.sandal
	check(s.stitches==[0,1,2,3] and s.tension>.35 and s.face==1,"return to the same old shoe and the same half-drawn cord")
	key(KEY_E,true);flow(.9);key(KEY_E,false)
	check(g.notes.has("sandal_father") and s.finished and not g.world.get("rescued",false),"his left heel is repaired where he is still waiting for the ferry")
	tap(KEY_ESCAPE);question_at("father","看看给爹收好的鞋跟");tap(KEY_R)
	check(g.sandal.finished and g.sandal.stitches==[0,1,2,3],"a completed repair can be handled without unravelling again")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout;cleanup();await create_timer(.22).timeout
	print("SANDAL_MEND ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}));quit(0 if failures.is_empty() else 1)
