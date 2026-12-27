extends RefCounted

# Each cel holds a sheet, source rectangle, pivot in sheet pixels, scale and facing.
# The authored sprites face left. Impact indices below start at zero.
const CLIPS = {
	# 8 phases. The fifth pose floats 44 source pixels above its virtual floor.
	"walk": [
		[preload("res://art/motions/v3/sas_walk_a.png"), Rect2(73, 18, 749, 444), Vector2(356, 446), 0.927, -1],
		[preload("res://art/motions/v3/sas_walk_a.png"), Rect2(907, 56, 724, 404), Vector2(1159, 441), 0.914, -1],
		[preload("res://art/motions/v3/sas_walk_a.png"), Rect2(144, 469, 678, 464), Vector2(353, 914), 0.94, -1],
		[preload("res://art/motions/v3/sas_walk_a.png"), Rect2(944, 470, 691, 462), Vector2(1186, 914), 0.92, -1],
		[preload("res://art/motions/v3/sas_walk_b.png"), Rect2(98, 43, 718, 407), Vector2(342, 429), 0.925, -1],
		[preload("res://art/motions/v3/sas_walk_b.png"), Rect2(924, 38, 706, 423), Vector2(1160, 440), 0.948, -1],
		[preload("res://art/motions/v3/sas_walk_b.png"), Rect2(95, 512, 700, 411), Vector2(344, 906), 0.948, -1],
		[preload("res://art/motions/v3/sas_walk_b.png"), Rect2(928, 475, 706, 454), Vector2(1157, 913), 0.945, -1],
	],
	# Impact 4. Raised over shoulder, overhead, left through torso and down to the ground.
	"slash": [
		[preload("res://art/motions/v3/sas_slash_a.png"), Rect2(149, 2, 416, 462), Vector2(435, 455), 1.08, -1],
		[preload("res://art/motions/v3/sas_slash_a.png"), Rect2(1082, 20, 490, 444), Vector2(1254, 455), 1.075, -1],
		[preload("res://art/motions/v3/sas_slash_a.png"), Rect2(248, 464, 439, 476), Vector2(442, 923), 1.16, -1],
		[preload("res://art/motions/v3/sas_slash_a.png"), Rect2(926, 473, 559, 466), Vector2(1272, 923), 1.155, -1],
		[preload("res://art/motions/v3/sas_slash_b.png"), Rect2(11, 7, 794, 458), Vector2(544, 451), 0.96, -1],
		[preload("res://art/motions/v3/sas_slash_b.png"), Rect2(860, 42, 767, 424), Vector2(1347, 451), 0.96, -1],
		[preload("res://art/motions/v3/sas_slash_b.png"), Rect2(19, 564, 805, 368), Vector2(531, 911), 0.94, -1],
	],
	# Impact 3. From the low left diagonal to a waist-level sweep and an upper left cut.
	"reverse": [
		[preload("res://art/motions/v3/sas_reverse_a.png"), Rect2(160, 4, 652, 488), Vector2(425, 471), 0.945, -1],
		[preload("res://art/motions/v3/sas_reverse_a.png"), Rect2(1044, 14, 491, 476), Vector2(1270, 469), 0.945, -1],
		[preload("res://art/motions/v3/sas_reverse_a.png"), Rect2(21, 548, 679, 388), Vector2(472, 916), 0.944, -1],
		[preload("res://art/motions/v3/sas_reverse_a.png"), Rect2(834, 512, 717, 423), Vector2(1294, 918), 0.925, -1],
		[preload("res://art/motions/v3/sas_reverse_b.png"), Rect2(37, 29, 695, 426), Vector2(492, 437), 1.005, -1],
		[preload("res://art/motions/v3/sas_reverse_b.png"), Rect2(904, 1, 613, 461), Vector2(1293, 446), 1.005, -1],
		[preload("res://art/motions/v3/sas_reverse_b.png"), Rect2(158, 457, 521, 483), Vector2(453, 928), 1.075, -1],
		[preload("res://art/motions/v3/sas_reverse_b.png"), Rect2(1070, 475, 334, 464), Vector2(1277, 926), 1.043, -1],
	],
	# Impact 3. The draw travels left, then up slightly and across the ankle line.
	"cross": [
		[preload("res://art/motions/v3/sas_cross_a.png"), Rect2(282, 0, 325, 505), Vector2(418, 487), 0.975, -1],
		[preload("res://art/motions/v3/sas_cross_a.png"), Rect2(1068, 56, 432, 449), Vector2(1275, 478), 0.95, -1],
		[preload("res://art/motions/v3/sas_cross_a.png"), Rect2(153, 529, 592, 391), Vector2(435, 903), 0.93, -1],
		[preload("res://art/motions/v3/sas_cross_a.png"), Rect2(766, 519, 896, 409), Vector2(1342, 909), 0.917, -1],
		[preload("res://art/motions/v3/sas_cross_b.png"), Rect2(15, 40, 776, 401), Vector2(517, 420), 0.98, -1],
		[preload("res://art/motions/v3/sas_cross_b.png"), Rect2(814, 89, 835, 351), Vector2(1374, 416), 0.94, -1],
		[preload("res://art/motions/v3/sas_cross_b.png"), Rect2(150, 535, 649, 400), Vector2(369, 909), 1.004, -1],
		[preload("res://art/motions/v3/sas_cross_b.png"), Rect2(1130, 448, 256, 493), Vector2(1251, 926), 1.025, -1],
	],
	# Impact 2. Both hands on hilt, blade moves from overhead to a steep down-left cut.
	"air": [
		[preload("res://art/motions/v3/sas_air.png"), Rect2(274, 26, 498, 458), Vector2(436, 463), 0.98, -1],
		[preload("res://art/motions/v3/sas_air.png"), Rect2(958, 0, 474, 456), Vector2(1292, 434), 1.01, -1],
		[preload("res://art/motions/v3/sas_air.png"), Rect2(99, 519, 638, 411), Vector2(527, 878), 0.995, -1],
		[preload("res://art/motions/v3/sas_air.png"), Rect2(944, 487, 519, 454), Vector2(1308, 861), 1.055, -1],
	],
}
