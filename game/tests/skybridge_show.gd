extends "res://tests/showcase.gd"
# Deterministic inputs at game speed. The cut after the combo resets both
# fighters on the top deck, aligned over the four drop-through lanes.
func _process(_dt:float)->bool:
	if not app.is_inside_tree() or done: return false
	var one:=0
	var two:=0
	if frame==0: reset(1,410,1510)
	if frame in [24,64,108,148]:
		one=B.K
		two=B.K
	if frame>=64 and frame<82: one|=B.RIGHT
	if frame>=64 and frame<79: two|=B.LEFT
	if frame>=185 and frame<212: one=B.RIGHT
	if frame>=185 and frame<207: two=B.LEFT
	if frame==222: one=B.I|B.DOWN
	if frame==390:
		reset(1,580,1340)
		for f in app.duel.sim.fighters: f.y=App.Sim.Stage.TOP
		for i in 55: app.rig.follow(app.duel.sim.fighters[0],app.duel.sim.fighters[1],false)
	if frame in [404,433,462,491]:
		one=B.DOWN|B.K
		two=one
	if frame>=540 and frame<731:
		one=B.LEFT
		two=B.RIGHT
	if frame>=780 and frame<963:
		var pair=app.duel.sim.fighters
		if pair[0].x<835: one=B.RIGHT
		if pair[1].x>1085: two=B.LEFT
		if frame in [780,805,830,855,880] and pair[1].x-pair[0].x>750:
			if one: one|=B.L
			if two: two|=B.L
	if frame==983:
		verify(contacts==6,"six contacts on roof")
		print("MAPSHOW contacts=",contacts," failures=",errors)
		app.shutdown()
		done=true
		return false
	app.advance_match(one,two)
	var sim=app.duel.sim
	var a=sim.fighters[0]
	var b=sim.fighters[1]
	if not sim.dance.is_empty():
		for event in app.duel.events:
			if event.type in ["hit","flurry"]: contacts+=1
		verify(a.y==App.Sim.Stage.TOP,"upper floor drift")
	var levels:={54:621,96:325,138:29,180:-267,430:29,459:325,488:621,525:917}
	if frame in levels or frame in [215,255,370,755,969]:
		print("MAPSHOW ",frame," ",a.x,",",a.y," ",b.x,",",b.y," zoom ",app.rig.zoom)
		if frame in levels: verify(a.y==levels[frame] and b.y==levels[frame],"layer at "+str(frame))
		if frame==755: verify(b.x-a.x==4320 and app.rig.zoom<0.37,"maximum span")
		if frame==969: verify(b.x-a.x<300 and app.rig.zoom>1.16,"back to close-up")
		if frame in [180,255,755,969]: snap("bridge_%03d"%frame)
	frame+=1
	return false
