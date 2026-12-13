extends RefCounted

const Ink:=preload("res://glance_ink.gd")
const Paper:=preload("res://skiff_fieldbook.gd")
const Rustle:=preload("res://assets/paper_rustle.wav")
const NAMES:=["浅金尾","青背","银脊"]
const PIGMENT:=[Color("#7e431f"),Color("#0d5248"),Color("#1f4059")]
const PRESS:=Rect2(661,17,150,38)
const BACK:=Rect2(836,14,116,49)
const NEXT:=Rect2(336,410,274,58)
const INK:=Color("#2b3c39")
const SEAL:=Color("#ad4127")
const STRIPS:=36
const VERSES:=[
	"一甩尾，夕阳也跟着碎了。",
	"柳影底下，藏着一小段春天。",
	"它转过身，水里多了一弯月亮。"
]
const LEFT:=Rect2(142,405,128,55)
const RIGHT:=Rect2(655,405,128,55)
var leaves:Dictionary={}
var active:=false
var tracking:=false
var fish:Dictionary={}
var at:=Vector2.INF
var marks:=PackedByteArray()
var count:=0
var copy:Texture2D

func can_take(g)->bool:
	var live:Dictionary=g.world.get("west_carp_live",{})
	return g.world.get("quay_carp_landed",false) and live.has("kind") and live.has("size") and live.has("id")

func paper_box()->Rect2:
	var width:=clampf(float(fish.size)*4.1,350.,515.)
	var size_:=Vector2(width,width*.5)
	return Rect2(Vector2(461,251)-size_*.5,size_)

func table(g)->Dictionary:
	var papers:Dictionary={}
	var found=g.world.get("fish_prints",{})
	if found is Dictionary:
		for i in NAMES.size():
			var entry=found.get(str(i))
			if entry is Dictionary and entry.get("kind",-1)==i and entry.has("id") and entry.has("size"):
				papers[i]=entry
	return papers

func can_show(g)->bool:
	return not g.world.has("fish_height") and not table(g).is_empty()

func show_mother(g)->void:
	var papers:=table(g)
	if papers.is_empty() or g.world.has("fish_height"):return
	var kind:=newest(papers)
	g.play_foley(Rustle)
	g.world["fish_height"]=kind
	g.say("阿芸","是"+NAMES[kind]+"呀。你爹也爱画鱼，就画在咱家门框上，一年添一尾。","你背靠门框站好，他拿根筷子往你头顶一搁。等你跑出去玩，那道横杠就长出头尾来了。")
	g.persist()

func journal_entry(g)->bool:
	return g.current_note()=="quay_carp" and not table(g).is_empty()

func newest(papers:Dictionary)->int:
	var latest:int=papers.keys()[0]
	for i in papers:
		if papers[i].id>papers[latest].id:latest=i
	return latest

func vignette(v,card:Rect2)->void:
	var kind:=newest(table(v.g))
	v.draw_texture_rect_region(Paper.DESK,card,Rect2(Paper.DESK.get_size()*.36,card.size*2.))
	v.draw_texture_rect(impression(v.g.fishing.CARP),Rect2(card.get_center()-Vector2(72,36),Vector2(144,72)),false,PIGMENT[kind])
	var stamp:=card.end-Vector2(24,23)
	v.draw_rect(Rect2(stamp,Vector2(16,16)),SEAL)
	v.center(stamp+Vector2(8,12),"澄",12,Color("#fff0c8"),true)

func browse(g)->void:
	leaves=table(g)
	if leaves.is_empty():return
	var latest:=newest(leaves)
	active=true;tracking=false;at=Vector2.INF
	marks.resize(STRIPS);marks.fill(1);count=STRIPS
	unfold(g,latest)

func unfold(g,i:int)->void:
	fish=leaves[i]
	g.play_foley(Rustle)

func flip(g,step:int)->void:
	if leaves.size()<2:return
	var ids:=leaves.keys()
	unfold(g,ids[posmod(ids.find(fish.kind)+step,ids.size())])

