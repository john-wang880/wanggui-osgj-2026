extends RefCounted

# A revisit names a fixed landmark. The witness may have left by the time the
# player comes back, so records about a person point to the place they met.
# Each entry contains its short title, source, map destination, hotspot and place name.
const ENTRIES={
	"rice_torn":["掰开热粢饭","亲手分过","home","rice_steamer","阿澄家饭桌"],
	"rice_two_people":["一团饭，两个人","带给人吃","home","rice_steamer","阿澄家饭桌"],
	"warm_cuff":["火边的袖口","挨着娘坐","home","mother","阿澄家灶边"],
	"warm_palms":["娘的小火炉","掌心相贴","home","mother","阿澄家灶边"],
	"bamboo_inlet":["拖着长竹进内埠","亲手撑过","quay","quay_tag","内埠系缆桩"],
	"scarf_berth":["船工横过了桨","亲手招船","west","lamp","西渡低阶"],
	"lamp_pattern":["屉底的补灯纸样","亲手翻出","home","repair_drawer","家里的修灯抽屉"],
	"lamp_pattern_fit":["纸上的弯痕对上了灯底","亲手比过","west","lamp","灯托上岸的低阶"],
	"pear_fold":["桥那头的三朵花","夹在纸里","west","pear_jar","白花下的瓮"],
	"singing_stones":["鞋底下的曲子","亲耳听见","bridge","channel_slabs","茶铺前的盖石"],
	"float_sketch_begin":["红布松手时的第一幅画","亲手画下","bridge","inlet","北渠木沿"],
	"float_sketch_filed":["一趟排好的行水画","亲手排过","home","mother","阿澄家"],
	"sieve_mark":["竹筛里的红布木浮","亲手提筛","bridge","bridge","柳桥石栏"],
	"table_echo":["饭桌上也有柳桥","和娘玩过","home","mother","阿澄家"],
	"rail_song":["柳桥的三种声音","贴栏听过","bridge","bridge","柳桥石栏"],
	"rail_pair":["石栏东头的两下震动","亲耳听见","bridge","plank","柳桥东桩"],
	"skip_paper_gate":["水纹送过苇门的纸船","亲手玩过","west","skipping_bank","西渡石阶"],
	"ring_answer":["门里落了一场雨","和娘一起敲","home","exit","阿澄家门槛"],
	"swallow_on_ring":["门环上的布燕","亲手系上","home","exit","阿澄家门槛"],
	"door_left_ajar":["给爹留了门","亲手做过","home","exit","阿澄家门槛"],
	"swallow_welcome":["布燕等到爹了","亲眼所见","home","exit","阿澄家门槛"],
	"held_door":["替爹扶住门","亲手做过","home","exit","阿澄家门槛"],
	"door_came_home":["爹跨过这道门","亲眼所见","home","exit","阿澄家门槛"],
	"duck_gates":["拨过两道苇门","西渡游戏","west","rack","西渡借用台"],
	"bowl_by_window":["青碗的锔钉朝着窗","家里的习惯","home","chair","爹的位子"],
	"tofu_fried":["我煎的一盘豆腐","亲手下厨","home","tofu_hearth","家里灶边"],
	"tofu_weighed":["棉线分出的八两","亲手称量","west","tofu_ferry","周伯的豆腐船"],
	"tofu_home":["荷叶包送到灶边","亲手送还","home","tofu_hearth","家里灶边"],
	"tofu_ferry_in":["雾里的白豆腐船","亲手引船","west","tofu_ferry","西渡埠桩"],
	"tofu_boat_witness":["船家看见的灯托","船上亲闻","west","lamp","西渡低木阶"],
	"west_pen_stock":["围里多了一尾银鲫","亲手倾篓","west","west_fish_pen","西渡低阶"],
	"west_pen_feed":["水面上最后一粒米","亲眼看见","west","west_fish_pen","西渡低阶"],
	"west_pen_river":["竹门外一闪的鱼尾","亲手放归","west","west_fish_pen","西渡低阶"],
	"scoop_notice":["柳桥头的寻物纸","桥头读过","bridge","bridge_scoop_notice","柳桥西头的红棚"],
	"scoop_find":["蓝线缠柄的茶则","亲手取回","tea","teaman","桥东茶铺"],
	"scoop_home":["炒青罐旁的一平则","亲手送还","tea","kettle","茶铺炉边"],
	"piling_lines_fit":["吃住粗缆的槽","亲手试过","west","boatwoman","西渡沈娘处"],
	"piling_lines_owner":["沈娘分出的两条船","当面问清","west","lamp","西渡低木阶"],
	"fold_ferry_word":["沈娘说的两半渡条","拿着原话问过","home","ferry_ticket","家里放碗的桌角"],
	"cat_hopper_shelf":["架边伸出的一只白爪","亲手逗过","west","stool","西岸网棚"],
	"cat_hopper_mat":["橘子拨回来的草蚱蜢","亲手逗过","west","basket","西岸网棚"],
	"sandal_lesson":["娘教的两道横绳","亲手穿过","home","mother","家中灶边"],
	"sandal_father":["给爹收紧的鞋跟","亲手补好","home","mother","家中灶边"],
	"heel_walk_west":["双横绳走到空桩","沿路比过","west","boatwoman","西渡木埠"],
	"heel_walk_bridge":["岔路分开的另一双鞋","沿路比过","west","crossed_heels","西渡岔路"],
	"tea_window_shaving":["窗下卷边的刨花","亲眼所见","tea","teaman","桥东茶铺"],
	"tea_window_float":["红结穿过了桥影","亲眼所见","west","drift_west","西渡拦枝"],
	"window_pact":["茶柜上约的三下","亲手约定","bridge","plank","柳桥东头"],
	"window_answer":["隔着水的一声盏盖","亲耳听见","tea","teaman","桥东茶铺"],
	"window_heard":["隔窗也认得敲声","互相核实","tea","teaman","桥东茶铺"],
	"shuttle_duet":["娘挑回来的那一脚","一来一回","west","doorstep_jianzi","家门外的石板"],
	"shuttle_ring":["铜钱落进粉圈","亲脚踢过","west","doorstep_jianzi","家门外的石板"],
	"vat_made":["从竹帘上揭一张纸","亲手抄过","mill","vat_work","旧纸坊浆槽"],
	"vat_ferrier":["给候船人留的纸","沈娘收下","west","boatwoman","西渡木柜"],
	"vat_boat":["从浆槽到小船","陪豆子折过","mill","vat_work","旧纸坊浆槽"],
	"ticket_fibre":["渡条背光的一截鱼尾","举纸透光","west","boatwoman","西渡沈娘处"],
	"ticket_stock":["旧纸坊裁的边纸","沈娘亲口说起","mill","sheet","纸坊抄纸槽"],
	"rice_packed":["自己裹的粢饭","亲手包过","home","rice_steamer","阿澄家饭桌"],
	"rice_shared":["掌心里的热饭","亲手递过","home","rice_steamer","阿澄家饭桌"],
	"kite_flower":["娘眼里的柳桥","隔窗回想","home","home_window","阿澄家后窗"],
	"kite_willow":["红尾上的柳叶","迎风收线","bridge","bridge","柳桥桥心"],
	"kite_span":["红尾巴越过柳梢","亲手放线","bridge","bridge","柳桥桥心"],
	"skip_three":["一片石头，三声铃","亲手敲过","west","skipping_bank","柳桥西岸石阶"],
	"skipping_arch":["桥洞里回过一声","亲手掷过","west","skipping_bank","柳桥西岸石阶"],
	"ferry_guest_names":["渡条上的两个人","母子亲口说起","west","boatwoman","西渡候船处"],
	"ferry_guest_stub":["碗旁的半张渡条","亲手收起","west","boatwoman","西渡沈娘处"],
	"ferry_guest_pair":["合缝后是候船二客","亲手对合","west","boatwoman","西渡沈娘处"],
	"balsam_seedcloth":["一帕凤仙籽","亲手收下","west","eaves_flower","家门的凤仙"],
	"knot_by_home":["朝着河的红布条","亲手系好","west","balsam_by_home","家门外的石缝"],
	"lid_by_tea":["扫帚认得的盏盖","亲手放好","east","balsam_by_tea","茶铺前的石缝"],
	"rain_by_home":["瓦下的一滴雨","亲手浇过","west","balsam_by_home","家门外的石缝"],
	"rain_by_tea":["茶铺前的雨","亲手浇过","east","balsam_by_tea","茶铺前的石缝"],
	"balsam_by_home":["门前那粒凤仙籽","亲手种下","west","balsam_by_home","家门外的石缝"],
	"balsam_by_tea":["隔着桥种下的凤仙","亲手种下","east","balsam_by_tea","茶铺前的石缝"],
	"balsam_eaves":["檐水落进凤仙根边","亲手引水","west","eaves_flower","家门外的瓦盆"],
	"piling_hemp":["拓片里的一绺麻","亲手抽出","west","boatwoman","西渡沈娘处"],
	"piling_twist":["粗缆里的细红丝","听沈娘说","west","witness_post","西渡空桩"],
	"piling_print":["宽窄两道缆痕","亲手拓下","west","witness_post","西渡空桩"],
	"piling_reader":["沈娘认得桩上的宽印","当面听到","west","boatwoman","西渡岸边"],
	"dry_tea_note":["檐下护住的字","亲手送到","tea","teaman","茶铺柜台"],
	"osmanthus_home":["饭里的一撮桂花","亲手送到","home","mother","娘身边"],
	"gate_fish":["门闩背后的小鱼","亲眼所见","east","gate","后巷格门"],
	"gate_fish_child":["尾巴旁的那一点","当面听到","mill","douzi","豆子"],
	"tea_at_counter":["半盏清茶递过柜台","亲手冲过","tea","teaman","茶铺柜边"],
	"witness_west":["出门以后，西渡空桩","对照原话","west","witness_post","西渡空桩"],
	"witness_east":["水口出来的刨花","对照原话","east","outlet","墙脚吐水口"],
	"bare_piling":["手心摸到两道缆槽","亲手摸过","west","witness_post","西渡空桩"],
	"caught_mothers_hoop":["娘推回来的铁环","我也接住了","bridge","bridge","桥头对滚"],
	"rolled_bridge":["一口气滚过柳桥","亲手推过","bridge","bridge","桥上的粉线"],
	"tea_together":["窗边的两只茶盏","一起喝过","tea","teaman","靠窗的茶桌"],
	"tea_for_mother":["揭开茶盖给娘","亲手送到","home","mother","娘手里的茶碗"],
	"tea_for_ferrier":["收缆人的茶","亲手送到","west","boatwoman","渡口茶香"],
	"ran_with_egret":["白鹭落在门前","亲自跑过","home","mother","阿澄家"],
	"moon_hare":["抱月的小瓷兔","从圆筛里取下","tea","teaman","桥东茶铺"],
	"wooden_carp":["木头刻的小鱼","从网上解下","west","perch","西岸网棚"],
	"walked_west_slip":["我认得去西渡的路","实地认过","west","lamp","西渡低阶"],
	"walked_tea_slip":["我认得去茶铺的路","实地认过","tea","kettle","茶灶"],
	"four_slabs":["陪娘数了四块","并肩走过","bridge","bridge","柳桥的四块石板"],
	"hand_bridge":["娘说起数桥板","亲历","bridge","bridge","桥心的石板"],
	"hand_to_ferry":["我领娘下到低阶","亲历","west","boatwoman","西渡低阶"],
	"whistle_father":["纸坊那头传回两声哨","亲耳听见","mill","father","家里约好的声音"],
	"map_lamp_thread":["河图上西渡的两个记号","与娘对过","home","mother","家里的河图"],
	"map_sound_thread":["隔墙的两响从桥脚来","与娘对过","home","mother","家里的河图"],
	"old_ford":["桥脚的旧汀步","亲脚走过","west","ford_west","西渡桥下"],
	"river_post_dye":["河邮带来的白鹭","亲手送到","market","xiaoman","南市的小满"],
	"bundle_gift":["蓝布里家中的心意","亲手递过","mill","frame","旧纸坊干阶"],
	"caltrop_quay":["从灶边挑来的红菱","亲手送过","west","rack","西渡借用台"],
	"cat_hand":["指节上的猫胡须","亲眼所见","west","perch","西渡网棚"],
	"bell_kitten":["染布后面还有一双耳朵","亲眼所见","market","dyer","染坊晾布架"],
	"letter_print":["爹落款的平安家书","亲手印过","home","mother","家里的阿芸"],
	"letter_home":["娘展开了家书","亲眼所见","home","mother","家里的阿芸"],
	"market_lock":["菜船过纸坊水闸","亲手开过","mill","sheet","纸槽边的余纸"],
	"greens_boat":["菜船捎来的纸坊水路","菜船阿婆所见","west","lamp","西渡低阶"],
	"bamboo_boat":["竹排旁的青边篷","竹行船工所见","tea","tea_sill","茶铺后窗"],
	"ferry_helm":["掌舵带一家人回西渡","亲手划过","west","lamp","西渡低木阶"],
	"gangway_walked":["搀爹过跳板","亲手走过","mill","prow","纸坊渡台"],
	"steamed_carp":["自家灶上的银鲫","亲手蒸过","home","mother","阿澄家灶边"],
	"quay_carp":["西渡石下的银鲫","亲手钓起","west","fishing_rod","西渡低阶"],
	"paper_channel":["纸屑来的那条河","亲手划过","mill","prow","旧纸坊河岸"],
	"heel_tracing":["纸上的左鞋跟","亲手取印","home","doorstep_heel","家门内的泥印"],
	"heel_quay":["在岔路重合的鞋印","亲手比过","west","crossed_heels","西渡石板路"],
	"heel_witness":["缆头补的草鞋","沈娘辨认","west","crossed_heels","西渡石板路"],
	"sail_reeds":["满船是雪","随风捎来","marsh","reeds","芦湾北堤"],
	"cup_mended":["三枚铜钉","亲手锔好","tea","teaman","桥东茶铺"],
	"cup_together":["一盏星河","亲手拼过","tea","teaman","桥东茶铺"],
	"cup_mate":["茶盘下的半只盏","茶伯取出来的","tea","teaman","桥东茶铺"],
	"moon_cup":["水底半轮月","从三岔水捞起","west","boatwoman","西渡红桩"],
	"skiff_tack":["逆风回南市","亲手试过","market","xiaoman","南市染坊"],
	"skiff_swallow":["借风过芦湾","小满的白线","market","xiaoman","南市染坊"],
	"returned_bite":["爹娘夹来的菜","在桌边接过","home","mother","家中饭桌"],
	"first_bites":["桌上的第一筷","一家人的晚饭","home","mother","家中饭桌"],
	"tide_witness":["沈娘指给我的印子","沈娘辨认","west","lamp","西渡低阶"],
	"tide_letter":["捎给沈娘的水尺笺","茶铺誊记","gauge","gauge","南市水尺"],
	"tide_print":["夹在纸页里的石尺","亲手拓下","gauge","gauge","南市水尺"],
	"rice_saved":["给爹留的碗","亲手摆过","home","mother","家中饭桌"],
	"hook_join":["钩尖正好卡住两道印","亲手比过","west","boatwoman","西渡沈娘处"],
	"today_trace":["哪道痕在捞灯前就有","沈娘提醒","west","lamp","西渡低阶"],
	"tray_scratch":["铁环里的两道白印","提灯所见","west","rack","西渡借用台"],
	"tray_thread":["木托下的红线","提灯所见","shed","shed_table","船娘棚屋"],
	"pole_relay":["娘托住了钩竿","一起捞灯","west","lamp","西渡低阶"],
	"dock_hook":["勾住木托侧环","亲手取回","west","lamp","西渡低阶"],
	"dock_scoop":["和沈娘一起收缆","一同取回","west","lamp","西渡低阶"],
	"quay_sign":["木牌的背面","翻过的小物","quay","quay_tag","内埠系缆桩"],
	"quay_seat":["船头四枚钉脚","亲眼所见","quay","quay_bench","内埠矮案"],
	"quay_compare":["扎绳与钉脚","亲手比过","quay","quay_bench","内埠矮案"],
	"quay_window":["后窗的高度","亲眼所见","tea","tea_sill","茶铺后窗"],
	"quay_witness":["茶伯认出的青边","茶伯所见","tea","teaman","桥东茶铺"],
	"quay_lender":["借船的人","沈娘亲述","quay","quay_bench","背侧内埠"],
	"thread_join":["两股线往一处捻","对过线头","west","boatwoman","西渡沈娘处"],
	"shed_patch":["新线接旧网","指间所见","shed","shed_table","船娘棚屋"],
	"shed_line":["临水的晒网长板","亲手挽网","shed","shed_net","船娘棚屋"],
	"sketch_fish":["豆子的扁扁鱼","豆子的铅笔画","bridge","bridge","柳桥桥心"],
	"sketch_pole":["一根没有叶的树杈","豆子的铅笔画","mill","lightstand","纸坊渡台"],
	"fish_seen":["鱼肚下的三级石阶","对过草图","west","fish_low","西渡低阶"],
	"pole_seen":["纸缝里的高杆","对过草图","mill","pole_aisle","晒纸架间"],
	"sketch_west":["夹在西渡的归路图","豆子领我读图","west","board_west","西渡展架"],
	"sketch_tea":["挂在茶铺的归路图","豆子领我读图","tea","board_tea","茶铺侧墙"],
	"loft_view":["从楼窗看染架","倚窗所见","loft","loft_window","染坊楼廊"],
	"paired_thread":["两根线碰在花心","和娘一起缝","market","swatch_table","染坊样桌"],
	"cloth_swatch":["小样有深浅两面","亲手翻看","market","swatch_table","染坊样桌"],
	"cloth_layers":["一前一后的木夹","亲眼所见","market","gauze_clip","染坊前杆"],
	"cloth_vine":["花枝接上了","亲手试过","market","dyer","南市染布架"],
	"two_knocks":["一前一后的木声","亲耳分辨","bridge","bridge","柳桥桥心"],
	"two_empty_places":["两处空位","把两句话系在一起","west","boatwoman","西渡沈娘处"],
	"departure":["出门前的那句话","娘的口述","home","mother","家中饭桌"],
	"mooring":["没系缆绳的木桩","沈娘口述","west","lamp","西渡低木阶"],
	"lamp_account":["爹说起那一滑","陈和口述","mill","frame","旧纸坊干阶"],
	"night":["留着的饭","亲眼所见","home","mother","家中饭桌"],
	"owner":["灯底的月牙","认过的旧物","west","lamp","西渡低木阶"],
	"duck_ferrier":["沈娘放鸭的那一竿","亲手试过","west","rack","西渡借用台"],
	"duck_ferrier_win":["这一趟我先靠岸","亲手试过","west","rack","西渡借用台"],
	"duck_pair":["两只木鸭到了同一个埠口","亲手试过","west","rack","西渡借用台"],
	"paired_haul":["两双手收回来的一盏灯","亲手试过","west","lamp","西渡低阶"],
	"sill_net_catch":["隔着一条河兜住了灯","亲手引网","west","scoop_post","西渡兜网桩"],
	"hemp_fitted":["绳口贴住纸坊断钩","亲手查验","mill","iron","旧纸坊门槽"],
	"fiber_witness":["磨亮的一面碰过哪儿","沈娘的经验","west","boatwoman","西渡木埠"],
	"fiber":["麻绳的断口","摸到的痕迹","west","lamp","西渡低木阶"],
	"bridge":["笃，笃","亲耳所闻","bridge","bridge","柳桥桥心"],
	"plank":["木片一停，声音也停","亲手试过","bridge","plank","桥东木桩"],
	"mouth":["墙脚的刨花","亲眼所见","bridge","outlet","墙脚吐水口"],
	"tea":["茶伯听见了什么","茶伯口述","tea","teaman","桥东茶铺"],
	"court_cloth":["湿布离开石路","亲手挂好","court","yard_hem","染缸后廊"],
	"court_basket":["筐沿套着筐沿","亲手码放","court","yard_hamper","染缸前廊"],
	"hinge_pin":["两只铁耳穿在一起","亲手插稳","hinge","board_pin","西岸踏板锁销"],
	"hinge_cross":["走到渠对面","亲脚走过","hinge","board_socket","染坊岸承托石"],
	"float_mouth":["石嘴里的一点红","亲眼所见","bridge","outlet","墙脚吐水口"],
	"float_west":["拦枝上的红布","亲手取回","west","drift_west","西渡拦枝"],
	"float_out":["木浮到了南埠","亲手取回","bridge","channel_south","南埠石阶"],
	"water":["认出自己系的红布","亲手试过","bridge","outlet","墙脚吐水口"],
	"wrongwater":["漂进大河的木片","亲手试过","bridge","channel_south","南埠石阶"],
	"gate":["从格孔挑闩","亲手试过","bridge","gate","后巷格门"],
	"insidebar":["门内的横闩","亲手试过","alley","gateback","后巷格门内侧"],
	"path":["铁挂钩松了","亲手试过","alley","bolt","茶铺后门外"],
	"report":["阿渡捎来的口信","阿渡口述","alley","tracks","后巷石阶"],
	"dye":["蓝布背面的双燕","亲手翻看","market","dyer","南市染布架"],
	"gauge":["铜钉旁的湿线","亲眼所见","gauge","gauge","南市水尺"],
	"reedline":["露出水面的芦根","亲眼所见","marsh","reeds","芦湾北堤"],
	"tidepair":["两地的水都退了","两处比对","gauge","gauge","南市水尺"],
	"gangway":["系在西桩的绳","亲手试过","marsh","winch","芦湾西桩"],
	"towpath":["沿墙的小门","亲手试过","hide","wallgate","北堤堡门"],
	"sill_study_witness":["画里的托灯木架","当面对认","west","lamp","西渡低阶"],
	"sill_signal":["窗里窗外一声招呼","亲手试过","west","scoop_post","西渡网桩"],
	"sill_woman":["窗外的沈娘","隔窗亲见","west","boatwoman","西渡木埠"],
	"sill_float":["窗外的一点亮","隔窗亲见","west","lamp","西渡低阶"],
	"mill_stair":["脚下的检修道","亲自走过","alley","landing","后巷石阶"],
	"mended_net":["一眼朱线","亲手试过","marsh","net","南堤晒网架"],
	"needle_home":["晒网架上的朱线","亲手试过","marsh","net","南堤晒网架"],
	"punt_landing":["亲手撑过芦湾","亲身经历","hide","blind","芦湾听鸟棚"],
	"egret_drawing":["膝上的白鹭小像","亲手描过","hide","blind","芦湾听鸟棚"],
	"egret_shown":["豆子看白鹭","豆子亲口说","mill","douzi","豆子身边"],
	"skiff_egret":["跟白鹭到芦湾","亲眼所见","hide","blind","芦湾听鸟棚"],
	"egret":["等到白鹭落下","亲眼所见","hide","blind","芦湾听鸟棚"],
	"watermark":["纸里的一尾鱼","迎光所见","mill","sheet","纸坊抄纸槽"],
	"ferry_clothes":["一包干衣裳","亲手试过","mill","prow","纸坊渡台"],
	"petal_boat":["给小鱼的一瓣花","亲手试过","mill","prow","纸坊下游石阶"],
	"caught_paper":["用竹筛接纸船","亲手试过","mill","prow","纸坊下游石阶"],
	"paper_boat":["豆子的纸船","亲眼所见","mill","sheet","纸坊抄纸槽"],
	"mill_meet":["爹脚上的伤","亲眼所见","mill","frame","旧纸坊干阶"],
	"lamp_imprint":["托底的两道印","亲手复摆","mill","iron","纸坊旧灯槽"],
	"mill_iron":["门槽上的断钩","纸坊旧记","mill","iron","纸坊断钩"],
	"mill_crew":["从外河来的船","亲眼所见","mill","prow","纸坊接船台"],
	"mill_clasp":["侧台上的铁环","亲手试过","mill","clasp","纸坊侧台"],
	"mill_return":["一船人都上了岸","亲眼所见","west","lamp","西渡低木阶"],
	"supper":["碗翻过来了","亲眼所见","home","mother","家中饭桌"],
	"cat_home":["架子上的爪痕","亲眼所见","west","perch","西岸网棚"],
	"cat_bell":["布卷里的铜铃","亲耳所闻","west","perch","西岸网棚"]
}

