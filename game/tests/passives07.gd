extends "res://tests/combat_test.gd"

func _initialize()->void:
	foresight()
	drain()
	marked()
	regeneration()
	policies()
	print("Passives 07 checks ",checks," failures ",failed)
	quit(int(failed>0))

func foresight()->void:
	var series=Match.new(packs,[0,1],3,Match.SOLO)
	var s=series.sim
	var v=s.fighters[1]
	var a=s.fighters[0]
	v.hp=1000
	s.strike(a,v,0)
	check(v.hp==1168 and v.eye_cd==540 and v.reads==1 and a.stun==26,"automatic counter")
	check(is_equal_approx(s.stats(v).atk,145*1.07),"first stack")
	advance(s,s.freeze+539)
	check(v.eye_cd==1,"last frame")
	s.step(0,B.O)
	s.strike(a,v,0)
	check(v.eye_cd==300 and v.hp==1336 and v.reads==2,"manual counter")
	check(is_equal_approx(s.stats(v).atk,145*1.14),"additive stacks")
	advance(s,s.freeze+6)
	s.step(0,B.O)
	s.strike(a,v,0)
	check(v.hp==1336 and v.reads==2 and v.eye_cd==293 and a.stun==26,"ordinary parry")
	advance(s,s.freeze+293)
	v.hp=2799
	s.strike(a,v,0)
	check(v.hp==2800 and v.reads==3,"heal capped but attack grows")
	series.begin_round()
	v=series.sim.fighters[1]
	check(not v.reads and not v.eye_cd and series.sim.stats(v).atk==145,"round reset")

func drain()->void:
	for i in [2,3]:
		for id in [0,1,2,3,4,5,6,7,8,9,10,11,12,13,19]:
			var s=fight(i,0)
			var a=s.fighters[0]
			a.hp=1000
			s.strike(a,s.fighters[1],id)
			check(a.hp==1000+(roundi(s.last_hit*0.1) if id<=11 else 0),"leech %d/%d"%[i,id])
		var duel=fight(i,0)
		var f=duel.fighters[0]
		f.hp=500
		var d=duel.fighters[1]
		advance(duel,8,0,B.O)
		duel.strike(f,d,0)
		check(f.hp==500 and duel.last_hit>0,"no chip drain")
		d.defend=false
		d.hp=15
		duel.strike(f,d,0)
		check(f.hp==502,"overkill excluded")
		f.hp=0
		check(not duel.heal(f,100) and not f.hp,"no revival")

func marked()->void:
	var s=fight(0,4)
	var a=s.fighters[0]
	var d=s.fighters[1]
	a.hp=1000
	s.strike(a,d,13)
	check(a.hp==1000 and a.mark==210,"first U")
	s.strike(a,d,0)
	check(a.hp==1375,"marked hit")
	s.strike(a,d,1)
	check(a.hp==1750,"repeat hit")
	a.mark=0
	s.strike(a,d,2)
	check(a.hp==1750,"mark expired")

func regeneration()->void:
	var s=fight(4,3,400,1500)
	var f=s.fighters[0]
	f.hp=300
	s.step(B.DOWN|B.I,0)
	advance(s,30+59)
	check(f.hp==300 and f.regen_ticks==59,"before first tick")
	s.step(0,0)
	check(f.hp==339,"first tick")
	advance(s,1140)
	check(f.hp==1080 and not f.form_ticks,"20 ticks including last")
	advance(s,120)
	check(f.hp==1080,"no regen in base form")
	f.form_ticks=31
	f.regen_ticks=29
	f.ring=1000
	s.step(B.DOWN|B.I,0)
	advance(s,30)
	check(f.hp==1119 and f.form_ticks==360,"extension preserves partial tick")

func policies()->void:
	check(Match.TIERS.size()==4 and Brain.REACTION.size()==4,"four levels")
	for id in [4,5]:
		var s=fight(id,0,500,1200)
		var ai=Brain.new(0,3,777)
		for tick in 10: s.step(ai.sample(s),0)
		check(s.fighters[0].act==(21 if id==4 else 19),"master opener "+str(id))
