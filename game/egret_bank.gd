extends RefCounted

# Water rings and reeds are pairs of points on the page. Keep only completed
# strokes in the draft, not a whole bitmap or every pointer event.
const Ink:=preload("res://glance_ink.gd")
const Lens:=preload("res://egret_frame.gd")
const PAPER:=Rect2(154,124,617,262)
const UNDO:=Rect2(614,58,151,38)
const LIMIT:=28
const ALERT:="纸快满了。按 Z 收回最后一笔，还能接着画。"
const MOSS:=[Color("#36462bc4"),Color("#688061b4"),Color("#485539ac"),Color("#4452449a")]
const TEXT:=Color("#573e2a")
var anchor:=Vector2.INF
var keyboard:=false

static func strokes(pad) -> Array:
	var a:Variant=pad.sheet.get("bank",[])
	return a if a is Array else []

static func ready(pad) -> bool:
	return pad.mode=="draw" and pad.marks==7

func cancel()->void:
	anchor=Vector2.INF
	keyboard=false

func begin(pad,p:Vector2,keys:bool)->void:
	if anchor.is_finite() or pad.drag or not PAPER.has_point(p):return
	if strokes(pad).size()>=LIMIT:
		pad.words=ALERT
		return
	anchor=p
	keyboard=keys
	pad.cursor=p

func keep(g,pad,a:Array)->void:
	pad.sheet["bank"]=a
	g.world["egret_drawing"]=pad.sheet.duplicate()
	pad.words=ALERT if a.size()>=LIMIT else ""
	g.persist()

func finish(g,pad,p:Vector2)->void:
	if anchor.is_finite() and PAPER.has_point(p):
		var a:=strokes(pad).duplicate()
		a.append(PackedVector2Array([anchor,p]))
		keep(g,pad,a)
	cancel()

func undo(g,pad)->void:
	if anchor.is_finite():
		cancel()
		return
	var a:=strokes(pad).duplicate()
	if a.is_empty():return
	a.pop_back()
	keep(g,pad,a)

func key(g,pad,k:Key,down:bool)->bool:
	if not ready(pad):return false
	if k==KEY_Z and down:
		undo(g,pad)
		return true
	if k==KEY_F:
		if down:begin(pad,pad.cursor.clamp(PAPER.position,PAPER.end-Vector2.ONE),true)
		elif keyboard:finish(g,pad,pad.cursor)
		return true
	return anchor.is_finite() and k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_R,KEY_TAB]

func pointer(g,pad,e:InputEventMouse,p:Vector2)->bool:
	if not ready(pad) or pad.drag:return false
	if e is InputEventMouseMotion:
		if keyboard:return false
		if anchor.is_finite() or PAPER.has_point(p):pad.cursor=p
		return true
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return false
	if keyboard:return e.pressed and not pad.CLOSE.has_point(p)
	if not e.pressed:
		if not anchor.is_finite():return false
		finish(g,pad,p)
		return true
	if UNDO.has_point(p) and not strokes(pad).is_empty():
		undo(g,pad)
		return true
	if PAPER.has_point(p):
		begin(pad,p,false)
		return true
	return p.y<451 and not pad.CLOSE.has_point(p)

static func reed(a:Vector2,z:Vector2)->bool:
	return a.y-z.y>=23.

static func leaf(v,a:Vector2,d:Vector2,width:float,turn:float,tint:Color)->void:
	var side:=d.normalized().orthogonal()
	var edge:=PackedVector2Array()
	var spine:=PackedVector2Array()
	for j in 12:
		var t:=j/11.
		var p:=a+d*t+side*turn*sin(t*PI)
		spine.append(p)
		if j>0 and j<11:edge.append(p+side*width*sin(t*PI)*(1.3-.58*t))
	edge.reverse()
	var shape:=spine.duplicate()
	shape.append_array(edge)
	v.draw_colored_polygon(shape,tint)
	v.draw_polyline(spine,Color("#38483279"),1.15,true)

