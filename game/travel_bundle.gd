extends RefCounted

static var CLOTH:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/bundle_cloth.webp")
const KNOT:=preload("res://assets/bundle_knot.webp")
static var HAND:Texture2D:
	get:return preload("res://painting_cache.gd").props.fetch("res://assets/bundle_open_hand.webp")
static var DESK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/letter_desk.webp")
const PROPS:=[preload("res://assets/bundle_flask.webp"),preload("res://assets/bundle_cake.webp"),preload("res://assets/bundle_linen.webp")]
const NAMES:=["竹水筒","葱油饼","干净布巾"]
const SIZES:=[Vector2(157,52),Vector2(92,74),Vector2(121,65)]
const SHELF:=[Vector2(775,112),Vector2(743,233),Vector2(800,355)]
const FIELD:=Rect2(20,31,620,400)
const CENTER:=Vector2(330,231)
const HALF:=preload("res://assets/bundle_half.webp")
const OFFERED:=Vector2(617,294)
const SAVED_HALF:=Vector2(604,303)
const PALM:=Vector2(766,217)
const CHEST:=Rect2(549,256,111,120)
const FOOT:=Vector2(579,422)
const CLOSE:=Rect2(817,16,119,35)
const ACTION:=Rect2(742,481,190,41)
var scene:="home"
var return_screen:="walk"
var items:Array=[]
var turned:int=0
var packed:int=0
var used:int=0
var folds:int=0
var selected:int=0
var grip:=-1
var grip_at:=Vector2.ZERO
var original_turns:=0
var corner:=false
var tip:=Vector2.ZERO
var words:=""
var received:=-1
var sealed:=false
var full:=false
var share:=""

func remember(g)->void:
	g.world["travel_bundle"]={"items":items.duplicate(),"turned":turned,"packed":packed,"used":used,"folds":folds,"sealed":sealed,"full":full,"share":share}
	g.persist()

func open(g,where:String)->void:
	var saved:Dictionary=g.world.get("travel_bundle",{})
	items=saved.get("items",SHELF).duplicate();turned=int(saved.get("turned",0));packed=int(saved.get("packed",0))
	used=int(saved.get("used",0));sealed=saved.get("sealed",false);full=saved.get("full",false)
	share=saved.get("share","")
	return_screen="bag" if where=="bag" else "walk"
	scene="bag" if where=="home" and used==7 else where
	folds=int(saved.get("folds",0)) if scene=="home" else 0
	if scene=="home" and sealed:folds=0;sealed=false
	selected=0;grip=-1;corner=false;received=1 if scene=="father" and share=="offered" else -1;words=""
	for i in 3:
		if available(i):selected=i;break
	g.scene_walk.stop();g.moving=false;g.screen="travel_bundle"
	if where=="home":remember(g)

func available(i:int)->bool:
	return used&(1<<i)==0 and (scene=="home" or (packed&(1<<i))!=0)

func bounds(i:int,at:Vector2)->Rect2:
	var s:Vector2=SIZES[i]
	if turned&(1<<i):s=Vector2(s.y,s.x)
	return Rect2(at-s*.5,s)

func inside(p:Vector2)->bool:
	var d:=p-CENTER
	return absf(d.x)/301+absf(d.y)/194<.985

func fits(i:int,at:Vector2)->bool:
	var box:=bounds(i,at).grow(-3)
	if not (inside(box.position) and inside(box.end) and inside(Vector2(box.end.x,box.position.y)) and inside(Vector2(box.position.x,box.end.y))):return false
	for j in 3:
		if j!=i and available(j) and inside(items[j]) and box.intersects(bounds(j,items[j]).grow(-3)):return false
	return true

func layout()->int:
	var mask:=0
	for i in 3:
		if available(i) and fits(i,items[i]):mask|=1<<i
	return mask

func current_tip()->Vector2:
	return Vector2(34,230) if folds==0 else Vector2(330,46)

func fold(g)->void:
	if scene!="home":return
	if folds==2:g.screen="walk";return
	var mask:=layout()
	if mask==0 and share!="kept":words="先挑一样给爹捎去的东西，放进蓝布中间。";return
	for i in 3:
		if available(i) and inside(items[i]) and not fits(i,items[i]):
			words="这个角还压着东西。往布心挪一挪，再收布角。";return
	folds+=1;packed=mask;words=""
	g.play_foley(preload("res://assets/paper_rustle.wav"))
	if folds==2:sealed=true
	remember(g)

func settle(g,i:int,at:Vector2)->void:
	if scene=="father":
		if at.distance_to(PALM)<100:offer(g,i)
		else:words="爹把手张开了。把想给他的那样东西递到手边。"
		return
	if scene!="home":return
	if fits(i,at):items[i]=at;words=NAMES[i]+"放稳了。"
	elif at.x>646:items[i]=SHELF[i];words="这件先留在箱里。"
	else:
		turned=original_turns;words="布角还得打结。腾出一块空处，或转个方向。"
	original_turns=turned;remember(g)

