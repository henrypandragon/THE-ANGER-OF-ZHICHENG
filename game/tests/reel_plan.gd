extends SceneTree
const Keys=preload("res://tests/reel_keys.gd")
const S=preload("res://combat/simulation.gd")
func _initialize():
	var roster=S.Registry.build()
	var args=OS.get_cmdline_user_args()
	for r in 3:
		if args.size() and not str(r+1) in args: continue
		var sim=S.new(roster,0,1,false)
		print("ROUND ",r+1)
		var limit:=0
		for row in Keys.BOUTS[r]: limit=maxi(limit,row[0]+row[1])
		for t in limit+57:
			var p=Keys.sample(sim,r)
			sim.step(p.x,p.y)
			var a=sim.fighters[0]
			var b=sim.fighters[1]
			var info:=""
			for e in sim.events:
				if e.type in ["flurry","swing","step"]:continue
				info+=" %d%s%s"%[e.who, e.tag if e.type=="move" else e.type, str(e.n) if e.type=="hit" else ""]
			if info!="" or t==limit+56 or sim.result>=0:
				print("%d%s  %d,%d/%d,%d D%d HP%d/%d P%d/%d"%[t,info,a.x,a.y,b.x,b.y,b.x-a.x,a.hp,b.hp,a.power,b.power])
			if sim.result>=0:
				print("KO ",t," side ",sim.result)
				break
	quit()
