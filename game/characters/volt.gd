extends RefCounted
const PROFILE={
	"body_fit":{
		"walk":[0.97,0.97,0.99,0.975,0.975,0.98,0.98,0.975],
		"slash":[1.0,0.99,0.955,0.95,0.98,0.98,0.98],
		"reverse":[0.965,0.96,0.96,0.96,0.985,1.0,0.99,1.0],
		"cross":[1.0,0.98,0.98,0.97,0.97,0.975,0.98,1.0],
		"hurt":[1.0,0.97,0.99,1.03]},
	"support":preload("res://characters/assist_motion.gd").SAS,
	"clips":preload("res://characters/sas_motion.gd").CLIPS,
	"contacts":{"slash":4,"reverse":3,"cross":3,"air":2},
	"portrait":preload("res://art/menu/sasuke_cut.png"),
	"id":"volt","title":"宇智波佐助","tag":"疾进  /  换位","hint":"U 留印，空格闪到敌人身后","accent":Color("82caff"),
	"sheet":0,"original_axis":-1,
	"body":preload("res://art/motions/sasuke_ready.png"),
	"extra":preload("res://art/motions/sasuke_motion.png"),
	"melee":preload("res://art/motions/sasuke_blade.png"),
	"reach":preload("res://art/motions/sasuke_reach.png"),
	"stride":preload("res://art/motions/sasuke_stride.png"),
	"origin":[Vector2(291,500),Vector2(759,500),Vector2(1279,495),Vector2(309,980),Vector2(790,1004),Vector2(1278,1012)],
	"pivot":[Vector2(257,418),Vector2(759,447),Vector2(1320,389),Vector2(219,991),Vector2(756,1004),Vector2(1318,994)],
	"melee_roots":[Vector2(260,509),Vector2(818,501),Vector2(1320,505),Vector2(331,992),Vector2(808,943),Vector2(1335,987)],
	"scale":{0:0.98,1:0.98,2:0.98,3:0.94,4:1.03,5:0.99,6:0.92,7:0.94,8:0.94,9:1.02,10:1.01,11:1.0,12:1.04,13:0.97,14:0.94,15:0.94,16:1.04,17:0.92},
	# Uneven columns keep extended blades intact. The launcher reaches above the second row.
	"dividers":{0:[512,1024,590,1024],1:[556,992,512,960],2:[476,1010,552,972]},
	"regions":{
		3:["stride",Rect2(0,0,836,471),Vector2(380,439)],
		6:["reach",Rect2(0,0,836,471),Vector2(347,441)],
		7:["stride",Rect2(836,0,836,471),Vector2(1160,450)],
		8:["stride",Rect2(0,471,836,470),Vector2(512,878)],
		10:["extra",Rect2(512,463,448,561),Vector2(756,1004)],
		13:["reach",Rect2(836,0,836,471),Vector2(1341,458)],
		14:["reach",Rect2(0,471,836,470),Vector2(519,922)],
		15:["reach",Rect2(836,471,836,470),Vector2(1353,925)],
		17:["stride",Rect2(836,471,836,470),Vector2(1260,890)]},
	"speed":12,"range":188,"trait":"mark","ammo":0,
	"names":["疾切","返锋","逐影","断雷","挑月","扫胫","追步","闪身斩","空切","回旋","飞燕","坠刃","崩架","雷印","升雷","脉冲","贯夜","残影","空雷","雷光斩","雷葬","天穹崩解","反刃","影袭"],
	"routes":["J → J → J → J","J → J → 前 U → I","J → 上 J → K → J → J → 下 J","U → 空格 → J → 上 U","前 J → 下 U → 上 I","防反 → 前 U → 下 I"]
}
