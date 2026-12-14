extends RefCounted
const Excursion=preload("res://excursion.gd")
const ID="wanggui.short.v3"
const START={"hook":false,"lamp":false,"identified":false,"wick":false,"lit":false,"rag":false,"drift":"none","gate_open":false,"shortcut":false}
const ITEMS={"piling_lines":"沈娘的两段缆绳","kite":"桥头的纸燕","umbrella":"桂花油纸伞","whistle":"爹削的竹哨","hands":"空手","hook":"长钩","lamp":"木托旧灯","float":"红布木浮","bell":"小铜铃","shuttle":"朱线网梭","carp":"盛银鲫的鱼篓"}
const JOURNAL={
	"warm_cuff":"我坐在娘跟前，把袖口挪到炭盆边。外边先褪了水色，翻过来，贴腕的针脚也干了。",
	"warm_palms":"我把方才烘暖的指尖贴上娘的手。她把我的手拢在手心，说家里添了只小火炉。",
	"bamboo_inlet":"我在竹行船头帮着撑篙。船头过了茶铺的木埠，竹梢还得绕过石尖。把它们顺着岸带直，才在红布下搭住缆绳。",
	"scarf_berth":"我把娘的红巾高高挥出一个来回。船工横住桨以后，我才把手往低阶一带，他沿着我指的岸靠了过来。",
	"lamp_pattern":"擦灯布和剪子下面压着一张旧薄纸。上回替爹补灯，我把铜皮外沿和锤子滑出的弯痕都描下来了。",
	"lamp_pattern_fit":"把纸样转到同一个方向，铜片的瘪角和那道偏向一侧的月牙都叠在描线里。这盏灯是我修过的。",
	"pear_fold":"我在桥这头放了三朵，爹从那头捧回三朵。两朵湿透了。还有一朵，花心那撮黄粉，一点也没湿。",
	"singing_stones":"我沿着水光一路踩下去。脚底下，一声比一声高。小时候爹给我补鞋，敲到最后三下，我总要抢着把另一只也脱下来。",
	"float_sketch_begin":"在北渠松开红布木片，我把手里的样子画下来。这一趟要是再见到它，就接着记。",
	"float_sketch_filed":"从北渠到西渡，我把同一趟木浮沿途所见排成一页，夹回了手记。",
	"table_echo":"壶盖是铜环，倒一碗水就是石嘴。拿筷子敲了两下，娘一下就听出了柳桥。她说爹以前也这么哄我吃饭。",
	"rail_song":"铜环打在桩上，水从孔里淌出来，木头又紧紧敲了两下。闭上眼睛，柳桥从这头一直响到那头。",
	"rail_pair":"我的手沿柳桥石栏挪到东头才停下。桩旁一声紧接一声，两下都从同一处传来。",
	"skip_paper_gate":"我在西渡朝小纸船旁边掷石。水纹轻轻撞上纸舷，一圈一圈把它送进了两面红旗。",
	"duck_ferrier":"沈娘把白头鸭放在我旁边。她先把鸭头拨向布条，再让水把它送过去。我也把自己的枣木鸭送进了埠口。",
	"duck_ferrier_win":"沈娘还在拨最后那一竿，我的枣木鸭先碰到了埠边。",
	"duck_pair":"西渡的水上，一只是枣木身子，一只是白头翘尾。两只木鸭各走各的水路，过了红门、蓝门，都靠进同一个小埠口。",
	"paired_haul":"绳肚先直起来，手上才觉得有分量。沈娘管着对面，我顺平托底，再和她一把把这盏灯提上了岸。",
	"sill_net_catch":"我在窗前把红帕压向水面。沈娘把竹圈沉在洄水里，等木托漫过网心。我扬手，她就兜住了。提缆还在西渡低阶。",
	"hemp_fitted":"手里的断绳翻到磨亮的一面，绳尾斜贴着纸坊断钩内侧。那道窄亮槽正好吃住被磨平的麻纤维。",
	"fiber_witness":"沈娘把平的那一边朝外翻。绳能磨亮，搭过绳的硬边多半也会留下一条同宽的亮槽。",
	"sill_study_witness":"在自家窗前描下的一角西渡，我带到了沈娘的岸桩上。我亲手指给她看，画里那道木边属于托灯的小架。",
	"ring_answer":"娘牵红线，我牵金线。她拨一下，我答两下。隔着门板听，和从前船篷上的那场雨一模一样。",
	"swallow_on_ring":"我把缝好的布燕系在家门上。在门里扯扯线，门外的铜环就轻轻响了一声。",
	"door_left_ajar":"木楔是我放的。我先用肩抵着门，等风把门推到薄头上，家里就给爹留了一道光。",
	"swallow_welcome":"爹掌心里有道旧茧。布燕的线挂在上面，他一根根解开，又把结捏了捏。",
	"held_door":"我把门环往怀里带，爹在门外踩了两下石板。木头上又响了两声，我才松手。",
	"door_came_home":"爹扶着门框回来了。一低头，就看见我出门前给他留的那道缝。",
	"duck_gates":"我从红布和蓝布之间把木鸭送到了埠口。水自己往前送，我只须从侧面拨它。",
	"bowl_by_window":"我找到爹常用的那圈碗印，把青碗的锔钉转向窗，给他的筷子空出右手边。",
	"tofu_fried":"从周伯船头带回家的八两豆腐，在自家的铁锅里煎成了三片。火候和铲子落过的印子，都留在那只青盘里。",
	"tofu_weighed":"周伯案上的一斤豆腐，我用棉线分成块。把砣推到红线，添减到一杆平，领回了八两。",
	"tofu_home":"我把自己称的豆腐递给娘。荷叶裹住了水汽，小包搁在家中灶边，还带着豆香。",
	"tofu_ferry_in":"周伯看着我手上的岸灯绕过两处浅石。他的豆腐船系在西渡的埠桩上了。",
	"tofu_boat_witness":"卖豆腐的周伯亲眼见过：低阶外有道回水，枝桠里拦着一只托灯的木架。他没看见爹。",
	"west_pen_stock":"把篓口放低，银鲫自己从篓里滑了出去。它就住在西渡低阶旁的活水鱼围里。",
	"west_pen_feed":"撒下几粒米，银鲫转过身，游过来轻轻啄走。它游到浅处，我看清了背脊的颜色。",
	"west_pen_river":"我掀起竹网门，把鱼引到网外的米粒边。尾巴亮了一下，银鲫回了河。",
	"scoop_notice":"茶伯从西渡往茶铺挑茶，临到对岸，筐左边碰了石柱。他丢的竹茶则上缠着三圈蓝线。",
	"scoop_find":"我把石缝里蓝线缠柄的竹物侧过来，顺着薄边抽出来。竹口有一小缺，内面一股炒青香。",
	"scoop_home":"茶伯认出竹口那一小缺，把茶则放回炒青罐旁。一平则抵两撮，下回冲茶我也用得着。",
	"piling_lines_fit":"我把两段绳从左到右抿过空桩，绕到另一头用力一拉。上槽咬得住细绳，粗缆搁在下槽里才不滚。",
	"piling_lines_owner":"我把试过的两道缆槽拿去问沈娘。上面是她小划子的细绳，下面才是爹的粗缆。",
	"fold_ferry_word":"我把娘那句「西渡还有客」指给沈娘看。她说约船条撕成两半，一半跟订船人走，一半留在柜里。要认那趟船，得把两半放在一处。",
	"cat_hopper_shelf":"我把草编的蚱蜢抖低。橘子扑到架沿用白爪按住它。我放松细线，它才把草蚱蜢拨开，伸爪去试矮凳。",
	"cat_hopper_mat":"橘子蹲在席上，盯着我手里的草梢。扑住草蚱蜢以后，它把玩具又往我的脚边拨了拨。",
	"sandal_lesson":"娘按住鞋，我把跟绳穿过四个旧眼。里外翻了三回，鞋底两道横线贴得平平的，手上一收就牢了。",
	"sandal_father":"爹的左草鞋就是门槛上那种横绳跟。我循着四个旧眼把绳子重新穿紧。他踩了踩地，鞋跟终于跟着他一起抬起来。",
	"heel_walk_west":"我从岔路一直跟到西渡空桩，三处印子都和门槛那只左鞋相合。两道横绳留在跟上，右角缺了一块。",
	"heel_walk_bridge":"往柳桥的一行也有草席纹，鞋跟却是齐整的。桥头与桥上的两枚都不是我从家门带出来那只。",
	"tea_window_shaving":"从茶伯的纸窗向外瞧，我认出一片卷边刨花。它在石嘴下翻身，从桥东钻入阴影，又从西边漂出来。",
	"tea_window_float":"站在临桥的茶窗前，我先在石嘴认出自己系的红布，推开另一边窗扇，又在桥西认出了同一个结。",
	"window_pact":"我在茶柜的木梆上敲了三下，间隔是我自己定的。茶伯照样敲了一遍。说好从桥脚听见这三下，他就用盏盖来应。",
	"window_answer":"我在柳桥脚的露水桩上敲完三下，窗里传来一声碰盏。桥下本来的两声木响还在。",
	"window_heard":"茶伯把我在桥脚敲的三下说了出来，长短也合得上。他的窗确实收得到桥下的声响。至于昨晚，听见声音的人并没有看见是谁。",
	"shuttle_duet":"我把门前的花毽踢给娘。她挪开两步，脚一挑，铜钱就从她那一头飞回来。我赶上去，把这一脚也接住了。",
	"shuttle_ring":"娘把鸡毛扎在穿孔的铜钱上，绑成花毽。我追着它的影子一路踢过去，红羽毛正倒在门前的粉圈里。",
	"vat_made":"两手托着帘子入水。换方向荡，浆才薄薄铺匀，平着提起来让水沥尽。湿纸一寸寸留在蓝毡上，帘里那尾鱼也跟着进了纸。",
	"vat_ferrier":"我把自己抄的纸送给沈娘。她举到光下看了一眼，说裁候船条时要顺着帘纹下刀。",
	"vat_boat":"这尾鱼是我从浆里荡出来的。豆子把纸折成小船时，我才想起它最早只贴在竹帘上。",
	"ticket_fibre":"渡条举到亮处，斜持着看，纸里的细丝分成两叉，像一截鱼尾。那道纹和纸上的朱印不一样。",
	"ticket_stock":"沈娘说，旧纸坊从抄好的纸边裁出这一摞渡条。同一张帘抄出来的纸，迎光时都能见到细丝里的一尾鱼。",
	"rice_packed":"从笼里取一捧热米，横着铺在叶子上，左右向里一折。我自己包的粢饭，揣在身上还暖。",
	"returned_bite":"饭桌上，我把自己的碗往前托了一托。爹娘递来的菜正好落进碗里。",
	"rice_torn":"我沿着自己捏的地方把糯米丝掰开。馅还在我裹进去的那头。一份递出去，另一份用荷叶折好。",
	"rice_two_people":"同一团粢饭分成两份，最后落到了两个人手上。",
	"rice_shared":"把自己包的粢饭送到手上。对方咬开荷叶的那一头，我才晓得送吃的是要看人怎么吃。",
	"kite_flower":"我学娘那样，侧过身子，避开一根木棂。纸燕飞得那么高，肚子上的小花还是看得清。怪不得娘一眼就认出了我。",
	"kite_willow":"收线时，纸燕的红尾上挂着一片柳叶。我把它夹在这儿。往后翻到这一页，还能听见风。",
	"kite_span":"我迎着桥上的东风跑，等线绷直才松线轴。娘糊的纸燕扬起两根红尾巴，飞到了后窗能看见的柳梢上头。",
	"skip_three":"水面上有三只拴铃的木浮。我把薄石片掷出去，头一只刚响，后两只就一前一后地接上了。",
	"skipping_arch":"我从柳桥西岸挑了一片青石，贴着水掷出去。石片沿一道道水圈弹进上游的拱洞，最后那声在石壁间转了回来。",
	"ferry_guest_names":"程素认出自己托沈娘留的渡条。豆子踮脚在柜上放过两枚船钱，一枚替娘，一枚替自己。纸上的二客如今都有了名字。",
	"ferry_guest_stub":"爹从袖里掏出的半张渡条留在饭桌边。上头有西渡的字，红印从中间断了。",
	"ferry_guest_pair":"沈娘存根的毛边同桌角半张渡条严丝合缝。上面记着西渡候船二客。约过船的人数有了，谁上了船还说不准。",
	"balsam_seedcloth":"荚皮弹开，里面的籽四下飞。我把小小的花籽裹在蓝花手帕里。",
	"knot_by_home":"娘找出一截旧红布。我把它系在家门前的碎瓦上，谁经过都能看见。爹可别再踩着了。",
	"lid_by_tea":"茶伯给我一只旧盖子。往石缝旁一搁，早上扫地的竹帚就知道该拐弯了。",
	"rain_by_home":"包粢饭的荷叶还留着。我把上头的雨拢成一滴，偏一偏手，水流进了门前的碎瓦底下。",
	"rain_by_tea":"茶铺前那粒籽也喝上了雨水。得跟茶伯说一声，明早扫门前的落花，别扫走了这片瓦。",
	"balsam_by_home":"我在家门边铺石间的松土里留下一粒籽，用一片碎瓦做了记号。",
	"balsam_by_tea":"我从家门一路带来一粒凤仙籽，把它种在茶铺门前有日光的石缝里。",
	"balsam_eaves":"我把两截竹槽挪到一块儿，檐水穿过竹节，一滴滴落进门边凤仙的根土。",
	"piling_hemp":"揭起拓片，宽印里粘着一小绺麻。我顺着纹路抽出来，麻股里还捻着一根细红丝。",
	"piling_twist":"沈娘说，捻进红丝是爹认自家粗缆的记号。木桩上留下的麻，能认船，认不出离岸的时辰。",
	"piling_print":"薄纸贴在空桩上。用炭从一边擦到另一边，上下留下两道白印。下面那道宽得多。",
	"piling_reader":"沈娘说，她用细绳拴小划子，留下上头的窄印。爹的船使粗缆，常在下头那道宽印里系稳。",
	"dry_tea_note":"檐水落在石板上，茶伯接过字条时，「桂花」两个字还清楚。",
	"osmanthus_home":"我把茶伯包的桂花带回娘身边。她说要在热饭里留一撮，叫一家人都尝得到。",
	"gate_fish":"格门的横木抬起后，灯下显出一条炭笔小鱼，尾巴旁多了个点。",
	"gate_fish_child":"豆子说画尾巴时炭头断了。画在格门上的小鱼，是他小时候留下的。",
	"tea_at_counter":"茶伯端起我冲的半盏清茶，说爹也总留一边碗沿给他端。",
	"witness_west":"娘看爹出门，沈娘见西渡空桩。先摸摸他惯常系缆的地方。",
	"witness_east":"茶伯听见响声，只看见水口的刨花。可以顺着刨花查水路。",
	"bare_piling":"我摸到西渡桩上的两道旧缆槽，桩上确实没有系船的绳。",
	"caught_mothers_hoop":"娘弯腰把圈接住，又往我这儿推。我赶上去，接住了她手里的红线头。",
	"rolled_bridge":"我追着红线头，把铁环从一道粉线推到了柳桥另一头。",
	"tea_together":"娘跟我进了桥东茶铺。一碗刚泡的茶，分成了两盏。",
	"tea_for_mother":"我从茶铺带回一碗盖好的热茶，亲手递给娘。",
	"tea_for_ferrier":"我把亲手冲的茶递给沈娘，等她收了缆再喝。",
	"ran_with_egret":"我抄过柳桥，赶在白鹭前头跑回了家。门口的网晃了一下，原来它把半边翅膀收进了屋檐。",
	"moon_hare":"茶铺炉子上挂着一只小圆筛。把筛子倒过来，白瓷珠会顺着三道竹弯掉进兔子怀里。兔子背上有道浅浅的牙印。",
	"wooden_carp":"娘把谜写在路笺背面。晾网架下，爹削的小鱼还挂在红绳上，肚皮上有个浅浅的「澄」。我把它系到了手记旁。",
	"walked_west_slip":"我认出了门上垂着的渔网、白花下的一对瓮，还有西渡石岸系着的乌篷。",
	"walked_tea_slip":"数过柳桥的四根石柱，绕到大壶的布篷下，再往里，便瞧见了茶伯的炉火。",
	"four_slabs":"我踩着老鞋印，娘牵着我的手。一、二、三、四。她说，我小时候数到这里就肯松手了。这一回我们还牵着。",
	"hand_bridge":"小的时候爹牵我数桥板，今天我牵娘上桥，她又提起这件事。",
	"hand_to_ferry":"这回是我领娘下到西渡低阶。娘把手松开，我们一起看河上过来的船。",
	"whistle_father":"我吹一低一高，旧纸坊有人从另一头应了一高一低。那是我家里约好的哨声。",
	"map_lamp_thread":"娘记得爹要去西渡，补过的旧灯也从西渡捞起来。灯到过那里，后面的路还得再问。",
	"map_sound_thread":"茶伯隔墙听见两下，我在桥边按住木片，两响就停了。这条线连的是水拍桩的声音。",
	"old_ford":"西渡的桥脚露出了旧墩石。竹排荡到两端时，各能送我到另一块石面，我踩着它过了水街。",
	"river_post_dye":"我在三岔水招手叫住河邮，靠到绿篷旁边接了布包。小满打开来，把一只白鹭夹在南市的晾布杆上。",
	"bundle_gift":"我把家里的蓝花布在爹面前重新摊开。走了这么远，布结里装的东西终于递进了他的手心。",
	"caltrop_quay":"我把娘留的红菱分进两只箩，自己挑到了西渡。转过巷口时，才知道要顺着担绳的晃动慢一慢步子。",
	"cat_hand":"我把手伸到橘子跟前，等它闻够了才贴近。它眯起眼，呼噜声顺着我的指节传过来。",
	"bell_kitten":"我把铜铃摇给橘子听，带它穿过网棚小门。染坊布下一只灰猫探出头来，等我退开才肯坐到它身边。",
	"letter_print":"我挑木印蘸了颜色，在纸坊印下一封平安信。爹把名字写在我的印子旁。",
	"letter_home":"我把带爹落款的画信摊在家里，娘仔细看了我印的花样。",
	"market_lock":"阿婆载我到纸坊水口。打开小水口，等菜船和石壁白痕齐高，闸绳就收得动了。",
	"greens_boat":"菜船阿婆从纸坊水口下来。她说晒纸墙前漂着一道碎纸丝，小划子能进去。",
	"bamboo_boat":"竹行船工送竹经过茶铺后窗，看见内埠停着一条青边篷船。隔着篷，看不见乘船的人。",
	"ferry_helm":"苇尖和残桥往身后退。我把一船人慢慢送到西渡的红灯下，放平了手里的桨。",
	"steamed_carp":"西渡钓来的银鲫上了竹笼。等汽细下来，揭盖，连同葱姜一块端到家里的桌边。",
	"quay_carp":"漂尖先点了两下，接着整个沉了。鱼挣的时候松些线，一尾银鲫便慢慢游到了脚边。",
	"rice_saved":"门缝里灌风。我把青碗从矮凳上端回来，扣在爹平日坐的那一边。",
	"court_cloth":"我托着布耳走到墙钩旁。挂好了，水顺着墙根滴，没有一角蹭到泥。",
	"court_basket":"两只空筐在檐下套成一摞，染缸前面腾出来了。小满还能照常晾布。",
	"hook_join":"从里向外划过铁环，两道白印正贴着钩尖的两侧。是我刚才拖灯上来时划的。",
	"today_trace":"沈娘叫我想想，哪一道痕是捞起灯前就有的。托角的半截麻绳早就断了，得把它翻过来，两面都摸一摸。",
	"tray_scratch":"提起木托，铁环里侧有两道银白的印子。刚才借来的长钩，钩尖是什么样的？",
	"tray_thread":"木托底下垂着一小截红线，捻成两股。沈娘刚才收网的时候，网边也闪过一星红。",
	"pole_relay":"我握的是红结。换手那会儿，娘从后头托住了竿，灯没漂回去。再抓住金结，一口气就到了岸边。",
	"dock_hook":"拨开压住木托的横枝，把长钩扣进木板侧环。我从低阶拖回了那盏直立的旧灯。",
	"dock_scoop":"我用竹竿把木托送进兜网，沈娘收住上头的缆。我们把旧灯连同木托一起提了上来。",
	"sail_reeds":"帆一鼓，水上的芦花扑起来，一簇，两簇，三簇。落在我袖子上的那点白，吹了好几回都没舍得吹掉。",
	"cup_mended":"三个铜钉把青瓷锔成了一只盏。茶伯从衣袋里摸出一枚铜钱，垫住了茶盘的短腿。他松开小指，轻轻按了一下。",
	"cup_together":"两片断口隔了十来年，还认得彼此。我把盏捧起来，一线日光从缝里漏下，刚好盛在掌心。",
	"cup_mate":"茶伯抽出垫在短腿下的青瓷，让我按一按茶盘。咯哒，咯哒。我一松手，他赶忙用小指头垫住了。",
	"moon_cup":"顺着旧罗盘背面的诗，我在三岔水捞起半只青瓷盏。把它攥在手里，盏底那颗星就落在掌心。",
	"skiff_tack":"来时风推着我的背。回去它还朝这边吹，我把船头偏一偏，让它推左肩，再推右肩。桨一直搁在脚边。",
	"skiff_swallow":"我从染坊收起双桨，让靛布一路吃风，到了白芦花底下。小满听完，拿白线在帆面补了一只小燕。",
	"shed_line":"把网的下纲挽到池边，露出来的临水长板从西渡通向南市。上面那条石路也能绕过船池。",
	"thread_join":"新线绕过结心，两头都打了小结。木托下那截也是两股，连捻的方向都一样。是我和沈娘提灯时蹭上的吗？",
	"shed_patch":"沈娘的旧网里有两截细红线。捻过才看清，原来是拿一段新线，把已经断过的旧网眼接了起来。",
	"loft_view":"小满的布架就在窗下。隔着楼上的窗格，也能认出两根杆上各挂着什么。",
	"paired_thread":"我从这头穿金线，娘从那头牵红线。碰到正中的白花，她把线头藏在了花心里。",
	"cloth_swatch":"同一块靛布有深浅两面。线头留在缝边凸起的一面。",
	"cloth_layers":"前杆夹着浅纱，后杆挂着花布。侧过身能看见两层之间的空隙。",
	"cloth_vine":"翻正花布，挪开前杆的纱，两只燕子下面的白花枝原是连在一起的。",
	"two_knocks":"笃，笃。水声里总是前后两下，停一会儿才又响起。",
	"paper_channel":"三岔水里的碎纸丝从芦花前的小汊口漂出来。我逆水绕过心滩，划到了纸坊晾纸架下的木梯。",
	"heel_tracing":"门槛里有一枚鞋印。我用薄纸取了它，跟边缺了一角，底下有两道横绳。",
	"heel_quay":"我在水街转过薄纸，把鞋尖和跟上的两道横绳一道重合。相同的一行往西渡木阶走。",
	"heel_witness":"沈娘认出爹用缆头补过的左鞋。她亲眼见他走到西渡船阶。",
	"two_empty_places":"家里留着爹的位子，西渡空着爹的船桩。娘提到的客人，沈娘会不会认得？",
	"departure":"娘说，爹出门时叮嘱她留饭，西渡还有客人等着。",
	"mooring":"沈娘看见木托打着转靠了桩。爹惯用的系缆处，还空着。",
	"towpath":"北堤的沿墙小门直通茶铺后巷。绳扣已解开，两头都能走。",
	"insidebar":"我从巷内抬起横闩，格门已经通向东岸水街。",
	"dye":"翻过蓝布，靛青底上露出两只白燕。南市染坊用这个记号招呼收布的船。",
	"gauge":"南市水尺的铜钉下方还有一圈湿线。昨夜的水漫过了低阶。",
	"reedline":"芦根上缠着新鲜水草，露出一小截湿泥。湾里的水也退了。",
	"tidepair":"石尺的湿线和芦根上的水草都在现在的水面以上。昨夜涨水，两处一起退了。",
	"gangway":"把系绳绕回桩上，系牢的浮桥已经能横穿芦塘。",
	"egret_drawing":"船边的鸟影，夹在我的手记里。",
	"egret_shown":"我把自己在船上画的白鹭给豆子看了。",
	"skiff_egret":"我歇了桨，在船边看白鹭捕鱼。到了芦湾，它又落下来。",
	"egret":"我在棚边安静下来，才看清白鹭如何从苇影里起飞。",
	"night":"雨停了。陈和还没有回家。",
	"owner":"灯底有向左歪的月牙凹痕，是我替爹补过的那盏。",
	"fiber":"托上留着半截麻绳，断口一面起毛，一面发亮。",
	"bridge":"桥东有两下木声。浅色刨花从东边墙脚漂出来。",
	"plank":"按住桩旁的木片，敲击就停了。松手，水又把它推向桩。",
	"mouth":"墙脚在往外吐水；先在桥边看见的刨花也从这里出来。",
	"tea":"茶伯只听见响声。他看见刨花从墙根出来，没有看见摇船的人。",
	"water":"北侧放下的红布木浮，出现在墙根下游的回水槽。两处水路相通。",
	"wrongwater":"临河小沟里的木片直接漂进主河。",
	"gate":"长钩从格孔挑开了后巷的横闩。",
	"path":"茶铺后门的挂钩已从巷侧解开，两边都能走。",
	"report":"阿渡说，他刚离开纸坊时，陈和、程素和豆子都在干处。陈和伤了脚。"
}
const DETAIL={
	"chair":["椅背搭着一件干外衣。桌边三双筷子，爹的位置空着。"],
	"mother":["娘把布巾折了一道，又展开，听着门外的水声。"],
	"boatwoman":["沈娘蹲在埠边，把刚被雨打湿的缆绳一圈圈盘回去。"],
	"rack":["竹竿尽头钉着向内弯的铁钩。台角有干布，火种藏在桐油纸下。"],
	"upper":["从这一级石岸探过去，长钩还差一截。沿岸向下，有两级湿木阶。"],
	"lamp":["低木阶旁有回水。木托被桩拦住，离岸还隔着一臂多。"],
	"bridge":["东岸响了两下。一撮浅黄刨花正从墙根滑进河里。"],
	"plank":["薄木片的一端抵在桩边；浪一抬，另一端就敲在木头上。"],
	"outlet":["石嘴朝河面吐水。涡里打着转的刨花，颜色和桥边的一样。"],
	"inlet":["窄渠的水往茶铺后墙底下钻。墙边搁着刨下的木片和裁剩的红布。"],
	"ditch":["浅沟坡向大河，沟底没有通往墙里的岔口。"],
	"gateface":["厚门板上没有孔。右手边一扇格门透出微微的光。"],
	"gate":["透过格孔，能看到横闩插在内侧门框上。格孔与横闩之间是空的。"],
	"backdoor":["从门缝里看出去，门环上还搭着什么。得在外面才摸得到。"],
	"bolt":["一根铁挂钩扣在门环上，钩柄朝着巷子。"],
	"tracks":["窄阶靠墙的一侧有湿脚印，一来一回。外侧只有水痕。"],
	"landing":["沿着内侧窄阶往前，越过栏杆看得见晾纸的木架。"],
	"kettle":["壶嘴上的一小团雾，刚冒出来，就被穿堂风吹散了。"],
	"adu":["阿渡的草鞋还湿着。他用布包着一把木工夹具。"],
	"teaman":["茶伯用抹布拢走木屑，留心听外边的动静。"]
}
static func take_hook(g)->void:
	g.world.hook=true;g.active="hook"