# Both pages must already be in the player's own journal.
const PAIRS=[
	["knot_by_home","lid_by_tea","娘怕爹没看见，茶伯怕扫帚不长眼。一截布，一只盖，替我看着桥两头的两粒籽。"],
	["moon_cup","cup_mate","一片天天泡在水里，一片天天垫在茶盘底下。青釉一深一浅，断口却像两座挨着的山。"],
	["skiff_swallow","skiff_tack","同一阵风，送我来，也送我回去。小满补的燕子倒比我先懂，翅膀总是斜斜的。"],
	["quay_witness","quay_sign","茶伯认得陈家的青边。牌子上留的却是借船人的名字。光站在后窗，哪能瞧见篷下坐的是谁。"],
	["quay_window","quay_witness","我踮了踮脚，也只看得见篷顶。茶伯说的那条青边，正好露在他的窗沿上。"],
	["quay_compare","fiber","我托着旧灯摸过扎绳。船头的座子连着钉脚，还好好地托着另一盏灯。"],
	["sketch_fish","fish_seen","那条鱼最先有的是肚子。从低阶往上看，石梁和自己的影子挨在一起，豆子只给它添了一条尾巴。"],
	["sketch_pole","pole_seen","我以为树长在渡台上。豆子那时隔着晾纸，只能瞧见高处的一杈。绳和石座，我替他添在纸边。"],
	["cloth_swatch","cloth_layers","背面能让整块布发灰。夹在前头的纱，却只挡住一段。刚才看见的两样怪事，各有各的缘故。"],
	["two_knocks","plank","压住木片，只剩下水声。松手，两下闷响又回来了。下回过桥，我认得它。"],
	["departure","mooring","娘知道爹是去接人。沈娘看到的是一根空桩。爹平常停船的地方，这会儿还等不到他。"],
	["lamp_account","lamp_imprint","爹说他扶豆子时滑了一跤。我把木托放回去，刚好坐在门边的老印子里。灯是从门边漂走的。"],
	["lamp_account","mill_iron","爹记得跌在阶上。门槽边留下的是灯绳和铁钩的痕迹。原来人和灯是在两个地方出的事。"],
	["bridge","plank","在桥上，我以为是谁在敲船梆。手按住这块薄木片，桥东就静了。"],
	["tea","water","茶伯只看见木屑从墙根出来。我认得从茶铺后面放下的红布。我们俩看见的，各是这条水路的一段。"],
	["wrongwater","water","同一片水街，两股水各走各的。明沟的木片沿南边走，北渠的红布却走了另一头。"],
	["fiber","mill_iron","灯托上麻绳磨亮的那一面，正对得上铁钩的亮槽。水带走木托以前，绳子已经磨断了。"],
	["gauge","reedline","铜钉旁和芦根上都留着高过水面的湿痕。原来昨夜这两处都涨过水。"],
	["report","mill_meet","阿渡说爹坐在干处。绕过窄阶亲眼见到他，我才晓得他那只脚为什么不能走回来。"],
	["ticket_fibre","watermark","当初渡条上只透出一小截尾巴。看过纸坊的整张纸，我才认出两边都是细帘丝里的那尾鱼。"],
	["watermark","paper_boat","那尾鱼原在帘纹里，纸一折，鱼就跟着豆子的船回来了。"],
	["night","supper","早些时候，娘摆了三双筷子，爹的碗却扣着。如今那只碗里也盛上饭了。"]
]

