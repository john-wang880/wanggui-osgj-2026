extends "res://dye_rack_art.gd"

const WHEELS:=[-83,83]
const GRIP:=Vector2(-48,-37)

func wheel(at:Vector2)->void:
	draw_circle(at,7,Color("#32221e"),true,-1,true)
	draw_arc(at,5,-2.8,1,16,Color("#aa7340"),2,true)
	draw_circle(at,2,Color("#f0ca7e"),true,-1,true)

# The handle is lashed to the near edge, clear of the measuring scale.
func loop()->void:
	for x in [-10,10]:
		var p:=GRIP+Vector2(x,-7)
		draw_circle(p,3,Color("#492921"),true,-1,true)
		draw_circle(p,1.9,Color("#ffe2a6"),true,-1,true)
	var cord:=PackedVector2Array()
	for i in 17:
		var t:=float(i)/16
		cord.append(GRIP+Vector2(20*t-10,sin(t*PI)*12-6))
	draw_polyline(cord,Color("#55221d"),5,true)
	draw_polyline(cord,Color("#e3512b"),3,true)
	draw_arc(GRIP+Vector2(0,8),3,0,TAU,12,Color("#f3bf6c"),2,true)

# Origin at the front wheels so a passing walker can face either side.
func _draw()->void:
	var loft:=Scenery.fetch("loft")
	var walnut:=Color("#583421")
	draw_set_transform(Vector2(0,-4),0,Vector2(1,.14))
	draw_circle(Vector2.ZERO,103,Color("#382d2f58"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
	for x in WHEELS:
		for y in [-34,-5]:
			rack_timber(Vector2(x,y-4),Vector2(x,y-36),10)
			wheel(Vector2(x,y))
	rack_timber(Vector2(-84,-18),Vector2(82,-18),7)
	var face:=Rect2(-98,-78,196,37)
	draw_texture_rect_region(loft,face,Rect2(454,660,197,35))
	draw_rect(face,Color("#ad623340"))
	draw_rect(face,walnut,false,2)
	draw_line(Vector2(-96,-76),Vector2(97,-76),Color("#e8b562"),2)
	rack_timber(Vector2(-98,-41),Vector2(98,-41),9)
	for x in [-94,91]:
		draw_rect(Rect2(x,-46,4,10),Color("#ca8c45"))
		draw_circle(Vector2(x+2,-42),1.2,Color("#ffe3a4"))
	var ruler:=Rect2(-87,-68,151,12)
	draw_rect(ruler,Color("#f1cf86"));draw_rect(ruler,walnut,false,1.5)
	for i in 31:
		var x:=ruler.position.x+3+i*4.8
		draw_line(Vector2(x,-67),Vector2(x,-60 if i%5==0 else -64),walnut,1)
		if i%10==0:draw_circle(Vector2(x,-60),1.6,Color("#ac492b"))
	# Use a folded swatch from the same rack as the player sees in the room.
	var swatch:=Rect2(58,-76,31,54)
	draw_rect(swatch.grow(1),Color("#412f29"))
	draw_texture_rect_region(loft,swatch,Rect2(583,470,67,96))
	draw_line(Vector2(58,-47),Vector2(89,-47),Color("#d6f4e4ae"),1.6)
	loop()