static func entries(g,id:String)->Array:
	if id=="eaves_order":return [["娘说要桂花","eaves:flowers"],["是炒青茶叶吧","eaves:green"]]
	if id=="sketch_first":return [["让豆子画出他看过去的方向","sketch:start"]]
	if id in g.Dye.SPOTS:return g.Dye.entries(g,id)
	if id in g.Wharf.LOOK:return g.Wharf.entries(g,id)
	var mill_actions:Array=g.Mill.entries(g,id)
	if not mill_actions.is_empty():return g.Sketch.options(g,id,mill_actions)
	if id in Excursion.LOOK:return Excursion.entries(g,id)
	var w:Dictionary=g.world
	match id:
		"rack":
			var a:Array=[["擦干灯把，借火点灯","light"]] if g.fit.carried(w) and not w.lit else []
			if w.lit and g.fit.carried(w) and g.world.get("home_stub",false):
				a.append(["把灯搁下，照一照渡条","bench:read"])
			if not w.hook:a.append(["拿起借用台上的长钩","borrow"])
			if g.ring_fit.available(g):
				var action:=["拿钩尖比一比铁环","ring:open"]
				if not g.notes.has("hook_join"):a.push_front(action)
				else:a.append(action)
			a.append(["看台上的干布和火种","racklook"])
			a.append(["接着拨水里的木鸭" if g.world.has("duck_current") else "用长钩拨木鸭过苇门","duck:open"])
			return a
		"lamp","lamp_detail":
			if w.get("lamp_seat","bag")!="bag":return [["回想纸坊灯座的位置","mounted"]]
			if w.lamp:return [["翻看灯底的补片","dent"],["摸木托和绳端","fiber"],["察看罩内灯芯","wick"]]
			return [["伸手够一够","reach"],["看看桩边的木托","floatlook"]]
		"inlet":
			var a:Array=[["取木片，系一条红布","makefloat"]]
			if w.rag:a.append(["把红布木浮放入北渠","launch"])
			a.append(["看水流进哪里","inletlook"])
			return a
		"outlet":
			var a:Array=[["看回水槽里的漂物","catch"],["观察墙脚石嘴","mouth"]]
			if g.Channel.course(g)==g.Channel.NORTH and w.drift=="moving" and g.float_left>g.Channel.duration(g.Channel.NORTH)-g.Channel.MOUTH_TIME:a.push_front(["蹲在石嘴边等一眼","channelwait"])
			if w.rag:a.append(["试从下游放木浮","reverse"])
			return a
		"ditch":
			var a:Array=[["放一块备用木片","ditchdrop"],["顺着沟沿看看","ditchlip"]]
			if w.rag:a.append(["让红布木浮走明沟","ditchmark"])
			return a
		"channel_south":
			var a:Array=[["顺着沟沿找木片","ditchlook"]]
			if w.get("float_rest_out",false):a.push_front(["拾起从墙脚漂来的红布","ditchsouth"])
			return a
		"gate":
			if w.gate_open:return [["穿过格门","enteralley"],["再看看木闩后头","gatepeek"]]
			return [["试着推门","push"],["凑近格孔","gatepeek"]]
		"bolt":
			return [["进茶铺","totea"]] if w.shortcut else [["从巷侧解开挂钩","unbolt"]]
		"boatwoman":
			var a:Array=[["问起西渡的木托","askfloat"],["问长钩怎么借","askhook"]]
			if g.notes.has("piling_print"):a.push_front(["把桩上的缆痕拓片给沈娘看","read_piling"])
			if g.notes.has("bare_piling") and not g.notes.has("mooring"):a.push_front(["问沈娘那根空桩系过谁的船","askfloat"])
			if w.lamp:a.push_front(["把旧灯递给沈娘看","showlamp"])
			if g.room == "street" and g.notes.has("piling_hemp"): a.push_front(["给沈娘看拓片里的红丝","piling_twist"])
			if g.room=="street" and (g.notes.has("hook_join") or g.notes.has("thread_join")):
				var trace:=["问沈娘木托下那截红线" if g.notes.has("thread_join") else "给沈娘看环里的两道白印","ring:ask"]
				if not g.notes.has("today_trace"):a.push_front(trace)
				else:a.append(trace)
			return a
		"mother":
			var a:Array=[["问爹几时离的家","asktime"],["陪娘坐一会儿","sit"]]
			if g.notes.has("rain_by_home") and not g.world.get("rain:knot",false) and not g.notes.has("knot_by_home"):
				a.append(["跟娘说门口种了凤仙","rain:knot"])
			if g.notes.has("balsam_eaves"):a.append(["问娘门边的凤仙是谁种的","askbalsam"])
			if g.room=="home" and g.notes.has("rail_song"):a.push_front(["把柳桥敲给娘听","table_echo"])
			if w.get("tested_bridge_wood",false):a.append(["说起柳桥底下那两声","tell_bridge_test"])
			if g.notes.has("report") and not g.told.has("mother"):a.push_front(["告诉娘阿渡捎来的消息","tellmother"])
			elif g.told.has("mother"):a.push_front(["问娘准备了什么","motherknows"])
			elif w.identified:a.push_front(["把找回来的旧灯给娘看","motherlamp"])
			return a
		"teaman":
			var a:Array=[["问桥东的响声","asksound"],["问后墙水口","askwater"]]
			if g.notes.has("rain_by_tea") and not g.world.get("rain:lid",false) and not g.notes.has("lid_by_tea"):
				a.append(["请茶伯扫地时绕过碎瓦","rain:lid"])
			if g.cup_mend.available(g):
				a.append(["接着锔那只青盏" if g.cup_mend.mask(g) else "借茶伯的铜钉锔好青盏","cup:mend"])
			if g.room=="tea" and g.notes.has("moon_cup") and not g.notes.has("cup_mate"):
				a.append(["给茶伯看青盏底的星","cup_witness"])
			if not g.rubbing.saved(w).is_empty():
				a.append(["摊开水尺拓片","show_rubbing"])
				if g.told.has("saw_tide_print"):
					a.append(["把拓片夹在茶柜边" if g.rubbing.saved(w,"tide_shop_print").is_empty() else "与柜边那张换一换","pin_rubbing"])
			if g.notes.has("tidepair") and not g.told.has("tea_tide"):a.append(["说起两处水痕","tell_tide"])
			if g.notes.has("water"):a.push_front(["说起系红布的木浮","teafloat"])
			return a
		"adu":return [["问他从哪儿来","adureport"],["看看他带来的夹具","clamps"]]
		"landing":return [["沿脚印走到检修道口","finish"]]
	return []