const FOLD_BUTTON:=Rect2(698,375,159,38)
const BACK_TO_FOLD:=Rect2(77,414,220,30)
const NOTE_ROWS:=Rect2(77,146,220,266)

static func first_row(g)->int:
	return clampi(g.note_scroll-3,0,maxi(0,g.notes.size()-7))

const WEST_PROOF=["认出自己系的红布","亲手试过","west","drift_west","西渡拦枝"]
static func entry(g,id:String)->Array:
	if id=="bundle_gift" and g.world.get("bundle_gift_home",false):return [ENTRIES[id][0],ENTRIES[id][1],"home","father","家中的爹"]
	if id=="cat_hand" and g.world.get("cat_hand_room","street")=="market":return [ENTRIES[id][0],ENTRIES[id][1],"market","dyer","南市染坊"]
	if id=="petal_boat" and g.world.get("petal_bank","")=="street":
		return [ENTRIES[id][0],ENTRIES[id][1],"west","boatwoman","西渡下游石阶"]
	if id=="caught_paper" and g.world.get("paper_sieve_bank","")=="street":
		return [ENTRIES[id][0],ENTRIES[id][1],"west","boatwoman","西渡下游石阶"]
	if id in ["sill_signal","sill_net_catch"] and g.world.lamp:return [ENTRIES[id][0],ENTRIES[id][1],"west","lamp","西渡低阶"]
	if id=="punt_landing":
		var to:=clampi(int(g.world.get("punt_to",0)),0,2)
		return [ENTRIES[id][0],ENTRIES[id][1],"hide",g.punt.IDS[to],str(g.punt.NAMES[to])+"的小排桩"]
	if id=="tide_print" and g.rubbing.saved(g.world).is_empty() and not g.rubbing.saved(g.world,"tide_shop_print").is_empty():
		return ["夹在纸页里的石尺","留在茶铺","tea","tea_paper","茶柜木夹"]
	if id=="wrongwater" and not g.world.has("float_gutter_mark"):return ["漂进大河的木片","亲手试过","bridge","ditch","东岸雨沟"]
	if id=="water" and g.world.get("float_proof_site","")=="rail":return ["在柳桥认出北渠的红布","亲手提筛","bridge","bridge","柳桥石栏"]
	if id=="water" and g.world.get("float_proof_site","")=="west":return WEST_PROOF
	return ENTRIES.get(id,[id,"手记","","",""])

