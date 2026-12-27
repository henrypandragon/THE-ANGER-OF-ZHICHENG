extends RefCounted

# [sheet, cutout, sheet-space anchor, size multiplier, source facing].
# jump: crouch, push-off, rise, apex, descent, landing.
# hurt: light, heavy, airborne, down. VAL.fire[2] is the flash.
const SAS = {
	"idle": [
		[preload("res://art/motions/v3/supp_sas_idle.png"), Rect2(250, 0, 332, 468), Vector2(466, 455), 1.064, -1],
		[preload("res://art/motions/v3/supp_sas_idle.png"), Rect2(997, 0, 368, 468), Vector2(1227, 455), 1.064, -1],
		[preload("res://art/motions/v3/supp_sas_idle.png"), Rect2(250, 469, 332, 472), Vector2(466, 928), 1.064, -1],
		[preload("res://art/motions/v3/supp_sas_idle.png"), Rect2(1013, 469, 336, 472), Vector2(1230, 928), 1.064, -1],
	],
	"jump": [
		[preload("res://art/motions/v3/supp_sas_jump.png"), Rect2(94, 180, 418, 316), Vector2(260, 471), 1.133, -1],
		[preload("res://art/motions/v3/supp_sas_jump.png"), Rect2(540, 62, 396, 439), Vector2(776, 477), 1.139, -1],
		[preload("res://art/motions/v3/supp_sas_jump.png"), Rect2(1032, 16, 445, 477), Vector2(1299, 466), 1.131, -1],
		[preload("res://art/motions/v3/supp_sas_jump.png"), Rect2(0, 546, 474, 345), Vector2(311, 866), 1.135, -1],
		[preload("res://art/motions/v3/supp_sas_jump.png"), Rect2(500, 530, 444, 481), Vector2(785, 987), 1.128, -1],
		[preload("res://art/motions/v3/supp_sas_jump.png"), Rect2(999, 701, 477, 309), Vector2(1331, 985), 1.128, -1],
	],
	"hurt": [
		[preload("res://art/motions/v3/supp_sas_hurt.png"), Rect2(312, 0, 260, 509), Vector2(425, 477), 1.027, -1],
		[preload("res://art/motions/v3/supp_sas_hurt.png"), Rect2(1025, 9, 417, 490), Vector2(1204, 473), 1.029, -1],
		[preload("res://art/motions/v3/supp_sas_hurt.png"), Rect2(165, 523, 548, 361), Vector2(438, 857), 0.974, -1],
		[preload("res://art/motions/v3/supp_sas_hurt.png"), Rect2(905, 712, 630, 229), Vector2(1217, 911), 0.913, -1],
	],
}

const VAL = {
	"fire": [
		[preload("res://art/motions/v3/supp_val_fire.png"), Rect2(210, 0, 543, 460), Vector2(490, 437), 0.987, -1],
		[preload("res://art/motions/v3/supp_val_fire.png"), Rect2(843, 0, 689, 459), Vector2(1234, 434), 0.987, -1],
		[preload("res://art/motions/v3/supp_val_fire.png"), Rect2(17, 477, 786, 458), Vector2(491, 905), 0.977, -1],
		[preload("res://art/motions/v3/supp_val_fire.png"), Rect2(969, 460, 470, 474), Vector2(1211, 905), 0.988, -1],
	],
	"jump": [
		[preload("res://art/motions/v3/supp_val_jump.png"), Rect2(98, 115, 349, 391), Vector2(267, 483), 1.089, -1],
		[preload("res://art/motions/v3/supp_val_jump.png"), Rect2(609, 17, 333, 490), Vector2(763, 486), 1.085, -1],
		[preload("res://art/motions/v3/supp_val_jump.png"), Rect2(1125, 0, 334, 507), Vector2(1282, 479), 1.066, -1],
		[preload("res://art/motions/v3/supp_val_jump.png"), Rect2(111, 512, 333, 412), Vector2(264, 895), 1.083, -1],
		[preload("res://art/motions/v3/supp_val_jump.png"), Rect2(607, 507, 330, 517), Vector2(758, 1002), 1.064, -1],
		[preload("res://art/motions/v3/supp_val_jump.png"), Rect2(1095, 605, 409, 419), Vector2(1287, 995), 1.057, -1],
	],
	"hurt": [
		[preload("res://art/motions/v3/supp_val_hurt.png"), Rect2(278, 0, 332, 481), Vector2(436, 457), 1.055, -1],
		[preload("res://art/motions/v3/supp_val_hurt.png"), Rect2(1023, 12, 472, 468), Vector2(1229, 457), 0.996, -1],
		[preload("res://art/motions/v3/supp_val_hurt.png"), Rect2(160, 481, 611, 433), Vector2(458, 891), 0.922, -1],
		[preload("res://art/motions/v3/supp_val_hurt.png"), Rect2(895, 735, 741, 206), Vector2(1237, 916), 0.907, -1],
	],
}
