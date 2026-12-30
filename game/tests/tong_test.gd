extends "res://tests/combat_test.gd"
const FIRE=B.DOWN|B.U
const ULT=B.DOWN|B.I
const RAM=B.RIGHT|B.U

func _initialize()->void:
	var sequences=[
		[B.J,B.J,RAM,B.I],[B.J,B.J,B.J,B.J],
		[B.RIGHT|B.J,FIRE,B.U],[B.J,B.J,B.J,B.UP|B.I],[B.O,RAM,ULT],[B.SPEC,RAM,B.J,B.J,FIRE]
	]
	for route in sequences:
		var s=fight(2,0)
		s.fighters[0].power=300
		s.fighters[0].ring=1000
		var ids:=[]
		for cmd in route:
			match cmd:
				B.O:
					s.step(0,B.J)
					advance(s,5)
					s.step(B.O,0)
					while s.freeze: s.step(0,0)
					check(s.fighters[0].window>0,"parry opening")
				B.K: s.step(cmd,0)
				B.SPEC:
					s.step(cmd,0)
					advance(s,36)
				_: ids.append(at_hit(s,cmd))
		print("Tong route ",ids," best ",s.score[0].best)
		check(-1 not in ids and s.score[0].best==ids.size(),"true combo "+str(route))
	var s=fight(2,0)
	s.step(B.SPEC,B.J)
	advance(s,45)
	check(s.fighters[0].hp<4000 and not s.fighters[0].roar_cd,"interrupt")
	s=fight(2,0,0,1380)
	var a=s.fighters[0]
	s.step(B.SPEC,0)
	advance(s,35)
	check(a.lock==1 and not a.roar,"startup")
	s.step(0,0)
	check(a.roar==360 and a.roar_cd==900 and a.power==100,"free activation")
	s.step(B.RIGHT,0)
	check(a.vx==11,"run speed")
	advance(s,359)
	check(not a.roar and a.roar_cd==540,"six seconds")
	s.step(B.SPEC,0)
	check(not a.lock,"no early re-use")
	advance(s,539)
	check(not a.roar_cd,"15 seconds")
	for buff in [0,360]:
		for cmd in [B.J,B.U,FIRE]:
			s=fight(2,0)
			s.fighters[0].roar=buff
			var id:=at_hit(s,cmd)
			var base:float=165*packs[2].moves[id].ratio*100/82
			check(s.score[0].damage==roundi(base*1.12 if buff and cmd!=FIRE else base),"damage "+str(cmd))
		s=fight(2,0,0,741)
		s.fighters[0].roar=buff
		s.step(FIRE,0)
		advance(s,62)
		check(s.score[0].damage==(171 if buff else 0),"fire reach")
	for side in [-1,1]:
		s=fight(2,0,310,310+side*410)
		s.fighters[0].y=621
		s.fighters[0].dir=side
		s.step(FIRE,0)
		advance(s,18)
		check(s.fighters[0].wave==280,"ledge stop")
		for tick in 23:
			var r=s.hitbox(s.fighters[0])
			check(not r.has_area() or (r.position.x>=30 and r.end.x<=590),"no spill")
	for choice in ["guard","parry","dodge","jump","miss","hit"]:
		s=fight(2,4,0,960 if choice=="miss" else 227)
		s.fighters[0].power=300
		s.fighters[0].ring=1000
		var cues:=[]
		for tick in 205:
			var defense:=0
			if choice=="guard": defense=B.O
			if choice=="parry" and tick==23: defense=B.O
			if choice=="dodge" and tick==22: defense=B.LEFT|B.L
			if choice=="jump" and tick==13: defense=B.K
			s.step(ULT if tick==0 else 0,defense)
			for e in s.events:
				if e.type in ["hit","flurry"]: cues.append(e.n)
			if tick==85 and choice=="hit":
				var snap=s.snapshot()
				advance(s,33)
				var later=s.snapshot()
				s.restore(snap)
				advance(s,33)
				check(later==s.snapshot(),"cinematic rollback")
				s.restore(snap)
		print(choice," ",cues)
		check(s.fighters[0].ring==0 and s.fighters[0].power==300 and s.dance.is_empty(),"spend once and finish")
		check(cues.size()==(8 if choice=="hit" else 0) and s.score[0].damage==(536 if choice=="hit" else (268 if choice=="guard" else 0)),"PVC "+choice)
	for tier in 3:
		var m=Match.new(packs,[2,2],tier,Match.SOLO)
		var bot=Brain.new(0,tier,55)
		for t in 20000:
			m.step(bot.sample(m.sim),0)
			if m.done: break
		check(m.done,"match completes")
		var replay=Match.new(packs,[2,2],tier,Match.REPLAY,m.archive)
		for t in 20000:
			replay.step(0,0)
			if replay.done: break
		check(replay.done and replay.stats==m.stats and replay.wins==m.wins,"replay tier "+str(tier))
	print("TONG ",checks," failures ",failed)
	quit(int(failed>0))
