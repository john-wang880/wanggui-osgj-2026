extends RefCounted

const SPOTS=["dyer","gauze_clip","swatch_table","xiaoman"]

const RACK:=Rect2(304,215,85,61)

# Both the painted cloth and the pointer follow the moving clip.
static func layer(r:Rect2,where:String)->Rect2:
	if where=="table":return Rect2()
	var w:=r.size.x
	var left:=r.position.x+w*(.405 if where=="middle" else 1.08)
	return Rect2(left,r.position.y+w*.017,w*.225,r.size.y+w*.013)

static func hit(g,p:Vector2)->String:
	var front:=layer(RACK,veil(g))
	if front.has_area() and front.grow(4.).has_point(p):return "gauze_clip"
	if RACK.has_point(p):return "dyer"
	return ""

static func anchor(g,id:String)->Vector2:
	var front:=layer(RACK,veil(g))
	if id=="gauze_clip":
		if front.has_area():return Vector2(front.get_center().x,front.position.y)
		return RACK.position+Vector2(103,0)
	return RACK.position+Vector2(17,27)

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
			if g.world.get("borrowed_skiff",false):
				if not g.world.get("skiff_sail",false):options.append(["借一面靛布小帆","dye:lend_sail"])
				elif g.world.get("wind_to_reeds",false) and not g.notes.has("skiff_swallow"):options.append(["告诉小满，风把船送到了芦湾","dye:wind_mark"])
				elif not g.notes.has("skiff_swallow"):options.append(["问问小帆怎么吃风","dye:sail_wind"])
			if g.notes.has("cloth_vine"):
				options.append(["把小纱样放在样桌上","dye:table"])
				options.append(["把两块布并排挂起来","dye:side"])
			return options
	return []

static func open(g,station:int)->void:
	g.dye_rails.clear();g.cloth_station=station;g.cloth_line="";g.screen="cloth";g.moving=false
	g.renderer.queue_redraw()

static func act(g,verb:String)->void:
	var closeup:bool=g.screen=="cloth"
	if not closeup:g.screen="walk"
	var words:=""
	match verb:
		"open":open(g,1 if g.source=="gauze_clip" else 0);return
		"lend_sail":
			g.world["skiff_sail"]=true;g.say("小满","这一角旧靛布，我都替你穿好帆脚绳了。装到小划子上试试。","风从染坊这头吹去白芦花。你试一趟，从我这儿到听鸟棚，看能不能一路把桨收着。")
		"sail_wind":g.say("小满","看桅顶的小红尾，风推着它往哪儿去？顺它走就放宽帆脚，斜着走就收些。")
		"wind_mark":
			g.fact("skiff_swallow");g.say("小满","真能一路送到啊？你把帆留一小会儿。","她用白线在帆肚上补了一只燕子。风一兜，燕子也会抬头。")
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
			g.swatch.clear();g.swatch_face=false;g.swatch_lift=false;g.screen="swatch";g.moving=false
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
