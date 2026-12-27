extends RefCounted

# Every anchor is a point in the original texture, independent of the crop.
# The final field is the source image’s forward direction along the X axis.
const BREATH = preload("res://art/motions/v3/val_breath.png")
const STRIDE_A = preload("res://art/motions/v3/val_dash_ink_a.png")
const STRIDE_B = preload("res://art/motions/v3/val_dash_ink_b.png")
const SLASH_A = preload("res://art/motions/v3/val_slash_a.png")
const SLASH_B = preload("res://art/motions/v3/val_slash_b.png")
const REVERSE_A = preload("res://art/motions/v3/val_reverse_a.png")
const REVERSE_B = preload("res://art/motions/v3/val_reverse_b.png")
const CROSS_A = preload("res://art/motions/v3/val_cross_a.png")
const CROSS_B = preload("res://art/motions/v3/val_cross_b.png")
const AIR_GUARD = preload("res://art/motions/v3/val_air_guard.png")
const AIR = preload("res://art/motions/v3/val_air.png")
const DANCE_A = preload("res://art/motions/v3/val_dance_a.png")
const DANCE_E = preload("res://art/motions/v3/val_dance_e.png")
const DANCE_F = preload("res://art/motions/v3/val_dance_f.png")
const DANCE_D = preload("res://art/motions/v3/val_dance_d.png")
const DANCE_GROUND = preload("res://art/motions/v3/val_dance_ground.png")

const EXEC_A = preload("res://art/motions/v3/val_execution.png")
const EXEC_B = preload("res://art/motions/v3/val_execution_b.png")

