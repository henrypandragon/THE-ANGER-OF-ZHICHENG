extends RefCounted
const Match=preload("res://modes/match.gd")
const B=Match.B

# A deterministic opening for the camera demonstration. All movement, parries
# and camera changes go through the same frame inputs used in a normal duel.
static func opening(t:int)->Vector2i:
	if t<22: return Vector2i(B.RIGHT,B.LEFT)
	if t==44: return Vector2i(B.J,0)
	if t>=49 and t<=52: return Vector2i(0,B.O)
	if t==66: return Vector2i(0,B.LEFT|B.U)
	if t>=105 and t<166: return Vector2i(B.LEFT,B.RIGHT)
	if t>=193 and t<263: return Vector2i(B.RIGHT,B.LEFT)
	if t==275: return Vector2i(B.U,0)
	if t==303: return Vector2i(B.SPEC,0)
	if t==316: return Vector2i(B.J,0)
	if t==332: return Vector2i(B.UP|B.J,0)
	if t==349: return Vector2i(B.K,0)
	if t==358 or t==374: return Vector2i(B.J,0)
	if t==390: return Vector2i(B.DOWN|B.J,0)
	return Vector2i.ZERO

static func make(roster:Array)->Dictionary:
	var fight=Match.new(roster,[0,1],1,Match.LOCAL)
	var a=Match.Brain.new(0,2,7910)
	var b=Match.Brain.new(1,2,943)
	for tick in 32000:
		if fight.done: return fight.recap()
		var s=fight.sim
		if fight.intro or fight.outro:
			fight.step(0,0)
		elif fight.round_no==1 and s.frame<425:
			var pair:=opening(s.frame)
			fight.step(pair.x,pair.y)
		else:
			fight.step(a.sample(s),b.sample(s))
	return {}
