extends "res://tests/combat_test.gd"
# Deterministic paired games: each policy has both seats with the same fighter.
func _initialize()->void:
	var pairs:=[ [0,1],[1,2],[2,3] ]
	var args:=OS.get_cmdline_user_args()
	if args.has("master"): pairs=[[2,3]]
	for pair in pairs:
		var tally:=[0,0,0]
		var times:Array=[]
		var timeout:=0
		for player in packs.size():
			for side in 2:
				for n in (3 if args.has("long") else 1):
					var sim=fight(player,player,610,1310)
					var l=Brain.new(0,pair[side],153+71*player+5207*n)
					var r=Brain.new(1,pair[1-side],793+71*player+5207*n)
					for tick in 16000:
						sim.step(l.sample(sim),r.sample(sim))
						if sim.result>=0: break
					if sim.left<=0: timeout+=1
					check(sim.result>=0,"round stalled")
					var winner:=2 if sim.result==2 else int(sim.result!=side)
					tally[winner]+=1
					times.append(sim.frame/60.0)
					print(pair," ",player," seat ",side," winner ",winner," secs ",sim.frame/60," HP ",sim.fighters[0].hp,"/",sim.fighters[1].hp," timeout ",sim.left<=0)
		times.sort()
		print("SUMMARY ",pair," wins ",tally," median ",(times[(times.size()-1)/2]+times[times.size()/2])*0.5," timeouts ",timeout)
	quit(int(failed>0))
