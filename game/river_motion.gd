extends "res://mill_art.gd"
func street_bounds() -> Rect2:
	# Other overlays can pan the camera without redrawing the river.
	if g.screen not in ["walk","talk","ford"]:return Rect2(Vector2.ZERO,g.Map.SIZE.street)
	return Rect2(g.cam,Vector2(960,540)/g.zoom_factor).grow(42)

func _draw()->void:
	if g==null:return
	g.bell_cat.draw(self,g)
	if g.room=="street":
		# One shared effects canvas spans the whole river. Cull only bounded
		# props, with space for the overhang of the brush and the easing camera.
		if g.egret_run.active():
			g.umbrella.drops(self,g)
			g.mother_walk.draw_boat(self)
			return
		var view:=street_bounds()
		street_motion(view)
		g.umbrella.drops(self,g)
		if view.intersects(g.garden.PROP):
			shade(g.garden.PROP.get_center()+Vector2(3,23),Vector2(21,8))
			g.garden.street(self,g)
		var pear=g.wayslip.prints.pear
		if view.intersects(pear.RACK):pear.branch(self,g.age)
		g.seeds.street(self,g)
		g.hoop.draw(self,g,view)
		if view.intersects(g.kite.PROP) or g.kite.held(g):g.kite.world(self,g)
		if view.intersects(g.jianzi.PROP):g.jianzi.world_prop(self)
		if g.fish_pen.trail.time>=0.:g.fish_pen.trail.draw(self,g,g.fish_pen)
		g.ford.draw_world(self,g,view)
		if view.intersects(g.testimony.PROP):
			shade(g.testimony.PROP.get_center()+Vector2(3,18),Vector2(15,6))
			draw_texture_rect(g.testimony.POST,g.testimony.PROP,false)
		g.mother_walk.draw_boat(self)
		if g.screen=="arriving":
			var hull:=quay_boat(g.crossing_time)
			boat_at(hull)
			g.Passage.passengers(self,g,hull)
		if g.world.get("rescued",false) and g.notes.has("paper_boat"):paper_skiff(Vector2(534+sin(g.age*.52)*6,713+cos(g.age)*2))
	elif g.room=="mill":
		if g.world.get("market_berthed",false) and not g.world.get("crew",false):g.market_lock.quay_boat(self)
		if g.screen=="crossing":
			var hull:Vector2=g.Passage.DEPART+departure_offset(g.crossing_time)
			boat_at(hull)
			g.Passage.passengers(self,g,hull)
	elif g.room=="marsh":
		g.punt.draw_world(self,g)
		if g.bird_time>0:bird_flight()

func paper_skiff(p:Vector2)->void:
	draw_colored_polygon(PackedVector2Array([p+Vector2(-13,-3),p+Vector2(0,-1),p+Vector2(12,-6),p+Vector2(6,5),p+Vector2(-6,5)]),Color("#f3dc9f"))
	draw_line(p+Vector2(-7,2),p+Vector2(8,-3),Color("#ad996e"),1.5,true)