func tab(i:int)->Rect2:
	return Rect2(786,143+i*78,66,58)

func open(g)->void:
	if not can_take(g):return
	active=true;tracking=false;at=Vector2.INF
	var next:Dictionary=g.world.west_carp_live
	if fish!=next:
		fish=next.duplicate()
		marks.resize(STRIPS);marks.fill(0);count=0
		var kept:Dictionary=g.world.get("fish_prints",{}).get(str(fish.kind),{})
		if kept==next:marks.fill(1);count=STRIPS
	g.play_foley(Rustle)

func close()->void:
	active=false;tracking=false
	if not leaves.is_empty():
		leaves.clear()
		fish={};marks.clear();count=0

func reset()->void:
	close()
	fish={}
	marks.clear();count=0

func dry(g)->void:
	tracking=false
	var pages:Dictionary=g.world.get("fish_prints",{}).duplicate()
	pages[str(fish.kind)]=fish.duplicate()
	g.world["fish_prints"]=pages
	g.play_foley(Rustle)
	g.persist()

func point(i:int)->Vector2:
	var box:=paper_box()
	return Vector2(box.position.x+box.size.x*(i+.5)/STRIPS,box.get_center().y)

func rub(g,a:Vector2,b:Vector2)->void:
	if count==STRIPS:return
	for i in STRIPS:
		if marks[i]:continue
		var p:=point(i)
		var near:=Geometry2D.get_closest_point_to_segment(p,a,b) if a!=b else a
		if ((near-p)/Vector2(40,62)).length_squared()>1.:continue
		marks[i]=1;count+=1
	if count==STRIPS:dry(g)

func next_patch(g)->void:
	if count==STRIPS:
		close();return
	var i:=marks.find(0)
	at=point(mini(i+2,STRIPS-1))
	rub(g,point(i),point(mini(i+6,STRIPS-1)))

func key(g,k:Key)->void:
	if k in [KEY_ESCAPE,KEY_Q,KEY_B]:close()
	elif not leaves.is_empty() and k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		flip(g,-1 if k in [KEY_LEFT,KEY_A] else 1)
	elif k in [KEY_SPACE,KEY_E,KEY_ENTER]:next_patch(g)

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if e is InputEventMouseMotion:
		if tracking:rub(g,at,p)
		at=p
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if tracking:rub(g,at,p)
		tracking=false;at=p
		return
	at=p
	if BACK.has_point(p):close()
	elif not leaves.is_empty():
		if LEFT.has_point(p):flip(g,-1)
		elif RIGHT.has_point(p):flip(g,1)
		else:
			for i in leaves:
				if tab(i).has_point(p) and fish.kind!=i:unfold(g,i)
	elif NEXT.has_point(p):next_patch(g)
	elif paper_box().grow(25).has_point(p) and count<STRIPS:
		tracking=true;rub(g,p,p)

# Derive ink density from the original scales once. The paper colour shows
# through the light parts of the fish and the gaps between the scales.
func impression(source:Texture2D)->Texture2D:
	if copy:return copy
	var image:=source.get_image()
	if not image or image.is_empty():return source
	if image.is_compressed() and image.decompress()!=OK:return source
	image.clear_mipmaps()
	image.convert(Image.FORMAT_RGBA8)
	var pixels:=image.get_data()
	for i in range(0,pixels.size(),4):
		if pixels[i+3]==0:continue
		var light:=pixels[i]*.3+pixels[i+1]*.57+pixels[i+2]*.13
		var speckle:=((i*104729)%173-86)*.21
		pixels[i+3]=roundi(pixels[i+3]*clampf((197.-light+speckle)/126.,.04,1.))
		pixels[i]=255;pixels[i+1]=255;pixels[i+2]=255
	image.set_data(image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8,pixels)
	copy=ImageTexture.create_from_image(image)
	return copy

