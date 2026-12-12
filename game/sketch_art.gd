extends "res://notebook_view.gd"

const CHARCOAL=Color("#4b4840")
const BLUE_INK=Color("#547f87")
const RUST=Color("#a56148")

func shed_bench()->void:
	rect(0,0,960,540,Color("#1d302f"))
	label_text(Vector2(36,53),"修网台",28,CREAM,true)
	label_text(Vector2(741,52),"沈娘的旧网",16,MINT)
	var frame:=Rect2(35,76,890,285)
	var knot:Vector2=g.Map.Shed.JOINTS[g.shed_joint]
	var source:=Rect2(0,270,1536,492)
	if g.shed_zoom:
		source=Rect2(clampf(knot.x-345,0,1536-690),knot.y-87,690,221)
	draw_texture_rect_region(g.Map.Shed.KNOTS,frame,source)
	var center_:Vector2=frame.position+(knot-source.position)/source.size*frame.size
	for direction:Vector2 in [Vector2.LEFT,Vector2.RIGHT]:
		var tip:=center_+direction*(68 if g.shed_zoom else 31)
		draw_line(tip,tip+direction*12,Color("#fff1bc"),2.5,true)
		draw_line(tip+direction*12-Vector2(0,4),tip+direction*12+Vector2(0,4),Color("#fff1bc"),2.0,true)
	var words:String=g.shed_line if not g.shed_line.is_empty() else "旧网摊在木板上，梭子还绕着线。指头顺着一排网眼摸过去。"
	wrapped_text(Vector2(42,407),words,860,20,CREAM,30)
	label_text(Vector2(40,502),"A / D　顺着网眼摸",15,MINT)
	label_text(Vector2(287,502),"R　放回台面" if g.shed_zoom else "R　凑近看",15,MINT)
	label_text(Vector2(489,502),"E　捻一捻结心",15,GOLD)
	label_text(Vector2(803,502),"Esc　起身",15,MINT)

func pencil(points:Array,tint:Color,width:float)->void:
	draw_polyline(PackedVector2Array(points),tint,width,true)

func child_drawing(kind:int,at:Vector2,s:float)->void:
	route_drawing(kind,Rect2(at,Vector2(100,76)*s))

func sketch_card(at:Vector2,kind:int,selected:bool,back:bool,clear_view:bool,lifted:bool)->void:
	draw_rect(Rect2(at+Vector2(3,5),Vector2(228,186)),Color("#121f21"))
	draw_rect(Rect2(at,Vector2(228,186)),Color("#e8d8b5") if not back else Color("#d8caa9"))
	if selected:draw_rect(Rect2(at-Vector2(2,2),Vector2(232,190)),GOLD,false,3)
	if back:
		center(at+Vector2(114,40),"纸背的铅笔印",15,FADED)
		var x:=37+kind*39
		pencil([at+Vector2(x,98),at+Vector2(x+55,93),at+Vector2(x+46,86)],BLUE_INK,3)
		pencil([at+Vector2(x+55,93),at+Vector2(x+47,101)],BLUE_INK,2)
		center(at+Vector2(114,149),g.Sketch.BACKS[kind],14,CHARCOAL)
	else:
		if clear_view:memory_photo(kind,Rect2(at+Vector2(13,12),Vector2(202,102)))
		else:child_drawing(kind,at+Vector2(48,5),1.4)
		center(at+Vector2(114,142),g.Sketch.NAMES[kind] if clear_view else g.Sketch.CHILD_NAMES[kind],24,CHARCOAL,true)
		center(at+Vector2(114,168),g.Sketch.CHILD_NAMES[kind] if clear_view else g.Sketch.NAMES[kind],15,FADED)
	if lifted:center(at+Vector2(114,-9),"手里这张",15,GOLD)

func note_scene(id:String,card:Rect2)->void:
	if id=="shed_patch":
		draw_texture_rect_region(g.Map.Shed.KNOTS,card,photo_crop(Rect2(1080,314,450,410),card));return
	if id=="shed_line":
		draw_texture_rect_region(Scenery.fetch("shed"),card,photo_crop(Rect2(350,498,825,360),card));return
	if not g.Sketch.FACTS.has(id):
		super.note_scene(id,card);return
	draw_rect(card.grow(2),PEN)
	draw_rect(card,Color("#e1cfa9"))
	match id:
		"fish_seen":memory_photo(1,card)
		"pole_seen":memory_photo(0,card)
		"sketch_fish","sketch_pole":
			child_drawing(1 if id=="sketch_fish" else 0,card.position+Vector2(47,0),.94)
			sketch_arrow(1 if id=="sketch_fish" else 0,card.position+Vector2(11,61),.55)
		_:
			for i in 3:child_drawing(i,card.position+Vector2(4+i*62,12),.62)