func offer(g,i:int)->void:
	if not available(i):return
	if i==0 and not full:
		words="爹轻轻一晃，筒是空的。西渡的沈娘和茶铺的茶伯都有水。";return
	used|=1<<i;packed&=~(1<<i);received=i
	match i:
		0:full=false;words="爹双手捧着竹筒喝了一口，说还留着一点茶香。"
		1:share="offered";words="爹把饼掰成两半，热葱香从油纸里透了出来。「你也吃。」"
		2:words="爹拿布巾擦干手上的水，把它叠好放在桌边。" if g.room=="home" else "爹把布巾叠好，垫在磨脚的鞋边，又站起来试了试。"
	if not g.notes.has("bundle_gift") and g.room=="home":g.world["bundle_gift_home"]=true
	g.fact("bundle_gift");remember(g)
	for j in 3:
		if available(j):selected=j;break

func take_half(g)->void:
	if scene=="father" and share=="offered":
		share="kept";words="爹留下另一半。我用纸把自己的半张饼包起来。"
	elif scene=="bag" and share=="kept":
		share="eaten";words="我咬开爹分的半张饼，饼心还有一点温。"
	else:return
	remember(g)

func fill(g)->void:
	var saved:Dictionary=g.world.get("travel_bundle",{})
	if not saved.get("sealed",false) or int(saved.get("packed",0))&1==0 or saved.get("full",false):return
	saved["full"]=true;g.world["travel_bundle"]=saved
	g.say("茶伯" if g.source=="teaman" else "沈娘","筒口递过来。温的，给你爹路上喝。","水声渐渐满了。我塞好筒盖，把它放回蓝布里。");g.persist()

func menu(g,id:String)->void:
	var s:Dictionary=g.world.get("travel_bundle",{})
	if not s.get("sealed",false) or (int(s.get("packed",0))==0 and s.get("share","")!="offered"):return
	if id=="father" and g.room in ["home","mill"] and g.world.get("met_father",false):g.options.append(["把家里的蓝布包袱摊给爹","bundle:give"])
	if id in ["boatwoman","teaman"] and int(s.packed)&1 and not s.get("full",false):g.options.append(["请沈娘灌满竹筒" if id=="boatwoman" else "请茶伯灌满竹筒","bundle:fill"])

func cancel()->void:
	if grip>=0:turned=original_turns
	grip=-1;corner=false

func close(g)->void:
	cancel()
	g.screen=return_screen

func rotate(g)->void:
	if scene!="home" or folds>0 or not available(selected):return
	turned^=1<<selected
	if grip<0 and inside(items[selected]) and not fits(selected,items[selected]):
		turned^=1<<selected;words="这里转不开，把它拿起来再转。"
	else:words=NAMES[selected]+"换了个方向。"
	if grip<0:remember(g)

func cycle()->void:
	for n in range(1,4):
		var i:=(selected+n)%3
		if available(i):selected=i;return

func key(g,k:Key,echo:bool)->void:
	if k in [KEY_ESCAPE,KEY_Q]:close(g);return
	if k==KEY_H and not echo:take_half(g);return
	if k==KEY_TAB and not echo:cancel();cycle();words=NAMES[selected] if available(selected) else "";return
	if k==KEY_R and not echo:rotate(g);return
	if k in [KEY_ENTER,KEY_F] and not echo:
		if scene=="home":cancel();fold(g)
		elif scene=="father" and grip>=0:settle(g,grip,tip);cancel()
		else:close(g)
		return
	if folds>0 or scene=="bag" or not available(selected):return
	if k in [KEY_E,KEY_SPACE] and not echo:
		if grip>=0:settle(g,grip,tip);cancel()
		else:grip=selected;original_turns=turned;tip=items[selected]
	elif grip>=0:
		var dirs:={KEY_LEFT:Vector2.LEFT,KEY_A:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT,KEY_D:Vector2.RIGHT,KEY_UP:Vector2.UP,KEY_W:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_S:Vector2.DOWN}
		if dirs.has(k):tip=(tip+dirs[k]*16).clamp(Vector2(35,47),Vector2(923,421))

func pointer(g,event:InputEventMouse,at:Vector2)->void:
	if event is InputEventMouseMotion:
		if corner:tip=at
		elif grip>=0:tip=at-grip_at
		return
	if not event is InputEventMouseButton:return
	if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:rotate(g);return
	if event.button_index!=MOUSE_BUTTON_LEFT:return
	if event.pressed:
		if CLOSE.has_point(at):close(g);return
		if (scene=="father" and share=="offered" and at.distance_to(OFFERED)<54) or (scene=="bag" and share=="kept" and at.distance_to(SAVED_HALF)<54):take_half(g);return
		if ACTION.has_point(at):
			if scene=="home":fold(g)
			else:close(g)
			return
		if scene=="home" and folds<2 and at.distance_to(current_tip())<41:corner=true;tip=at;return
		if folds>0:return
		for j in range(2,-1,-1):
			if available(j) and bounds(j,items[j]).has_point(at):
				selected=j
				if scene=="bag":words=NAMES[j]+("里装着温茶。" if j==0 and full else "。");return
				grip=j;original_turns=turned;grip_at=at-Vector2(items[j]);tip=items[j];return
	elif corner:
		if at.distance_to(CENTER)<100:fold(g)
		else:words="把布角往正中间收。"
		corner=false
	elif grip>=0:
		settle(g,grip,at-grip_at);cancel()