func tabs(v,tex:Texture2D)->void:
	for i in NAMES.size():
		var box:=tab(i)
		var selected:bool=fish.kind==i
		if selected:box.size.x+=12
		var a:=box.position
		var b:=box.end
		var mark:Color=PIGMENT[i]
		var hot:=leaves.has(i) and box.has_point(at)
		var shape:=PackedVector2Array([a,Vector2(b.x,a.y),Vector2(b.x-7.,box.get_center().y),b,Vector2(a.x,b.y)])
		v.draw_set_transform(Vector2(2,3))
		v.draw_colored_polygon(shape,Color("#30190a55"))
		v.draw_set_transform(Vector2.ZERO)
		v.draw_colored_polygon(shape,mark if selected else Color("#f6e7c9") if hot else Color("#ddbd8e"))
		var tint:=Color("#ffecc2") if selected else mark
		var at_:=box.get_center()-Vector2(4,0)
		if leaves.has(i):
			v.draw_texture_rect(tex,Rect2(at_-Vector2(23,12),Vector2(46,24)),false,tint)
		else:
			Ink.drop(v,at_,Color("#977448"),3.5)
		v.draw_line(a+Vector2(4,4),Vector2(a.x+4,b.y-4),Color(tint,.5),1.,true)
	v.center(Vector2(463,439),VERSES[fish.kind],18,INK,true)
	if leaves.size()>1:
		for side in [LEFT,RIGHT]:
			var title:="A  上一页" if side==LEFT else "下一页  D"
			v.center(side.get_center()+Vector2(0,6),title,16,SEAL if side.has_point(at) else INK,true)

func draw(v,f)->void:
	v.draw_texture_rect(Paper.DESK,Rect2(0,0,960,540),false)
	var box:=paper_box()
	var tex:=impression(f.CARP)
	var ink:Color=PIGMENT[fish.kind]
	v.draw_texture_rect(tex,box,false,Color(INK,.15))
	var i:=0
	while i<STRIPS:
		if not marks[i]:
			i+=1;continue
		var begin:=i
		while i<STRIPS and marks[i]:i+=1
		var a:=float(begin)/STRIPS
		var span:=float(i-begin)/STRIPS
		var src:=Rect2(Vector2(tex.get_width()*a,0),Vector2(tex.get_width()*span,tex.get_height()))
		var to:=Rect2(box.position+Vector2(box.size.x*a,0),Vector2(box.size.x*span,box.size.y))
		v.draw_texture_rect_region(tex,to,src,ink)
	v.label_text(Vector2(156,102),"西渡鱼拓",31,INK,true)
	v.label_text(Vector2(158,132),"柳桥  ·  石阶下",16,Color("#77603c"),true)
	v.label_text(Vector2(650,103),NAMES[fish.kind],25,ink,true)
	var done:=count==STRIPS
	if done:
		v.draw_set_transform(Vector2(711,345),-.09)
		v.draw_rect(Rect2(0,0,45,51),SEAL)
		v.draw_rect(Rect2(3,3,39,45),Color("#ffe7b8"),false,1.3,true)
		v.center(Vector2(22,22),"阿",17,Color("#fff0c8"),true)
		v.center(Vector2(22,41),"澄",17,Color("#fff0c8"),true)
		v.draw_set_transform(Vector2.ZERO)
	else:
		var hint:=point(marks.find(0))
		if not tracking:Ink.drop(v,hint+Vector2(0,59),SEAL,6.)
		if box.grow(20).has_point(at):
			v.draw_circle(at,23.,Color(ink,.14),true,-1.,true)
			v.draw_arc(at,23.,.4,TAU-.4,36,Color(ink,.76),1.5,true)
	v.draw_line(Vector2(165,403),Vector2(759,403),Color(INK,.37),1.,true)
	if not leaves.is_empty():tabs(v,tex)
	else:v.center(Vector2(463,439),"鱼纹印好了。按 E 合上，回到水边。" if done else "贴着鱼身横着擦过去　·　E 拓一段",18,INK,true)
	Ink.wash(v,BACK.get_center(),Vector2(99,58),.95)
	Ink.action(v,BACK,"B","合上",BACK.has_point(at),Color("#ffebc3"))
