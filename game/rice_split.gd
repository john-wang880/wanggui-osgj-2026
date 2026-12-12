extends RefCounted

static var MAT: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/rice_share_mat.webp")
static var ROLL:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/unwrapped_rice.webp")
const RUSTLE := preload("res://assets/paper_rustle.wav")
const BED := Rect2(126,226,527,126)
const LEAF := Vector2(758,112)
const CLOSE := Rect2(822,16,116,35)
const ACTION := Rect2(762,476,175,41)
const LEFT := Rect2(602,477,66,39)
const RIGHT := Rect2(678,477,66,39)
const SNAP := 65.0
const NAMES := {"mother":"娘","father":"爹","douzi":"豆子"}
const FIELD := "rice_sections"
const TOPPINGS := ["pickle","sugar"]

var guest := ""
var seam := .5
var cut := false
var selected := -1
var grip := ""
var anchor := Vector2.ZERO
var finger := Vector2.ZERO
var stretch := 0.
var key_pull := false
var frozen := false
var sending := -1.
var words := ""

func record(g,work:Dictionary)->void:
	var sheet:Dictionary={}
	for i in 2:
		var at=work.get(g.rice.NAMES[i+1])
		if at is Vector2:sheet[TOPPINGS[i]]=clampf((at.x-g.rice.BED.position.x)/g.rice.BED.size.x,0,1)
	g.world[FIELD]=sheet

func half_left(g)->bool:
	return g.world.get(FIELD,{}).has("first")

func divided(g)->bool:
	var sheet:Dictionary=g.world.get(FIELD,{})
	return sheet.has("seam") and not sheet.has("first")

func sheet_for(g)->Dictionary:
	if not g.world.has(FIELD):
		var sheet:Dictionary={}
		var flavor:=int(g.world.get("wrapped_rice",0))
		if flavor&1:sheet["pickle"]=.32
		if flavor&2:sheet["sugar"]=.68
		g.world[FIELD]=sheet
	return g.world[FIELD]

func open(g,id:String)->void:
	if not id in NAMES or not g.rice.parcel(g) or half_left(g) or not g.local_spots.has(id):return
	guest=id
	var sheet:=sheet_for(g)
	cut=sheet.has("seam");seam=float(sheet.get("seam",.5));selected=-1
	cancel();words="";frozen=false
	g.scene_walk.stop();g.screen="rice_split";g.moving=false;g.persist()

func cancel()->void:
	grip="";key_pull=false;stretch=0;sending=-1.

func close(g)->void:
	cancel();g.screen="walk";g.persist()

func chosen_flavor(g,side:int)->int:
	var result:=0
	var sheet:=sheet_for(g)
	for i in 2:
		var key:String=TOPPINGS[i]
		if not sheet.has(key):continue
		var location:float=sheet[key]
		if (side==0 and location<seam+.035) or (side==1 and location>seam-.035):result|=1<<i
	return result

func seam_x()->float:return BED.position.x+BED.size.x*seam

func part(side:int)->Rect2:
	if side==0:return Rect2(BED.position,Vector2(BED.size.x*seam,BED.size.y))
	return Rect2(Vector2(seam_x(),BED.position.y),Vector2(BED.size.x*(1.-seam),BED.size.y))

func spread(side:int)->Vector2:
	var sign_:=-1 if side==0 else 1
	return Vector2(sign_*(29. if cut else stretch*.44),0)

func placement(side:int)->Vector2:
	var at:=spread(side)
	if cut and selected==side:
		if sending>=0:return at.lerp(LEAF-part(side).get_center(),smoothstep(0,1,sending))
		if grip=="carry":return at+finger-anchor
		return at+Vector2(0,-6)
	return at

func tear(g)->void:
	cut=true;cancel();selected=-1;words="两份分开了。挑一份递给"+NAMES[guest]+"。"
	sheet_for(g)["seam"]=seam
	g.play_foley(RUSTLE);g.persist()

func move_seam(amount:float)->void:
	seam=clampf(amount,.18,.82);words=""

func pull(g,amount:float)->void:
	stretch=clampf(amount,0,SNAP)
	if stretch>=SNAP:tear(g)

func send()->void:
	if cut and selected>=0:
		grip="";sending=0;words=""

func deliver(g)->void:
	var flavor:=chosen_flavor(g,selected)
	var other:=chosen_flavor(g,1-selected)
	var sheet:=sheet_for(g)
	sheet["first"]=guest;sheet["first_side"]=selected
	g.world["wrapped_rice"]=other
	g.fact("rice_torn");cancel()
	g.rice.serve(g,guest,flavor,true)

func step(g,dt:float)->void:
	if frozen:return
	var span:=minf(dt,.1)
	if key_pull and not cut:pull(g,stretch+span*79)
	if sending>=0:
		sending=minf(1,sending+span*2.0)
		if sending>=1:deliver(g)

func steer(delta:int)->void:
	if cut:
		selected=0 if delta<0 else 1;words=""
	elif not key_pull:move_seam(seam+delta*.045)