const CLIPS = {
	"idle": [
		[BREATH, Rect2(0, 0, 510, 778), Vector2(256, 753), 0.640, -1],
		[BREATH, Rect2(510, 0, 505, 778), Vector2(761, 753), 0.640, -1],
		[BREATH, Rect2(1015, 0, 505, 778), Vector2(1266, 753), 0.640, -1],
		[BREATH, Rect2(1520, 0, 502, 778), Vector2(1770, 753), 0.640, -1],
	],
	# Body-only cels store closed fist positions in sheet space, angle in
	# degrees and signed camber (saber first, then revolver rapier).
	"walk": [
		[STRIDE_A, Rect2(0,0,836,462), Vector2(320,458), 0.82,-1, [401,29,-27,18,545,210,-7]],
		[STRIDE_A, Rect2(836,0,836,462), Vector2(1109,459), 0.82,-1, [1203,29,-25,18,1327,210,-6]],
		[STRIDE_A, Rect2(0,462,836,479), Vector2(296,921), 0.82,-1, [385,486,-23,18,513,666,-6]],
		[STRIDE_A, Rect2(836,462,836,479), Vector2(1111,920), 0.82,-1, [1200,487,-22,18,1343,665,-8]],
		[STRIDE_B, Rect2(0,0,836,468), Vector2(320,457), 0.82,-1, [406,37,-20,18,520,180,-11]],
		[STRIDE_B, Rect2(836,0,836,468), Vector2(1110,461), 0.82,-1, [1215,44,-18,18,1306,179,-12]],
		[STRIDE_B, Rect2(0,468,836,473), Vector2(296,926), 0.82,-1, [404,516,-20,18,492,647,-11]],
		[STRIDE_B, Rect2(836,468,836,473), Vector2(1111,926), 0.82,-1, [1217,524,-24,18,1305,646,-9]],
	],
	"slash": [
		[SLASH_A, Rect2(0, 0, 836, 460), Vector2(462, 449), 0.960, -1],
		[SLASH_A, Rect2(0, 460, 836, 481), Vector2(357, 930), 1.000, -1],
		[SLASH_A, Rect2(836, 460, 836, 481), Vector2(1307, 930), 1.000, -1],
		[SLASH_B, Rect2(776, 0, 896, 474), Vector2(1289, 465), 1.000, -1],
		[SLASH_B, Rect2(0, 474, 870, 467), Vector2(566, 919), 1.000, -1],
		[SLASH_B, Rect2(870, 474, 802, 467), Vector2(1170, 919), 1.000, -1],
	],
	"reverse": [
		[REVERSE_A, Rect2(836, 0, 836, 470), Vector2(1355, 458), 0.900, -1],
		[REVERSE_A, Rect2(0, 470, 836, 471), Vector2(530, 922), 0.900, -1],
		[REVERSE_A, Rect2(836, 470, 836, 471), Vector2(1324, 919), 0.900, -1],
		[REVERSE_B, Rect2(0, 0, 836, 470), Vector2(518, 456), 1.000, -1],
		[REVERSE_B, Rect2(836, 0, 836, 470), Vector2(1236, 455), 1.020, -1],
		[REVERSE_B, Rect2(0, 470, 836, 471), Vector2(455, 923), 1.030, -1],
	],
	"cross": [
		[CROSS_A, Rect2(836, 0, 836, 480), Vector2(1218, 472), 1.000, -1],
		[CROSS_A, Rect2(0, 480, 836, 461), Vector2(420, 917), 1.000, -1],
		[CROSS_A, Rect2(836, 480, 836, 461), Vector2(1330, 916), 1.000, -1],
		[CROSS_B, Rect2(0, 0, 836, 468), Vector2(496, 454), 0.900, -1],
		[CROSS_B, Rect2(836, 0, 836, 468), Vector2(1320, 457), 0.910, -1],
		[CROSS_B, Rect2(836, 468, 836, 473), Vector2(1239, 925), 0.980, -1],
	],
	"air": [
		[AIR_GUARD, Rect2(0, 0, 836, 466), Vector2(420, 456), 1.070, -1],
		[AIR_GUARD, Rect2(836, 493, 836, 448), Vector2(1230, 900), 1.050, -1],
		[AIR, Rect2(0, 472, 836, 469), Vector2(444, 866), 1.000, -1],
		[AIR, Rect2(836, 464, 836, 477), Vector2(1242, 904), 1.000, -1],
	],
	"dance": [
		[DANCE_A, Rect2(0, 0, 836, 487), Vector2(378, 472), 1.020, -1],
		[DANCE_A, Rect2(836, 0, 836, 487), Vector2(1240, 473), 1.000, -1],
		[DANCE_A, Rect2(0, 487, 836, 454), Vector2(451, 905), 1.000, -1],
		[DANCE_A, Rect2(836, 487, 836, 454), Vector2(1306, 904), 1.000, -1],
		[DANCE_E, Rect2(0, 0, 836, 465), Vector2(436, 383), 1.350, -1],
		[DANCE_E, Rect2(836, 0, 836, 465), Vector2(1197, 405), 1.370, -1],
		[DANCE_E, Rect2(0, 465, 836, 476), Vector2(446, 862), 1.420, -1],
		[DANCE_E, Rect2(836, 465, 836, 476), Vector2(1178, 861), 1.560, -1],
		[DANCE_F, Rect2(0, 0, 766, 477), Vector2(432, 435), 1.290, -1],
		[DANCE_F, Rect2(766, 0, 906, 477), Vector2(1301, 424), 1.250, -1],
		[DANCE_GROUND, Rect2(0, 0, 1254, 635), Vector2(705, 574), 0.674, -1],
		[DANCE_GROUND, Rect2(0, 635, 1254, 619), Vector2(768, 1215), 0.655, -1],
		[DANCE_D, Rect2(0, 0, 780, 465), Vector2(376, 454), 1.040, -1],
		[DANCE_D, Rect2(780, 0, 892, 465), Vector2(1276, 454), 0.990, -1],
		[DANCE_D, Rect2(0, 465, 780, 476), Vector2(407, 923), 0.980, -1],
		[DANCE_D, Rect2(780, 465, 892, 476), Vector2(1283, 928), 1.040, -1],
	],
	"execution": [
		[EXEC_A,Rect2(0,0,627,627),Vector2(234,578),0.85,-1,[349,350,25,14]],
		[EXEC_B,Rect2(0,0,627,627),Vector2(290,545),0.85,-1,[279,123,-23,-12,384,275,-6]],
		[EXEC_A,Rect2(627,0,627,627),Vector2(915,566),0.90,-1,[853,195,-90,12,815,351,150]],
		[EXEC_A,Rect2(0,627,627,627),Vector2(294,1178),0.84,-1,[302,785,-31,-13,386,934,-13]],
		[EXEC_B,Rect2(627,0,627,627),Vector2(898,548),0.87,-1,[804,524,166,11,714,410,167]],
		[EXEC_B,Rect2(0,627,570,627),Vector2(322,1205),0.86,-1,[0,0,0,0,470,840,-26]],
		[EXEC_B,Rect2(570,627,684,627),Vector2(918,1197),0.85,-1,[1024,963,7,-14,610,935,180]],
		[EXEC_A,Rect2(627,627,627,627),Vector2(946,1203),0.85,-1,[1049,986,29,13,760,825,180]],
	],
}