static func run(g,a:String)->void:
	var w:Dictionary=g.world
	g.last_action=a
	if a in g.seeds.Gift.ASK:g.seeds.Gift.ask(g,g.seeds.Gift.ASK.find(a));return
	if a=="cup:mend":g.cup_mend.start(g);return
	if a=="ring:open":g.ring_fit.open(g);return
	if a=="ring:ask":g.ring_fit.ask(g);return
	if a=="table_echo":g.table_echo.open(g);return
	if a=="fiber:witness":
		g.fact("fiber_witness");g.say("沈娘","你顺着摸过？经年吃力的一面才磨得平。找找绳子曾经搭过的地方，要看硬边上有没有一条同样宽的亮槽。");g.persist();return
	if a=="sill:show":g.window_study.open(g,"boatwoman");return
	if a=="float_sketch:home":g.float_sketchbook.open(g,"walk");return
	if a=="duck:open":g.duck_course.open(g);return
	if a=="tofu:give":g.tofu.give(g);return
	if a=="fog:begin":g.fog_ferry.open(g);return
	if a=="scoop:give":g.lost_scoop.give(g);return
	if a=="lines:lend":g.piling_lines.lend(g);return
	if a=="lines:return":g.piling_lines.give_back(g);return
	if a=="lines:owner":g.piling_lines.identify(g);return
	if a=="pounce:open":g.cat_pounce.open(g);return
	if a in ["sandal:home","sandal:father"]:g.sandal.open(g,a=="sandal:father");return
	if a=="teasight:open":g.tea_sight.open(g);return
	if a=="teasight:report":g.tea_sight.report(g);return
	if a=="windowknock:desk":g.window_knock.open(g);return
	if a=="windowknock:report":g.window_knock.report(g);return
	if a=="shuttle:invite":g.jianzi.partner.invite(g);return
	if a=="shuttle:rest":g.jianzi.partner.rest(g);return
	if a=="shuttle:mother":
		g.say("阿芸","真进去了？从前你爹教你踢，毽子总掉到我择菜的匾里。那两道粉圈，就是他蹲下画的。");return
	if a=="vat:gift":g.vat.give(g,false);return
	if a=="vat:boat":g.vat.give(g,true);return
	if a=="ricewrap:split":g.rice_split.open(g,g.source);return
	if a=="ricewrap:give":g.rice.give(g,g.source);return
	if a=="ricewrap:make":g.rice.open(g);return
	if a=="guest_ticket:guest":g.stub.witness(g,g.source);return
	if a=="guest_ticket:mother":g.stub.ask(g);return
	if a=="guest_ticket:match":g.stub.open(g,"counter");return
	if a=="steam_carp":g.steamer.open(g);return
	if a=="heel_witness":
		g.fact("heel_witness")
		if not w.lamp and not w.get("crew",false) and not w.get("rescued",false):
			w["landing_partner"]=true
			g.say("沈娘","这两道，是你爹自己拿缆头补的。我看见他从这儿下的船阶。","我把兜网放下去。你到低阶来，看看水里拦着什么。")
		else:g.say("沈娘","两道绳一齐压在左跟上，是你爹。我看见他从这儿下的船阶。")
		g.persist();return
	if a=="sill_ferry":
		var reply:="我刚在石阶上看水。雨后别踩最下面那块，来，站我这边。"
		if g.notes.has("sill_float"):reply="你认得倒影和真东西了。木托贴着低阶来回漂，钩子就在借用台。" if not w.lamp else "你瞧见的木托，就是后来捞上来的这盏灯。"
		if g.notes.has("paired_haul"):reply="在窗边我看你手里的红帕，下到岸边就看绳肚。最后你把木托顺平，我俩才好一把接住它。" if g.notes.has("sill_net_catch") else "那天你在岸边，先把绳肚收直，再慢慢收；最后一把我俩倒像一双手。"
		g.say("沈娘",reply);return
	if a=="ferry_reply":
		g.say("沈娘","前两下是叫人，等一等，再敲一下是应声。你爹撑船时，也认得这三下。")
		return
	if a=="point_tide_letter":g.tide_inquiry.open(g);return
	if a=="read_tide_letter":g.rubbing.show_letter(g);return
	if a=="show_rubbing":g.rubbing.show_to_keeper(g);return
	if a in ["pin_rubbing","take_rubbing"]:g.rubbing.exchange(g,a=="pin_rubbing");return
	if a=="compare_rubbings":
		g.screen="compare_rubbings"
		g.play_foley(preload("res://assets/paper_rustle.wav"))
		return
	if a=="see_rubbing":
		var slip:Dictionary=g.rubbing.saved(w,"tide_shop_print")
		if not slip.is_empty():g.say("阿澄",g.rubbing.describe(slip.slot,slip.mask))
		return
	if a.begins_with("letter:"):g.family_letter.open(g,a.trim_prefix("letter:"));return
	if a=="bundle:give":g.travel_bundle.open(g,"father");return
	if a=="bundle:fill":g.travel_bundle.fill(g);return
	if a=="chestnut_give":g.chestnuts.deliver(g);return
	if a.begins_with("motherwalk:"):g.mother_walk.act(g,a.trim_prefix("motherwalk:"));return
	if a.begins_with("eaves:"):g.umbrella.run(g,a.trim_prefix("eaves:"));return
	if a=="hoop:invite":g.hoop.volley.invite(g);return
	if a=="hoop:end":g.hoop.volley.end(g);g.say("阿芸","好，咱们歇歇。");g.persist();return
	if a=="teatable:sit":g.shared_tea.open(g);return
	if a=="teatable:pack":g.shared_tea.pack(g);return
	if a=="teabrew:open":g.tea_counter.open(g);return
	if a=="teabrew:give":g.tea_counter.give(g,g.source);return
	if a.begins_with("wayslip:"):g.wayslip.take(g,a.trim_prefix("wayslip:"));return
	if a=="whistle:teach":g.whistle.demonstrate(g);return
	if a=="whistle:father":g.say("陈和","是爹。腿还使不上劲，亏得你记着这两声。","我听你那声越吹越长，就知道你在找我。");return
	if a=="rivermap:open":g.family_map.open(g);return
	if a=="riverpost:start":g.skiff.post.start(g);return
	if a=="riverpost:deliver":g.skiff.post.receive(g);return
	if a=="riverpost:look":g.Dye.open(g,0);g.cloth_line="小满把新来的白鹭夹在右手边。风一吹，它好像就要离开芦苇。";return
	if a=="skiff:borrow":g.skiff.open(g);return
	if a=="mooring:practice":g.mooring.open(g,false);return
	if a=="board:invite":g.board.invite(g);return
	if a in ["quay:witness","quay:lender"]:g.quay.speak(g,"teaman" if a=="quay:witness" else "boatwoman");return
	if a=="landing:invite":g.landing.unfold(g);return
	if a=="floatlook":g.landing.open(g,"look");return
	if a=="shed:talk":
		g.say("沈娘","那天收网，旧眼破了一个。我手边只有缠梭子的这截红线。","下回再洗网，看见两根小尾巴，我就知道哪一眼要轻些搓。");return
	if a=="sketch:start":g.Sketch.start(g);return
	if a=="sketch:child":g.Sketch.child(g);return
	if a=="sketch:witness":g.Sketch.witness(g);return
	if a.begins_with("dye:"):g.Dye.act(g,a.trim_prefix("dye:"));return
	if a.begins_with("wharf:"):g.Wharf.act(g,a.trim_prefix("wharf:"));return
	if a.begins_with("mill:"):g.Mill.act(g,a.trim_prefix("mill:"));return
	if g.source in Excursion.LOOK:
		g.screen="walk";Excursion.act(g,a);return
	match a:
		"borrow":
			take_hook(g);g.landing.invite(g,"阿澄","钩柄都叫人握亮了。下到低木阶，正好能探到那只木托。","lamp")
		"dent":g.lamp_marks.open(g)
		"fiber":g.lamp_fiber.open(g)
		"wick":g.wick_glass.open(g)
		"ticket_stock":
			g.fact("ticket_stock");g.say("沈娘","印是我盖的，鱼是帘上带出来的。旧纸坊每回开帘，都替我把边纸留一摞。","你拿这条去迎光照照坊里的纸。整尾鱼比这半截尾巴好认。")
		"kite_window":g.say("阿芸","先是红尾巴过了窗棂，再是肚上的那朵花。我就猜是你把它放起来了。","以前你爹牵着你跑，你还得用两只手抱着线轴呢。")
		"skip_chimes":g.say("沈娘","三声。我隔着船篷都听清了。那是你爹教你打水漂那年，拿我补网剩的木浮做的。","起先就一只。你一敲响，他夜里又悄悄往远处添了一只。")
		"skip_echo":g.say("沈娘","你那一下我听到了。石片掠水是噗、噗，进洞又回过来一声。","柳桥下那两响可硬多了。你站到桥心，扶着栏听听。")
		"showlamp":
			g.lamp_bench.show(g)
		"bench:read":
			g.lamp_bench.open(g)
			g.lamp_bench.read(g)
		"light":g.lamp_bench.open(g)
		"mounted":g.say("阿澄","旧灯还挂在纸坊的灯座上。要拿回来，得回那里。")
		"reach":g.landing.invite(g,"阿澄","指尖还差半臂。我扶住石栏，木托又在那根横枝上磕了一下。","look")
		"high":g.landing.invite(g,"阿澄","这儿太高，钩尖只能扫到水。得下到低木阶去。","lamp")
		"racklook":g.say("阿澄","长钩挂过的地方有一道干印。干布下面还压着一包火种。")
		"read_piling":
			g.fact("piling_reader");g.say("沈娘","上头浅浅一线，是我那条小划子的细绳磨的。","你爹使的是粗缆。看，贴着下头那道宽印系，船才不晃。")
		"piling_twist":
			g.fact("piling_twist")
			g.say("沈娘","反着捻一根红丝……你爹的粗缆。夜里摸不清是哪家的绳，他就想了这个法子。","绳是他的。可这一绺麻，兴许上回泊船就留在那儿了。")
			if g.room=="street" and not g.world.lamp:g.landing.trip="today"
		"askfloat":
			g.told["west_piling"]=true;g.fact("mooring")
			if g.world.get("landing_in_net",false) and not g.world.lamp:
				g.landing.invite(g,"沈娘","那木托已经进了兜网。你爹惯停的那根桩呀，绳子还没系回来。","caught")
			else:g.landing.invite(g,"沈娘","刚才这湾水一兜，就把那木托兜住了。你爹惯停的那根桩呀，绳子还没系回来。","eddy")
		"askhook":g.landing.invite(g,"沈娘","用吧。钩柄搭在台上。下木阶的时候，脚要踩实。","rack")
		"askbalsam":g.say("阿芸","你爹从西渡石缝里移回来的。盆太沉，便削了竹槽接檐水。","方才听水滴在石板上，这会儿可听不到了。")
		"asktime":
			g.told["departure"]=true;g.fact("departure");g.say("阿芸","落雨前出去的。他说西渡还有客，叫我把饭先温着。",g.door_wedge.REQUEST+"。我在屋里也能听见他回来。")
		"sit":
			var words:="你袖口也沾上水了。来，挨着火坐一会儿。"
			if g.notes.has("warm_cuff"):words="袖口暖着了？来，再挨着娘坐一会儿。"
			g.say("阿芸",words,"","hearth_cuff" if g.room=="home" else "")
		"motherlamp":
			g.told["showed_lamp"]=true
			var drawer:bool=g.room=="home" and not w.get("lamp_pattern",false) and g.local_spots.has(g.repair_drawer.ID)
			var last:="他每次出船前都要摸摸这道印子，怕拿错了旁人的灯。"
			if drawer:last="你爹每回出船都要摸摸它。你当年留下的纸样，还压在红木柜里呢。"
			if w.has("lamp_tracing"):
				g.say("阿芸","这么弯一下……跟你手记上画的一样。",last)
			else:g.say("阿芸","这是他的。灯找回来了，人有消息么？","还记得你给他补灯那天么？旧纸样还在红木柜里。" if drawer else "阿澄摇了摇头。娘又往灶里添了一块柴。")
		"tellmother":
			g.told["mother"]=true;g.say("阿芸","人在干处就好。脚伤了……我把干布和衣裳拿出来。")
		"motherknows":g.say("阿芸","布和衣裳都搁在手边了。等你们回来就能用。")
		"bridge":g.fact("bridge");g.say("阿澄","笃、笃。声音从桥东传过来。那撮浅色木屑，也从东边出来……会是爹的船梆吗？")
		"tell_bridge_test":g.say("阿芸","饭勺刚搁下，我也听见那两下了。亏你肯趴下去瞧。","你爹真到了门口，会先喊我一声。")
		"cup_witness":
			g.fact("cup_mate")
			g.play_foley(preload("res://assets/tea_wood_tap.wav"))
			g.say("茶伯","等会儿。帮我按着这只茶盘，可别让它翻了。","瞧，垫了十来年。你这半只盏，倒比我这半只洗得干净。")
		"asksound":g.fact("tea");g.say("茶伯","我听见两下响，没瞧见人。要说看见了什么，就是墙脚吐出来的刨花。")
		"tell_tide":g.told["tea_tide"]=true;g.say("茶伯","原来南市的石阶也露出来了。等石缝干了，我再把竹匾拿出去晾。","幸亏你亲自走了一圈。我只坐在屋里，哪晓得下游的水。")
		"askwater":g.say("茶伯","屋后那条细渠，水一直往墙底钻。这边石嘴呢，只见它往外吐。")
		"teafloat":g.told["teaman"]=true;g.say("茶伯","你认得自己系的布，我认得窗下这把刨花。今儿这股水，倒是你跟得比我远。")
		"makefloat":g.Channel.open_knot(g)
		"launch":g.Channel.release_marked(g,g.Channel.NORTH)
		"inletlook":g.say("阿澄","一线水光往墙里收。到墙底，就看不见了。")
		"mouth":g.fact("mouth");g.say("阿澄","又吐出一撮刨花。木屑是从这里出来的。")
		"catch":g.Channel.outlet(g)
		"channelwait":g.Channel.wait_at_mouth(g)
		"reverse":g.Channel.release_marked(g,g.Channel.OUT)
		"ditchdrop":g.Channel.release_spare(g)
		"ditchmark":g.Channel.release_marked(g,g.Channel.GUTTER)
		"ditchlip":g.say("阿澄","水贴着明沟往南走，顺石岸下去就是低阶。")
		"ditchlook":g.Channel.check_south(g)
		"ditchsouth":g.Channel.take_out(g)
		"push":g.say("阿澄","门只让出一条缝。横闩抵在里面，我的手伸不进去。")
		"gatepeek","unlock":g.lattice_gate.open(g)
		"lattice:child":
			g.fact("gate_fish_child");g.say("豆子","那是我小时候画的！画尾巴的时候，炭头断啦，就多了一个点。","那时候木闩还在我头顶。现在我伸手就摸得到。")
		"enteralley":g.enter("alley",Vector2(152,717),2)
		"unbolt":w.shortcut=true;g.fact("path");g.say("阿澄","原来是个挂钩。轻轻一抬，茶铺的后门就能往两边走了。")
		"totea":g.enter("tea",Vector2(204,500),0)
		"adureport":g.fact("report");g.say("阿渡","阿澄姐，我刚从旧纸坊过来。陈叔、程婶和豆子都在干处。","陈叔脚扭了。那条检修道我一个人能挤，他扶着孩子可过不来。")
		"clamps":g.say("阿渡","夹具取来了。我刚出纸坊时，陈叔和程婶娘俩都还在干处。","他脚伤了，走不得这道窄阶。");g.fact("report")
		"finish":
			w.erase("mill_high_stair");g.seen_end=true;g.enter("mill",Vector2(101,579),2)
	g.persist()

