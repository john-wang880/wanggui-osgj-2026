extends RefCounted
# Walkable outlines follow the stone paving and the raised embankments in the source art.
static var market_polys:Array[PackedVector2Array]=[
	# Landing steps below the western bridge abutment.
	PackedVector2Array([Vector2(397,610),Vector2(465,610),Vector2(450,676),Vector2(445,731),Vector2(383,731)]),
	PackedVector2Array([Vector2(380,167),Vector2(408,167),Vector2(430,265),Vector2(415,305),Vector2(374,305),Vector2(385,255)]),
	PackedVector2Array([Vector2(1005,246),Vector2(1120,238),Vector2(1196,273),Vector2(1232,284),Vector2(1322,266),Vector2(1386,283),Vector2(1447,301),Vector2(1502,330),Vector2(1495,349),Vector2(1386,351),Vector2(1302,341),Vector2(1267,369),Vector2(1160,386),Vector2(1042,379),Vector2(983,314)]),
	PackedVector2Array([Vector2(1210,642),Vector2(1343,634),Vector2(1406,625),Vector2(1504,620),Vector2(1511,701),Vector2(1460,722),Vector2(1376,715),Vector2(1287,756),Vector2(1203,696)]),
	PackedVector2Array([Vector2(407,208),Vector2(485,195),Vector2(488,266),Vector2(540,264),Vector2(538,298),Vector2(501,309),Vector2(494,389),Vector2(513,412),Vector2(507,505),Vector2(491,585),Vector2(477,626),Vector2(407,623),Vector2(377,721),Vector2(318,745),Vector2(281,816),Vector2(302,1008),Vector2(162,1008),Vector2(175,822),Vector2(34,825),Vector2(37,748),Vector2(131,716),Vector2(152,662),Vector2(172,640),Vector2(192,594),Vector2(184,488),Vector2(157,477),Vector2(145,347),Vector2(209,324),Vector2(285,301),Vector2(400,292)]),
	PackedVector2Array([Vector2(480,412),Vector2(624,387),Vector2(700,377),Vector2(808,376),Vector2(925,383),Vector2(1048,416),Vector2(1049,489),Vector2(935,468),Vector2(821,453),Vector2(692,456),Vector2(599,471),Vector2(482,497)]),
	PackedVector2Array([Vector2(954,38),Vector2(1039,33),Vector2(1034,144),Vector2(1071,178),Vector2(1129,197),Vector2(1120,248),Vector2(1188,275),Vector2(1206,338),Vector2(1284,355),Vector2(1263,380),Vector2(1163,405),Vector2(1180,491),Vector2(1184,584),Vector2(1212,626),Vector2(1370,646),Vector2(1437,639),Vector2(1470,680),Vector2(1430,728),Vector2(1359,736),Vector2(1336,792),Vector2(1391,1010),Vector2(1244,1010),Vector2(1236,834),Vector2(1218,764),Vector2(1169,726),Vector2(1148,671),Vector2(1006,656),Vector2(1007,600),Vector2(991,547),Vector2(983,493),Vector2(958,450),Vector2(948,320),Vector2(946,256),Vector2(980,232),Vector2(973,184),Vector2(937,170)]),
	PackedVector2Array([Vector2(385,620),Vector2(464,619),Vector2(445,733),Vector2(393,737)]),
	PackedVector2Array([Vector2(1096,653),Vector2(1156,664),Vector2(1160,750),Vector2(1105,753)]),
	PackedVector2Array([Vector2(150,477),Vector2(178,443),Vector2(218,441),Vector2(215,418),Vector2(240,413),Vector2(349,423),Vector2(379,404),Vector2(403,348),Vector2(480,334),Vector2(500,377),Vector2(487,479),Vector2(300,506),Vector2(180,503)])
]
const TEA_TABLE=Rect2(1211,284,95,43)
const TABLE=Rect2(207,353,158,66)
const RAFT=Rect2(506,470,610,31)
const RAMP=Rect2(413,470,100,31)
static var marsh_routes:Array=[
	[28.8,PackedVector2Array([Vector2(85,11),Vector2(123,69),Vector2(102,122),Vector2(155,160),Vector2(211,186),Vector2(251,234),Vector2(334,222),Vector2(510,222),Vector2(648,187),Vector2(784,184),Vector2(944,203),Vector2(1080,219),Vector2(1186,232),Vector2(1312,245),Vector2(1358,200),Vector2(1410,150),Vector2(1514,102)])],
	[25.6,PackedVector2Array([Vector2(254,234),Vector2(240,269),Vector2(187,304),Vector2(157,350),Vector2(165,397),Vector2(192,435),Vector2(190,474),Vector2(141,509),Vector2(99,541),Vector2(74,592),Vector2(80,645),Vector2(104,696),Vector2(152,723),Vector2(246,747),Vector2(360,768),Vector2(448,803),Vector2(560,813)])],
	[27.200000000000003,PackedVector2Array([Vector2(547,811),Vector2(678,827),Vector2(816,835),Vector2(939,834),Vector2(1050,797),Vector2(1136,770),Vector2(1254,758),Vector2(1344,730),Vector2(1392,704),Vector2(1413,656),Vector2(1429,595),Vector2(1442,550),Vector2(1456,515),Vector2(1400,493),Vector2(1322,472),Vector2(1246,458)])],
	[24,PackedVector2Array([Vector2(1318,243),Vector2(1352,285),Vector2(1395,317),Vector2(1435,333),Vector2(1477,368),Vector2(1485,414),Vector2(1491,478),Vector2(1454,515)])],
	[19.200000000000003,PackedVector2Array([Vector2(1246,456),Vector2(1245,429),Vector2(1258,400),Vector2(1278,389),Vector2(1299,411),Vector2(1333,443),Vector2(1405,474),Vector2(1459,504)])],
	[17.6,PackedVector2Array([Vector2(187,478),Vector2(256,478),Vector2(307,485),Vector2(418,485)])],
	[17.6,PackedVector2Array([Vector2(1114,485),Vector2(1181,485),Vector2(1238,472),Vector2(1264,466)])],
	[24,PackedVector2Array([Vector2(200,723),Vector2(259,717),Vector2(331,723),Vector2(400,741),Vector2(365,774)])],
	[19.200000000000003,PackedVector2Array([Vector2(1163,229),Vector2(1190,203),Vector2(1218,176),Vector2(1235,149)])]
]
static func marsh_paths()->Array[PackedVector2Array]:
	var result:Array[PackedVector2Array]=[]
	for band in marsh_routes:
		result.append_array(Geometry2D.offset_polyline(band[1],band[0],Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND))
	return result

