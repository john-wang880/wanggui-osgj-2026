extends RefCounted

const Ink := preload("res://glance_ink.gd")
const Mist := preload("res://town_chart_art.gd")
const GOLD := Color("#ffde92")
const JADE := Color("#bfe6d3")
const NIGHT := Color("#092224")
const RICE := Color("#fff4dc")

static func scarf(v,n) -> void:
	# Keep the lower edge of the sleeve behind the window ledge even when
	# pointing at the far side of the canal.
	var grip:=Vector2(94,470)
	var tilt:=-.25
	if n.held:
		grip.x+=(n.aim.x-450.)*.13
		grip.y-=10.+(395.-n.aim.y)*.042
		tilt=clampf((n.aim.x-430.)*.00055,-.18,.24)
	v.draw_set_transform(grip,tilt+sin(n.age*3.2)*.014)
	v.draw_texture_rect(n.CLOTH,Rect2(-91,-179,186,186),false)
	v.draw_set_transform(Vector2.ZERO)

static func reflection(v,n,obj:Vector2) -> void:
	var w:float=sin(n.age*2.9)
	v.draw_texture_rect(n.TRAY,Rect2(obj+Vector2(-46+w*3.,26),Vector2(95,-19)),false,Color("#88947566"))
	for i in 3:
		var at:=obj+Vector2(sin(i*7.2+n.age*2.1)*17,12+6*i)
		v.draw_line(at-Vector2(11,0),at+Vector2(16,0),Color("#e8c98d53"),1.,true)

static func wake(v,n,at:Vector2,ready:bool) -> void:
	if not n.held:return
	var t:=fposmod(float(n.age)*.96,1.)
	var rim:=GOLD if ready else JADE
	for i in 2:
		var r:=fposmod(t+i*.5,1.)
		n.curve(v,at,Vector2(48.+26.*r,19.+10.*r),.38,PI-.27,Color(rim,(1.-r)*(.75 if ready else .43)),1.4)
	if ready:
		n.curve(v,at,Vector2(49,20),PI+.14,TAU-.14,GOLD,2.1)
		for side in [1,-1]:
			Ink.drop(v,at+Vector2(56*side,0),GOLD,5.5)

static func draw(v,g,n,caught:bool,ready:bool) -> void:
	var free:bool=g.world.get("landing_branch_free",false)
	Ink.wash(v,Vector2(50,12),Vector2(222,72),.91)
	Ink.drop(v,Vector2(28,30),GOLD,6.)
	v.label_text(Vector2(43,38),"红帕引网",22,RICE,true)
	Ink.wash(v,Vector2(903,26),Vector2(150,61),.87)
	v.center(n.BACK.get_center()+Vector2(0,5),"Esc　回窗边",16,GOLD if n.BACK.has_point(n.hover) else RICE,true)
	Mist.mist(v,Rect2(0,402,960,34),Color(NIGHT,0),NIGHT)
	v.rect(0,436,960,104,NIGHT)
	var words:String=n.words
	if words=="":
		if caught:words="木托进了网。沈娘还攥着绳头。"
		elif ready:words="木托进圈了！" if free else "竹圈托住枝叉了。"
		elif free:words="木托在洄水里打转。让沈娘在它前头等。"
		else:words="枝叉压着木托。把帕子指向叉口，让沈娘从底下挑开。"
	v.label_text(Vector2(32,469),words,19,GOLD if ready else RICE,true)
	if caught:
		v.label_text(Vector2(32,509),"到西渡，和沈娘一起提缆。",16,JADE)
		Ink.action(v,Rect2(735,484,182,34),"O","去西渡接缆",n.DOCK.has_point(n.hover),GOLD)
		return
	var how:="按住水面指路　·　松手提网　　　方向键移动　·　按住空格沉网"
	if n.held:
		var release:="松开空格" if n.key_grip else "松手"
		how=release+("，把灯兜起来" if free else "，挑开横枝") if ready else "再等等，竹圈亮起时"+release+"。"
	v.label_text(Vector2(32,509),how,16,JADE,true)
	if ready:
		var tag:Vector2=n.net+Vector2(0,51 if n.net.y<340 else -66)
		Ink.wash(v,tag,Vector2(66,27),.94)
		v.center(tag+Vector2(0,6),"提网" if free else "挑枝",17,GOLD,true)
