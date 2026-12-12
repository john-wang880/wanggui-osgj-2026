extends RefCounted

const ROWS:=6
const PITCH:=39
const WIDTH:=342

# The ink line, pointer hit area and voice card must share line breaks.
# When a clue straddles a wrap, start the next row with the whole phrase.
static func spoken_rows(v, line: String, width: float, phrase: String) -> PackedStringArray:
	var rows: PackedStringArray = v.page_rows(line, width, 19)
	if phrase.is_empty() or rows.size() < 2: return rows
	var first := line.find(phrase)
	var end := 0
	for i in rows.size():
		var start := end
		end += rows[i].length()
		if first > start and first < end and first + phrase.length() > end:
			var out := rows.slice(0, i)
			out.append(line.substr(start, first - start))
			out.append_array(v.page_rows(line.substr(first), width, 19))
			return out
	return rows

static func phrase_boxes(v,card:Rect2,line:String,phrase:String)->Array[Rect2]:
	var result:Array[Rect2]=[]
	if not card.has_area() or not line.contains(phrase):return result
	var first:=line.find(phrase);var finish:=first+phrase.length()
	var start:=0;var y:=card.position.y+52
	for row in spoken_rows(v, line, card.size.x-132, phrase):
		var end:int=start+row.length()
		var a:=maxi(start,first);var b:=mini(end,finish)
		if a<b:
			var x:float=card.position.x+116+v.SANS.get_string_size(row.left(a-start),HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
			var width:float=v.SANS.get_string_size(line.substr(a,b-a),HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
			result.append(Rect2(x,y-19,width,24))
		start=end;y+=26
	return result

static func partner(g)->Dictionary:
	if g.source=="market_vendor" and g.mother_walk.afloat():
		return {"id":"market_vendor","label":g.speaker,"p":g.mother_walk.boat_position()+Vector2(38,-6),"person":true}
	var person:Dictionary=g.local_spots.get(g.source,{})
	if not person.get("person",false):return {}
	var foot:Vector2=(person.p-g.cam)*g.zoom_factor
	if not Rect2(0,0,960,540).has_point(foot):return {}
	return person

# Some contextual R actions already have a spoken option. Put the key on that
# option so giving the lamp has one line on the page, whether using keys or mouse.
static func evidence_row(g)->int:
	if g.present_label(g.source)=="":return -1
	for i in g.options.size():
		if g.options[i][1] in ["showlamp","motherlamp","tellmother","mill:tell_home","teafloat"]:return i
	return -1

const GROUPS := ["全部","聊几句","做件事"]
const WASH := preload("res://assets/talk_wash.tres")
const IVORY := Color("#f8efd9")
const LIGHT := Color("#ffe0a1")
const SOFT := Color("#bed1c8")
const RULE := Color("#b8ccb75a")
const TASKS := [
	"tofu:give",
	"fog:begin",
	"scoop:give",
	"lines:lend","lines:return",
	"steam_carp","chestnut_give","whistle:teach","teabrew:open","teabrew:give","teatable:sit","teatable:pack",
	"ricewrap:make","ricewrap:give","ricewrap:split","sandal:home","sandal:father","teasight:open","windowknock:desk",
	"motherwalk:invite","motherwalk:hand","motherwalk:back","eaves:ask","eaves:again","eaves:show","eaves:home",
	"hoop:invite","hoop:end","shuttle:invite","shuttle:rest","mooring:practice","board:invite","landing:invite",
	"skiff:borrow","letter:make","letter:read","letter:home","bundle:give","bundle:fill","vat:boat","vat:gift",
	"guest_ticket:match","dye:lend_sail","dye:table","dye:side","riverpost:start","riverpost:deliver",
	"mill:load_clothes","mill:child_view","mill:fold","mill:seats","mill:board","mill:summon","mill:supper",
	"mill:home","mill:walk_home","pin_rubbing","point_tide_letter","sketch:start"]
# A page has an addressee and a real story action. The action must still be available here.
const FOLDS := {
	"piling_lines_fit":["boatwoman","lines:owner"],
	"night":["mother","asktime"],"departure":["boatwoman","fold:fare"],"fold_ferry_word":["mother","fold:stub"],
	"ferry_guest_stub":["boatwoman","guest_ticket:match"],"piling_print":["boatwoman","read_piling"],
	"heel_walk_west":["boatwoman","heel_witness"],"heel_quay":["boatwoman","heel_witness"],
	"ticket_fibre":["boatwoman","ticket_stock"],"skipping_arch":["boatwoman","skip_echo"],
	"tea_window_shaving":["teaman","teasight:report"],"tea_window_float":["teaman","teasight:report"],
	"window_answer":["teaman","windowknock:report"],"gate_fish":["douzi","lattice:child"],
	"kite_span":["mother","kite_window"],"shuttle_ring":["mother","shuttle:mother"],
	"balsam_eaves":["mother","askbalsam"],"shed_patch":["boatwoman","shed:talk"],
	"tide_letter":["boatwoman","point_tide_letter"],"whistle_father":["father","whistle:father"]}
const NAMES := {"mother":"娘","boatwoman":"沈娘","teaman":"茶伯","douzi":"豆子","father":"爹"}

static func fold_recipient(id:String)->String:
	return NAMES[FOLDS[id][0]] if FOLDS.has(id) else ""

static func prepare(g)->void:
	g.talk_group=0
	g.talk_first=0
	g.talk_lists=[[],[],[]]
	g.talk_fold=""
	var binding:Array=FOLDS.get(g.folded_note,[])
	if not g.notes.has(g.folded_note) or binding.is_empty() or binding[0]!=g.source:binding=[]
	for i in g.options.size():
		var action:String=g.options[i][1]
		var physical:=action in TASKS or action.begins_with("wayslip:") or action.begins_with("rivermap:")
		g.talk_lists[0].append(i)
		g.talk_lists[2 if physical else 1].append(i)
		if not binding.is_empty() and action==binding[1]:g.talk_fold=action
	if not binding.is_empty():
		if binding[1]=="fold:fare" and g.room=="street":g.talk_fold=binding[1]
		if binding[1]=="fold:stub" and g.room=="home":g.talk_fold=binding[1]
	for group in g.talk_lists:group.append(g.options.size())

static func show_fold(g)->void:
	match g.talk_fold:
		"":return
		"fold:fare":
			g.play_foley(preload("res://assets/paper_rustle.wav"))
			g.fact("fold_ferry_word")
			var reply:="你回家瞧瞧，他带走的那半张约船条多半还在碗边。我替他留的这一半在柜里。"
			if g.notes.has("ferry_guest_pair"):reply="你已经把那张条子对过了。约的是两位。上船的是谁，还得听他们自己讲。"
			elif g.world.get("home_stub",false):reply="你手里的半张就是他的。把它拿出来，同我柜里的存根一合就晓得。"
			g.say("沈娘","「西渡还有客」……他跟你娘是这么说的？约船的条子一撕两半，我倒还收着。",reply)
			g.persist()
		"fold:stub":g.stub.ask(g)
		_:
			for i in g.options.size():
				if g.options[i][1]==g.talk_fold:
					g.focus=i;g.select();return

static func change_group(g,group:int)->void:
	if g.talk_lists[group].size()<2:return
	g.talk_group=group
	g.talk_first=0
	var ids:Array=g.talk_lists[group]
	if not ids.has(g.focus) or g.focus==g.options.size():g.focus=ids[0]
	keep_visible(g)

static func move(g,delta:int,wrap:bool)->void:
	var ids:Array=g.talk_lists[g.talk_group]
	var next:int=ids.find(g.focus)+delta
	g.focus=ids[posmod(next,ids.size()) if wrap else clampi(next,0,ids.size()-1)]
	keep_visible(g)

static func key(g,k:Key)->bool:
	if k==KEY_F and g.talk_fold!="":show_fold(g);return true
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_TAB]:
		var dir:=-1 if k in [KEY_A,KEY_LEFT] else 1
		for step in range(1,4):
			var group:=posmod(g.talk_group+dir*step,3)
			if g.talk_lists[group].size()>1:change_group(g,group);break
		return true
	if k in [KEY_PAGEUP, KEY_PAGEDOWN]:
		move(g, -ROWS if k == KEY_PAGEUP else ROWS, false)
		return true
	if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		move(g,-1 if k in [KEY_W,KEY_UP] else 1,true);return true
	return false

static func separate_offer(g)->bool:
	return g.present_label(g.source)!="" and not g.talk_lists[g.talk_group].has(evidence_row(g))

static func box(g,person:Dictionary)->Rect2:
	var middle:float=((person.p.x+g.hero.x)*.5-g.cam.x)*g.zoom_factor
	var height:=158+mini(g.talk_lists[g.talk_group].size(),ROWS)*PITCH
	if separate_offer(g):height+=34
	if g.talk_fold!="":height+=48
	return Rect2(23 if middle>480 else 937-WIDTH,clampf((540-height)*.5,14,500),WIDTH,height)

# Keyboard focus can scroll the page. A pointer moving within the visible
# rows must not slide a different option under the player's finger.
static func keep_visible(g) -> void:
	var ids: Array = g.talk_lists[g.talk_group]
	var index: int = maxi(0, ids.find(g.focus))
	g.talk_first = clampi(g.talk_first, maxi(0, index - ROWS + 1), mini(index, maxi(0, ids.size() - ROWS)))

static func first_row(g) -> int:
	return g.talk_first

static func row_at(g, panel: Rect2, at: Vector2) -> int:
	var ids: Array = g.talk_lists[g.talk_group]
	for slot in range(g.talk_first, mini(g.talk_first + ROWS, ids.size())):
		if row_box(panel, slot - g.talk_first).has_point(at): return ids[slot]
	return -1

static func hover(g, at: Vector2) -> bool:
	var person := partner(g)
	if person.is_empty(): return false
	var index := row_at(g, box(g, person), at)
	if index < 0 or g.focus == index: return false
	g.focus = index
	return true

static func scroll(g, panel: Rect2, at: Vector2, delta: int) -> void:
	var ids: Array = g.talk_lists[g.talk_group]
	if ids.size() <= ROWS:
		move(g, delta, false)
		return
	var next := clampi(g.talk_first + delta, 0, ids.size() - ROWS)
	if g.talk_first == next: return
	g.talk_first = next
	var under_mouse := row_at(g, panel, at)
	g.focus = under_mouse if under_mouse >= 0 else ids[clampi(ids.find(g.focus), next, next + ROWS - 1)]

static func row_box(panel:Rect2,row:int)->Rect2:
	return Rect2(panel.position+Vector2(11,117+row*PITCH),Vector2(WIDTH-26,PITCH))

static func tab_box(panel:Rect2,i:int)->Rect2:
	return Rect2(panel.position+Vector2(9+i*103,72),Vector2(99,34))

static func exit_box(panel:Rect2)->Rect2:
	return Rect2(panel.position+Vector2(WIDTH-77,16),Vector2(62,33))

static func offer_box(panel:Rect2)->Rect2:
	return Rect2(panel.position+Vector2(15,panel.size.y-71),Vector2(WIDTH-30,29))

static func folded_box(g,panel:Rect2)->Rect2:
	var offset:=34 if separate_offer(g) else 0
	return Rect2(panel.position+Vector2(15,panel.size.y-86-offset),Vector2(WIDTH-30,44))

static func topic_key(g,index:int)->String:
	if index<0 or index>=g.options.size():return ""
	var topic:String=g.options[index][0]
	for verb in ["问","说起","告诉","陪","聊","听","打听","再问"]:
		if topic.begins_with(verb):return "asked/"+g.source+"/"+str(g.options[index][1])
	return ""

static func asked(g,index:int)->bool:
	var key:=topic_key(g,index)
	if key=="":return false
	if g.told.get(key,false):return true
	match key:
		"asked/mother/asktime":return g.told.get("departure",false)
		"asked/boatwoman/askfloat":return g.told.get("west_piling",false)
		"asked/teaman/asksound":return g.notes.has("tea")
	return false

static func paint(view, g, person: Dictionary) -> void:
	var panel := box(g, person)
	var origin := panel.position
	# Leave the middle of the scene clear for both people, on either bank.
	if origin.x > 480:
		view.draw_set_transform(Vector2(960, 0), 0, Vector2(-1, 1))
	view.draw_texture_rect(WASH, Rect2(0, 0, 518, 540), false)
	view.draw_set_transform(Vector2.ZERO)
	var name_x := 18
	if view.Portraits.has_face(person.id):
		var face := Rect2(origin + Vector2(15, 2), Vector2(58, 58))
		view.Portraits.paint(view, person.id, face, true)
		view.draw_arc(face.get_center(), 30, 0, TAU, 56, Color("#dec18a"), 1.2, true)
		view.draw_arc(face.get_center(), 33, .13, 2.3, 24, Color("#bda77e"), 1, true)
		name_x = 92
	view.label_text(origin + Vector2(name_x, 40), person.label, 27, IVORY, true)
	view.center(exit_box(panel).get_center() + Vector2(0, 6), "告辞 ›", 16, SOFT, true)
	view.draw_line(origin + Vector2(12, 106), origin + Vector2(WIDTH - 17, 106), RULE, 1)
	for i in GROUPS.size():
		var tab := tab_box(panel, i)
		var current: bool = i == g.talk_group
		var tint := LIGHT if current else (SOFT if g.talk_lists[i].size() > 1 else Color("#819589"))
		view.center(tab.get_center() + Vector2(0, 5), GROUPS[i], 17, tint, true)
		if current:
			view.draw_line(tab.position + Vector2(19, 34), tab.end - Vector2(19, 0), LIGHT, 1.7, true)
	var ids: Array = g.talk_lists[g.talk_group]
	var first := first_row(g)
	var evidence := evidence_row(g)
	for slot in range(first, mini(first + ROWS, ids.size())):
		var i: int = ids[slot]
		var row := row_box(panel, slot - first)
		var hot: bool = i == g.focus
		if hot:
			view.draw_texture_rect(view.TITLE_SHADE, row.grow_individual(0,-1,0,-1), false, Color("#fff0c389"))
			view.wick_cursor(row.position + Vector2(14, 20))
		var words: String = "先告辞" if i == g.options.size() else g.options[i][0]
		var mark := "R" if i == evidence else ("已问" if asked(g,i) else "")
		var font_size := 18
		var room := row.size.x - (73 if mark != "" else 33)
		while font_size > 12 and view.SANS.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > room:
			font_size -= 1
		var tint := LIGHT if hot else (SOFT if mark == "已问" else IVORY)
		view.label_text(row.position + Vector2(31, 26), words, font_size, tint)
		if mark != "":
			view.label_text(Vector2(row.end.x - 37, row.position.y + 25), mark, 14, LIGHT if i == evidence else SOFT)
	if ids.size() > ROWS:
		var top := origin + Vector2(WIDTH - 7, 121)
		var length := ROWS * PITCH - 8.0
		var step := length / ids.size()
		view.draw_line(top, top + Vector2(0, length), RULE, 1)
		view.draw_line(top + Vector2(0, step * first), top + Vector2(0, step * (first + ROWS)), Color("#cbba92"), 2)
	if g.talk_fold != "":
		var fold := folded_box(g, panel)
		view.draw_texture_rect(g.piling.PAPER, fold, false)
		var crease := Vector2(fold.end.x - 15, fold.position.y)
		view.draw_colored_polygon(PackedVector2Array([crease, crease + Vector2(15, 0), crease + Vector2(15, 15)]), Color("#b78a67"))
		view.label_text(fold.position + Vector2(10, 28), "F  递折页", 15, Color("#834532"), true)
		view.label_text(fold.position + Vector2(91, 28), str(g.Notebook.ENTRIES[g.folded_note][0]), 16, Color("#453b30"))
	if separate_offer(g):
		var offer := offer_box(panel)
		view.label_text(offer.position + Vector2(10, 20), "R　" + g.present_label(g.source), 16, LIGHT)
	var foot := Vector2(origin.x + 16, panel.end.y - 12)
	view.draw_line(foot - Vector2(0, 21), foot + Vector2(WIDTH - 35, -21), RULE, 1)
	view.label_text(foot, "← → 换栏　 ↑ ↓ 选话　 E 开口", 14, SOFT)
	if ids.size() > ROWS:
		view.label_text(Vector2(panel.end.x - 68, foot.y), "%d / %d" % [ids.find(g.focus) + 1, ids.size()], 14, SOFT)
	g.handoff.pockets(view, g, panel)

static func click(g,at:Vector2,button:int)->bool:
	var person:=partner(g)
	if person.is_empty():return false
	var panel:=box(g,person)
	if button==MOUSE_BUTTON_LEFT and g.handoff.click(g,panel,at):return true
	if not panel.has_point(at):return false
	if button in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		scroll(g,panel,at,-1 if button==MOUSE_BUTTON_WHEEL_UP else 1);return true
	if button!=MOUSE_BUTTON_LEFT:return false
	if exit_box(panel).has_point(at):g.focus=g.options.size();g.select();return true
	for i in GROUPS.size():
		if tab_box(panel,i).has_point(at):change_group(g,i);return true
	if g.talk_fold!="" and folded_box(g,panel).has_point(at):show_fold(g);return true
	if separate_offer(g) and offer_box(panel).has_point(at):g.present_to(g.source);return true
	var index := row_at(g, panel, at)
	if index >= 0:
		g.focus = index
		g.select()
	return true