func sketch_arrow(kind:int,at:Vector2,s:float)->void:
	draw_set_transform(at,0,Vector2.ONE*s)
	var tip:=Vector2(62,-19 if kind==1 else 14)
	if kind==1:
		pencil([Vector2(-17,7),Vector2(-3,7),Vector2(-3,2),Vector2(6,2),Vector2(6,-4)],RUST,2)
	else:
		for shift in [-8,6]:draw_rect(Rect2(shift,-12,9,19),RUST,false,1.5)
	pencil([Vector2(17,0),tip,tip+Vector2(-10,-3 if kind==1 else -7)],BLUE_INK,2.2)
	pencil([tip,tip+Vector2(-6,7 if kind==1 else 4)],BLUE_INK,2.2)
	draw_set_transform(Vector2.ZERO)

func pocket_sketch(kind:int)->void:
	var card:Rect2=g.Sketch.POCKET_CARD
	draw_rect(Rect2(card.position+Vector2(3,4),card.size),Color("#1d302ca6"))
	draw_rect(card,PAPER)
	label_text(card.position+Vector2(11,22),g.Sketch.CHILD_NAMES[kind],17,PEN,true)
	route_drawing(kind,Rect2(card.position+Vector2(30,25),Vector2(117,73)))
	sketch_arrow(kind,card.position+Vector2(23,100),.68)
	var seen:bool=g.notes.has("fish_seen" if kind==1 else "pole_seen")
	var caption:="贴水看，鱼肚在哪儿？" if kind==1 else "树杈两边，纸垂着。"
	if seen:caption="桥影下有三级石阶。" if kind==1 else "纸缝下是缆绳和石座。"
	label_text(card.position+Vector2(10,126),caption,15,PEN)
	draw_line(card.position+Vector2(10,134),card.position+Vector2(167,134),RULE,1)
	label_text(card.position+Vector2(10,151),"V / 点击　换一张" if kind==1 and g.notes.has("sketch_pole") else "V / 点击　收起",13,FADED)

func sketch_draft()->void:
	var kind:int=1-g.sketch_pick
	var observed:bool=g.notes.has("fish_seen" if kind==1 else "pole_seen")
	rect(65,53,830,433,PAPER)
	label_text(Vector2(102,107),"豆子膝上的两张纸",31,PEN,true)
	child_drawing(kind,Vector2(152,155),2.85)
	sketch_arrow(kind,Vector2(136,366),1.05)
	label_text(Vector2(495,216),g.Sketch.CHILD_NAMES[kind],28,CHARCOAL,true)
	var phrase:="船上先看见鱼肚。岸上那几级台阶，我还没画。" if kind==1 else "我和娘挨着晾纸的架子。两片纸中间，长出这根树杈。"
	wrapped_text(Vector2(497,264),phrase,319,19,CHARCOAL,30)
	if observed:
		if kind==1:
			pencil([Vector2(180,332),Vector2(205,332),Vector2(205,322),Vector2(228,322),Vector2(228,312),Vector2(249,312)],RUST,2.5)
		else:
			pencil([Vector2(247,361),Vector2(261,345),Vector2(307,345),Vector2(315,357),Vector2(247,361)],RUST,2.4)
			for i in 3:draw_arc(Vector2(334,351+i*3),11,.1,TAU,18,BLUE_INK,1.6,true)
		label_text(Vector2(495,369),"阿澄添过一笔",15,RUST)
	label_text(Vector2(103,451),"A / D 换张纸",16,FADED)
	label_text(Vector2(389,451),"V 拿着这张走",16,PEN)
	label_text(Vector2(698,451),"E / Esc 收起",16,FADED)

func hanging_sheet(left:float,right:float,depth:float)->void:
	var corners:=PackedVector2Array([Vector2(left,81),Vector2(right,81),Vector2(right-5,depth-3),Vector2(lerpf(left,right,.52),depth+2),Vector2(left+3,depth-1)])
	# Sample the actual texture of one sheet hanging in the illustrated courtyard.
	var uv:=PackedVector2Array([Vector2(69,585),Vector2(160,585),Vector2(160,716),Vector2(115,719),Vector2(69,716)])
	for i in uv.size():uv[i]/=RETURN_VIEWS.get_size()
	draw_polygon(corners,PackedColorArray([Color.WHITE]),uv,RETURN_VIEWS)
	pencil([corners[2],corners[3],corners[4]],Color("#9d805d"),1.5)
	for peg in [left+10,right-10]:draw_line(Vector2(peg,79),Vector2(peg+1,91),Color("#70503c"),3,true)

