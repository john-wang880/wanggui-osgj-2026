extends RefCounted

# Each row is a journal question, an observation, a suggestion, and the actual input.
const CLUES = {
	"lamp_fit":["这盏灯原来搁在哪儿？","门框和石阶都淋了雨。灯要是搁过，总该留下点什么。","看看哪一处能托住整块木底，再把绳头和断钩贴在一起。","带灯走到断钩旁按 E，选「把木托放回去试试」。A 看低槽，E 放下；再按 E 取回，R 对绳口。"],
	"sketch":["豆子为什么把桥画成鱼？","他画的是坐船时看见的样子。他和娘在纸坊等船时，躲在晒纸架边。","试试西渡比桥面低的石阶。纸坊那边，从晒纸架之间望向渡台。","在西渡低阶系船石和纸坊晒纸架间各按 R，对上草图再按 R 添一笔。两处先后都行。"],
	"sketch_board":["怎样把豆子的记忆连成一条路？","手里的三张纸，背后都留着话。","上船在纸坊，过桥在河中，上岸是西渡。","在豆子身边摊开归路图，R 翻到背面，A / D 选位、E 拿放，排好按 Enter。"],
	"sketch_hang":["归路图该挂哪儿？","豆子想让后来的人也能看见。","西渡有展架，茶铺有空墙。带着图去喜欢的一处。","走到西渡展架或桥东茶铺侧墙，按 E 试放。再按 E 夹牢。"],
	"court_hand":["我手上这件东西往哪放？","布边有孔，竹筐是口大底小。抬头看墙，再低头看檐下。","就近的墙钩能挂布耳；大干筐可以套住小筐。东西不用搬到对岸。","拿布走到墙钩旁按 E；提筐走到檐下干筐旁按 E。也能回原处把东西放下。"],
	"court_done":["缸边的走道通哪里？","石阶那头传来量布的木轮声，另一边是南市。","去楼廊能从南埠后梯下街。朝对面的布帘走能回染坊外院。","沿清出来的一侧走过去，在门口按 E，也可以径直走出去。"],
	"court":["从哪边能绕过染缸？","雨停了，布底还往下滴水。染缸另一面放着两只空筐。","布边有扣眼，两头墙上都留了钩。空筐的边沿比檐下的干筐小一圈。","贴近布角或空筐按 E。用 WASD 走到同侧的墙钩或干筐旁，再按 E 放稳。"],
	"hinge_up":["这道渠平时怎么过？","水两边的石路正对着。竖起来的板底还拴着一根绳。","顺绳往墙上看。若带了长钩，也能在板脚够到拉环。","拿着长钩在拉环旁按 E，或先取墙脚绳圈，再上短阶套墙环。茶伯也能扶绳。"],
	"hinge_down":["板头怎么还会动？","板虽落进石槽，脚边那根短链还垂着。","看看链子末端，板脚和岸边各有一只孔。","到西岸锁销旁按 E，S 压平板脚，D 向右送销。"],
	"hinge_open":["从这里到染坊有多远？","插销已经扣住。石路和木板现在连在一起。","沿木纹走到对岸。蓝布晾着的那边通染坊，另一边回茶铺。","用 WASD 穿过去。按 G 可以从水街图上选择回访地点。"],
	"hinge_east":["隔岸那块板从哪边放？","承托石在脚下。拉环和销链都挂在茶铺那一岸。","可以原路从外院上水街，进茶铺后廊找拉环。","返回染坊，经过水街到背侧内埠，沿石廊往东走到后渠。"],
	"quay_away":["这会儿船去了哪里？","泊位旁只有一圈解下的缆，船已经离岸。","沈娘去了纸坊，茶铺后窗还在。要找这条船，可以到纸坊看。","要听当时的事，找茶伯说话；要去登船，去纸坊的渡台。"],
	"quay":["茶铺后窗到底望得见什么？","去窗前试试。石窗沿比船里的座板高。","从两侧石梯都能走到水面，把船边的小牌翻过来看。","在木案旁按 R 看钉脚，若旧灯在手，按 E 把木托放到案沿比较。"],
	"shed":["棚里的路从哪儿绕？","池子边有脚印。西边的石阶和东边的蓝布帘都有人走过。","北边能绕过修网台。临水木板上的湿网也能从两边够到。","站到下纲侧边按 E，把湿网挽到桩上，就能沿前排木板直走。"],
	"loft":["从哪里上窗边去？","桌下的木轮把地板磨出了两道浅槽。","两边靠墙都能绕过去。若想从正中间穿，就去扶住带轮的量布案。","靠近量布案按 E 挪开。走到后墙中间的窗边，按 E 推窗，A / D 看不同的街口。"],
	"cloth":["整枝花怎么缺了一截？","布是发灰了，可中间还压着一道更浅的颜色。","绕到布架右边，看看近处的夹子和远处的夹子各夹着什么。","布架边按 R。A 选后杆，E 翻花布；D 选前杆，E 移纱。也可以先动前杆。"],
	"cat":["橘子在等什么？","一叫它，它就缩回去。它盯着地上哪一处？","空篓挡着旧凳。架面和凳脚旁边，都有旧日留下的印子。","把绳篓搬到门边干地，凳脚对准旧磨痕，再用 WASD 让开凳前的路。"],
	"sheet":["这张纸上有花纹吗？","纸槽边留着一截薄薄的纸角。","稍微斜过来，看看透光的地方。","到纸槽按 E 举起纸，连续按两次 A 或 D，迎光看看。"],
	"frame":["纸框挡住了什么？","框子底下露出一级石阶。","墙根那道干印，和纸框一样宽。","在纸框旁按 E，把空框立到墙根，再沿石阶向右走。"],
	"meet":["爹，你在这儿吗？","晒纸架下有人歇脚。那个挽着裤脚的人正朝这边看。","从窄阶往右走，听爹自己说说。","走到陈和身边按 E，问他的脚还疼不疼。"],
	"crew":["怎样带三个人过河？","窄阶能侧着走一个人。两个人并肩，就没地方落脚了。","西渡的沈娘熟悉外河。她的船能靠在纸坊外侧。","回西渡木埠找沈娘，选「请沈娘从外河接人」。"],
	"boards":["检修盖为什么总落下来？","铁环在盖底下，从石岸探手够不到。","长板能顶起盖。短板换个方向，能让人站上侧台。","把长板支在盖下，短板搭回侧台。按 Q 拿好长钩，走上侧台，到铁环旁按 E。"],
	"ramp":["怎样让爹扶着栏杆走？","铁环已经扣住，长板可以抽出来了。","沿岸往船头看，中间需要平板，最后一级需要斜坡。","长板横搭通路槽，短板翻作缓坡。"],
	"low_light":["豆子能看清最后一级吗？","我站在这里看得见的光，蹲下去还在吗？","问问豆子，到船头再看一眼。盖檐会挡住高钩的光。","在纸坊灯座按 E，把灯挪到矮柱上。"],
	"board":["可以走了吗？","台口到船边，已经有了一段连续的亮路。","沈娘扶着船。告诉她，岸上准备好了。","走到纸坊船边和沈娘说话，选「可以接人了」。"],
	"homeward":["娘还留着饭吗？","西渡的缆绳又系上了。爹就在岸上。","可以陪爹再坐会儿，也可以自己先推开家门。","回家跟娘说话，选「把爹的碗翻过来」。"],
	"home": ["爹是什么时候走的？", "爹的椅子空着。娘在灶边，听着门外的动静。", "爹出门前兴许跟娘交代过。", "走到娘身边按 E，选「问爹几时离的家」。"],
	"west": ["西渡还有谁在等船？", "雨过了，西渡还有人守着泊位。", "沿西岸往南走，下到木埠。沈娘常在那儿收缆绳。", "到沈娘身边按 E，选「问起西渡的木托」。按 G 可以给西渡木埠标路。"],
	"borrow": ["隔着这截水，怎么够到木托？", "桩拦住了木托，手却还差一截。", "看看沈娘身旁的借用台。船家平时怎么够远处的缆绳？", "到借用台按 E，选「拿起借用台上的长钩」。借来就已经拿在手里了。"],
	"scoop":["兜网怎么接住木托？","网圈在低阶南边。沈娘手边的那根缆一直牵着网。","从网口看过去，浮枝把托板拦在水面上。","在桩边按 E 下网。先拨枝，再用竹竿顶托板，木托进网后按 E 握缆。用左右转动蓝结，把窄头送过木桩，再横放到岸边。"],
	"low": ["从哪一级岸边够得着？", "钩够长了，站得太高还是使不上力。", "沿借用台往南走两级。贴着水面的木阶离木托最近。", "在低木阶按 E 伸出长钩，先拨开浮枝，再用 A / D 找到木托侧环。"],
	"equip_hook": ["长钩放哪儿了？", "长钩还在行囊里，眼下腾一只手就能拿。", "按 Q 打开行囊，用 W / S 找到长钩。", "选中「长钩」按 E 拿好。回到低木阶，靠近木托再按一次 E。"],
	"lamp": ["这是我补过的那盏灯吗？", "灯罩都长得差不多。爹那盏，有我亲手敲过的地方。", "把灯翻个面，看看底下补片上的印子。", "按 Q，选中「木托旧灯」按 R，翻看补片。托住灯身往下翻，认一认铜片上弯弯的锤印。"],
	"bridge": ["桥上听得清什么？", "站在两岸中间，也许能分清水街的动静从哪边来。", "走到柳桥桥心，扶栏听一会儿。", "到桥心按 R，边走边听。木片旁按住 E，听听木响还在不在。"],
	"plank": ["会是爹的船在响吗？", "笃、笃。桩边那块木片也晃了两下。", "要是把木片按住，那两下还会响吗？", "靠近木片按住 E，听一会儿，再松开 E。"],
	"float": ["钻进墙底的水，从哪儿出来？", "水一进墙根就看不见了。岸边倒有几片刨花。", "挑块木片，给它做个记号。这样它再漂出来，一眼就能认得。", "到茶铺西侧的北侧小渠按 E，选「取木片，系一条红布」。"],
	"launch": ["带红布的木片该从哪头放？", "有一头往外吐刨花，另一头的水却往墙底下钻。", "走到北侧小渠，在水钻进墙以前把木片放下。", "北侧小渠旁按 E。手里拿着木浮就会放下，否则选「把红布木浮放入北渠」。"],
	"drifting": ["那点红色会在哪里冒出来？", "红布已经绕过石角了。岸上还能沿墙跟一段。", "沿墙往南走，到吐水的石嘴，留心旁边打转的水。", "在墙脚吐水口等一会儿，再按 E 选「看回水槽里的漂物」。"],
	"westcatch":["桥影过后，红布会靠哪一岸？","西渡低阶旁有个旧岸桩，枝杈上常挂着黄叶。","从柳桥回西岸，贴着水往低阶走。","在西渡点拦枝，顺着枝尖带开挂住的布尾，再把木片拖上左边石阶。也可用方向键和 E。"],
	"southcatch":["墙外这股水把木片带到哪儿？","沿石槽向南，那里有一片浅水。","沿临河雨沟往南走，到南埠石阶低头找找。","南埠石阶旁按 E，查看沟沿，或拾起从墙脚漂来的红布。"],
	"catch": ["回水槽留住了什么？", "石嘴旁的水在打转。有什么被兜在里头了？", "蹲近一点，辨辨漂物上有没有自己做的记号。", "靠近墙脚吐水口按 E，选「看回水槽里的漂物」。"],
	"gate": ["门从哪一侧闩住了？", "两扇门贴在一起，一扇是实板，一扇有透光的小格。", "靠有格孔的那一边，用 R 看看里面的门闩。", "西渡借长钩。格门左端垂着一只提耳，钩住往上托。"],
	"hook_gate": ["钩尖能从哪儿伸进去？", "实板挡得严，右手边的格孔却透着光。", "透过格孔找横闩。钩子得从这一侧伸进去。", "到格门前按 E。从左格钩住提耳往上拖，也可以按 A、E，再按几下 ↑。"],
	"open_gate": ["门后有人走过吗？", "门闩抬起来了。推开门就能看见背巷。", "穿过格门，沿着茶铺背墙往里走。", "靠近后巷格门按 E，选「穿过格门」。"],
	"adu": ["巷里那人从哪儿来？", "一个人抱着用布包好的东西，草鞋还是湿的。", "去问问他，这一路有没有碰见爹。", "走到阿渡身边按 E，选「问他从哪儿来」。"],
	"news": ["怎么让娘早些听到这个消息？", "阿渡见着爹了。娘还在家等。", "回到灶边，把纸坊里听来的事亲口告诉她。", "按 G 可以给「阿澄家」标路。回家后和娘说话，选「告诉娘阿渡捎来的消息」。"],
	"landing": ["阿渡说的窄阶在哪儿？", "屋墙边有一串湿脚印，走到高处就拐了弯。", "在后巷从阿渡身边往东走，沿脚印上靠墙的窄阶。", "沿着鞋印走上画里的石阶，走到顶会进入纸坊。湿处可以慢走。也可在阶下按 E 选「沿脚印走到检修道口」。"],
	"dye": ["这幅布的另一面是什么？", "蓝布被风掀起了一个角，背面的颜色好像不一样。", "布边穿着绳。顺手翻一面，也许就看清了。", "在染坊晾布架旁按 E，选「翻一下晾布」。"],
	"gauge": ["昨夜的水涨到哪一级？", "水尺上钉着颗铜钉，石阶上干湿两色。", "蹲低些，把铜钉、湿线和眼前的水面放在一起看。", "到南市东岸的石刻水尺旁按 E，选「蹲下比一比水线」。"],
	"reeds": ["这片芦苇记得昨夜的水位吗？", "苇秆底下挂着水草，倒像有人把它们排在了一条线上。", "沿芦湾北堤找那丛芦根，拨开看看水草挂得有多高。", "靠近「芦根水痕」按 E，选「拨开芦根看水痕」。"],
	"tide": ["两处水痕，能讲给谁听？", "南市的石阶和芦根留着同一夜的水印。", "茶伯守在屋里。他也许想知道下游现在是什么样子。", "到桥东茶铺找茶伯，按 E 选「说起两处水痕」。"],
	"rope": ["这根绳子牵着什么？", "一根绳越过水面，另一头搭在跳板上。", "在桩头收绳，看看浮排和岸之间那块板子。", "在西桩卷绳或浮排扣绳旁按 E，选「收绳，放下浮桥跳板」。"],
	"bird": ["棚下那团白影动了吗？", "苇丛里露出一点白。隔着这层叶子，看不清。", "靠着棚柱站一会儿，留心左边的水面。", "点棚子，或靠近按 E 选「靠着棚柱静静看水面」。先找重复漾开的水圈。"],
	"watching": ["白影往哪边去了？", "尖嘴点一下，水就漾一下。", "它飞过去以后，换个地方找找直起来的长脖子。", "点岸边靠近，再点白影细看。按 R 看全湾，换一处再试。"],
	"wall": ["石拱下的木门能开吗？", "一截绳头垂在门环上，就在堤的这一侧。", "摸摸那道绳结，看看门扇往哪边开。", "在北堤堡门按 E，选「解下绳扣，推开堡门」。"],
	"pass_wall": ["石拱后面通到哪儿？", "绳扣已经解开。门另一头就是茶铺后巷。", "推开北堤的门，可以沿茶铺背墙找人。", "靠近北堤堡门按 E，选「穿过沿墙小门」。"],
	"tea": ["茶伯整天坐在这里，听见过什么？", "炉子紧靠河墙，桥东的动静屋里也听得见。", "问问茶伯，他听见响动时，有没有看见人。", "在茶伯身边按 E，选「问桥东的响声」。"],
	"roam": ["还有哪处想再走走？", "翻翻上面的见闻。想再看哪一处，就在那里多待一会儿。", "合上手记按 G，看看水街图上还有哪处想去。", "在水街图用 W / S 选地点，按 E 标路。沿小地图的青线走，菱形是要找的地方。"]
}

