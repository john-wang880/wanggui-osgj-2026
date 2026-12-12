extends "res://tests/route.gd"

const Cache:=preload("res://painting_cache.gd")
const Shoe:=preload("res://sandal_mend.gd")
const Cat:=preload("res://cat_greeting.gd")
const Lamp:=preload("res://lamp_fiber.gd")
const Helm:=preload("res://ferry_helm.gd")
const Cloth:=preload("res://travel_bundle.gd")

func run()->void:
	dest=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("props-%d.cfg"%Time.get_ticks_usec())
	spawn()
	var props=Cache.props
	check(props.order.is_empty(),"no close-up props loaded to open the title")
	for name in ["sandal_inner.webp","cat_outstretched_hand.webp","bundle_cloth.webp","homebound_family.webp","swallow_cloth.png"]:
		check(not ResourceLoader.has_cached("res://assets/"+name),"deferred "+name)
	var rooms_before:=Cache.recent.duplicate()
	var first:=Shoe.INSIDE.resource_path
	var gone:WeakRef=weakref(Shoe.INSIDE)
	var held:=Cat.HAND
	check(Lamp.HAND==held and props.order.size()==2,"one hand is shared by several scenes")
	check(Cloth.CLOTH.get_width()>0 and Helm.FAMILY.get_height()>0,"decode cloth and family poses")
	var from_disc:="res://assets/"
	for file in DirAccess.get_files_at(from_disc):
		if not file.ends_with(".webp"):continue
		var path:=from_disc+file
		if path==first or props.textures.has(path):continue
		props.fetch(path)
		check(Cat.HAND==held,"recent use preserves hot art")
		if not props.textures.has(first):break
	check(not props.textures.has(first) and not gone.get_ref(),"free a cold prop")
	check(props.order.size()==props.limit and props.textures.size()==props.limit,"separate bounded working set")
	check(Shoe.INSIDE.resource_path==first,"reopen a cold scene")
	check(Cache.recent==rooms_before and Cache.pending.is_empty(),"no evictions from the room cache")
	g.hush();g.writer.poll(true)
	await create_timer(.25).timeout
	cleanup()
	await create_timer(.25).timeout
	print("PROP_CACHE ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
