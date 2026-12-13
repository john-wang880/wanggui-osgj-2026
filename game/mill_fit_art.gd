extends "res://hinge_detail.gd"

# All anchors are in the close-up's 960 by 400 coordinate system.
const FIT_AREA:=Rect2(0,0,960,400)
const LOW_SEAT:=Vector2(268,284)
const HIGH_PEG:=Vector2(714,78)
const BROKEN_HOOK:=Vector2(485,174)
static var FIT_FLOAT:Texture2D:
	get:
		const Cache=preload("res://painting_cache.gd")
		return Cache.fetch(Cache.FLOATING_LAMP)
const FLOAT_SIZE:=Vector2(242,116)
const IRON_DARK:=Color("#302f29")
const IRON_EDGE:=Color("#a99981")
static var FIT_BACK: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/mill_fit.webp")
static var fit_light:=make_fit_light()

static func make_fit_light()->GradientTexture2D:
	var ramp:=Gradient.new()
	ramp.offsets=PackedFloat32Array([0.0,0.34,0.72,1.0])
	ramp.colors=PackedColorArray([Color("#ffd188cb"),Color("#f4b96588"),Color("#e7a45237"),Color("#d18b4500")])
	var tex:=GradientTexture2D.new()
	tex.gradient=ramp
	tex.width=128;tex.height=128
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5);tex.fill_to=Vector2(1,.5)
	return tex

func fit_glow_patch(at:Vector2,radius:Vector2,angle:float,strength:float)->void:
	var x:=Vector2(radius.x,0).rotated(angle)
	var y:=Vector2(0,radius.y).rotated(angle)
	draw_polygon(PackedVector2Array([at-x-y,at+x-y,at+x+y,at-x+y]),PackedColorArray([Color(1,1,1,strength)]),
		PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]),fit_light)

func fit_footprint()->void:
	var mill_boards := Scenery.fetch("mill")
	# A water-darkened oak sill sits flush in the granite. Two nails stay behind when the float lifts.
	var face:=PackedVector2Array([Vector2(145,288),Vector2(366,265),Vector2(393,278),Vector2(176,313)])
	var grain:=Rect2(1058,586,319,40)
	var board_uv:=PackedVector2Array()
	for corner:Vector2 in [grain.position,Vector2(grain.end.x,grain.position.y),grain.end,Vector2(grain.position.x,grain.end.y)]:
		board_uv.append(corner/mill_boards.get_size())
	draw_polygon(face,PackedColorArray([Color("#aeb7ae")]),board_uv,mill_boards)
	draw_polyline(PackedVector2Array([face[2],face[3],face[0]]),Color("#493d32ce"),2.4,true)
	for nail:Vector2 in [Vector2(166,291),Vector2(376,276)]:
		pin_ellipse(nail,Vector2(2.5,1.5),Color("#493f36"))
	var origin:=LOW_SEAT-FLOAT_SIZE*Vector2(.44,.85)
	var edge:=PackedVector2Array()
	for uv:Vector2 in [Vector2(.043,.808),Vector2(.764,.616),Vector2(.845,.746),
			Vector2(.818,.879),Vector2(.091,.985),Vector2(.045,.938)]:
		edge.append(origin+uv*FLOAT_SIZE)
	draw_colored_polygon(edge,Color("#3d312d7b"))
	draw_polyline(PackedVector2Array([edge[5],edge[0],edge[1],edge[2]]),Color("#443933c9"),2.6,true)
	draw_polyline(PackedVector2Array([edge[2],edge[3],edge[4],edge[5]]),Color("#c5ac83bd"),1.8,true)
	for x in [0.24,0.53,0.73]:
		var across:Vector2=edge[0].lerp(edge[1],x)
		draw_line(across+Vector2(1,1),across+Vector2(7,13),Color("#705b466f"),1.7,true)