static func dock(g)->String:
	if g.world.lamp:return "bridge" if g.world.identified else "lamp"
	if not g.world.hook:return "borrow"
	return "low" if g.active=="hook" else "equip_hook"

static func water(g)->String:
	if g.Channel.course(g) in [g.Channel.GUTTER,g.Channel.OUT] and g.world.drift!="none":return "southcatch"
	if g.Channel.course(g)==g.Channel.NORTH and (g.world.drift=="caught" or g.world.drift=="moving" and g.float_left<6.05):return "westcatch"
	if g.world.drift=="moving":return "drifting"
	if g.world.drift=="caught":return "catch"
	return "launch" if g.world.rag else "float"

static func gate(g)->String:
	if g.world.gate_open:return "open_gate"
	return "hook_gate" if g.world.hook else "gate"

static func topic(g)->String:
	if g.guide_target!="":
		var next:Dictionary=g.guided_spot()
		if not next.is_empty():return "pin/%s/%s/%s" % [g.guide_target,g.room,next.id]
	var id:String=g.closest().get("id","")
	if g.world.get("sketch_started",false) and g.world.get("sketch_site","")=="" and (id in ["douzi","chengsu"] or g.Sketch.LOOKOUTS.has(id) or g.Sketch.BOARDS.has(id)):
		if g.world.get("sketch_ready",false):return "sketch_hang"
		return "sketch_board" if g.Sketch.knows_both(g) else "sketch"
	if g.room=="court":
		if not str(g.world.get("yard_load","")).is_empty():return "court_hand"
		return "court_done" if g.Map.Court.layout(g.world)!=0 else "court"
	if g.room=="hinge":
		if g.board.locked(g.world):return "hinge_open"
		if g.hero.x>=g.board.EAST:return "hinge_east"
		return "hinge_down" if g.board.down(g.world) else "hinge_up"
	if g.room=="quay" or id=="tea_sill":return "quay" if g.Map.Quay.moored(g.world) else "quay_away"
	if g.room=="shed":return "shed"
	if g.room=="loft":return "loft"
	if not g.world.lamp and (id=="scoop_post" or (id=="boatwoman" and g.world.get("landing_partner",false))):return "scoop"
	if id in ["perch","stool","basket","net_pass"] and not g.world.get("cat_home",false):return "cat"
	if id=="sheet" and not g.notes.has("watermark"):return "sheet"
	if id=="iron" and g.fit.carried(g.world) and not g.notes.has("lamp_imprint"):return "lamp_fit"
	if g.world.get("rescued",false) and g.room in ["home","street","alley","mill"]:return "roam" if g.world.get("supper",false) else "homeward"
	if g.room=="mill":
		if not g.world.get("frame_dry",false):return "frame"
		if not g.world.get("met_father",false):return "meet"
		if not g.world.get("crew",false):return "crew"
		if id in ["lightstand","douzi","prow"] and g.world.get("lamp_seat","bag")!="low":return "low_light"
		if not g.world.get("clipped",false):return "boards"
		if not g.Mill.ready(g.world):return "ramp"
		return "board" if g.world.get("lamp_seat","bag")=="low" else "low_light"
	if g.world.get("met_father",false) and g.room in ["street","home","tea","alley"]:return "landing" if g.world.get("crew",false) else "crew"
	if g.seen_end and g.room=="alley":return "landing"
	match g.room:
		"home":
			if g.notes.has("report"):return after_report(g)
			if g.world.lamp and not g.world.identified:return "lamp"
			if g.world.identified:return "bridge" if not g.notes.has("bridge") else gate(g)
			if g.told.has("west_piling") or g.world.hook:return dock(g)
			return "west" if g.told.has("departure") else "home"
		"market":
			if id in ["gauze_clip","swatch_table","xiaoman"] and not g.notes.has("cloth_vine"):return "cloth"
			if id=="dyer" and not g.notes.has("dye"):return "dye"
			if id=="gauge" and not g.notes.has("gauge"):return "gauge"
			if not g.notes.has("gauge"):return "gauge" if g.hero.x>=768 or g.notes.has("dye") or g.notes.has("reedline") else "dye"
			if not g.notes.has("reedline"):return "reeds"
			if not g.notes.has("dye"):return "dye"
			if not g.told.has("tea_tide"):return "tide"
			return "roam"
		"marsh":
			if id=="blind" and (g.screen=="reed_hide" or g.world.has("egret_follow")) and not g.notes.has("egret"):return "watching"
			if id=="blind" and not g.notes.has("egret"):return "bird"
			if id in ["winch","raftpin"] and not g.world.get("gangway",false):return "rope"
			if id=="wallgate" and not g.notes.has("report"):return "pass_wall" if g.world.get("towpath",false) else "wall"
			if not g.notes.has("reedline"):return "reeds"
			if not g.notes.has("gauge"):return "gauge"
			if not g.notes.has("egret"):return "bird"
			if not g.world.get("gangway",false):return "rope"
			if not g.told.has("tea_tide"):return "tide"
			return "roam"
		"alley":
			if not g.notes.has("report"):return "adu"
			if not g.seen_end:return "landing"
			return "roam" if g.told.has("mother") else "news"
		"tea":
			if g.notes.has("tidepair") and not g.told.has("tea_tide"):return "tide"
			if g.notes.has("report"):return after_report(g)
			if not g.notes.has("tea"):return "tea"
			if not g.notes.has("water"):return water(g)
			return gate(g)
	if id=="boatwoman" and not g.told.has("west_piling") and not g.world.hook and not g.world.lamp and not g.notes.has("report"):return "west"
	if id in ["rack","lamp","upper","boatwoman"] and not g.world.identified and not g.notes.has("report"):return dock(g)
	if id=="plank" and not g.notes.has("plank"):return "plank"
	if id in ["inlet","outlet","ditch","drift_west","channel_slabs","channel_south"] and not g.notes.has("water"):return water(g)
	if g.notes.has("report"):return after_report(g)
	if id in ["gate","gateface"]:return gate(g)
	if g.world.gate_open:return "open_gate"
	if g.notes.has("water"):return gate(g)
	if g.world.rag or g.notes.has("mouth") or g.notes.has("plank"):return water(g)
	if g.notes.has("bridge") or g.notes.has("tea"):return "plank"
	if g.world.lamp or g.world.hook:return dock(g)
	if id=="bridge":return "bridge"
	if g.told.has("west_piling"):return "borrow"
	return "west"