func sketch_look()->void:
	var id:String=g.sketch_subject
	var is_fish:=id.begins_with("fish")
	var card:=Rect2(31,78,898,272)
	var examined:bool=not g.sketch_line.is_empty()
	var src:Rect2
	var tex:Texture2D=RETURN_VIEWS
	match id:
		"fish_low":src=Rect2(30,2,1714,437)
		"pole_aisle":
			var shift:=smoothstep(0,1,g.sketch_reveal)
			src=Rect2(Vector2(765,446).lerp(Vector2(190,446),shift),Vector2(864,264).lerp(Vector2(1560,438),shift))
		"fish_high":tex=STREET;src=Rect2(486,407,540,185)
		_:tex=Scenery.fetch("mill");src=Rect2(1047,532,432,159)
	rect(0,0,960,540,Color("#19302f"))
	label_text(Vector2(32,54),g.Sketch.LOOKOUTS[id][2],24,CREAM,true)
	var crop:=photo_crop(src,card)
	draw_texture_rect_region(tex,card,crop)
	if id=="pole_aisle":
		var shift:=smoothstep(0,1,g.sketch_reveal)
		hanging_sheet(32,lerpf(319,147,shift),lerpf(301,267,shift))
		hanging_sheet(lerpf(796,883,shift),928,lerpf(290,261,shift))
	elif id=="pole_deck":
		var zoom:=card.size.x/crop.size.x
		draw_set_transform(card.position-crop.position*zoom,0,Vector2.ONE*zoom)
		mooring_post();draw_set_transform(Vector2.ZERO)
	elif id=="fish_low" and examined:
		var scale_xy:=card.size/crop.size
		var ink_points:PackedVector2Array=[]
		for point in [Vector2(688,284),Vector2(882,275),Vector2(1118,267),Vector2(1329,257)]:
			ink_points.append(card.position+(point-crop.position)*scale_xy)
		draw_polyline(ink_points,Color("#eac77ec7"),2.8,true)
	draw_rect(Rect2(48,305,105,81),PAPER)
	child_drawing(1 if is_fish else 0,Vector2(49,307),1)
	label_text(Vector2(174,381),g.Sketch.CHILD_NAMES[1 if is_fish else 0]+"  ·  豆子的草图",16,MINT)
	wrapped_text(Vector2(49,425),g.sketch_line if examined else g.Sketch.VIEW_CAPTIONS[id],863,20,CREAM,30)
	label_text(Vector2(49,502),"Esc 起身",15,MINT)
	if not examined:label_text(Vector2(684,502),"R 把纸上的轮廓对一对",15,GOLD)
	elif id in ["fish_low","pole_aisle"]:label_text(Vector2(754,502),"E 起身",15,GOLD)

func sketch_board()->void:
	var mode:String=g.sketch_mode
	rect(0,0,960,540,Color("#19302f"))
	var subtitle:="把三张纸放在木板上。"
	if mode=="style":subtitle="字写在图的哪里？给小路选个画法。"
	elif mode=="hang":subtitle="这里的木夹还空着。"
	elif mode=="read":subtitle="豆子的指头从第一幅划到最后一幅。"
	label_text(Vector2(75,76),"豆子的归路图",35,CREAM,true)
	label_text(Vector2(77,113),subtitle,17,MINT)
	rect(64,169,832,219,Color("#835e45"))
	rect(64,372,832,16,Color("#664c3c"))
	var sequence:String=g.Sketch.order(g) if mode=="arrange" else "012"
	var clear_view:bool=g.sketch_pick==1 if mode=="style" else g.world.get("sketch_style",0)==1
	if mode=="arrange" and g.sketch_lift>=0:
		var forecast:=sequence.split("")
		var held:String=forecast[g.sketch_lift]
		forecast.remove_at(g.sketch_lift);forecast.insert(g.sketch_pick,held)
		sequence="".join(forecast)
	for i in 3:
		var offset:=12.0 if mode=="arrange" and g.sketch_lift>=0 and g.sketch_pick==i else 0.0
		var at:=Vector2(92+i*274,183-offset)
		sketch_card(at,int(sequence[i]),i==g.sketch_pick and mode in ["arrange","read"],mode=="arrange" and g.sketch_back,clear_view,offset>0)
	var words:String=g.sketch_line
	var keys:="A / D 选位置     E 拿起或放下     R 翻到纸背     Enter 请豆子看看     Esc 离开"
	if mode=="style":
		words="把地名写在画下面，让扁扁鱼留在正中。" if not clear_view else "把街景画清楚，在角上署上豆子起的小名。"
		keys="A / D 换画法     E 把纸系成一幅     Esc 离开"
	elif mode=="hang":
		words="西渡展架靠着街坊常走的石路。" if g.sketch_subject=="board_west" else "从茶铺侧墙进门的人，一眼就能看见。"
		keys="E 把图夹在这里     Esc 再去别处看看"
	elif mode=="read":
		if words.is_empty():words="豆子：「"+g.Sketch.LEGENDS[g.sketch_pick]+"。」"
		keys="A / D 顺着图走     E / Esc 放下"
	if not words.is_empty():wrapped_text(Vector2(77,433),words,822,19,CREAM,28)
	label_text(Vector2(77,502),keys,15,GOLD)

func sketch_page()->void:
	match g.sketch_mode:
		"draft":rect(0,0,960,540,Color("#102424bd"));sketch_draft()
		"look":sketch_look()
		_:sketch_board()
	if g.Sketch.HELP.has(g.sketch_mode):
		var ink:=FADED if g.sketch_mode=="draft" else MINT
		label_text(Vector2(795,65 if g.sketch_mode!="draft" else 105),"H 想一想",15,ink)
		if g.sketch_hint_level>0:
			draw_rect(Rect2(56,414,848,73),Color("#243a36"))
			wrapped_text(Vector2(75,445),g.Sketch.HELP[g.sketch_mode][g.sketch_hint_level-1],809,17,CREAM,25)