func key(g,k:Key,down:bool,echo:bool)->void:
	if down and k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if frozen or sending>=0:return
	if down and k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		steer(-1 if k in [KEY_LEFT,KEY_A] else 1);return
	if not k in [KEY_SPACE,KEY_E,KEY_ENTER] or echo:return
	if cut:
		if down:send()
		return
	if down:key_pull=true;words=""
	else:
		key_pull=false
		if stretch>0:words="糯米丝又黏了回去。再多掰开一点。"
		stretch=0

func on_leaf(p:Vector2)->bool:
	return ((p-LEAF)/Vector2(132,70)).length()<1.

func pointer(g,e:InputEventMouse,p:Vector2)->void:
	if frozen or sending>=0:return
	if e is InputEventMouseMotion:
		finger=p
		if grip=="tear":pull(g,absf(finger.x-anchor.x))
		return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip=="carry" and on_leaf(p):send();return
		if grip=="tear" and stretch>0:words="米丝缩回去了。捏住想分的地方，再向旁边掰开些。"
		grip="";stretch=0;return
	if CLOSE.has_point(p):close(g);return
	if LEFT.has_point(p):steer(-1);return
	if RIGHT.has_point(p):steer(1);return
	if cut:
		if selected>=0 and (ACTION.has_point(p) or on_leaf(p)):send();return
		for side in 2:
			if part(side).grow(-5).has_point(p-placement(side)):
				selected=side;grip="carry";anchor=p;finger=p;words="";return
	elif BED.has_point(p):
		move_seam((p.x-BED.position.x)/BED.size.x)
		grip="tear";anchor=p;finger=p

func render_part(v,g,side:int)->void:
	var dx:=seam_x()
	var poly:=PackedVector2Array()
	if side==0:poly.append(BED.position)
	else:poly.append(Vector2(BED.end.x,BED.position.y))
	for j in 13:
		var f:=j/12.
		var jiggle:=sin(f*39.+seam*25.)*3.+sin(f*17.)*2.
		poly.append(Vector2(dx+jiggle,BED.position.y+f*BED.size.y))
	poly.append(Vector2(BED.position.x if side==0 else BED.end.x,BED.end.y))
	var uv:=PackedVector2Array()
	for at in poly:uv.append((at-BED.position)/BED.size)
	var shift:=placement(side)
	v.draw_set_transform(shift)
	v.draw_polygon(poly,PackedColorArray([Color.WHITE]),uv,ROLL)
	var sheet:=sheet_for(g)
	for i in 2:
		if not sheet.has(TOPPINGS[i]):continue
		var x:float=BED.position.x+BED.size.x*float(sheet[TOPPINGS[i]])
		var y:=BED.get_center().y+(-10. if i==0 else 11.)
		if (side==0 and x<dx) or (side==1 and x>=dx):
			var texture:Texture2D=g.rice.BITS[i+1]
			for j in 3:
				var sample:=Vector2(x+sin(i*3.+j*3.)*5.,y+(j-1)*5.)
				v.draw_texture_rect(texture,Rect2(sample-Vector2(7,4),Vector2(14,8)),false,Color(1,1,1,.75))
	v.draw_set_transform(Vector2.ZERO)

func draw(v,g)->void:
	v.draw_texture_rect(MAT,Rect2(0,0,960,457),false)
	if cut and selected==0:
		render_part(v,g,1);render_part(v,g,0)
	else:
		render_part(v,g,0);render_part(v,g,1)
	var dx:=seam_x()
	if not cut and stretch>0:
		for i in 8:
			var y:=BED.get_center().y+(i-3.5)*6
			var slack:=sin(i*3.1)*3.+stretch*.08
			v.draw_polyline(PackedVector2Array([Vector2(dx-stretch*.44-2,y),Vector2(dx,y+slack),Vector2(dx+stretch*.44+2,y+sin(i)*4.)]),Color("#ecdfba"),2.2,true)
	elif not cut:
		v.draw_arc(Vector2(dx,BED.position.y+16),11,.12*PI,.88*PI,12,Color("#996949"),2,true)
		v.draw_arc(Vector2(dx,BED.end.y-16),11,1.12*PI,1.88*PI,12,Color("#996949"),2,true)
	v.draw_texture_rect(v.TITLE_SHADE,Rect2(0,0,330,66),false)
	v.label_text(Vector2(25,43),"一团粢饭，两份吃",25,v.CREAM,true)
	g.testimony.button(v,CLOSE,"Esc　收好")
	v.draw_rect(Rect2(0,457,960,83),Color("#394133"))
	var line:=words
	if line=="":
		if not cut:line="捏住想分开的地方，往旁边掰。甜的咸的，还在你放馅的地方。"
		elif selected<0:line="掰好了。挑一份放到右上的小荷叶里，递给"+NAMES[guest]+"。"
		else:line="这份给"+NAMES[guest]+"，另一份留着带走。"
	v.label_text(Vector2(24,488),line,17,v.CREAM)
	v.label_text(Vector2(25,520),"拖一份到小荷叶　·　或用 ← → 选，E 递出" if cut else "拖着饭团往旁掰　·　或用 ← → 选位置，按住空格掰开",15,v.MINT)
	if cut:
		g.testimony.button(v,LEFT,"← 左");g.testimony.button(v,RIGHT,"右 →")
		if selected>=0:g.testimony.button(v,ACTION,"E　递给"+NAMES[guest])
