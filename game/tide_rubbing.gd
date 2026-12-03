extends RefCounted

const Art = preload("res://tide_rubbing_art.gd")
const KEEP := Rect2(695,398,208,37)
const AGAIN := Rect2(695,444,208,32)
var phase := "align"
var slot := 0
var mask := 0
var pad := 3
var feedback := ""
var drag := false
var last_band := -1
var repeat_time := 0.0

func open(g) -> void:
	reset_paper()
	g.moving=false
	g.screen="rubbing"

func reset_paper() -> void:
	phase="align"
	slot=0
	mask=0
	pad=3
	release_pad()
	feedback="石阶上搁着拓包。我从手记里抽出一张薄纸，比了比宽窄。"

func release_pad() -> void:
	drag=false
	last_band=-1
	repeat_time=0

static func saved(world: Dictionary,where: String="tide_print") -> Dictionary:
	var slip=world.get(where)
	if not slip is Dictionary:return {}
	if not slip.get("slot") is int or not slip.get("mask") is int:return {}
	if slip.slot<0 or slip.slot>2 or slip.mask<=0 or slip.mask>255:return {}
	return slip

# The copper nail straddles the two middle bands. The broken mud line can be
# followed only where at least two neighbouring bands were actually rubbed.
static func nail_seen(level: int,bands: int) -> bool:
	return level<2 and (bands & 24)==24

static func mud_seen(level: int,bands: int) -> bool:
	return level>0 and (bands & (bands>>1))!=0

static func describe(level: int,bands: int) -> String:
	var nail:=nail_seen(level,bands)
	var mud:=mud_seen(level,bands)
	if nail and mud:return "纸上留下半圆的钉边。往下摸，有一条断断续续的泥痕。揭纸时，石脚下的水还低了一截。"
	if nail:return "钉帽压出了一圈亮边。纸下边是干净的，钉下的泥痕没拓进来。"
	if mud and level==2:return "一缕泥印从纸上斜过，底边洇湿了。上头那颗铜钉留在纸外。"
	if mud:return "擦过的几处连起一线浅泥。钉帽还没显全。"
	return "石面在纸上留下几道细纹，还看不出钉与水痕的高低。"

func primary(g) -> String:
	match phase:
		"align":return "贴上薄纸"
		"rub":return "揭纸看看"
	if mask==0:return "重新铺纸"
	return "换下手记里的旧拓片" if not saved(g.world).is_empty() else "把这张夹进手记"

func secondary() -> String:
	return "再拓一张" if phase=="lift" else "起身"

func action(g) -> void:
	match phase:
		"align":
			phase="rub"
			feedback="纸贴住了。把拓包从想看的那一处擦过去。"
			g.play_foley(preload("res://assets/paper_rustle.wav"))
		"rub":
			phase="lift"
			release_pad()
			feedback=describe(slot,mask) if mask!=0 else "揭起来还是白的。这张纸还能再用。"
			g.play_foley(preload("res://assets/paper_rustle.wav"))
		"lift":
			if mask==0:
				reset_paper()
				return
			g.world["tide_print"]={"slot":slot,"mask":mask}
			if nail_seen(slot,mask) and mud_seen(slot,mask):
				g.fact("gauge")
				if g.notes.has("reedline"):g.fact("tidepair")
			g.fact("tide_print")
			g.screen="walk"
			g.alert("拓片夹进了手记。",2.6)
			g.persist()

static func tide_letter(world: Dictionary) -> Dictionary:
	var letter = world.get("tide_letter")
	if not letter is Dictionary:return {}
	if saved(letter,"cabinet").is_empty() or saved(letter,"book").is_empty():return {}
	return letter

static func matches_letter(world: Dictionary) -> bool:
	var letter := tide_letter(world)
	return not letter.is_empty() and letter.cabinet == saved(world,"tide_shop_print") and letter.book == saved(world)

static func transcribe(g) -> void:
	var cabinet := saved(g.world,"tide_shop_print")
	var book := saved(g.world)
	if cabinet.is_empty() or book.is_empty() or matches_letter(g.world):return
	g.world["tide_letter"] = {"cabinet":cabinet.duplicate(), "book":book.duplicate()}
	g.fact("tide_letter")
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.persist()

static func boatwoman_reading(letter: Dictionary) -> String:
	var nail := false
	var mud := false
	for slip:Dictionary in [letter.cabinet, letter.book]:
		nail = nail or nail_seen(slip.slot, slip.mask)
		mud = mud or mud_seen(slip.slot, slip.mask)
	if nail and mud:return "认得。歪钉子在这儿，泥线在这儿。昨夜我的船帮蹭了一下石阶，蹭的就是这一道。"
	if nail:return "这颗歪钉子我摸过。下回把纸往低处挪挪，我想瞧瞧泥边离它有几指。"
	if mud:return "纸上这道毛边是泥。可我常拴绳的那颗钉子在哪儿？你把它也捎回来，我才好比。"
	return "你瞧，这几道都是石头的纹路。把拓包往当中多擦两下，那颗歪钉子才肯露脸。"

