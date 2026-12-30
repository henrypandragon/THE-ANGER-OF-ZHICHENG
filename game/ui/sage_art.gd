extends RefCounted
const SHEETS=[preload("res://art/sage/atlas.png"),preload("res://art/sage/extra.png")]
# Cropped full-body keys, with an independent weight-bearing foot and painted silhouette height.
const KEYS=[
	[20,0,255,318,151,474],[318,0,559,318,463,474],[618,18,888,318,753,447],[936,0,1245,318,1135,471],
	[8,376,309,619,142,381],[334,334,605,617,467,427],[642,321,906,559,799,361],[945,322,1249,614,1110,437],
	[3,644,315,920,133,439],[317,652,621,919,441,435],[626,616,896,918,762,501],[899,686,1252,917,1035,375],
	[8,927,241,1248,149,484],[299,958,592,1244,438,437],[623,994,883,1249,765,386],[919,928,1241,1247,1091,499],
	[4,7,348,351,182,457],[391,7,664,350,520,474],[700,27,1082,351,870,437],
	[26,355,345,714,191,518],[363,374,691,716,527,462],[695,403,1084,724,880,436],
	[0,728,329,1064,183,476],[334,725,750,1040,550,440],[720,783,1086,1067,871,396],
	[0,1085,336,1438,181,485],[372,1081,638,1439,535,489],[688,1081,1050,1439,872,491]
]
const LABELS=["抱盘","听风","架挡","受击","趋前","提膝","踏云","落地","推盘","反拨","挑起","重砸","结印","投珠","伏身","展域","回身","护盘","穿行","举盘","扣腕","劈落","撤势","逐星","着地","指诀","拨珠","起阵"]

static func draw(surface:CanvasItem,cel:int,at:Vector2,zoom:float,facing:int,tint:Color)->void:
	if cel<0 or cel>=KEYS.size(): cel=0
	var k:Array=KEYS[cel]
	var src:=Rect2(k[0],k[1],k[2]-k[0],k[3]-k[1])
	var z:float=zoom*k[5]/src.size.y
	var dest:=Rect2(at+Vector2(0,zoom*9)-Vector2((k[4]-k[0])*z*facing,src.size.y*z),src.size*z)
	if facing<0:
		dest.position.x-=dest.size.x
		dest.size.x=-dest.size.x
	# Adjacent aerial and landing keys interlock at the corner of their bounds.
	if cel in [23,24]:
		var clip:PackedVector2Array
		if cel==23: clip=PackedVector2Array([Vector2(334,725),Vector2(750,725),Vector2(750,849),Vector2(724,973),Vector2(724,1040),Vector2(334,1040)])
		else: clip=PackedVector2Array([Vector2(750,783),Vector2(1086,783),Vector2(1086,1067),Vector2(720,1067),Vector2(720,978),Vector2(750,849)])
		var points:=PackedVector2Array()
		var uv:=PackedVector2Array()
		for v in clip:
			points.append(at+(v-Vector2(k[4],k[3]-9))*Vector2(facing,1)*z)
			uv.append(v/SHEETS[1].get_size())
		surface.draw_polygon(points,PackedColorArray([tint]),uv,SHEETS[1])
		return
	surface.draw_texture_rect_region(SHEETS[int(cel>=16)],dest,src,tint,false,true)

static func pose(f:Dictionary,sim)->int:
	if f.down: return 24
	if f.stun or f.seal or f.bound: return 3
	if f.status=="grace": return 26 if f.lock>9 else 12
	if f.defend: return 2
	if f.dash: return 18
	if f.act>=0:
		var m:Dictionary=sim.move_of(f)
		var seq:Array
		match m.kind:
			"invert": seq=[26,12,25,25,17]
			"realm":
				if f.intro_ticks: return [26,12,14,27][(sim.Oracle.INTRO-f.intro_ticks)/12]
				if f.reveal_ticks: return 15
				seq=[27,15,15,15,12]
			"meteor": seq=[17,26,13,25,1]
			"crossing": seq=[16,18,23,11,22]
			_:
				match f.act:
					0,8: seq=[1,20,8,8,17]
					1,9: seq=[17,16,9,22,1]
					2,20: seq=[14,20,10,19,17]
					3,10,11,12: seq=[27,19,21,11,24]
					7: seq=[2,16,22,9,17]
					_: seq=[16,4,8,11,17]
		if f.age<m.start: return seq[int(f.age*2>=m.start)]
		if f.age<m.start+m.active: return seq[2]
		return seq[3 if f.age<m.start+m.active+m.end/2 else 4]
	if not f.ground: return 6 if f.vy<0 else 7
	if absi(f.vx)>1: return [4,5,18,5][(sim.frame/5)%4]
	return 1 if sim.frame%168>=136 else 0
