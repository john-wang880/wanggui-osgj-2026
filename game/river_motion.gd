extends "res://mill_art.gd"
func _draw()->void:
	if g==null:return
	g.bell_cat.draw(self,g)
	if g.room=="street":
		street_motion()
		g.umbrella.drops(self,g)
		g.garden.street(self,g);g.seeds.street(self,g)
		g.hoop.draw(self,g);g.kite.world(self,g);g.jianzi.world_prop(self)
		draw_texture_rect(g.testimony.POST,g.testimony.PROP,false)
		g.ford.draw_world(self,g)
		g.mother_walk.draw_boat(self)
		if g.screen=="arriving":boat_at(quay_boat(g.crossing_time))
		if g.world.get("rescued",false) and g.notes.has("paper_boat"):paper_skiff(Vector2(534+sin(g.age*.52)*6,713+cos(g.age)*2))
	elif g.room=="mill":
		if g.world.get("market_berthed",false) and not g.world.get("crew",false):g.market_lock.quay_boat(self)
		if g.screen=="crossing":boat_at(Vector2(1286,750)+departure_offset(g.crossing_time))
	elif g.room=="marsh":
		g.punt.draw_world(self,g)
		if g.bird_time>0:bird_flight()

func paper_skiff(p:Vector2)->void:
	draw_colored_polygon(PackedVector2Array([p+Vector2(-13,-3),p+Vector2(0,-1),p+Vector2(12,-6),p+Vector2(6,5),p+Vector2(-6,5)]),Color("#f3dc9f"))
	draw_line(p+Vector2(-7,2),p+Vector2(8,-3),Color("#ad996e"),1.5,true)

