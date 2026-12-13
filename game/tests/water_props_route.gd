extends "res://tests/skiff_sail_route.gd"
const Cache:=preload("res://painting_cache.gd")
const PATHS:=["res://assets/towed_bamboo.webp",
	"res://assets/market_bamboo_boat.webp",
	"res://assets/acheng_pole.webp",
	"res://assets/river_skiff_empty.webp",
	"res://assets/skiff_blade.webp",
	"res://assets/paper_lock_door.webp",
	"res://assets/paper_lock_frame.webp",
	"res://assets/paper_lock_screw.webp",
	"res://assets/father_gangway.webp",
	"res://assets/acheng_gangway.webp",
	"res://assets/market_greens_boat.webp",
	"res://assets/ferrier_grip.webp",
	"res://assets/acheng_grip.webp",
	"res://assets/netted_lamp.webp",
	"res://assets/sieve_water.webp",
	"res://assets/river_skiff.webp",
	"res://assets/skiff_passenger.webp",
	"res://assets/skiff_at_oars.webp",
	"res://assets/sail_helm.webp",
	"res://assets/indigo_sail.webp"]
var seen:={}

func load_prop(texture:Texture2D,path:String)->void:
	check(texture!=null and texture.resource_path==path and texture.get_width()>0,"load "+path)
	check(Cache.props.textures.size()<=Cache.props.limit,"bounded prop cache")
	seen[path]=true

func run()->void:
	dest=OS.get_cmdline_user_args()[0];graphics=OS.get_cmdline_user_args().has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("cargo-%d.cfg"%Time.get_ticks_usec())
	spawn()
	var loaded:=0
	var pixels:=0
	for path in PATHS:
		if ResourceLoader.has_cached(path):
			loaded+=1
			var tex:=load(path) as Texture2D
			pixels+=tex.get_width()*tex.get_height()
	check(loaded==0,"the title does not decode waterway props")
	print("TITLE_CARGO ",loaded," rgba_bytes=",pixels*4)
	var rooms:Array=Cache.recent.duplicate()
	load_prop(preload("res://bamboo_inlet.gd").POLES,"res://assets/towed_bamboo.webp")
	load_prop(preload("res://bamboo_inlet.gd").HULL,"res://assets/market_bamboo_boat.webp")
	load_prop(preload("res://bamboo_inlet.gd").CHILD,"res://assets/acheng_pole.webp")
	load_prop(preload("res://skiff_cast_off.gd").HULL,"res://assets/river_skiff_empty.webp")
	load_prop(preload("res://skiff_cast_off.gd").OAR,"res://assets/skiff_blade.webp")
	load_prop(preload("res://market_lock.gd").DOOR,"res://assets/paper_lock_door.webp")
	load_prop(preload("res://market_lock.gd").FRAME,"res://assets/paper_lock_frame.webp")
	load_prop(preload("res://market_lock.gd").VALVE,"res://assets/paper_lock_screw.webp")
	load_prop(preload("res://mill_gangway.gd").OLD_HAND,"res://assets/father_gangway.webp")
	load_prop(preload("res://mill_gangway.gd").YOUNG_HAND,"res://assets/acheng_gangway.webp")
	load_prop(preload("res://mother_walk.gd").GREENS,"res://assets/market_greens_boat.webp")
	load_prop(preload("res://mother_walk.gd").BAMBOO,"res://assets/market_bamboo_boat.webp")
	load_prop(preload("res://net_haul.gd").FERRY_HAND,"res://assets/ferrier_grip.webp")
	load_prop(preload("res://net_haul.gd").NEAR_HAND,"res://assets/acheng_grip.webp")
	load_prop(preload("res://net_haul.gd").TRAY,"res://assets/netted_lamp.webp")
	load_prop(preload("res://paper_current.gd").UNDER_SIEVE,"res://assets/sieve_water.webp")
	load_prop(preload("res://river_skiff.gd").CREW,"res://assets/river_skiff.webp")
	load_prop(preload("res://river_skiff.gd").EMPTY,"res://assets/river_skiff_empty.webp")
	load_prop(preload("res://river_skiff.gd").FATHER,"res://assets/skiff_passenger.webp")
	load_prop(preload("res://skiff_deck.gd").HULL,"res://assets/skiff_at_oars.webp")
	load_prop(preload("res://skiff_deck.gd").BLADE,"res://assets/skiff_blade.webp")
	load_prop(preload("res://skiff_sail.gd").HELM,"res://assets/sail_helm.webp")
	load_prop(preload("res://skiff_sail.gd").CANVAS,"res://assets/indigo_sail.webp")
	check(seen.size()==PATHS.size() and rooms==Cache.recent,"do not compete with room paintings")
	g.set_process(false)
	tap(KEY_ENTER);use("exit");choose_at("boatwoman","借小划子认水路")
	glide(.25)
	await capture("oars")
	paddle_to(g.skiff.BERTHS[1]);tap(KEY_E);choose_at("xiaoman","借一面靛布小帆")
	start_boat();tap(KEY_F);set_wide();click_book(g.skiff.BERTHS[2]);glide(.9)
	check(g.skiff.sail.raised and g.skiff.sail.sheet>76,"take the sail out again on the water")
	await capture("sail")
	g.hush();g.writer.poll(true);await process_frame
	await create_timer(.25).timeout;cleanup();await create_timer(.25).timeout
	print("CARGO ",JSON.stringify({"objects":seen.size(),"errors":failures,"passed":failures.is_empty()}))
	quit(0 if failures.is_empty() else 1)
