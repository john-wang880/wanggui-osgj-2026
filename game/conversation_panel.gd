extends RefCounted

const ROWS:=6
const PITCH:=39
const WIDTH:=327

static func phrase_boxes(v,card:Rect2,line:String,phrase:String)->Array[Rect2]:
	var result:Array[Rect2]=[]
	if not card.has_area() or not line.contains(phrase):return result
	var first:=line.find(phrase);var finish:=first+phrase.length()
	var start:=0;var y:=card.position.y+52
	for row in v.page_rows(line,card.size.x-132,19):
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

static func box(g,person:Dictionary)->Rect2:
	var middle:float=((person.p.x+g.hero.x)*.5-g.cam.x)*g.zoom_factor
	var height:=88+mini(g.options.size()+1,ROWS)*PITCH
	if g.present_label(g.source)!="" and evidence_row(g)<0:height+=36
	return Rect2(21 if middle>480 else 939-WIDTH,clampf((540-height)*.5,18,500),WIDTH,height)

static func first_row(g)->int:
	return clampi(g.focus-ROWS+1,0,maxi(0,g.options.size()+1-ROWS))

static func row_box(panel:Rect2,row:int)->Rect2:
	return Rect2(panel.position+Vector2(13,49+row*PITCH),Vector2(WIDTH-26,PITCH-3))

static func offer_box(panel:Rect2)->Rect2:
	return Rect2(panel.position+Vector2(13,panel.size.y-66),Vector2(WIDTH-26,29))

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

static func paint(view,g,person:Dictionary)->void:
	var panel:=box(g,person)
	view.draw_rect(Rect2(panel.position+Vector2(3,5),panel.size),Color("#12282372"))
	view.panel(panel)
	var name_x:=17
	if view.Portraits.has_face(person.id):
		view.Portraits.paint(view,person.id,Rect2(panel.position+Vector2(14,7),Vector2(35,35)))
		name_x=61
	view.label_text(panel.position+Vector2(name_x,33),person.label,23,view.GOLD,true)
	var first:=first_row(g)
	var evidence:=evidence_row(g)
	var count:int=g.options.size()+1
	if count>ROWS:
		view.label_text(panel.position+Vector2(WIDTH-59,30),"%d / %d"%[g.focus+1,count],14,view.MINT)
	for i in range(first,mini(first+ROWS,count)):
		var row:=row_box(panel,i-first)
		var hot:bool=i==g.focus
		view.draw_rect(row,Color("#e3cda4") if hot else Color("#2c463e"))
		if hot:view.draw_rect(Rect2(row.position,Vector2(3,row.size.y)),Color("#b8753b"))
		var line:String="先告辞" if i==count-1 else str(g.options[i][0])
		var ink:Color=view.INK if hot else view.CREAM
		var mark:="R" if i==evidence else ("已问" if asked(g,i) else "")
		var size_:=16
		while size_>12 and view.SANS.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x>row.size.x-(52 if mark!="" else 19):size_-=1
		view.label_text(row.position+Vector2(10,24),line,size_,ink)
		if mark!="":
			view.label_text(Vector2(row.end.x-37,row.position.y+23),mark,13,Color("#725338") if hot else view.MINT)
	var offer:String=g.present_label(g.source)
	if offer!="" and evidence<0:
		var r:=offer_box(panel)
		view.draw_rect(r,Color("#335047"));view.label_text(r.position+Vector2(10,20),"R　"+offer,15,view.GOLD)
	view.label_text(Vector2(panel.position.x+16,panel.end.y-13),"W / S 选话　 E 或点选　 Esc 告辞",14,view.MINT)

	g.handoff.pockets(view,g,panel)

static func click(g,at:Vector2,button:int)->bool:
	var person:=partner(g)
	if person.is_empty():return false
	var panel:=box(g,person)
	if button==MOUSE_BUTTON_LEFT and g.handoff.click(g,panel,at):return true
	if not panel.has_point(at):return false
	var count:int=g.options.size()+1
	if button in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		g.focus=clampi(g.focus+(-1 if button==MOUSE_BUTTON_WHEEL_UP else 1),0,count-1);return true
	if button!=MOUSE_BUTTON_LEFT:return false
	if g.present_label(g.source)!="" and evidence_row(g)<0 and offer_box(panel).has_point(at):g.present_to(g.source);return true
	var first:=first_row(g)
	for i in range(first,mini(first+ROWS,count)):
		if row_box(panel,i-first).has_point(at):g.focus=i;g.select();return true
	return true