static func show_letter(g) -> void:
	var letter := tide_letter(g.world)
	if letter.is_empty():return
	g.say("沈娘", boatwoman_reading(letter))
	if letter.get("reviewed",false) != true:
		letter = letter.duplicate()
		letter["reviewed"] = true
		g.world["tide_letter"] = letter
		g.persist()

func show_to_keeper(g) -> void:
	var slip:=saved(g.world)
	if slip.is_empty():return
	var nail:=nail_seen(slip.slot,slip.mask)
	var mud:=mud_seen(slip.slot,slip.mask)
	var words:="这几条像我茶碗底的花。你指的那道痕，纸上还瞧不出。"
	if nail and mud:
		words="认得，这是东埠那颗歪钉。你瞧，泥边落在钉子下面，昨夜水到过那儿。"
	elif nail:
		words="这是东埠的钉帽吧？小时候我还拿它拴过线。水落在哪儿，这张纸上没带来。"
	elif mud:
		words="这条毛边倒像退水留下的泥。没把钉子放在一起，我可说不准是多高。"
	g.told["saw_tide_print"]=true
	g.say("茶伯",words)
	g.persist()

static func exchange(g, pinning: bool) -> void:
	var book:=saved(g.world)
	var counter:=saved(g.world,"tide_shop_print")
	if (pinning and book.is_empty()) or (not pinning and counter.is_empty()):return
	if counter.is_empty():g.world.erase("tide_print")
	else:g.world["tide_print"]=counter
	if book.is_empty():g.world.erase("tide_shop_print")
	else:g.world["tide_shop_print"]=book
	if g.guide_note=="tide_print":g.guide_target=g.Notebook.entry(g,"tide_print")[2]
	g.refresh_sketch_spots()
	g.screen="walk"
	if not book.is_empty() and not counter.is_empty():g.alert("换好了。柜边原先那张，收进了我的手记。")
	elif pinning:g.alert("薄纸夹在茶柜边，纸角朝着窗。")
	else:g.alert("我松开木夹，把拓片收回手记。")
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	g.persist()

func rub_to(band: int,from_band: int) -> bool:
	var previous:=mask
	var original_pad:=pad
	pad=clampi(band,0,7)
	for i in range(mini(from_band,pad),maxi(from_band,pad)+1):mask|=1<<i
	return previous!=mask or original_pad!=pad

func key(g,k: Key) -> void:
	if k in [KEY_ESCAPE,KEY_Q]:
		release_pad();g.screen="walk";return
	if phase=="rub" and k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		rub_to(pad+(-1 if k in [KEY_LEFT,KEY_A] else 1),pad)
		repeat_time=.22
	elif phase=="align" and k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		slot=clampi(slot+(-1 if k in [KEY_W,KEY_UP] else 1),0,2)
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:action(g)
	elif k==KEY_R and phase=="lift":reset_paper()

func tick(g,dt: float) -> void:
	if phase!="rub" or drag:return
	var dir:=roundi(Input.get_axis("walk_w","walk_e"))
	if dir==0:return
	repeat_time-=minf(dt,.08)
	if repeat_time<=0:
		repeat_time=.085
		if rub_to(pad+dir,pad):g.renderer.queue_redraw()

func pointer(g,event: InputEventMouse,at: Vector2) -> void:
	var sheet: Rect2=Art.sheet_rect(slot)
	if event is InputEventMouseButton:
		if event.button_index!=MOUSE_BUTTON_LEFT:return
		if not event.pressed:
			release_pad();return
		if KEEP.has_point(at):
			action(g);return
		if AGAIN.has_point(at):
			if phase=="lift":reset_paper()
			else:
				release_pad();g.screen="walk"
			return
		if phase=="align":
			var closest:=INF
			for level in 3:
				var candidate:Rect2=Art.sheet_rect(level)
				var distance:=absf(at.y-candidate.get_center().y)
				if candidate.has_point(at) and distance<closest:
					closest=distance;slot=level
			return
		drag=phase=="rub" and sheet.has_point(at)
		last_band=-1
	if not drag:return
	if not sheet.has_point(at):
		last_band=-1;return
	var band:=clampi(floori(8*(at.x-sheet.position.x)/sheet.size.x),0,7)
	rub_to(band,band if last_band<0 else last_band)
	last_band=band
