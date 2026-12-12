extends RefCounted

static var WINDOW: Texture2D:
	get: return preload("res://painting_cache.gd").fetch("res://assets/ferry_light_window.webp")
const LANTERN:=preload("res://assets/lamp_body.webp")
const ENTRY:=Rect2(621,16,179,35)
const LEAVE:=Rect2(813,16,121,35)
const TILT:=[Rect2(28,418,105,36),Rect2(142,418,105,36)]
const LOCAL:=Rect2(-173,-127,346,254)
const SIGNS:=[Vector2(112,-18),Vector2(-4,76),Vector2(-142,44)]
var sheet_mesh:=ArrayMesh.new()
var traces:=[PackedVector2Array([Vector2(-54,-5),Vector2(-40,-3),Vector2(-28,1),Vector2(-18,4),Vector2(-7,5),Vector2(4,1),Vector2(31,-15),Vector2(29,-6),Vector2(27,3),Vector2(31,12),Vector2(38,20),Vector2(16,15),Vector2(4,10),Vector2(-10,9),Vector2(-25,11),Vector2(-43,12)]),PackedVector2Array([Vector2(-3,8),Vector2(14,7),Vector2(26,3)]),PackedVector2Array([Vector2(1,7),Vector2(20,13),Vector2(34,17)])]
var source:=""
var origin:=""
var paper:=Vector2.ZERO
var turn:=0.
var grip:=""
var start:=Vector2.ZERO
var offset:=Vector2.ZERO
var angle_at_start:=0.
var sign_index:=-1
var words:=""

func source_at(g)->String:
	if not g.world.get("home_stub",false):return ""
	if g.room=="home" and (g.screen=="home_window" or (g.local_spots.has("home_window") and g.hero.distance_to(g.local_spots.home_window.p)<84)):return "window"
	if g.world.lit and g.world.lamp and g.world.get("lamp_seat","bag")=="bag":return "lamp"
	return ""

func button(v,g)->void:
	if source_at(g)!="":g.testimony.button(v,ENTRY,"L  把渡条举到"+("窗前" if source_at(g)=="window" else "灯前"))

func open(g)->void:
	source=source_at(g)
	if source=="":return
	origin=g.screen;g.home_window.grip=false;g.stub.dragging=false
	var w:Dictionary=g.world.get("ticket_light_"+source,{})
	paper=w.get("paper",Vector2(310,304) if source=="window" else Vector2(622,265))
	turn=clampf(float(w.get("turn",0.)),-.55,.55)
	grip="";sign_index=-1;words="";g.screen="ticket_light";g.scene_walk.stop()

func remember(g)->void:
	g.world["ticket_light_"+source]={"paper":paper,"turn":turn};g.persist()

func close(g)->void:
	grip="";remember(g);g.screen=origin

func light_at()->Vector2:return Vector2(505,246) if source=="window" else Vector2(376,278)
func optimum()->float:return .28 if source=="window" else -.28

func local_point(at:Vector2)->Vector2:
	var p:=(at-paper).rotated(-turn)
	return Vector2(p.x/maxf(.65,cos(turn*1.2)),p.y)

func on_paper(local:Vector2)->Vector2:
	return paper+Vector2(local.x*cos(turn*1.2),local.y).rotated(turn)

func illumination(at:Vector2)->float:
	return 1.-smoothstep(10.,121. if source=="window" else 95.,at.distance_to(light_at()))

func visibility()->float:
	return illumination(on_paper(SIGNS[1]))*(1.-smoothstep(.07,.37,absf(turn-optimum())))

func move(at:Vector2)->void:
	paper=at.clamp(Vector2(159,114),Vector2(807,348));words=""

func tilt(a:float)->void:
	turn=clampf(a,-.55,.55);words=""

func inspect(g,at:Vector2)->void:
	var local:=local_point(at)
	if not LOCAL.has_point(local):return
	var index:=-1
	for i in SIGNS.size():
		if ((local-SIGNS[i])/Vector2(49,26)).length()<=1.:index=i;break
	if index==1 and visibility()>=.64:
		g.fact("ticket_fibre");words="两股细丝斜着分开，像鱼尾。放平就淡了，是抄在纸里的纹。";g.persist()
	elif index==0:words="朱砂印压在纸面上。移开光源，还是红的。"
	elif index==2:words="裁纸的毛边，朝哪边倾都是这一道。"
	elif index==1:words="这里的细丝比别处薄。挪到亮处，试着把纸斜过来。"
	else:words="灯下是纸纤维和旧墨。把纸挪一挪，看看哪里会透亮。"

func pointer(g,e:InputEventMouse,at:Vector2)->void:
	if e is InputEventMouseMotion:
		if grip=="move":move(at-offset)
		elif grip=="turn":tilt(angle_at_start+(at.y-start.y)/105.)
		return
	if not e is InputEventMouseButton:return
	if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		tilt(turn+(.07 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.07));remember(g);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if not e.pressed:
		if grip=="":return
		var moved:=at.distance_to(start)>5
		if grip=="move" and moved:move(at-offset)
		if grip=="turn" and moved:tilt(angle_at_start+(at.y-start.y)/105.)
		grip="";remember(g)
		if not moved:inspect(g,at)
		return
	if LEAVE.has_point(at):close(g);return
	for i in 2:
		if TILT[i].has_point(at):tilt(turn+(-.07 if i==0 else .07));remember(g);return
	var local:=local_point(at)
	if not LOCAL.has_point(local):return
	sign_index=-1;start=at;offset=at-paper;angle_at_start=turn
	grip="turn" if local.x>117 and local.y>55 else "move"

