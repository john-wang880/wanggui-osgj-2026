extends RefCounted

const Quay:=preload("res://quay_ink.gd")
const Ink:=preload("res://glance_ink.gd")

# Stretch only the stones of the near bank under the lettering. Keep
# every point on the water, including both piers, at its original scale.
static func shore(v,canal:Texture2D)->void:
	var size:=canal.get_size()
	var split:=size.y*378./456.
	v.draw_texture_rect_region(canal,Rect2(0,0,960,378),Rect2(0,0,size.x,split))
	v.draw_texture_rect_region(canal,Rect2(0,378,960,162),Rect2(0,split,size.x,size.y-split))

static func rest(v,g,f)->void:
	v.draw_rect(Rect2(0,0,960,540),Color("#10202671"))
	Ink.wash(v,Vector2(480,248),Vector2(432,168))
	for side in [-1,1]:Quay.tide(v,Vector2(480+side*112,214),side,Quay.GOLD)
	v.center(Vector2(480,220),"把篙搁在船边",24,Quay.PAPER,true)
	v.center(Vector2(480,254),"正在重玩，原来的进度会保留。" if g.sample_replay else "下回可以从这段水路接着走。",16,Ink.GREEN)
	Ink.action(v,f.RESUME,"E","继续",false,Quay.GOLD)
	Ink.action(v,f.TITLE,"T","回标题",false,Quay.PAPER)
	Ink.action(v,f.HOME,"B","回西渡",false,Quay.PAPER)

static func draw(v,g,f)->void:
	Quay.heading(v,"竹船进内埠",f.PAUSE,"继续" if f.paused else "歇篙",Vector2.INF)
	Quay.mist(v)
	if f.paused:
		rest(v,g,f)
		return
	var line:="船工把篙让给我。拖着长竹，去挂红布的埠头。"
	var how:="按住水面引船　·　↑ ↓ 撑船或倒船　·　← → 掉头"
	var tint:=Quay.PAPER
	var action:=""
	if f.ready():
		line="竹捆顺直了。阿澄，搭住缆圈就能上岸。"
		how="点红布边的缆圈"
		action="搭缆上岸"
	elif f.touch_age>0.:
		line="竹梢蹭了岸，给长竹留个转身的空当。" if f.hit_tow else "船头挨着石沿了。"
		tint=Quay.GOLD
		how="点水圈，用篙撑开　·　按住 ↓ 倒一点"
		action="撑离石沿"
	elif f.bow.x>664:line="右上方的红布。沿着岸，把船和长竹摆直。"
	elif f.bow.x>422:line="瞧，船头过了木埠，竹尾还在拐弯。"
	Quay.caption(v,line,how,tint,Ink.GREEN,524.)
	Ink.action(v,f.DIRECTION,"↓","按住倒船",f.reverse_mouse or f.keys.has(KEY_DOWN) or f.keys.has(KEY_S),Ink.GREEN)
	if not action.is_empty():Ink.action(v,f.ACTION,"E",action,false,Quay.GOLD)
