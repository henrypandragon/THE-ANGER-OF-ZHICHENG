extends "res://tests/combat_test.gd"

func armor_checks()->void:
	for row in [[20,0,80],[20,20,100],[20,30,100],[35,10,75],[0,0,100],[100,0,0]]:
		check(is_equal_approx(Sim.armor_factor(row[0],row[1])*100.0,row[2]),"defense / penetration "+str(row))
	var duel=fight(0,4)
	var a=duel.fighters[0]
	var d=duel.fighters[1]
	check(is_equal_approx(duel.scaled(a,d,1.0),195.0),"Sasuke cancels 20 defense")
	d.form_ticks=60
	check(is_equal_approx(duel.scaled(a,d,1.0),175.5),"20 penetration leaves ten after release")
	duel=fight(3,5)
	a=duel.fighters[0]
	d=duel.fighters[1]
	Sim.Allies.create(duel,d)
	var helper=duel.allies[1]
	check(duel.scaled(a,helper,1.0)==128.0,"companion armor")
	check(is_equal_approx(duel.scaled(helper,a,1.0),120.0*0.71),"companion penetration")
	duel.endless=true
	check(is_equal_approx(duel.scaled(a,d,1.0),128.0*0.794),"endless defense grows before penetration")

func _initialize():
	armor_checks()
	for id in packs.size():
		var s=fight(id,0)
		var f=s.fighters[0]
		f.ring=0
		for move in [0,13,19,21]: s.charge(f,move,false)
		check(f.ring==45+68+84,"new meter %d"%id)
		s.charge(f,0,true)
		check(f.ring==211,"block scales before rounding")
		f.ring=998
		s.charge(f,19,false)
		check(f.ring==1000,"cap")
	for mirrored in [false,true]:
		var sign_x:=-1 if mirrored else 1
		var s=fight(5,4,960,960+sign_x*961)
		var f=s.fighters[0]
		var d=s.fighters[1]
		s.step(B.I,0)
		check(f.act<0 and f.summon_cd==0 and f.power==100,"outside range")
		s.step(0,0)
		d.x=960+sign_x*960
		s.step(B.I,0)
		check(f.act==19 and f.power==0 and f.summon_cd==180,"edge")
		check(not s.Twins.in_range(f,f.x+920,f.y-300),"height counts")
		s=fight(5,4)
		f=s.fighters[0]
		f.dragon=true
		f.power=300
		s.fighters[1].invul=80
		s.step(B.I,0)
		check(f.summon_cd==300 and f.power==200 and s.crit_rate(f)==18,"dragon CD at cast")
		advance(s,297)
		s.step(B.I,0)
		check(f.act<0 and f.power==200 and f.summon_cd==2,"cannot recast before 300")
		s.step(0,0)
		s.step(B.I,0)
		check(f.summon_cd==300 and f.power==100,"recast at 300")
		for coords in [[-1150,-510],[-1100,2990],[2480,3100]]:
			s=fight(6,0,coords[int(mirrored)],coords[int(not mirrored)])
			f=s.fighters[0]
			d=s.fighters[1]
			f.ring=1000
			var gap:int=d.x-f.x
			s.step(B.I|B.DOWN,0)
			advance(s,s.Oracle.INTRO+16+s.Oracle.REVEAL)
			check(f.realm>0 and d.x-f.x==gap,"realm keeps signed gap")
			check(s.realm_bounds.y-s.realm_bounds.x==maxi(2880,absi(gap)),"realm size")
		s=fight(6,0,420,1360)
		f=s.fighters[0]
		d=s.fighters[1]
		s.Oracle.begin(s,f)
		advance(s,s.Oracle.REVEAL)
		advance(s,5,0,B.LEFT if mirrored else B.RIGHT)
		check(d.x==1360+sign_x*2*packs[0].speed,"40 percent both directions")
		for person in [d,f]:
			person.combo=2
			person.stun=30
			person.power=100
		f.realm=1
		check(s.can_escape(f) and not s.can_escape(d),"only foe trapped")
		s.step(0,B.L|B.O)
		s.step(0,0)
		check(d.power==100 and not d.burst_cd and d.stun>0,"last tick cannot buffer escape")
		s.step(0,B.L|B.O)
		check(not d.power and d.burst_cd==480,"new chord after expiry")
	var duel=Match.new(packs,[5,6],1,Match.SOLO,[],183,[2,3])
	check(duel.spectator and duel.left_brain.level==2 and duel.brain.level==3,"independent bots")
	for i in 60000:
		if duel.done: break
		duel.step(B.L,B.O)
	check(duel.done and duel.stats[0].hits and duel.stats[1].hits,"spectator finishes")
	var replay=Match.new(packs,duel.ids,duel.tier,Match.REPLAY,duel.archive)
	for i in 60000:
		if replay.done: break
		replay.step(0,0)
	check(replay.done and replay.wins==duel.wins and replay.stats==duel.stats,"spectator replay")
	print("SUMMARY balance083 ",checks," failures ",failed)
	quit(int(failed>0))