func fit_iron(at:Vector2,broken:bool)->void:
	var end_:=at+Vector2(19,11) if broken else at+Vector2(24,-9)
	var plate:=PackedVector2Array([at+Vector2(-6,-18),at+Vector2(4,-17),at+Vector2(6,10),at+Vector2(-4,12)])
	draw_colored_polygon(plate,Color("#463b32"))
	draw_line(plate[0],plate[1],Color("#99866b"),1.6,true)
	for dy in [-13,6]:
		draw_circle(at+Vector2(0,dy),2.0,Color("#958674"),true,-1,true)
	var curve:=PackedVector2Array([at,at+Vector2(7,7),at+Vector2(13,12),at+Vector2(18,12),end_])
	draw_polyline(curve,IRON_DARK,6,true)
	draw_polyline(curve,IRON_EDGE,2.3,true)
	if broken:
		draw_line(end_-Vector2(3,1),end_+Vector2(2,-1),Color("#d2c5a7"),2.8,true)

func fit_fray(start:Vector2,bend:Vector2,tip:Vector2)->void:
	var neck:=tip.lerp(bend,.17)
	var spine:=PackedVector2Array([start,bend,neck,tip])
	draw_polyline(spine,Color("#624c36"),4,true)
	draw_polyline(spine,Color("#b39a6c"),2,true)
	var normal:=neck.direction_to(tip).orthogonal()
	for i in 5:
		var spread:=normal*(i-2)*1.7
		var end_:=tip+spread+neck.direction_to(tip)*(2+(i%3)*2)
		draw_polyline(PackedVector2Array([neck,neck.lerp(tip,.64)+spread*.33,end_]),
			Color("#d3bc8a") if i%2==0 else Color("#8b7957"),1.1,true)

func fit_lamp(at:Vector2,lit:bool)->void:
	var box:=Rect2(at-FLOAT_SIZE*Vector2(.44,.85),FLOAT_SIZE)
	draw_texture_rect(FIT_FLOAT,box,false)
	if not lit:return
	# Warm the two paper panes between the brass strips. The timber and ring stay dark.
	for pane:Array in [[Vector2(.321,.335),Vector2(.390,.353),Vector2(.389,.568),Vector2(.321,.465)],
			[Vector2(.425,.354),Vector2(.516,.331),Vector2(.512,.487),Vector2(.430,.588)],
			[Vector2(.324,.510),Vector2(.378,.595),Vector2(.326,.688)],
			[Vector2(.442,.615),Vector2(.515,.523),Vector2(.515,.704)]]:
		var poly:=PackedVector2Array()
		for uv:Vector2 in pane:poly.append(box.position+uv*FLOAT_SIZE)
		draw_colored_polygon(poly,Color("#ffce788c"))
	fit_glow_patch(box.position+FLOAT_SIZE*Vector2(.426,.459),Vector2(34,36),0,.54)

func fit_carrier(placed:int,comparing:bool)->Vector2:
	if placed==0:return LOW_SEAT
	if placed==1:return HIGH_PEG+Vector2(26,86)
	if comparing:return BROKEN_HOOK+Vector2(176,85)
	return Vector2(112,354)