static func source_for(g,id:String)->String:
	if id=="quay_carp" and g.world.get("on_shoulders",false):return "我想起来了"
	if id=="quay_carp" and g.world.has("fish_height"):return "娘告诉我的"
	if id=="pear_fold" and g.world.get("pear_hairpin",false):return "娘告诉我的"
	if id=="tide_print":return entry(g,id)[1]
	if id=="mill_iron" and g.world.get("iron_examined",false):return "亲手查验"
	return ENTRIES[id][1] if ENTRIES.has(id) else "手记"

static func text_for(g,id:String)->String:
	if id=="two_empty_places" and g.notes.has("fold_ferry_word"):
		return "饭桌上留着爹的位子，西渡空着爹的船桩。我拿娘的话问过沈娘。她说，那趟船还留着一张约船条。"
	if id=="quay_carp":
		if g.world.get("on_shoulders",false):
			return "那一年我比爹高。高多少？爹说，整整一个阿澄。我坐在他肩上，笑得差点把他的头巾扯下来。"
		if g.world.get("fish_eyes",0)>=4:
			return "爹给我量过四回身高。四尾鱼还在门框上，头三尾贴得近。最上头那尾离得老远，我伸手才摸得到。"
		if g.world.has("fish_height"):
			return "我把"+str(g.fishing.print_page.NAMES[g.world.fish_height])+"的拓片拿给娘看。原来门框上的鱼都是爹画的。我每长高一截，鱼就往上游一点。"
		var sheets:Dictionary=g.fishing.print_page.table(g)
		var names:=PackedStringArray()
		for i in sheets:names.append(g.fishing.print_page.NAMES[i])
		if not names.is_empty():
			return "西渡石阶下，漂尖点了两下，才沉下去。我把鱼身上的花纹拓在纸上。翻一翻，已经有了"+"、".join(names)+"。"
	if id=="pear_fold" and g.world.get("pear_hairpin",false):
		return "原来最后一朵是娘从鬓边摘下来的。那天我跑过桥，两个人肩挨着肩蹲在石阶上，谁也没告诉我。"
	if id=="ran_with_egret" and g.world.get("egret_lace",false):
		return "我跟白鹭跑回家，娘提起从前的事。爹每回跑到柳桥上，都要蹲下系鞋带。等我跑到前头，他才起身。爹穿的，分明是一双圆口布鞋。"
	if id=="owner" and g.world.has("lamp_tracing"):
		if g.world.has("crescent_side"):return "我沿一头，娘沿另一头。指尖在月牙弯里碰到了。那年爹说，锤子滑了就滑了，歪一点才好认。"
		return "指尖从凹下去的地方滑过，又往上拐了一点。那年我没握稳锤子，爹笑着说，别敲平，留着好认。"
	if id=="rice_two_people":
		var pair:Array=g.world.get("rice_shared_pair",[])
		if pair.size()==2 and g.rice_split.NAMES.has(pair[0]) and g.rice_split.NAMES.has(pair[1]):
			return "这团粢饭是我亲手包的。我先把一份分给"+str(g.rice_split.NAMES[pair[0]])+"，另一份折在荷叶里，后来带给了"+str(g.rice_split.NAMES[pair[1]])+"。"
	if id=="scarf_berth":
		var who:="菜船阿婆" if int(g.world.get("scarf_boat_kind",0))==0 else "竹行船工"
		return "我把红手巾挥了一个来回，"+who+"横住桨等着。我把手巾往石阶一带，船头就转向了西渡低阶。"
	if id=="petal_boat" and g.world.get("petal_ink",false):
		var body:int=g.petal_press.restore(g)[0]
		if body>=0:return "豆子说，小鱼也要分一瓣花。我挑了"+["粉红","杏黄","胭脂红"][body]+"的那一瓣做鱼身，把另两瓣摆成翘起来的尾巴。"
	if id=="paper_boat" and g.world.has("paper_boat_face"):
		return "我和豆子一人牵着一头，把鱼纹纸撑成了船。小鱼贴在外侧船舷上。" if g.world.paper_boat_face=="outside" else "我和豆子一人牵着一头，把鱼纹纸撑成了船。他低下头，在船肚里找到了那尾鱼。"
	if id=="egret_drawing":
		var names:=PackedStringArray()
		for i in 3:
			if g.fieldbook.pages(g).has(g.fieldbook.KIND[i]):names.append(g.fieldbook.NAMES[i])
		return "手记里夹着我在船上描的白鹭。" + "、".join(names) + "。"
	if id=="egret_shown":return "豆子看了我画的「"+str(g.fieldbook.NAMES[clampi(int(g.world.get("egret_shown",0)),0,2)])+"」，蹲到我身边看了好久。"
	if id=="skiff_egret":
		var first:=clampi(int(g.world.get("egret_first_fish",2)),0,3)
		return "我最先在%s看见它俯下身去捉鱼。到了芦湾，白鹭就在听鸟棚这一岸。" % preload("res://skiff_egret.gd").PLACES[first]
	if id=="egret" and g.world.has("egret_bank"):
		var bank:=clampi(int(g.world.egret_bank),0,2)
		return "白鹭在"+str(g.reed_hide.NAMES[(bank+1)%3])+"低着头觅食。我跟着它的翅影，看到它落在"+str(g.reed_hide.NAMES[bank])+"的浅水里。"
	if id=="dock_scoop" and g.notes.has("sill_net_catch"):return "我从后窗用红帕引她下网，又自己到西渡低阶接了绳。沈娘管着另一头，我们一起把旧灯提上来。"
	if id=="sill_net_catch" and g.world.lamp:return "窗边红帕一扬，沈娘就在洄水里兜住了那盏灯。后来我走下低阶，跟她一块把它接上岸。"
	if id=="sill_signal" and g.notes.has("sill_net_catch"):return "她看见了我的红帕，跟着我的手把竹圈沉进洄水里。那盏灯就是这么兜住的。"
	if id=="sill_signal":return "先让沈娘看见红帕，再把桩边的木托指给她。她转身把竹圈送下了水。我得自己下低阶，才能把木托推到她那边。"
	if id=="sill_woman":return "我把身子挪过木棂，看见沈娘在西渡埠头望着水面。出门就能去找她。"
	if id=="sill_float":return "对岸窗子的倒影散成碎光。西渡低阶那一点却跟着一块木托一起晃，岸边的人兴许知道它的来历。"
	if id=="mill_stair":return "靠墙的草鞋印绕开两处泛白的石头，到了拐角就看不见了。我自己走上去，才认出墙后的晾纸架。"
	if id=="mended_net":return "把两处断头兜在同一个旧结上，给它留出一眼水的余地。新补的那段朱线，隔着芦花也认得出来。"
	if id=="needle_home":return "湾心漂着一把吊朱线的木梭。我在水上把它捞起来，挂回了南堤晒网架上的旧木钉。"
	if id=="punt_landing":return g.punt.journal(g.world)
	if id=="returned_bite":return g.returned_bite.journal(g)
	if id=="first_bites":return g.serving.journal(g.world)
	if id=="tide_witness":return g.tide_inquiry.journal(g.world)
	if id=="tide_letter":
		var letter:Dictionary=g.rubbing.tide_letter(g.world)
		if letter.is_empty():return "纸页空着。"
		if letter.get("reviewed",false)==true:return "沈娘指着笺上的印子说：「"+g.rubbing.boatwoman_reading(letter)+"」"
		return "我把两张拓片照着石尺上的高低誊在一页上。下回碰见沈娘，问问她昨夜行船时看见了什么。"
	if id=="tide_print":
		var slip:Dictionary=g.rubbing.saved(g.world)
		if not slip.is_empty():return g.rubbing.describe(slip.slot,slip.mask)
		if not g.rubbing.saved(g.world,"tide_shop_print").is_empty():return "纸夹在茶铺柜台边，隔窗就有风。想再看看，可以回去松开那枚木夹。"
		return "夹页里还留着薄纸的位置。"
	if id=="lamp_imprint":
		var line:="门边有两道浅印。木托一落，两角刚好坐进印子里。"
		if g.world.get("mill_fit_lit",false):line+="灯光贴着门槽落下去。"
		if g.world.get("mill_fit_rope",false):line+="绳头上磨亮的一面，正贴着断钩的铁口。"
		return line
	if g.board.FACTS.has(id):return g.board.FACTS[id]
	if id=="sieve_mark" or (id=="water" and g.world.get("float_proof_site","")=="rail"):return "我把竹筛搁在细屑经过的水路上，又去北渠放木浮。提上来的"+g.Channel.knot_name(g.world.get("sieve_first_knot",0))+"，正是我系的那一块。"
	if g.Channel.FACTS.has(id):return g.Channel.FACTS[id]
	if id=="water" and g.world.get("float_proof_site","")=="west":return "我在北渠放手，又在西渡认出自己的红布。中间有一段藏进了墙根。"
	if g.Map.Quay.EVIDENCE.has(id):return g.Map.Quay.EVIDENCE[id]
	if g.Sketch.FACTS.has(id):return g.Sketch.FACTS[id]
	return g.Story.JOURNAL.get(id,g.Mill.FACTS.get(id,g.Wharf.FACTS.get(id,id)))

static func related(notes:Array,id:String)->Array:
	var result:Array=[]
	for pair in PAIRS:
		if id==pair[0] and notes.has(pair[1]) or id==pair[1] and notes.has(pair[0]):result.append(pair)
	return result