static func after_report(g)->String:
	if not g.told.has("mother"):return "news"
	return "landing"

static func bearing(delta:Vector2)->String:
	return ["东","东南","南","西南","西","西北","北","东北"][posmod(roundi(delta.angle()/(PI/4)),8)]

static func first_leg(g,next:Dictionary)->String:
	var nav=g.minimap.walking_route
	if not g.show_minimap or nav.area!=g.room or nav.target!=next.id:return ""
	for i in range(1,nav.points.size()):
		var delta:Vector2=nav.points[i]-g.hero
		if delta.length_squared()>18*18:return bearing(delta)
	return ""

static func pin_step(g)->String:
	var next:Dictionary=g.guided_spot()
	if next.is_empty():return ""
	var name_:String=g.route_name()
	if next.id==g.Mark.ID:
		var blocked:String=g.Mark.obstruction(g)
		if not blocked.is_empty():return blocked
		var path=g.minimap.walking_route
		if path.area==g.room and path.target==next.id and path.built and path.last_start!=Vector2.INF and path.points.is_empty():return "中间的路断开了。先看看踏板和门，记号还在原处。"
	if g.guide_target==g.Mark.ID and g.Mark.other_bank_exit(g)!="":
		return "落脚处在对面。先走「"+str(next.label)+"」，从另一头绕过去。"
	if g.scene_walk.at_pin(g, next.id):
		return name_ + " · E  " + str(next.label)
	if g.room == "street" and next.id in ["tea", "home"]:
		var bank: String = g.Mark.chart_node(g.room, g.hero)
		if bank == "west" and next.id == "tea": return name_ + " · 过柳桥，到东岸"
		if bank == "east" and next.id == "home": return name_ + " · 过柳桥，到西岸"
	var leg:=first_leg(g,next)
	if leg!="":return "%s · 先往%s走" % [name_,leg]
	if g.room==g.Guide.room_for(g,g.guide_target):
		return name_+"就在这一带。"+("沿青线走。" if g.show_minimap else "按 M 展开小地图。")
	return "去%s · %s" % [name_,next.label]