func key(g,k:Key)->void:
	match k:
		KEY_ESCAPE,KEY_L:close(g);return
		KEY_LEFT,KEY_A:move(paper+Vector2.LEFT*14)
		KEY_RIGHT,KEY_D:move(paper+Vector2.RIGHT*14)
		KEY_UP,KEY_W:move(paper+Vector2.UP*14)
		KEY_DOWN,KEY_S:move(paper+Vector2.DOWN*14)
		KEY_Q:tilt(turn-.07)
		KEY_R:tilt(turn+.07)
		KEY_F:sign_index=posmod(sign_index+1,3);words=""
		KEY_E,KEY_ENTER:
			if sign_index>=0:inspect(g,on_paper(SIGNS[sign_index]))
			else:words="F 换一处，E 辨认目光落下的位置。"
			return
		_:return
	remember(g)

func translucent_paper(v,g)->void:
	sheet_mesh.clear_surfaces()
	var vertices:=PackedVector3Array();var colors:=PackedColorArray();var texcoords:=PackedVector2Array();var indices:=PackedInt32Array()
	for row in 13:
		for col in 17:
			var fraction:=Vector2(col/16.,row/12.)
			var local:=LOCAL.position+LOCAL.size*fraction
			var light:=illumination(on_paper(local))
			var ink:=Color("#b8b19b").lerp(Color("#fff5c9"),light)
			ink.a=1.-light*.23
			vertices.append(Vector3(local.x,local.y,0));colors.append(ink)
			texcoords.append(fraction*Vector2(346,255)/g.stub.HOME.get_size())
			if col<16 and row<12:
				var i:=row*17+col
				indices.append_array(PackedInt32Array([i,i+1,i+17,i+1,i+18,i+17]))
	var arrays:=[];arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_TEX_UV]=texcoords;arrays[Mesh.ARRAY_INDEX]=indices
	sheet_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	v.draw_mesh(sheet_mesh,g.stub.HOME)

func draw(v,g)->void:
	if source=="window":v.draw_texture_rect(WINDOW,Rect2(-46,-5,1050,606),false)
	else:
		v.draw_texture_rect(g.stub.DESK,Rect2(0,0,960,540),false,Color("#716353"))
		v.draw_texture_rect(LANTERN,Rect2(266,42,212,347),false)
		for i in range(12,0,-1):v.draw_circle(light_at(),i*5.7,Color(1.,.73,.32,.033),true,-1,true)
		v.draw_colored_polygon(PackedVector2Array([light_at()+Vector2(-4,7),light_at()+Vector2(-3,0),light_at()+Vector2(1,-12),light_at()+Vector2(4,2),light_at()+Vector2(2,7)]),Color("#fff3b2"))
	g.testimony.button(v,LEAVE,"Esc  放下渡条")
	var read:=visibility()
	v.draw_set_transform(paper,turn,Vector2(cos(turn*1.2),1))
	translucent_paper(v,g)
	for i in 14:
		var y:=52.+i*3.8
		v.draw_line(Vector2(-126,y),Vector2(83,y-1.5+sin(i*.61)),Color(.49,.40,.24,.08+read*.11),.8,true)
	v.draw_set_transform(on_paper(SIGNS[1]),turn,Vector2(cos(turn*1.2),1))
	for line in traces:
		v.draw_polyline(line,Color(.45,.38,.25,.03+read*.94),2.1,true)
		v.draw_set_transform(on_paper(SIGNS[1])+Vector2(0,-1.5),turn,Vector2(cos(turn*1.2),1))
		v.draw_polyline(line,Color(1.,.98,.78,read*.93),1.4,true)
		v.draw_set_transform(on_paper(SIGNS[1]),turn,Vector2(cos(turn*1.2),1))
	v.draw_set_transform(Vector2.ZERO)
	if sign_index>=0:v.draw_arc(on_paper(SIGNS[sign_index]),24,.27,TAU-.35,38,Color("#864f34"),1.5,true)
	g.testimony.button(v,TILT[0],"Q  左倾");g.testimony.button(v,TILT[1],"R  右倾")
	v.draw_rect(Rect2(0,469,960,71),Color("#28382feb"))
	var text:=words
	if text=="":
		if read>=.64:text="一束细丝在亮处岔了开来。点一下你认出的那处纸纹。"
		elif illumination(on_paper(SIGNS[1]))>.57:text="亮处已经透过纸来。斜一斜纸面，让暗纹浮出来。"
		else:text="把渡条挪到窗光里，慢慢转动手腕，看看哪处和朱印不同。" if source=="window" else "把渡条移到灯芯前，让光从背面透过来。"
	v.label_text(Vector2(28,498),text,18,Color("#fff2d9"))
	v.label_text(Vector2(29,524),"拖纸移位，捏右下纸角上下倾转　·　方向键移动，Q / R 倾转　·　F 换一处，E 辨认",14,Color("#d4d2b8"))
