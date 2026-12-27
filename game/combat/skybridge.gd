extends RefCounted
# A standing jump climbs 306 units. The step leaves a ten-unit landing margin.
const FLOOR:=917
const STEP:=296
const TOP:=FLOOR-4*STEP
const CEILING:=TOP-563
const MIN_X:=-1200
const MAX_X:=3120
const LEDGES:=[
	Rect2i(30,621,560,30), Rect2i(1330,621,560,30),
	Rect2i(-1060,621,724,30), Rect2i(2256,621,724,30),
	Rect2i(-780,325,708,30), Rect2i(525,325,870,30), Rect2i(1992,325,708,30),
	Rect2i(-1140,29,600,30), Rect2i(-160,29,830,30), Rect2i(1250,29,830,30), Rect2i(2460,29,600,30),
	Rect2i(-655,-267,719,30), Rect2i(420,-267,1080,30), Rect2i(1856,-267,719,30)
]

static func fire_limit(x:int,y:int,face:int,reach:int)->int:
	if y==FLOOR: return mini(reach,MAX_X-x if face>0 else x-MIN_X)
	for r in LEDGES:
		if r.position.y==y and x>=r.position.x and x<=r.end.x:
			return mini(reach,r.end.x-x if face>0 else x-r.position.x)
	return 0

# Aim for the nearest useful take-off lane. A bot uses its delayed sighting
# of the opponent and public stage geometry, never the opponent's inputs.
static func next_landing(x:int,level_y:int,enemy_x:int)->int:
	var best:=1<<25
	var target:=x
	for r in LEDGES:
		if r.position.y!=level_y-STEP: continue
		var point:=clampi(clampi(enemy_x,x-164,x+164),r.position.x+66,r.end.x-66)
		var cost:=absi(point-x)*2+absi(point-enemy_x)
		if cost<best:
			target=point
			best=cost
	return target
