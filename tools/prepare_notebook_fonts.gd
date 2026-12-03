extends SceneTree
# Run with Godot --headless --path game --script /absolute/path/to/this/file.
# The font importer keeps the resulting glyphs in its bitmap cache; new text still
# renders normally. Regenerate the selections when editing journal entries or their controls.

class JournalContext extends RefCounted:
	const Notebook=preload("res://notebook.gd")
	const board=preload("res://hinge_lane.gd")
	const Channel=preload("res://float_channel.gd")
	const Map=preload("res://places.gd")
	const Sketch=preload("res://return_sketch.gd")
	const Story=preload("res://episode.gd")
	const Mill=preload("res://paper_mill.gd")
	const Wharf=preload("res://wharf_life.gd")
	var world:Dictionary={}

func collect(groups:Dictionary,size:int,words:String)->void:
	if not groups.has(size):groups[size]={}
	for i in words.length():groups[size][words.unicode_at(i)]=true

func store_selection(font_path:String,groups:Dictionary,native_sizes:Array)->bool:
	var config:=ConfigFile.new()
	if config.load(font_path)!=OK:return false
	var sizes:Array=groups.keys()
	sizes.sort()
	var presets:Array=[]
	for size:int in sizes:
		var pixels:=size*2
		var chars:Array=groups[size].keys()
		chars.sort()
		if size in native_sizes:
			presets.append({"name":"手记 %d"%size,"size":Vector2i(size,0),"chars":chars,"glyphs":[]})
		presets.append({"name":"手记 %d"%pixels,"size":Vector2i(pixels,0),"chars":chars,"glyphs":[]})
	config.set_value("params","preload",presets)
	return config.save(font_path)==OK

func _initialize()->void:
	var model:=JournalContext.new()
	var sans:Dictionary={};var serif:Dictionary={}
	for conditions in [{},{"float_proof_site":"west","iron_examined":true,"float_gutter_mark":true,"mill_fit_lit":true,"mill_fit_rope":true}]:
		model.world.merge(conditions,true)
		for id:String in model.Notebook.ENTRIES:
			var entry:Array=model.Notebook.entry(model,id)
			collect(sans,16,str(entry[0])+model.Notebook.source_for(model,id)+str(entry[4]))
			collect(serif,28,entry[0])
			collect(sans,20,model.Notebook.text_for(model,id))
		for pair in model.Notebook.PAIRS:
			for id in [pair[0],pair[1]]:
				collect(sans,15,model.Notebook.source_for(model,id))
				collect(serif,23,model.Notebook.entry(model,id)[0])
				collect(sans,17,model.Notebook.text_for(model,id))
			collect(sans,18,pair[2])
	collect(sans,15,"W / S 换一组   0123456789 / R / Esc 回到这一页　 Tab 合上")
	collect(serif,19,"放在一处看")
	collect(sans,14,"0123456789 / ")
	collect(sans,15,"W / S 翻页 E 标记重访处 R 对照两页 H 想一想 Tab / Esc 合上")
	collect(sans,16,"A / D　见闻  ·  水街图 重访处  ·  ")
	collect(serif,18,"见闻")
	collect(serif,29,"阿澄的手记柳桥堡水街图")
	var ok:=store_selection("res://assets/NotoSansSC-Regular.otf.import",sans,[15,17,18]) and store_selection("res://assets/NotoSerifSC-SemiBold.otf.import",serif,[19,23])
	for groups in [sans,serif]:
		for size in groups:print("journal font ",size," chars ",groups[size].size())
	quit(0 if ok else 1)
