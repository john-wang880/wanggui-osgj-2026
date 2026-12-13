extends "res://tests/wayside_seal_route.gd"

const Cache:=preload("res://painting_cache.gd")
const PATHS:=[
	"moon_hare.svg","egret_flags.svg","sieve_lift.webp","umbrella_open.webp",
	"window_wave.webp","washed_willow.svg","bronze_kettle.webp","bridge_notice_board.webp",
	"eaves_balsam.webp","carp_bookmark.svg","letter_father_hand.webp","letter_mother_hand.webp",
	"tofu_golden_face.webp","witness_post.webp","ivory_duck.webp","balsam_split.webp"
]

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dest=args[0];graphics=args.has("graphics")
	DirAccess.make_dir_recursive_absolute(dest)
	chapter_file=dest.path_join("first-use-%d.cfg"%Time.get_ticks_usec())
	spawn();g.set_process(false);g._process(.03)
	await frame("title")
	for name in PATHS:
		check(not ResourceLoader.has_cached("res://assets/"+name),"not needed for the title: "+name)
	tap(KEY_ENTER);settle()
	check(not g.dusk_lamp.visible,"no title art over the first room")
	await frame("home")
	var cloth:Texture2D=g.home_window.KERCHIEF
	check(cloth==g.mother_walk.CLOTH and cloth==g.sill_net.CLOTH,"share the kerchief across the rooms")
	var weave:Texture2D=preload("res://tea_moon_art.gd").WEAVE
	check(weave==preload("res://paper_current.gd").DRY_SIEVE and weave==g.rail_sieve.BASKET,"one sieve in all three close-ups")
	var cold:WeakRef=weakref(preload("res://tea_moon_art.gd").HARE)
	check(cold.get_ref()!=null,"retain a recently used prop")
	for file in PATHS.slice(1):Cache.props.fetch("res://assets/"+file)
	Cache.props.fetch("res://assets/route_paper.webp")
	check(not cold.get_ref() and Cache.props.textures.size()==Cache.props.limit,"release the oldest prop")
	check(preload("res://tea_moon_art.gd").HARE.get_width()>0,"recover a cold illustration")
	use("exit");settle()
	await frame("street")
	g.hush();g.writer.poll(true);await create_timer(.25).timeout
	cleanup();await create_timer(.25).timeout
	print("PROP_OPEN ",JSON.stringify({"passed":failures.is_empty(),"errors":failures}))
	quit(0 if failures.is_empty() else 1)
