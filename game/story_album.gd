extends RefCounted

const Ink := preload("res://town_chart_art.gd")
const Plates := preload("res://painting_cache.gd")
const Tokens := preload("res://story_tokens.gd")
const Mark:=preload("res://glance_ink.gd")
const Dusk:=preload("res://dusk_title.gd")
const Quay:=preload("res://quay_ink.gd")
const DEEP := Color("#071d22")
const SHADE := Color("#071c1d")
const RICE := Color("#fff2d8")
const AMBER := Color("#ffd897")
const SILVER := Color("#c3d7ce")
const RULE := Color("#acbca777")
const FRAME := Rect2(244,0,716,412)

static func picture(v, chapter: Array) -> void:
	if chapter.is_empty():
		v.draw_texture_rect_region(v.STREET, FRAME, v.photo_crop(Rect2(327,193,1064,691),FRAME))
		return
	var plate := Plates.fetch(chapter[2])
	if not plate: return
	var i: int = chapter[3]
	if i < 0:
		if chapter.size()>4 and chapter[4]=="pear_dipper":
			v.draw_texture_rect(plate,FRAME,false)
			v.g.wayslip.prints.pear.cover(v)
			return
		if chapter.size()>4 and chapter[4]=="channel":
			channel_plate(v,plate)
			return
		if chapter.size()>4 and chapter[4]=="bridge_mirror":
			bridge_plate(v,plate)
			return
		v.draw_texture_rect(plate, FRAME, false)
		if chapter.size()>4:
			if chapter[4]=="double_swallow":swallows(v)
			elif chapter[4]=="moon_crossing":preload("res://moon_leaf.gd").cover(v)
			elif chapter[4]=="net_shadow":swim_plate(v)
			elif chapter[4]=="fishing":preload("res://quay_fishing.gd").cover(v,FRAME)
			else:Tokens.draw(v,chapter[4])
		return
	var region := Rect2((i%2)*600, floori(i/2.0)*345, 600,345)
	v.draw_texture_rect_region(plate, FRAME, region)
	if chapter.size()>4 and chapter[4]=="haul":
		var seat:=Transform2D(0.,FRAME.position+FRAME.size*Vector2(.516,.508))
		preload("res://towline_ink.gd").lantern(v,seat)

static func swallows(v)->void:
	var cloth:=Rect2(413,78,409,194)
	v.draw_set_transform(cloth.get_center(),-.07,Vector2.ONE)
	var body:=Rect2(-cloth.size*.5,cloth.size)
	v.draw_rect(Rect2(body.position+Vector2(3,6),body.size),Color("#32140880"))
	v.fabric_face(body,true)
	var stitches:Array=v.g.swatch.thread.TWIG
	for half in 2:
		var line:=PackedVector2Array()
		for i in range(half*7,half*7+8):
			line.append(body.position+stitches[i]*cloth.size.x/550.)
		v.draw_polyline(line,Color("#381615"),3.,true)
		v.draw_polyline(line,AMBER if half==0 else Color("#ff8065"),1.9,true)
		Mark.drop(v,line[0 if half==0 else 7],RICE,4.)
	v.draw_set_transform(Vector2.ZERO)

static func channel_plate(v,plate:Texture2D)->void:
	v.draw_texture_rect(plate,FRAME,false,Color("#cedfd8"))
	var ribbon=v.g.ribbon
	var stage:=Vector2(639,187)
	v.draw_set_transform(stage,-.18,Vector2(.73,.73))
	var log:=Rect2(-304,-43,608,86)
	v.draw_texture_rect(ribbon.CHIP,Rect2(log.position+Vector2(3,14),log.size),false,Color("#2e231ab5"))
	v.draw_texture_rect(ribbon.CHIP,log,false)
	ribbon.knot(v,1,Vector2(-102,-6))
	v.draw_set_transform(Vector2.ZERO)
	for i in 5:
		var at:=Vector2(432+87*i,288+sin(i*1.6)*9-i*7)
		if i<3:
			v.draw_arc(at,22.,.32,2.82,22,Color("#ffffc29a"),1.4,true)
			preload("res://slab_steps.gd").bloom(v,at,1.6-i*.15)
		else:
			v.draw_arc(at,13.,.18,2.9,22,Color("#a6ffe6bf"),1.6,true)
			v.Hud.Ink.drop(v,at,Color("#e4fff4"),4.)
		if i>0:
			v.draw_line(at-Vector2(65,2),at-Vector2(25,0),Color("#c7fbe771"),1.2,true)

