extends "res://tests/river_dialogue_route.gd"

class CountingPage extends "res://notebook_view.gd":
	var measures:=0
	func page_rows(content:String,width:float,size:int)->PackedStringArray:
		measures+=1
		return super.page_rows(content,width,size)

func sweep(tag:String)->void:
	var v=g.renderer
	var line:String=g.lines[0]
	var voice=v.Voice
	var samples:PackedInt64Array=[]
	var phrase:String=voice.clue(g)
	var card:Rect2=v.speech_rect()
	var rows:PackedStringArray=voice.spoken_rows(v,line,phrase)
	var page:=CountingPage.new()
	for i in 60:
		check(voice.spoken_rows(page,line,phrase)==rows,"reuse a balanced line")
	check(page.measures==1,"one layout for sixty reads")
	voice.spoken_rows(page,line,"")
	voice.spoken_rows(page,line,phrase)
	voice.spoken_rows(page,line,phrase,354.)
	voice.spoken_rows(page,line,phrase,354.,20)
	check(page.measures==5,"clue, width and type size all take part in layout")
	page.free()
	var rects:Array=voice.phrase_boxes(v,card,line,phrase)
	check(rects.size()==1,"the invitation is still one phrase")
	if rects.is_empty():return
	var at:Vector2=rects[0].get_center()
	lift_at(at)
	check(g.voice_focus.hot(KEY_F),"a real hover")
	await capture(tag)
	for lap in 5:
		var start:=Time.get_ticks_usec()
		var hits:=0
		for i in 60:
			var target:Rect2=v.speech_rect()
			if voice.key_at(v,g,target,at+Vector2(i%10-5,0),KEY_NONE)==KEY_F:hits+=1
		samples.append(Time.get_ticks_usec()-start)
		check(hits==60,"the same characters remain under the pointer")
	samples.sort()
	print("HITTEST ",tag," ",samples[2]," us for 60")
	for size in [15,18,19,21]:
		for width in [246.,354.,400.]:
			var copy:PackedStringArray=voice.spoken_rows(v,line,"",width,size)
			check("".join(copy)==line,"keep every word at every width")
			for row in copy:
				check(v.SANS.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=width+.01,"fit within the line")
	check(voice.spoken_rows(v,line,phrase)==rows and voice.phrase_boxes(v,card,line,phrase)==rects,"reflow elsewhere cannot move the invitation")

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0]
	graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("measure-%d.cfg"%Time.get_ticks_usec())
	spawn()
	g.set_process(false)
	tap(KEY_ENTER)
	question_at("mother","问爹几时离的家")
	g._process(.5)
	await sweep("ma")
	finish_talk()
	use("exit")
	question_at("boatwoman","问起西渡的木托")
	g._process(.5)
	await sweep("shen")
	g.hush()
	g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("VOICE_MEASURE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
