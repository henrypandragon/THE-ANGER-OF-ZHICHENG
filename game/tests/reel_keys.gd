extends RefCounted
# Choreography for two local players, specified entirely in controller inputs.
# IN/OUT face the opponent or move away. CLOSE runs until melee distance.
const B=preload("res://combat/buttons.gd")
const IN=2048
const OUT=4096
const CLOSE=8192
const J=B.J
const U=B.U
const I=B.I
const O=B.O
const K=B.K
const L=B.L
const SP=B.SPEC
const UP=B.UP
const DN=B.DOWN
const LT=B.LEFT
const RT=B.RIGHT
# [first tick, duration, Sasuke, Valencina]
const BOUTS=[
	[
		[0,1,0,U],
		[0,12,IN,0],
		[7,1,K,0],
		[49,1,U,0],
		[55,1,0,K],
		[55,10,0,IN],
		[97,1,OUT|L,OUT|L],
		[114,15,IN,0],
		[114,22,0,IN],
		[139,1,IN,0],
		[150,22,IN,IN],
		[173,1,J,0],
		[177,4,0,O],
		[193,1,0,IN|U],
		[209,1,0,J],
		[223,1,0,J],
		[237,1,0,J],
		[255,1,0,J],
		[301,1,U,0],
		[306,7,0,IN],
		[326,1,SP,0],
		[331,1,J,0],
		[345,1,UP|J,0],
		[362,1,K,0],
		[372,1,J,0],
		[387,1,J,0],
		[402,1,DN|J,0],
		[438,1,0,IN|U],
		[492,1,0,J],
		[512,1,0,J],
		[551,1,IN|L,0],
		[563,4,IN,0],
		[568,1,UP|I,0],
		[625,24,CLOSE,0],
		[655,1,IN|U,0],
		[666,6,0,O],
		[689,1,0,IN|U],
		[704,1,0,DN|I],
		[852,18,0,IN],
		[858,1,U,0],
		[883,1,SP,0],
		[890,1,J,0],
		[907,1,J,0],
		[926,1,J,0],
		[943,1,J,0],
		[985,1,0,IN|L],
		[1000,7,0,IN],
		[1011,1,0,IN|U]
	],
	[
		[0,7,OUT,OUT],
		[7,1,K,K],
		[33,1,K,K],
		[59,1,K,K],
		[85,1,K,K],
		[111,1,IN|L,IN|L],
		[123,1,0,IN|U],
		[134,5,O,0],
		[152,1,IN|U,0],
		[165,1,UP|J,0],
		[185,1,UP|I,0],
		[239,1,K,K],
		[267,1,0,UP|I],
		[330,14,0,CLOSE],
		[344,1,0,J],
		[359,1,0,J],
		[374,1,0,J],
		[393,1,0,J],
		[439,1,IN|U,0],
		[460,1,SP,0],
		[471,1,J,0],
		[486,1,IN|U,0],
		[511,1,I,0],
		[570,20,IN,IN],
		[599,1,J,0],
		[603,4,0,O],
		[620,1,0,IN|U],
		[634,1,0,J],
		[648,1,0,UP|J],
		[660,1,0,K],
		[675,1,0,J],
		[690,1,0,J],
		[705,1,0,DN|J],
		[747,1,J,0],
		[763,1,J,0],
		[779,1,J,0],
		[799,1,J,0],
		[842,24,RT,0],
		[870,1,DN|K,DN|K],
		[884,4,IN,IN],
		[894,1,U,0],
		[921,1,SP,0],
		[931,1,DN|I,0]
	],
	[
		[0,6,IN,IN],
		[7,1,U,0],
		[28,1,SP,0],
		[33,1,J,0],
		[47,1,UP|J,0],
		[65,1,K,0],
		[74,1,J,0],
		[89,1,J,0],
		[104,1,DN|J,0],
		[144,1,0,I],
		[211,1,0,IN|L],
		[235,4,0,IN],
		[241,1,0,U],
		[264,1,O|L,0],
		[286,1,0,IN|U],
		[321,1,IN|L,0],
		[339,1,IN|U,0],
		[362,1,UP|I,0],
		[418,24,CLOSE,IN],
		[440,1,J|U,0],
		[441,24,0,O],
		[494,1,IN|J,0],
		[515,1,UP|U,0],
		[570,1,0,IN|L],
		[589,3,0,IN],
		[592,1,0,J],
		[606,1,0,J],
		[620,1,0,J],
		[642,1,0,DN|U],
		[672,1,0,DN|I],
		[838,21,OUT,IN],
		[864,1,0,IN|L],
		[883,8,IN,CLOSE],
		[896,1,DN|I,0],
		[911,6,0,O],
		[941,1,0,IN|U],
		[962,1,0,U]
	]
]

static func axes(mask:int,f:Dictionary,b:Dictionary)->int:
	var toward:=B.RIGHT if b.x>f.x else B.LEFT
	var away:=B.LEFT if b.x>f.x else B.RIGHT
	var v:=mask&2047
	if mask&IN or (mask&CLOSE and absi(f.x-b.x)>151): v|=toward
	if mask&OUT: v|=away
	return v

static func sample(sim,idx:int)->Vector2i:
	var pair:=Vector2i.ZERO
	var a=sim.fighters[0]
	var b=sim.fighters[1]
	for row in BOUTS[idx]:
		if sim.frame>=row[0] and sim.frame<row[0]+row[1]:
			pair.x|=axes(row[2],a,b)
			pair.y|=axes(row[3],b,a)
	return pair