static func bridge_plate(v,plate:Texture2D)->void:
	var bridge=v.g.wayslip.prints.bridge
	var factor:=FRAME.size/Vector2(960,540)
	var water:float=bridge.WATER*factor.y
	v.draw_texture_rect(plate,FRAME,false,Color("#7894b6"))
	v.draw_set_transform(Vector2(FRAME.position.x,water),0,Vector2(1,-1))
	v.draw_texture_rect_region(plate,Rect2(0,-water,FRAME.size.x,water),Rect2(Vector2.ZERO,Vector2(plate.get_width(),plate.get_height()*bridge.WATER/540.)),Color("#80b5cabb"))
	v.draw_set_transform(Vector2.ZERO)
	Ink.mist(v,Rect2(244,water,716,245),Color("#14506640"),DEEP)
	for stone:Vector2 in bridge.STONES:
		var foot:Vector2=FRAME.position+stone*factor
		var image:Vector2=FRAME.position+bridge.mirror(stone)*factor
		bridge.light(v,foot,Vector2(72,70),Color("#ffbd5eab"))
		bridge.light(v,image,Vector2(43,60),Color("#ffd37599"))
		v.draw_circle(foot,5.5,Color("#ffce6e"),true,-1,true)
		v.draw_circle(foot,3.8,RICE,true,-1,true)
		for j in 4:
			var p:=image+Vector2(0,j*5.)
			v.draw_line(p-Vector2(4+j,0),p+Vector2(4+j,0),Color(AMBER,.79-j*.15),1.6,true)
	var glow:Vector2=FRAME.position+bridge.PAIR*factor
	bridge.light(v,glow,Vector2(96,70),Color("#fde4a37c"))
	for i in 2:
		var actor:Texture2D=v.actor_sheet("father" if i==0 else "acheng")
		var cell:=actor.get_size()/4.
		var size:=Vector2(33,44)*(1. if i==0 else .73)
		var p:=glow+Vector2(10 if i==0 else -11,9)
		v.draw_texture_rect_region(actor,Rect2(p-Vector2(size.x*.5,size.y),size),Rect2(Vector2(0,1 if i==0 else 2)*cell,cell))

static func swim_plate(v)->void:
	var pen=v.g.fish_pen
	var swim=v.g.wayslip.prints.fish
	v.draw_rect(FRAME,Color("#06273db3"))
	var opening:=Vector2(666,188)
	swim.shine(v,opening,Vector2(283,190),Color("#64e6c973"))
	for i in 26:
		var dust:=Vector2(368+(i*157+i*i*13)%557,33+(i*83+i*i*7)%293)
		swim.Ink.drop(v,dust,Color("#fee6b080"),1.5+(i%3)*.8)
	for side in [-1.,1.]:
		var start:=opening+Vector2(-24.*side,100.*side)
		swim.rope(v,start,Vector2(651,0 if side<0. else 410),Color("#ffda8ece"))
		swim.shine(v,start,Vector2(60,45),Color("#fcb5699f"))
		v.draw_set_transform(start,.13)
		v.draw_rect(Rect2(-22,-7,44,14),Color("#a4432b"))
		v.draw_rect(Rect2(-21,-5,42,6),Color("#ffdc91"))
		for x in [-12,12]:v.draw_line(Vector2(x,-7),Vector2(x,8),Color("#48301f"),3.)
		v.draw_set_transform(Vector2.ZERO)
	for i in 9:
		var dot:=Vector2(437+i*11,268-i*4+6*sin(i*.83))
		v.draw_arc(dot,1.3+(i%4)*.6,0.,TAU,12,Color("#d2ffeed0"),1.,true)
	var at:=Vector2(627,191)
	swim.shine(v,at,Vector2(245,97),Color("#ffdc788e"))
	pen.fish_art(v,{"at":at,"angle":-.28,"speed":182.,"fish":{"size":244.,"kind":0,"id":3}},1.4)

