extends RefCounted

# A small set of shapes with the same meaning on every bank. Keep the
# coordinates of the map itself available for precise, unnamed marks.
const INK:=Color("#0a2325")
const RICE:=Color("#fff1cd")
const JADE:=Color("#b4f0db")
const GILT:=Color("#ffcb7b")
const RED:=Color("#ffa26f")
const SIGNS:={
	"swatch_table":"flower","dyer":"rack",
	"home":"house","chair":"meal",
	"tea":"cup","kettle":"cup","quay_tea":"cup","bolt":"cup",
	"ferry_board":"boat","quay_bench":"boat","prow":"boat","shed_boat":"boat",
	"lamp":"lamp","lightstand":"lamp",
	"court_loft":"stairs","up_front":"stairs","up_back":"stairs",
	"down_front":"stairs","down_back":"stairs","landing":"stairs"
}

static func radius(id:String,expanded:bool)->float:
	return 9. if expanded and SIGNS.has(id) else 5.

static func emblem(v,point:Vector2,id:String,lit:bool)->void:
	var sign_:String=SIGNS[id]
	var line:=RICE
	match sign_:
		"house","lamp":line=RED
		"cup","boat","rack":line=JADE
		"meal","stairs","flower":line=GILT
	var fill:=INK
	if lit:fill=GILT;line=INK
	v.draw_circle(point+Vector2(0,1.4),9.6,Color("#081c1bb9"),true,-1,true)
	v.draw_circle(point,8.9,fill,true,-1,true)
	v.draw_arc(point,9.,0.,TAU,32,RICE if lit else line,1.3 if lit else .87,true)
	match sign_:
		"flower":
			for i in 5:
				var tip:=point+Vector2.UP.rotated(i*TAU/5.)*3.7
				v.draw_circle(tip,2.15,line,true,-1,true)
			v.draw_circle(point,2.,fill,true,-1,true)
			v.draw_circle(point,1.,line,true,-1,true)
		"rack":
			v.draw_line(point-Vector2(5.7,3.5),point+Vector2(5.7,-3.5),line,1.6,true)
			v.draw_rect(Rect2(point-Vector2(4.,2.),Vector2(3.,7.)),line)
			v.draw_rect(Rect2(point+Vector2(0.,-2.),Vector2(4.,5.)),line)
		"house":
			v.draw_polyline(PackedVector2Array([point+Vector2(-5,0),point+Vector2(0,-4.4),point+Vector2(5,0)]),line,1.65,true)
			v.draw_rect(Rect2(point+Vector2(-3.2,0),Vector2(6.4,4.4)),line)
			v.draw_rect(Rect2(point+Vector2(-1,1.6),Vector2(2.,3.)),fill)
		"meal","cup":
			v.draw_colored_polygon(PackedVector2Array([point+Vector2(-5,-1),point+Vector2(5,-1),point+Vector2(2,3),point+Vector2(-2,3)]),line)
			v.draw_line(point+Vector2(-3,4.2),point+Vector2(3,4.2),line,1.,true)
			if sign_=="cup":
				for x in [-1.8,1.6]:
					v.draw_polyline(PackedVector2Array([point+Vector2(x,-2.5),point+Vector2(x-.7,-4),point+Vector2(x+.4,-5.5)]),line,1.15,true)
			else:v.draw_arc(point-Vector2(0,.7),3.2,PI,TAU,14,line,2.,true)
		"boat":
			v.draw_colored_polygon(PackedVector2Array([point+Vector2(-5.5,1.8),point+Vector2(5.5,1.8),point+Vector2(2.6,4.2),point+Vector2(-2.6,4.2)]),line)
			v.draw_colored_polygon(PackedVector2Array([point+Vector2(-1,-5),point+Vector2(4.4,.4),point+Vector2(-1,.4)]),line)
			v.draw_line(point-Vector2(2.6,0),point-Vector2(2.6,4.6),line,1.,true)
		"lamp":
			v.draw_circle(point,4.,line,true,-1,true)
			for y in [-5.,5.]:v.draw_line(point+Vector2(-2,y),point+Vector2(2,y),line,1.5,true)
			v.draw_line(point-Vector2(0,2),point+Vector2(0,2),fill,1.3,true)
		"stairs":
			var steps:=PackedVector2Array()
			for i in 3:
				steps.append(point+Vector2(-4.5+i*3,4.-3*i))
				steps.append(point+Vector2(-4.5+i*3,1.-3*i))
			steps.append(point+Vector2(4.5,-5))
			v.draw_polyline(steps,line,1.8,true)
