extends SceneTree

var g
var rows:Dictionary={}

func tap(code:Key)->void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code;event.physical_keycode=code;event.pressed=down
		Input.parse_input_event(event);Input.flush_buffered_events()

func frames(n:int)->void:
	for i in n:await RenderingServer.frame_post_draw

func measure(label:String,key:Key)->void:
	var samples:Array=[]
	var then:=Time.get_ticks_usec()
	tap(key)
	for i in 5:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec();samples.append((now-then)/1000.0);then=now
	rows[label]=samples
	await frames(12)

func _initialize()->void:call_deferred("run")

func run()->void:
	var a:=OS.get_cmdline_user_args()
	if DirAccess.copy_absolute(a[0],a[1])!=OK:quit(2);return
	g=load("res://main.tscn").instantiate();g.save_path=a[1];root.add_child(g)
	await frames(25);tap(KEY_ENTER);await frames(45)
	if g.screen!="walk" or g.Map.Supper.where(g.world)!="hand" or g.closest().get("id")!="chair":quit(3);return
	await measure("扣碗",KEY_E)
	if not g.notes.has("rice_saved"):quit(3);return
	await measure("第一次翻开留碗手记",KEY_TAB)
	if g.current_note()!="rice_saved" or g.screen!="journal":quit(3);return
	await measure("收起手记",KEY_ESCAPE)
	tap(KEY_ESCAPE)
	for i in 3:tap(KEY_S)
	await frames(12);await measure("回标题看存档",KEY_ENTER)
	if g.screen!="title" or not g.renderer.last_visit().contains("给爹留的碗"):quit(3);return
	await measure("从标题续玩",KEY_ENTER)
	if g.Map.Supper.where(g.world)!="table" or g.screen!="walk":quit(3);return
	var file:=FileAccess.open(a[2],FileAccess.WRITE)
	file.store_string(JSON.stringify({"size":str(root.size),"frames_ms":rows}));file.close()
	g.hush();g.writer.poll(true);root.remove_child(g);g.free();quit()
