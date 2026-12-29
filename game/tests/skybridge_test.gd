extends SceneTree
const S=preload("res://combat/simulation.gd")
const B=S.B
const Brain=preload("res://combat/brain.gd")
const Rig=preload("res://ui/duel_camera.gd")
var roster=S.Registry.build()
var errors:=0
var samples:=0

func require(ok:bool,why:String)->void:
	samples+=1
	if ok: return
	if errors<10: push_error(why)
	errors+=1

func _initialize():
	for platform in S.LEDGES:
		var sim=S.new(roster,0,1,true)
		var a=sim.fighters[0]
		a.x=platform.get_center().x
		a.y=platform.position.y+S.Stage.STEP
		sim.fighters[1].x=S.MIN_X if a.x>960 else S.MAX_X
		for tick in 27: sim.step(B.K if tick==0 else 0,0)
		require(a.ground and a.y==platform.position.y,"jump onto "+str(platform))
		for tick in 34: sim.step(B.K|B.DOWN if tick==0 else 0,0)
		var landing:=S.FLOOR
		for lower in S.LEDGES:
			if lower.position.y>platform.position.y and lower.position.x<=a.x and a.x<=lower.end.x:
				landing=mini(landing,lower.position.y)
		require(a.ground and a.y==landing,"drop to first platform below "+str(platform))
	var cam=Rig.new()
	var fighters=[{"x":0,"y":0},{"x":0,"y":0}]
	var xs:=[S.MIN_X,-1000,-400,650,960,1600,2250,2950,S.MAX_X]
	var ys:=[S.FLOOR,621,325,29,S.Stage.TOP,S.Stage.CEILING]
	for x in xs:
		for other in xs:
			for y in ys:
				for second in ys:
					fighters[0]={"x":x,"y":y}
					fighters[1]={"x":other,"y":second}
					cam.follow(fighters[0],fighters[1],true,1.0)
					for f in fighters:
						var foot=cam.project(Vector2(f.x,f.y))
						require(foot.x>=71 and foot.x<=1849 and foot.y<=909 and foot.y-282*cam.zoom>=168,"escaped "+str(foot))
	for level in Brain.REACTION.size():
		for slot in 2:
			for deck in S.LEDGES.size():
				var sim=S.new(roster,slot,1-slot,true)
				var goal=S.LEDGES[deck]
				sim.fighters[0].x=goal.get_center().x
				sim.fighters[0].y=goal.position.y
				var bot=sim.fighters[1]
				bot.x=S.MIN_X if goal.get_center().x>960 else S.MAX_X
				var ai=Brain.new(1,level,77+deck)
				var chaser=false
				for tick in 1300:
					sim.step(0,ai.sample(sim))
					if bot.ground and bot.y==goal.position.y and absi(bot.x-sim.fighters[0].x)<320:
						chaser=true
						break
				require(chaser,"AI tier %d fighter %d target %d ended %d,%d"%[level,slot,deck,bot.x,bot.y])
	print("Stage platforms=",S.LEDGES.size()," checks=",samples," errors=",errors)
	quit(1 if errors else 0)
