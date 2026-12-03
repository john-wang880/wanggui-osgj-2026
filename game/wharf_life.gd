extends RefCounted

const SHELF=Rect2(62,443,103,35)
const PERCH=Vector2(149,429)
const STOOL=Vector2(127,515)
const BASKET_DRY=Vector2(205,474)
const BASKET_BLOCK=Vector2(145,483)
const FAR_STOOL=Vector2(77,512)
const MAT=Vector2(174,508)
const FACTS={
	"cat_home":"架子和矮凳上的爪痕是同一只猫留下的。橘子下架以后，西岸网棚的小路通到了染坊。",
	"cat_bell":"沈娘的布卷里滚出一枚小铜铃。橘子抬了一下耳朵，又趴下了。"
}
const LOOK={
	"perch":"架面上两道浅爪印，偏偏都朝着矮凳，背着门口。",
	"basket":"空篓里盘着两圈干绳。门边有一块铺过油布的干地。",
	"stool":"矮凳底上有三道旧抓痕。旁边石板上，四个磨白的点正好对着凳脚。",
	"net_pass":"棚架横在过道上。另一头传来染布人抖布的声音。",
	"dye_pass":"这扇小门通西岸网棚。门那头才是收架子的一侧。"
}

static func entries(g,id:String)->Array:
	var w:Dictionary=g.world
	match id:
		"perch":
			if w.get("cat_home",false):
				if not w.get("bell",false):return [["捡起布卷旁的铜铃","wharf:bell"],["伸手让它闻闻","wharf:nose"]]
				if g.bell_cat.room!="" and (g.bell_cat.room!="street" or g.bell_cat.foot.distance_to(MAT)>48):return [["看看篓旁的小爪印","wharf:tracks"]]
				return [["蹲下看看橘子","wharf:nap"],["伸手让它闻闻","wharf:nose"],["轻摇铜铃，带橘子走走","wharf:listen"]]
			return [["轻声叫它","wharf:call"],["看看它在盯哪里","wharf:paws"],["蹲下给橘子挪地方","wharf:arrange"],["伸手让它闻闻","wharf:nose"]]
		"basket":
			if w.get("cat_home",false):
				if g.bell_cat.room!="" and (g.bell_cat.room!="street" or g.bell_cat.foot.distance_to(MAT)>48):return [["看看篓旁的小爪印","wharf:tracks"]]
				return [["看看篓边的猫","wharf:nap"],["伸手让它闻闻","wharf:nose"]]
			if w.get("basket_aside",false):return [["看看干地上的绳篓","wharf:basket_ok"]]
			return [["把篓搬到门边干地","wharf:move_basket"],["先搁在过道中间","wharf:doorway"]]
		"stool":
			if w.get("cat_home",false):return [["摸摸凳面","wharf:warm"]]
			if w.get("stool_at","")=="marks":return [["退开，给它留条路","wharf:retreat"]]
			return [["把凳脚对准旧磨痕","wharf:stool_marks"],["把凳子摆到架子另一边","wharf:stool_far"]]
		"net_pass","dye_pass":
			if w.get("cat_home",false):return [["穿过网棚小路","wharf:cross"]]
			return [["探看棚架后的路","wharf:pass_closed"]]
	return []

static func observe(g,id:String)->void:
	if g.bell_cat.room!="" and id in ["perch","basket"] and (g.bell_cat.room!="street" or g.bell_cat.foot.distance_to(MAT)>48):
		g.say("阿澄","布卷和空篓还在这里。石板上有几枚小小的爪印。");return
	if g.world.get("cat_home",false) and id in ["net_pass","dye_pass"]:
		g.say("阿澄","网架折进墙角了。透过小门，能看见另一头街上的人。");return
	if id=="perch" and g.world.get("cat_home",false):g.say("阿澄","橘子把爪子全收进肚皮下，耳朵还朝着人的脚步。");return
	g.say("阿澄",LOOK[id])

static func move_basket(g)->void:
	g.world["basket_aside"]=true
	g.local_spots.basket.p=BASKET_DRY
	g.play_foley(preload("res://assets/wood_slide.wav"))

static func place_stool(g,correct:bool)->void:
	g.world["stool_at"]="marks" if correct else "far"
	g.local_spots.stool.p=STOOL if correct else FAR_STOOL
	g.play_foley(preload("res://assets/wood_slide.wav"))

static func act(g,verb:String)->void:
	var w:Dictionary=g.world
	g.screen="walk"
	match verb:
		"nose":g.cat_greeting.open(g);return
		"arrange":g.cat_stool.open(g);return
		"call":
			g.play_foley(preload("res://assets/cat_call.wav"));g.say("阿澄","橘子？……它往架子里缩了缩，眼睛却一直瞄着地上的凳子。")
		"paws":observe(g,"perch")
		"doorway":g.say("阿澄","放这儿，它有路了，人倒出不去。还是给门留个空。")
		"move_basket":move_basket(g);g.alert("空篓挪到了干地。下面露出几处凳脚磨的白印。")
		"basket_ok":g.say("阿澄","绳子没沾水，凳边也腾干净了。")
		"stool_marks","stool_far":
			if not w.get("basket_aside",false):g.say("阿澄","凳腿卡在篓底下，手一松又歪回去了。")
			else:
				var correct:=verb=="stool_marks"
				place_stool(g,correct)
				g.say("阿澄","四只凳脚落进了旧印。橘子探出前爪，又看了看我的脚。" if correct else "橘子伸了伸爪子。这边离架子还是太远。")
		"retreat":g.alert("橘子望着凳前的空地。往旁边让几步。")
		"tracks":g.say("阿澄","爪印到了门槛就往外折。它跟我走过这道染坊小门。" if g.bell_cat.room=="market" else "爪子踩到过道上去了。铃摇过的地方，泥点也跟了一路。")
		"listen":g.bell_cat.start(g);return
		"nap":g.say("阿澄","我还以为你舍不得那块布。原来你惦记着空篓旁边这片太阳。")
		"warm":g.say("阿澄","凳面晒得暖和，灰上面多了两枚小爪印。")
		"bell":
			if not w.get("bell",false):
				w["bell"]=true;g.fact("cat_bell")
				g.play_foley(preload("res://assets/little_bell.wav"));g.say("阿澄","叮。橘子抬了抬耳朵，又把下巴搁回去了。","铃上缠着沈娘的蓝线。我先收好。")
		"cross":
			g.bell_cat.through_gate(g,"market" if g.room=="street" else "street")
			if g.room=="street":g.enter("market",Vector2(211,458),2)
			else:g.enter("street",Vector2(71,495),2)
		"pass_closed":observe(g,g.source)
	g.persist()

static func step_away(g)->void:
	if g.room!="street" or g.world.get("cat_home",false) or g.world.get("stool_at","")!="marks":return
	if g.hero.distance_squared_to(STOOL)<82*82:return
	g.world["cat_home"]=true;g.cat_jump=1.45;g.fact("cat_home")
	g.play_foley(preload("res://assets/cat_call.wav"));g.alert("橘子踩了两下木头，就到了篓边。网棚的小路腾出来了。",4)
	g.persist()
