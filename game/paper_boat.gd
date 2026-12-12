extends RefCounted

static var BOARD: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/folding_board.webp")
const RUSTLE:=preload("res://assets/paper_rustle.wav")
const Art:=preload("res://boat_ink.gd")
const EXIT:=Rect2(820,18,116,37)
const REVERSE:=Rect2(31,486,168,39)
const POCKET:=Rect2(722,481,205,45)
const LEFT:=Vector2(467,175)
const RIGHT:=Vector2(493,175)
const PULL:=132.0
var angle:=0.
var held_at:=Vector2.INF
var before:=0.
var side:=0
var spread:=0.0
var grip_x:=0.0
var words:=""

func open(g)->void:
	if not g.world.get("kept_paper",false) or g.notes.has("paper_boat"):return
	g.screen="paper_boat";side=0;angle=0.;held_at=Vector2.INF
	spread=1.0 if g.world.get("boat_open",false) else 0.0
	words=""

func drop_grip(g)->void:
	if held_at.is_finite():rock(g,before);held_at=Vector2.INF
	if side!=0:words=""
	side=0
	spread=1.0 if g.world.get("boat_open",false) else 0.0

func turn(g)->void:
	side=0;spread=0;angle=0.;held_at=Vector2.INF
	if g.world.get("boat_open",false):
		g.world.erase("boat_open");words="我把船轻轻合上。还可以翻一面。"
	else:
		g.world["boat_fish_out"]=not g.world.get("boat_fish_out",false)
		words="这边折出去，鱼就贴着船舷。" if g.world.boat_fish_out else "鱼纹转回里头了。"
	g.play_foley(RUSTLE);g.persist()

func opened(g)->void:
	side=0;spread=1;g.world["boat_open"]=true
	words="豆子：鱼探出头来了！" if g.world.get("boat_fish_out",false) else "豆子：低下头看，它藏在船肚里！"
	g.play_foley(RUSTLE);g.persist()

func pocket(g)->void:
	if not g.world.get("boat_open",false) or not g.world.get("kept_paper",false):return
	g.world["paper_boat_face"]="outside" if g.world.get("boat_fish_out",false) else "inside"
	for k in ["boat_open","boat_fish_out","kept_paper"]:g.world.erase(k)
	if g.world.get("folding_vat_paper",false):g.world.erase("folding_vat_paper");g.fact("vat_boat")
	g.fact("paper_boat");g.play_foley(RUSTLE)
	g.source="douzi"
	g.last_action="paper_launch"
	g.say("豆子","姐，咱们去水边放船吧。","你在上游轻轻拨，我到下面用竹筛接着。")
	g.persist()

func rock(g,amount:float)->void:
	angle=clampf(amount,-1.,1.)
	var outside:bool=g.world.get("boat_fish_out",false)
	if angle>.65:words="连尾巴都露出来了。豆子拿手遮着光，好像真怕鱼游走。" if not outside else "船肚里空空的。试试把船舷抬起来。"
	elif angle<-.65:words="鱼贴在侧面。等船下了水，就像游在波浪里。" if outside else "这边只有折痕。低一点，往船里瞧。"
	else:words=""

func key(g,k:Key)->void:
	if k==KEY_ESCAPE:drop_grip(g);g.screen="walk";return
	if side!=0 or held_at.is_finite():return
	if spread>=1 and k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		rock(g,angle+(.5 if k in [KEY_DOWN,KEY_S] else -.5))
		return
	if k==KEY_R:turn(g)
	elif k in [KEY_ENTER,KEY_E,KEY_SPACE]:
		if spread>=1:pocket(g)
		else:opened(g)

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if held_at.is_finite():rock(g,before+(at.y-held_at.y)/92.)
		elif side!=0:spread=clampf(side*(at.x-grip_x)/PULL,0,1)
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		if EXIT.has_point(at):drop_grip(g);g.screen="walk";return
		if REVERSE.has_point(at):turn(g);return
		if spread>=1:
			if POCKET.has_point(at):pocket(g)
			elif Rect2(283,143,395,227).has_point(at):held_at=at;before=angle
			return
		if POCKET.has_point(at):opened(g);return
		if minf(at.distance_to(LEFT),at.distance_to(RIGHT))<=35:
			side=-1 if at.x<480 else 1
			grip_x=at.x;words="豆子捏住另一头，等我往外拉。"
		elif Rect2(394,231,172,62).has_point(at):turn(g)
	elif held_at.is_finite():
		var delta:=at.y-held_at.y
		held_at=Vector2.INF
		if absf(delta)<5.:
			rock(g,0. if absf(before)>.5 else (-1. if g.world.get("boat_fish_out",false) else 1.))
		else:rock(g,before+delta/92.)
	elif side!=0:
		var distance:=side*(at.x-grip_x)
		if distance>=PULL*.86:opened(g)
		else:
			drop_grip(g)
			words="我和豆子的手碰到一起了。两只手得分开。" if distance<0 else "两层纸还贴着。豆子仍捏着另一头。"

func draw(v,g)->void:
	Art.draw(v,g,self)