func fit_scene(placed:int,comparing:bool,lit:bool,held=null)->void:
	draw_texture_rect(FIT_BACK,FIT_AREA,false)
	fit_footprint()
	fit_iron(BROKEN_HOOK,true);fit_iron(HIGH_PEG,false)
	var hook_tip:=BROKEN_HOOK+Vector2(32,31)
	fit_fray(BROKEN_HOOK+Vector2(11,9),BROKEN_HOOK+Vector2(17,22),hook_tip)
	if lit:draw_rect(FIT_AREA,Color("#172c365c"))
	var carrier:=fit_carrier(placed,comparing)
	if held!=null:
		carrier=held.carrier
		if lit:fit_glow_patch(held.swung(Vector2(-2,-40)),Vector2(124,88),held.swing,.72)
		for foot:Vector2 in held.FEET:
			if held.foot_fits(LOW_SEAT,foot):
				var contact:=LOW_SEAT+foot
				draw_line(contact-Vector2(9,-1),contact+Vector2(9,-1),Color("#ffe3aa"),2.4,true)
		if (carrier+held.LOOP).distance_to(HIGH_PEG+Vector2(23,-8))<26:
			draw_arc(HIGH_PEG+Vector2(20,-5),8,-.8,.9,10,Color("#ffdfa5"),2,true)
	elif placed==0:
		pin_ellipse(carrier+Vector2(2,2),Vector2(99,10),Color("#292b244b"))
		if lit:
			fit_glow_patch(carrier+Vector2(97,-4),Vector2(124,28),-.16,.83)
			draw_line(carrier+Vector2(69,3),carrier+Vector2(154,-8),Color("#d9af635b"),2,true)
	elif placed==1 and lit:fit_glow_patch(HIGH_PEG+Vector2(11,69),Vector2(57,87),.03,.90)
	var local_center:=carrier
	if held!=null:
		draw_set_transform(carrier+held.LOOP,held.swing)
		local_center=-held.LOOP
	fit_lamp(local_center,lit)
	var left_end:=local_center+Vector2(-96,10)
	if comparing and held==null:fit_fray(left_end,left_end.lerp(hook_tip,.57)+Vector2(-1,6),hook_tip+Vector2(4,7))
	else:fit_fray(left_end,left_end+Vector2(-8,5),left_end+Vector2(-13,13))
	if held!=null:draw_set_transform(Vector2.ZERO)

func rope_tag()->Rect2:return Rect2(BROKEN_HOOK+Vector2(28,8),Vector2(98,28))

func fit_page()->void:
	var fit=g.fit
	fit_scene(fit.placed,fit.comparing,g.world.lit,fit if fit.lifting else null)
	if fit.placed==fit.HAND and not fit.comparing and not fit.lifting:
		var tag:=rope_tag()
		draw_rect(tag,Color("#293e36e6"));center(tag.get_center()+Vector2(0,5),"断钩 · 对绳端",14,CREAM)
	if not fit.lifting and (fit.hover_lamp or (fit.placed==fit.HAND and not fit.comparing)):
		var above:Vector2=fit_carrier(fit.placed,fit.comparing)+fit.LOOP-Vector2(0,15)
		draw_line(above,above-Vector2(0,14),CREAM,1.7,true)
		draw_polyline(PackedVector2Array([above+Vector2(-5,-9),above-Vector2(0,14),above+Vector2(5,-9)]),CREAM,1.7,true)
	draw_texture_rect(g.renderer.TITLE_SHADE,Rect2(0,0,362,75),false)
	label_text(Vector2(26,42),"旧纸坊 · 门槽",23,CREAM,true)
	draw_rect(fit.BACK,Color("#253e35ed"));center(fit.BACK.get_center()+Vector2(0,5),"Esc　起身",15,CREAM)
	rect(0,400,960,140,Color("#253b34"))
	var held:="木托在手" if fit.placed<0 else ("木托在低槽" if fit.placed==0 else "木托挂在高钩")
	if fit.lifting:held="提着灯"
	label_text(Vector2(30,430),held,16,GOLD,true)
	var words:String=fit.feedback
	if fit.lifting:words="木托在晃。" if absf(fit.swing)>.085 else "稳住了。"
	elif words=="":words="一处在门槛，一处在梁上。"
	wrapped_text(Vector2(30,465),words,906,19,CREAM,23)
	if fit.lifting:
		label_text(Vector2(30,514),"方向键挪动　·　E 放下　·　Esc 收手" if fit.keyboard_lift else "松开提梁，把灯放下",16,MINT)
	else:
		label_text(Vector2(30,514),"拖住灯挪动，松手试放　·　空格提灯",16,CREAM)
		var name_at:="低槽" if fit.cursor==fit.LOW else "高钩"
		label_text(Vector2(477,514),"A / D 选位（"+name_at+"）　 E 取放　 R 察看　 H 提示",15,MINT)

func note_scene(id:String,card:Rect2)->void:
	if id!="lamp_imprint":
		super.note_scene(id,card)
		return
	draw_rect(card.grow(2),PEN)
	draw_set_transform(card.position,0,card.size/FIT_AREA.size)
	fit_scene(0,false,g.world.get("mill_fit_lit",false))
	draw_set_transform(Vector2.ZERO)
