extends RefCounted

# Source pixels, viewed from the right-facing pose. The root is always on the ground.
const SHEETS = [preload("res://art/motions/thrust.png"), preload("res://art/motions/parry.png")]
const CLIPS = [
	{
		"id":"thrust", "name":"雷刃突刺", "en":"PIERCING THRUST",
		"input":"前  +  U", "color":Color("c6acff"),
		"poses":["持刃","压身","蹬地","刺出","卸力","归位"],
		"timing":[8,5,3,7,6,7],
		"roots":[Vector2(242,502),Vector2(732,502),Vector2(1194,500),
			Vector2(202,1009),Vector2(727,1010),Vector2(1274,1014)],
		"travel":[0,0,46,185,196,196],
		"tip":Vector2(406,-186)
	},
	{
		"id":"parry", "name":"枪剑防反", "en":"GUNBLADE RIPOSTE",
		"input":"O  →  前  +  U", "color":Color("ffb65e"),
		"poses":["戒备","沉肩","架刀","反击","后坐","收势"],
		"timing":[7,3,9,5,6,8],
		"roots":[Vector2(244,501),Vector2(760,501),Vector2(1280,501),
			Vector2(251,1012),Vector2(789,1012),Vector2(1260,1012)],
		"travel":[0,0,0,32,32,32],
		"tip":Vector2(250,-254)
	}
]

# The extended blade and pistol straddle a grid line. Follow the empty gap
# between silhouettes so the point stays on the attack cel in both directions.
static func outline(move: int, cel: int) -> PackedVector2Array:
	if cel == 3 or cel == 4:
		var cut: Array
		if move == 0:
			cut = [Vector2(536,512),Vector2(631,760),Vector2(631,850),Vector2(516,933),Vector2(516,1024)]
		else:
			cut = [Vector2(520,512),Vector2(520,700),Vector2(588,750),Vector2(588,787),Vector2(511,863),Vector2(511,1024)]
		if cel == 3:
			return PackedVector2Array([Vector2(0,512)] + cut + [Vector2(0,1024)])
		cut.reverse()
		return PackedVector2Array([Vector2(1024,512),Vector2(1024,1024)] + cut)
	var p := Vector2((cel % 3)*512,512 if cel >= 3 else 0)
	return PackedVector2Array([p,p+Vector2(512,0),p+Vector2(512,512),p+Vector2(0,512)])

static func pose(surface: CanvasItem, move: int, cel: int, at: Vector2, zoom: float, facing: int = 1) -> void:
	var points := outline(move,cel)
	var coords := PackedVector2Array()
	var bitmap: Texture2D = SHEETS[move]
	var pivot: Vector2 = CLIPS[move].roots[cel]
	for i in points.size():
		coords.append(points[i]/bitmap.get_size())
		points[i] = at + (points[i]-pivot)*Vector2(zoom*facing,zoom)
	surface.draw_polygon(points,PackedColorArray([Color.WHITE]),coords,bitmap)

static func first_tick(move: int, cel: int) -> int:
	var t := 0
	for i in cel:
		t += CLIPS[move].timing[i]
	return t

static func cel_at(move: int, tick: int) -> int:
	for i in CLIPS[move].timing.size():
		if tick < first_tick(move,i+1):
			return i
	return 5
