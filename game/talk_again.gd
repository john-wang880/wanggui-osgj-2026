extends RefCounted

# Only a reply to an explicit question can reopen its own conversation.
# Ambient lines, scripted invitations and follow-up scenes keep their exits.
var person := ""
var action := ""
var group := 0
var first := 0
var row := 0

func begin(g, who: String, topic: String, index: int) -> void:
	if g.screen!="talk" or g.source!=who or g.after!="":return
	if g.talk_lists.is_empty() or g.whistle.learning(g) or g.tofu.at_vendor(g) or g.fry.invited(g):return
	var actor: Dictionary=g.Conversation.partner(g)
	if actor.is_empty() or not g.renderer.Portraits.has_face(who): return
	if g.renderer.Voice.face_id(g,actor)!=who:return
	person=who
	action=topic
	group=g.talk_group
	first=g.talk_first
	row=maxi(0,g.talk_lists[group].find(index))

func available(g) -> bool:
	if person.is_empty() or person!=g.source or g.screen!="talk" or g.lines.size()!=1 or g.after!="":return false
	var actor: Dictionary=g.Conversation.partner(g)
	return not actor.is_empty() and g.hero.distance_squared_to(actor.p)<g.REACH_SQUARED

func more(g) -> void:
	if not available(g):return
	var who:=person
	person=""
	g.lines.clear()
	g.screen="walk"
	g.choices(who)
	if g.screen!="interact":return
	if g.talk_lists[group].size()>1:g.Conversation.change_group(g,group)
	var items:Array=g.talk_lists[g.talk_group]
	if items.size()<2:return
	# Names or list lengths can change after learning a fact. The stable
	# action key anchors the view. A removed topic leaves its neighbour.
	var at:=clampi(row,0,items.size()-2)
	for i in items.size()-1:
		if g.options[items[i]][1]==action:
			at=i
			break
	g.focus=items[at]
	g.talk_first=first
	g.Conversation.keep_visible(g)

static func area(card: Rect2) -> Rect2:
	return Rect2(card.position+Vector2(9,4),Vector2(96,card.size.y-8))

static func draw(v, id:String, card:Rect2) -> void:
	var box:=area(card)
	var at:=box.get_center()-Vector2(0,12)
	var zoom:=minf(1.,(box.size.y-28)/90.)
	v.draw_set_transform(at,0.,Vector2.ONE*zoom)
	v.Voice.portrait(v,id,Vector2.ZERO)
	v.draw_set_transform(Vector2.ZERO)
	var tag:=Vector2(at.x,at.y+46*zoom+11)
	v.center(tag+Vector2(0,5),"Tab   再聊",14,Color("#ffe39e"),true)