func draw_item(v,i:int,at:Vector2)->void:
	var s:Vector2=SIZES[i]
	v.draw_set_transform(at,PI/2 if turned&(1<<i) else 0.0,Vector2.ONE)
	var rect:=Rect2(-s*.5,s)
	v.draw_texture_rect(PROPS[i],Rect2(rect.position+Vector2(2,3),s),false,Color(.14,.10,.08,.30))
	v.draw_texture_rect(PROPS[i],rect,false)
	v.draw_set_transform(Vector2.ZERO)

func flap(v,t:float,upper:bool)->void:
	var a:=Vector2(178,140) if not upper else Vector2(244,115)
	var b:=Vector2(178,323) if not upper else Vector2(416,115)
	var old:=Vector2(29,231) if not upper else Vector2(330,37)
	var p:=old.lerp(CENTER,t)
	var poly:=PackedVector2Array([a,b,p])
	if absf((b-a).cross(p-a))<3:return
	var uv:=PackedVector2Array([(a-FIELD.position)/FIELD.size,(b-FIELD.position)/FIELD.size,(old-FIELD.position)/FIELD.size])
	v.draw_polygon(poly,PackedColorArray([Color("#dde0f2")]),uv,CLOTH)
	v.draw_line(a,p,Color("#bfb399"),2,true);v.draw_line(b,p,Color("#bfb399"),2,true)

func draw(v,g)->void:
	v.draw_texture_rect(DESK,Rect2(0,0,960,540),false)
	if scene=="father":v.draw_texture_rect(HAND,Rect2(638,47,344,242),false)
	if folds==2 and scene=="home":
		v.draw_texture_rect(KNOT,Rect2(202,106,261,226),false)
	else:
		var sheet:=FIELD
		if folds>=1:sheet=Rect2(Vector2(178,FIELD.position.y),Vector2(FIELD.end.x-178,FIELD.size.y))
		var tex_ratio:=CLOTH.get_size()/FIELD.size
		v.draw_texture_rect_region(CLOTH,sheet,Rect2((sheet.position-FIELD.position)*tex_ratio,sheet.size*tex_ratio))
		for i in 3:
			if available(i) and grip!=i:draw_item(v,i,items[i])
		if folds>=1:flap(v,1,false)
		if corner:flap(v,clampf(1-tip.distance_to(CENTER)/current_tip().distance_to(CENTER),0,1),folds==1)
		if received==1:
			v.draw_texture_rect(HALF,Rect2(PALM-Vector2(40,25),Vector2(80,50)),false)
		elif received>=0:draw_item(v,received,PALM)
		if (scene=="father" and share=="offered") or (scene=="bag" and share=="kept"):
			var half_at:=OFFERED if scene=="father" else SAVED_HALF
			v.draw_set_transform(half_at,-.22,Vector2.ONE)
			v.draw_texture_rect(HALF,Rect2(-40,-25,80,50),false)
			v.draw_set_transform(Vector2.ZERO)
		if grip>=0:draw_item(v,grip,tip)
	v.draw_rect(CLOSE,Color("#29392fea"));v.center(CLOSE.get_center()+Vector2(0,5),"收手  Esc",15,v.CREAM)
	v.draw_rect(Rect2(0,454,960,86),Color("#283a32"))
	var line:=words
	if line=="":
		match scene:
			"bag":line="揭开一角看看。我带的是家里亲手包的东西。"
			"father":line="爹把手伸过来。把家里带来的东西递到他掌心。"
			_:
				line=["爹出门早。要给他捎什么？把箱里的东西放到蓝布上。","左角折进去了。把上角也拢到布心。","布结扎紧了，想带的东西都在里头。"][folds]
	v.label_text(Vector2(29,486),line,17,v.CREAM)
	var hint:="拖动物件　·　右键转向　·　Tab 换物，空格拿放，方向键移动" if scene=="home" else "点物件看一眼" if scene=="bag" else "拖到掌心　·　Tab 换物，空格拿放，方向键移动"
	if scene=="father" and share=="offered":hint="点爹递来的半张饼，或按 H 接过来"
	if scene=="bag" and share=="kept":hint="点爹分的半张饼，或按 H 吃一口"
	if folds==1:hint="把上方布角拖到中间，也可以按 Enter 折好"
	if folds==2:hint="到了渡口，装进包里的竹筒可以请人添水"
	v.label_text(Vector2(29,520),hint,14,Color("#bdd0be"))
	v.draw_rect(ACTION,Color("#dfc393"))
	var msg:String=["折左角　Enter","折上角　Enter","背起包袱　Enter"][folds] if scene=="home" else "收好包袱"
	v.center(ACTION.get_center()+Vector2(0,6),msg,16,Color("#26332a"))