static func scenery(v, chapter: Array) -> void:
	v.draw_rect(Rect2(0,0,960,540),DEEP)
	v.draw_texture_rect(v.g.piling.PAPER,Rect2(-33,-27,1026,623),false,Color("#19565246"))
	Ink.mist(v,Rect2(0,0,960,540),Color("#05152015"),Color("#041519c7"))
	picture(v, chapter)
	# Feather the illustration right into the binding and the lower ink wash.
	Ink.mist(v, Rect2(244,0,98,412), DEEP, Color(DEEP,0), true)
	Ink.mist(v, Rect2(244,226,716,186), Color(DEEP,0), DEEP)
	Ink.mist(v, Rect2(244,304,716,108), Color(SHADE,0), Color(SHADE,.68))
	Ink.mist(v,Rect2(244,412,716,128),SHADE,Color(SHADE,0))
	Ink.mist(v,Rect2(244,301,716,111),Color(SHADE,0),SHADE)
	Ink.mist(v,Rect2(156,0,88,412),Color(DEEP,0),DEEP,true)

# Folded leaf for the reverse, lit wick for an existing save. Keep them
# distinct when a player has visited both sides of the same scene.
static func corner(v,g,i:int,pos:Vector2,hot:bool)->void:
	var at:Vector2=g.Samples.corner(pos).get_center()
	var saved:bool=g.sample_backs.get(i,false)
	var paper:=AMBER if hot or saved else Color("#a1bfb9")
	v.draw_set_transform(at,-.09 if not g.Samples.other(g,i) else .16)
	v.draw_polyline(PackedVector2Array([Vector2(-10,-8),Vector2(-10,12),Vector2(6,12)]),Color(paper,.85),1.2,true)
	var page:=PackedVector2Array([Vector2(-6,-11),Vector2(4,-11),Vector2(10,-5),Vector2(10,8),Vector2(-6,8),Vector2(-6,-11)])
	v.draw_colored_polygon(page,Color(paper,.19 if hot else .08))
	v.draw_polyline(page,paper,1.3,true)
	v.draw_colored_polygon(PackedVector2Array([Vector2(4,-11),Vector2(4,-5),Vector2(10,-5)]),paper)
	if not saved:
		v.draw_line(Vector2(-2,-1),Vector2(6,-1),paper,1.,true)
		v.draw_line(Vector2(-2,3),Vector2(3,3),paper,1.,true)
	v.draw_set_transform(Vector2.ZERO)
	if saved:
		v.draw_circle(at+Vector2(2,0),8.,DEEP,true,-1.,true)
		v.wick_cursor(at+Vector2(2,0))

static func leaves(v)->void:
	# Willow stems over the binding, painted once per new selection.
	for i in 5:
		var stem:=PackedVector2Array()
		for j in 9:
			var t:=j/8.
			var p:=Vector2(208.+i*19.+sin(i*1.7+t*3.)*7.-16.*t, -8.+t*(61.+sin(i*2.1)*24.))
			stem.append(p)
			if j%2==0:continue
			var d:=Vector2(-7.-i*1.3,16.+j*.6).rotated(sin(i*1.4+j)*.48)
			var tip:=p+d
			var mid:=p+d*.41
			v.draw_colored_polygon(PackedVector2Array([p,mid+Vector2(1.,2.),tip,mid-Vector2(3.,2.)]),Color("#65887577"))
		v.draw_polyline(stem,Color("#7a927a69"),1.,true)

static func row(v,g,i:int,pos:Vector2)->void:
	var hot:bool=i==g.focus
	var center:=pos+Vector2(18,26)
	if hot:
		Mark.Light.wash(v,pos+Vector2(110,24),Vector2(178,35),0,Color("#94c5a751"))
		Mark.Light.wash(v,center,Vector2(37,33),0,Color("#ffc76c38"))
		v.draw_arc(center,17.,.15,PI-.15,23,Color(AMBER,.66),1.,true)
		v.draw_arc(center,17.,PI+.15,TAU-.15,23,Color(AMBER,.66),1.,true)
		Mark.drop(v,center-Vector2(18,0),AMBER,4.)
		v.draw_line(pos+Vector2(44,44),pos+Vector2(175,44),Color(AMBER,.52),1.,true)
		Mark.drop(v,pos+Vector2(181,44),AMBER,3.)
	v.center(center+Vector2(0,5),"%02d"%(i+1),15,AMBER if hot else Color("#91b7b1"),true)
	var title:String=g.Samples.title(g,i)
	var size_:=minf(21.,143./title.length()) if hot else minf(18.,143./title.length())
	v.label_text(pos+Vector2(45,32),title,int(size_),AMBER if hot else RICE,true)
	if g.Samples.double_page(i):corner(v,g,i,pos,hot)
	if g.sample_saves[i]:v.wick_cursor(pos+Vector2(239,25))

