extends "res://tests/showcase.gd"
# Exercise stage projection, mirrored choreography, and the transition back to play.
const Duet=preload("res://ui/twin_duet.gd")
const Rules=preload("res://combat/twins.gd")
const Stage=preload("res://combat/skybridge.gd")
const CASES=[[750,1170,Stage.FLOOR],[1170,750,Stage.TOP]]
const DURATION=260
var count:=0

func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	var case_id:=frame/DURATION
	var t:=frame%DURATION
	if case_id==CASES.size():
		print("Duet projections: ",count," frames, failures ",errors)
		verify(count==Rules.LENGTH*2,"complete mirrored performances")
		done=true
		if errors>0: quit(1)
		else: app.shutdown()
		return false
	if t==0:
		app.silent=true
		app.data.music_level=0
		app.data.voice_level=0
		app.mode=Match.LOCAL
		app.picks=[5,1]
		app.new_match()
		app.duel.intro=0
		var pair=app.duel.sim.fighters
		for seat in 2:
			var f=pair[seat]
			f.x=CASES[case_id][seat]
			f.y=CASES[case_id][2]
			f.dir=signi(CASES[case_id][1-seat]-f.x)
			f.enemy_side=f.dir
			app.poses[seat].facing=f.dir
		for i in 75: app.rig.follow(pair[0],pair[1],false)
	if t==14:
		app.duel.sim.fighters[0].dragon=true
		app.duel.sim.fighters[0].power=300
	app.advance_match(B.DOWN|B.I if t==20 else 0,0)
	if t==10: snap("duet_scale_%s"%case_id)
	var sim=app.duel.sim
	if not sim.dance.is_empty():
		var a=sim.fighters[0]
		var b=sim.fighters[1]
		var tick:int=sim.dance.tick
		count+=1
		for dragon in [true,false]:
			var track:=Duet.DRAGON if dragon else Duet.SWORD
			var feet:=Duet.root_at(track,tick,Vector2(b.x,b.y),Vector2(a.x,a.y),a.dir,dragon)
			var screen:Vector2=app.rig.project(feet)
			verify(screen.x>120 and screen.x<1800,"off stage")
			verify(screen.y-app.rig.zoom*245>=169 and screen.y<=920,"HUD overlap %d"%tick)
			if dragon and tick in [0,Rules.LENGTH-1]:
				verify(feet.is_equal_approx(Vector2(a.x,a.y)),"match gameplay root")
		if tick==46:
			var start:=Duet.sample(Duet.SWORD,32)
			var end:=Duet.sample(Duet.SWORD,46)
			verify(start.x-end.x>=800 and start.x*end.x<0,"third hit crosses the target")
		if tick in [19,32,37,38,42,46,52,59,82,139]: snap("duet_%s_%s"%[case_id,tick])
	frame+=1
	return false