static func blade(v,a:Vector2,z:Vector2,i:int)->void:
	var d:=z-a
	var length:=d.length()
	var side:=d.normalized().orthogonal()
	var along:=d.normalized()
	var bend:=1. if d.x>0 else -1.
	var tint:Color=MOSS[i%MOSS.size()]
	# The same gesture draws a leaf, or a flowering stem for long pulls.
	if length<101. or absf(d.x)>absf(d.y)*.74:
		leaf(v,a,d,clampf(length*.08,3.,10.)*bend,length*.15*bend,tint)
	else:
		var stem:=PackedVector2Array()
		var bow:=clampf(length*.1,8.,18.)*bend
		for j in 13:
			var t:=j/12.
			stem.append(a+d*t+side*bow*sin(t*PI))
		v.draw_polyline(stem,Color("#574628be"),1.6,true)
		leaf(v,stem[2],d*.39+side*32.*bend,5.6*bend,12.*bend,tint)
		leaf(v,stem[4],d*.27-side*25.*bend,-4.*bend,-10.*bend,Color("#8b7c4291"))
		var tilt:=(along-side*bow*PI/length).normalized()
		for j in 15:
			var t:=j/14.
			var root:=z-tilt*(4.+t*28.)
			var flare:=sin(.3+t*PI*.82)*(7.5+2.*sin(j*4.))
			var spike:=root+tilt*(10.-3.*t)+side*flare*(1. if j%2 else -1.)
			v.draw_line(root,spike,Color("#92602c86"),2.9,true)
			v.draw_line(root+side,spike+tilt*4.,Color("#ffe5a997"),1.1,true)
	# Short broken reflections end before the paper's lower edge.
	for j in 4:
		var p:=a+Vector2(d.x*.035*j,2.+3.*j)
		var dx:=Vector2(5.-j*.8,0)
		v.draw_line(p-dx,p+dx,Color("#42675552"),1.4,true)


static func ring(v,a:Vector2,z:Vector2)->void:
	var r:=clampf(absf(z.x-a.x),23.,minf(minf(a.x-109.,807.-a.x),110.))
	v.draw_set_transform(a,0.,Vector2(1.,.24))
	for i in 3:
		var start:=.52+i*1.69
		v.draw_arc(Vector2.ZERO,r*(.46+.26*i),start,start+5.13-i*.47,38,Color("#385d5eaa"),1.7,true)
		v.draw_arc(Vector2(1,-4),r*(.46+.26*i),start+.4,start+3.7,26,Color("#fff6bdc2"),1.6,true)
	v.draw_set_transform(Vector2.ZERO)

static func stroke(v,a:Vector2,z:Vector2,i:int)->void:
	if reed(a,z):blade(v,a,z,i)
	else:ring(v,a,z)

func paint(v,pad,offset:=Vector2.ZERO)->void:
	var a:=strokes(pad)
	for i in mini(a.size(),LIMIT):
		var pair:Variant=a[i]
		if pair is PackedVector2Array and pair.size()==2 and PAPER.has_point(pair[0]) and PAPER.has_point(pair[1]):
			stroke(v,pair[0]+offset,pair[1]+offset,i)
	if not ready(pad):return
	if not a.is_empty():
		v.center(UNDO.get_center()+Vector2(0,6),"Z　收回一笔",17,TEXT,true)
	if PAPER.has_point(pad.cursor):
		if anchor.is_finite():stroke(v,anchor,pad.cursor,a.size())
		v.draw_arc(pad.cursor,5,0,TAU,18,TEXT,1.2,true)

static func controls(v,g,pad)->void:
	Ink.wash(v,pad.CLOSE.get_center(),Vector2(100,51),.8)
	Ink.action(v,pad.CLOSE,"Esc","放下",pad.CLOSE.has_point(pad.hover),Lens.SHEET)
	Lens.Chart.mist(v,Rect2(0,410,960,41),Color(Lens.WATER,0.),Lens.WATER)
	v.draw_rect(Rect2(0,451,960,89),Lens.WATER)
	var line:String=pad.words
	var hint:="按住鼠标沿着淡线描　·　方向键移笔，E 落笔"
	var title:="落笔"
	if pad.mode=="album":
		if line.is_empty():line="挑一张给豆子看。" if pad.source=="child" else "夹在手记里的白鹭小像。"
		title="给豆子看" if pad.source=="child" else ("再看一眼" if pad.source=="river_skiff" else "合上画夹")
		hint="左右翻页　·　展开后点画面收起" if pad.pages(g).size()>1 else "展开后点画面收起"
		Ink.action(v,pad.Mount.OPEN,"P","展画",pad.Mount.OPEN.has_point(pad.hover),Lens.SHEET)
		if pad.pages(g).size()>1:
			for page in [pad.PREV,pad.NEXT]:
				var point:Vector2=page.get_center()+Vector2(0,7)
				v.center(point,"‹  上一张" if page==pad.PREV else "下一张  ›",17,Color("#993524") if page.has_point(pad.hover) else TEXT,true)
	else:
		if ready(pad):
			line="点一下画水纹，往上挑一笔，添几枝芦苇。" if line!=ALERT else line
			hint="方向键移笔，按住 F 画　·　Z 收回一笔"
			title="夹进手记"
		elif line.is_empty():line="沿着淡淡的铅线，描一描这只白鹭。"
		Ink.action(v,pad.OTHER,"R","重新取景",pad.OTHER.has_point(pad.hover),Lens.SHEET)
	if pad.asleep:line="本子搁在膝上。点一下，接着画。"
	v.label_text(Vector2(31,480),line,18,v.CREAM,true)
	v.label_text(Vector2(32,516),hint,14,v.MINT)
	Ink.action(v,pad.ACTION,"E",title,pad.ACTION.has_point(pad.hover) or ready(pad),Ink.HONEY)
