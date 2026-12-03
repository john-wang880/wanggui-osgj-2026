extends RefCounted

const SPOTS=["dyer","gauze_clip","swatch_table","xiaoman"]

static func veil(g)->String:
	return g.world.get("cloth_veil","middle")

static func entries(g,id:String)->Array:
	match id:
		"dyer","gauze_clip":
			var main:=id=="dyer"
			var first:Array=["翻一下晾布","dye:flip"] if main else ["拉开薄纱" if veil(g)=="middle" else "把纱移回布前","dye:slide"]
			var actions:Array=[first,["走近看看两根杆","dye:open"],["看看布边" if main else "瞧瞧侧边的夹子","dye:inspect"]]
			if g.active=="hook":actions.append(["试试用长钩挑起来","dye:hook"])
			if g.active=="lamp" and g.world.lit:actions.append(["举灯看看颜色","dye:lamp"])
			return actions
		"xiaoman":
			var options:Array=[["问问这幅布","dye:chat"]]
			if g.notes.has("cloth_vine"):
				options.append(["把小纱样放在样桌上","dye:table"])
				options.append(["把两块布并排挂起来","dye:side"])
			return options
	return []

static func open(g,station:int)->void:
	g.cloth_station=station;g.cloth_line="";g.screen="cloth";g.moving=false
	g.renderer.queue_redraw()

static func act(g,verb:String)->void:
	var closeup:bool=g.screen=="cloth"
	if not closeup:g.screen="walk"
	var words:=""
	match verb:
		"open":open(g,1 if g.source=="gauze_clip" else 0);return
		"flip":
			var front:=not bool(g.world.get("dyeturn",false));g.world["dyeturn"]=front
			if front:g.fact("dye")
			words="两只白燕露出来了。" if front else "翻回缝边这面，靛色淡下去。"
		"slide":
			var aside:=veil(g)=="middle";g.world["cloth_veil"]="side" if aside else "middle"
			words="小纱样顺着前杆滑开，后头的大布没动。" if aside else "浅纱又垂在花枝前面。"
			g.fact("cloth_layers")
		"inspect":
			var front_rod:bool=g.cloth_station==1 if closeup else g.source=="gauze_clip"
			if front_rod:
				words="侧过身能看见一道空隙，两只木夹一前一后。" if veil(g)!="table" else "前杆空着。刚才挡在这里的那层薄纱摊在样桌上。"
				g.fact("cloth_layers")
			else:words="白线平平整整，两只燕子都在这面。" if g.world.get("dyeturn",false) else "指肚摸到了凸起的缝边。线头都留在这面。"
		"swatch":
			g.swatch_face=false;g.swatch_lift=false;g.screen="swatch";g.moving=false
		"hook":g.say("阿澄","钩尖一动，两只夹子都晃起来了。它们各夹着各的杆。")
		"lamp":g.say("阿澄","灯挨过去，能看清布上的针脚。前头那一层还在。")
		"chat":
			if g.notes.has("cloth_vine"):g.say("小满","我还当中间那条河把花冲走了。原来河也能挪开呀。","纱样摆哪儿好？有人来看，我想把这一招给他瞧。")
			else:g.say("小满","我刚挂上去的，还没敢裁。怎么一整枝花，到中间就断了？")
		"table","side":
			g.world["cloth_veil"]=verb
			g.say("小满","那我把纱摊在桌角，让人拿起来比。" if verb=="table" else "一块挨着一块挂。站在桥上也能看清了。")
		_:return
	if g.world.get("dyeturn",false) and veil(g)!="middle" and not g.notes.has("cloth_vine"):
		g.fact("cloth_vine");words="花枝一直连到另一头。刚才缺的那一截，原来在纱后面。"
	if words!="":
		if closeup:g.cloth_line=words
		else:g.alert(words,3.3)
	g.persist();g.renderer.queue_redraw()
