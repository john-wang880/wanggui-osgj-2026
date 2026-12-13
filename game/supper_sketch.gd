extends RefCounted

# A margin drawing on the home question. The table is inked in three
# passes, each leaving the same empty seat to its left.
const AREA:=Rect2(379,224,410,150)
const INK:=Color("#503d2ed9")
const LIGHT:=Color("#74533373")
const SILT:=Color("#7851343a")
const RICE:=Color("#e9d3ab")
const JADE:=Color("#395d55e5")
const RED:=Color("#96422fd1")

static func stroke(v,points:Array,tint:=INK,width:=1.)->void:
	var path:=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	v.draw_polyline(path,tint,width,true)

static func wash(v,points:Array,tint:=SILT)->void:
	var path:=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	v.draw_colored_polygon(path,tint)

static func leg(v,x:int,y:int,height:int,slant:=0)->void:
	var foot:=x+slant
	var end:=y+height
	wash(v,[x,y,x+8,y,foot+6,end,foot,end+1])
	stroke(v,[x,y,foot,end+1,foot+6,end, x+8,y],INK,1.4)
	stroke(v,[x+5,y,foot+3,end],LIGHT,1.3)
	for i in 4:
		stroke(v,[foot+2,end-2*i-3,foot+6,end-2*i-5],LIGHT,.8)

static func chair(v)->void:
	for i in 10:
		stroke(v,[21+i*6,133+i%3,74+i*5,127-i*.4],SILT,2.)
	leg(v,94,91,33,3)
	leg(v,44,95,30,-4)
	leg(v,84,100,39,1)
	leg(v,34,101,31,-5)
	stroke(v,[38,116,83,121,95,113,85,125,36,119],LIGHT)
	wash(v,[29,95,46,86,106,91,90,102],RICE)
	wash(v,[29,95,90,102,105,91,105,97,90,108,29,101])
	stroke(v,[29,95,46,86,106,91,90,102,29,95,29,101,90,108,105,97,106,91],INK,1.4)
	stroke(v,[43,94,68,96,76,95,96,97],LIGHT)
	stroke(v,[48,89,88,93],LIGHT)
	for i in 3:stroke(v,[67+3*i,100,71+3*i,103],INK,.9)

static func window(v)->void:
	wash(v,[4,48,88,48,228,120,157,126],Color("#ffecb752"))
	for i in 5:
		var x:=i*18+11
		stroke(v,[x,6,x+1,47],LIGHT,1.6)
		stroke(v,[x+3,7,x+3,46],SILT)
		stroke(v,[x,15,x+4,19,x+4,30,x,34],SILT)
	for y in [14,34,46,50]:stroke(v,[6,y,61,y+.7,97,y],LIGHT,1.2)
	for i in 5:stroke(v,[8+i*16,51,74+i*18,82],SILT,1.)

static func dish(v)->void:
	for i in 7:
		stroke(v,[193+i*4,69+i*.36,237+i*2,68+i*.68],SILT,.85)
	var clay:=[175,44,240,44,232,60,219,66,218,69,194,69,194,65,182,59]
	wash(v,clay,RICE)
	wash(v,clay,Color("#77918959"))
	for i in 11:
		stroke(v,[214+i*1.8,64-i*.6,226+i,51-i*.22],Color(JADE,.36),.8)
	stroke(v,[175,44,180,55,187,62,194,65,194,69,218,69,219,66,229,62,236,53,240,44],JADE,1.6)
	stroke(v,[194,65,203,66,220,65],JADE)
	for i in 2:
		var lip:=PackedVector2Array()
		for n in 45:
			var p:=Vector2.from_angle(n*TAU/44.)
			lip.append(Vector2(207.5,44)+p*Vector2(32.-i*5.,6.-i*2.))
		if i==0:v.draw_colored_polygon(lip,Color("#e9d9bb"))
		v.draw_polyline(lip,JADE,1.2-i*.48,true)
	for i in 5:
		var x:=189+i*9
		stroke(v,[x-3,54,x,57+i%2,x+3,54],JADE,1.)
	stroke(v,[179,47,181,51,185,50,185,46],RED,1.7)

static func draw(v,level:int)->void:
	v.draw_set_transform(AREA.position)
	if level>=2:window(v)
	chair(v)
	for i in 26:
		var x:=98.+i*8.1
		var y:=137.-sin(i*.12)*14.+sin(i*2.8)*2.
		stroke(v,[x,y,x+28,y-4,x+49,y-4,x+62,y-7],SILT,.8+(i%4)*.35)
	leg(v,149,94,39,-1)
	leg(v,338,92,40,2)
	leg(v,299,102,43,1)
	wash(v,[117,81,174,54,368,61,323,94],RICE)
	wash(v,[117,81,323,94,368,61,368,70,323,103,117,90])
	stroke(v,[117,81,174,54,367,61,323,94,117,81,117,90,323,103,367,70,367,61],INK,1.55)
	stroke(v,[121,89,323,101,323,95],LIGHT,1.5)
	stroke(v,[155,92,157,113,169,101,181,95],LIGHT)
	stroke(v,[280,101,292,107,299,123],LIGHT)
	for i in 18:
		var x:=123+i*10
		stroke(v,[x,88+i*.63,x+6,84+i*.63],LIGHT,.7)
	for i in 5:
		var x:=156+i*29
		stroke(v,[x,80+i, x+31,79+i,x+44,80+i],SILT)
	for i in 6:
		stroke(v,[321+i*4,96-i*3,325+i*4,99-i*3],LIGHT,.9)
	dish(v)
	if level>=2:
		for i in 2:
			stroke(v,[250+i*7,80,296+i*6,64],LIGHT,1.6)
			stroke(v,[248+i*7,79,293+i*6,63],RED,1.75)
	if level==3:
		wash(v,[172,72,210,71,220,78,174,78],Color("#f9e7bb"))
		stroke(v,[172,72,211,71,221,78,172,79,172,72],LIGHT)
		stroke(v,[200,74,204,74,204,77,200,77,200,74],RED,1.3)
	v.draw_set_transform(Vector2.ZERO)
