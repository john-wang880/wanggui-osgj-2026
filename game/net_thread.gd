extends RefCounted

# The point of the shuttle is the cursor. Between two motion events catch
# the first eligible knot, even when a low frame rate skips over its centre.
const RADIUS := 24.
var at := Vector2.INF
var sewing := false
var winding := false
var start_x := 0.
var start_pull := 0

func release() -> void:
	sewing=false
	winding=false
	at=Vector2.INF

func eligible(m,i:int) -> bool:
	if i in m.stitches or m.stitches.size()>=3:return false
	return (m.stitches.size()!=1)==(i in [0,4])

func pass_over(g,m,a:Vector2,b:Vector2) -> void:
	if a.is_equal_approx(b):return
	if m.stitches.size()==3:
		var end:Vector2=m.node(m.CELLS[m.stitches.back()])
		m.pull(g,roundi((b.distance_to(end)-32.)/24.))
		return
	if m.stitches.size()==2 and b.distance_to(m.node(m.CELLS[m.stitches[0]]))<RADIUS:
		m.undo(g)
		return
	var nearest:=-1
	var distance:=INF
	for i in m.CELLS.size():
		if not eligible(m,i):continue
		var knot:Vector2=m.node(m.CELLS[i])
		var contact:=Geometry2D.get_closest_point_to_segment(knot,a,b)
		if knot.distance_to(contact)<RADIUS and a.distance_squared_to(contact)<distance:
			nearest=i
			distance=a.distance_squared_to(contact)
	if nearest!=-1:m.thread(g,nearest)

func pointer(g,m,e:InputEventMouse,p:Vector2) -> void:
	var previous:=at
	at=p
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
		if e.button_index==MOUSE_BUTTON_RIGHT:release()
		return
	if e is InputEventMouseMotion or not e.pressed:
		if winding:m.pull(g,start_pull+roundi((p.x-start_x)/17.))
		elif sewing:pass_over(g,m,previous,p)
		if e is InputEventMouseButton:
			sewing=false
			winding=false
		return
	sewing=false
	winding=false
	if m.EXIT.has_point(p):m.leave(g);return
	if m.TIE.has_point(p):m.cinch(g);return
	if g.notes.has("mended_net"):return
	if m.UNDO.has_point(p):m.undo(g);return
	if m.shuttle_box().grow(14).has_point(p):
		m.hint=""
		if m.stitches.size()==3:
			winding=true
			start_x=p.x
			start_pull=m.tension
		else:sewing=true
		return
	if m.stitches.size()==3:return
	for i in m.CELLS.size():
		if m.node(m.CELLS[i]).distance_to(p)>=31:continue
		if m.stitches.is_empty() or m.stitches.back()!=i:m.thread(g,i)
		sewing=not m.stitches.is_empty() and m.stitches.back()==i
		return