static func index_page(v, g) -> void:
	var book = g.Samples
	var box: Rect2 = v.front_menu_box()
	var page: int = book.page_at(g.focus)
	var last: int = book.page_at(book.SEEDS.size()-1)
	leaves(v)
	v.label_text(Vector2(34,57),"水街片段",36,RICE,true)
	v.label_text(Vector2(39,88),"各段单独存档",15,SILVER)
	if g.sample_saves.has(true) or g.sample_backs.values().has(true):
		v.wick_cursor(Vector2(177,82))
		v.label_text(Vector2(193,88),"可续玩",15,AMBER)
	v.draw_line(Vector2(39,100),Vector2(265,100),RULE,1)
	Mark.drop(v,Vector2(271,100),SILVER,3.5)
	var first: int = page*book.PAGE_SIZE
	for i in range(first,mini(first+book.PAGE_SIZE,book.SEEDS.size())):
		row(v, g, i, box.position+Vector2(0,(i-first)*box.size.y))
	for direction in [-1,1]:
		var rect: Rect2 = book.PREVIOUS if direction < 0 else book.NEXT
		var active: bool = page + direction >= 0 and page + direction <= last
		v.center(rect.get_center()+Vector2(0,6), "‹  上一页" if direction < 0 else "下一页  ›",16, AMBER if active else Color("#798f84"),true)
	v.center(Vector2(158,464),"%d  /  %d" % [page+1,last+1],16,RICE)
	if g.focus == book.SEEDS.size(): v.wick_cursor(Vector2(34,504))
	v.label_text(Vector2(48,510),"Esc   回到标题",16,AMBER if g.focus == book.SEEDS.size() else SILVER)
	v.label_text(Vector2(187,510),"← →  翻页",15,SILVER)

static func draw(v, g) -> void:
	var book = g.Samples
	var back: bool = g.focus >= book.SEEDS.size()
	var chapter: Array = [] if back else book.CHAPTERS[book.key(g.focus,book.other(g,g.focus))]
	scenery(v, chapter)
	index_page(v, g)
	if back:
		v.label_text(Vector2(355,428),"望归",58,RICE,true)
		v.label_text(Vector2(360,474),"柳桥堡　·　雨歇",20,AMBER,true)
		return
	v.label_text(Vector2(357,359),chapter[0],17,AMBER,true)
	var span:float=v.SERIF.get_string_size(chapter[0],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	Quay.tide(v,Vector2(376+span,353),1.,AMBER)
	v.label_text(Vector2(353,416),book.title(g,g.focus),42,RICE,true)
	var problem: bool = not g.sample_error.is_empty()
	var lines: PackedStringArray = v.Voice.spoken_rows(v, g.sample_error if problem else chapter[1], "", 354.,17)
	for i in lines.size():
		v.label_text(Vector2(357,456+i*26), lines[i],17, Color("#ffb79b") if problem else RICE)
	if book.has_other(g):
		var switcher:Rect2=book.EARLIER
		var alternate:String=book.switch_label(g)
		var flip:="翻到"+alternate if not alternate.begins_with("换到") else alternate
		Mark.action(v,switcher,"F",flip,false,AMBER)
	if book.can_replay(g):
		Mark.action(v,book.REPLAY,"R","从头重玩  ·  不存档",false,SILVER)
	var button:Rect2=book.START
	Mark.Light.wash(v,button.get_center(),Vector2(133,33),0,Color("#ffa84832"))
	v.draw_line(button.position+Vector2(4,0),button.position+Vector2(194,0),Color(AMBER,.49),1.,true)
	Mark.action(v,Rect2(button.position+Vector2(0,10),button.size-Vector2(0,10)),"E","接着上次玩" if g.sample_saves[g.focus] else "进入片段",false,RICE)
	Dusk.sprig(v,button.position+Vector2(140,27),1.,AMBER)