static func hint(g,key:String,level:int)->String:
	if not key.begins_with("pin/"):return CLUES[key][level]
	if level==0:return "去"+g.route_name()+"怎么走？"
	if level==1:return pin_step(g)
	if g.guide_target==g.Mark.ID and g.map_mark.room==g.room:
		var exit_id:String=g.Mark.other_bank_exit(g)
		if not exit_id.is_empty():
			var door:Dictionary=g.local_spots[exit_id]
			return "先走「"+str(door.label)+"」，从另一侧的入口回来。"
		var blocked:String=g.Mark.obstruction(g)
		if not blocked.is_empty():return blocked
		if level==3:
			if g.map_mark.get("from_map",false):return "沿线走到小地图上圈下的位置，到了就会收起青线。"
			return "走回小地图上笔尖落下的位置。脚踩到原处，青线就会收起。"
	if level==2:
		var spot:Dictionary=g.guided_spot()
		var towards:=bearing(spot.p-g.hero)
		var leg:=first_leg(g,spot)
		if leg!="":return "路标在"+towards+"面。从脚下先往"+leg+"走，转弯处跟着青线。"
		return "路标在"+towards+"面。"+("合上手记，看看青线往哪条路拐。" if g.show_minimap else "按 M 展开小地图看路。")
	var next:Dictionary=g.guided_spot()
	if g.room==g.Guide.room_for(g,g.guide_target):return "走到「"+str(next.label)+"」旁，路签会自动收起。"
	return "沿小地图的青线，走到「"+str(next.label)+"」旁，按 E。小地图收起时按 M 展开。"
