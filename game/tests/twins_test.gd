extends "res://tests/combat_test.gd"
const SUPER=B.DOWN|B.I
const CLEAN=B.L|B.O

func _initialize()->void:
	thresholds()
	summon()
	armor()
	duet()
	blood()
	print("Twins checks ",checks," failures ",failed)
	quit(int(failed>0))

func thresholds()->void:
	var s=fight(5,4)
	var f=s.fighters[0]
	check(f.hp==3200 and f.power==100 and s.stats(f).def==22,"initial")
	f.power=300
	f.ring=1000
	f.hp=1120
	s.step(0,0)
	check(not f.dragon and f.power==300,"strict threshold")
	s.step(0,0)
	f.hp=1119
	s.step(0,0)
	check(f.hp==1119 and f.power==300 and f.dragon and f.dragon_defense==900,"no instant heal")
	check(s.armored(f) and f.x==976 and f.y==Sim.FLOOR-520 and is_equal_approx(s.stats(f).atk,176.0) and is_equal_approx(s.stats(f).def,21.0),"above opponent")
	advance(s,Sim.Twins.INTRO)
	check(f.age==0 and f.dragon_defense==900 and f.regen_ticks==0 and s.score[0].damage==0,"full dive and buff after portrait")
	advance(s,30)
	check(s.score[0].damage==roundi(176.0*3.00*0.90),"single enhanced dive")
	advance(s,884)
	check(f.dragon_defense==1 and f.y==Sim.FLOOR and not f.descent,"899 active ticks")
	s.step(0,0)
	check(f.dragon and not f.dragon_defense and s.stats(f).atk==176.0 and s.stats(f).def==20 and f.hp==1119+15*32,"permanent form")
	var ai=fight(1,5)
	ai.endless=true
	var g=ai.fighters[1]
	g.power=300
	ai.damage(ai.fighters[0],g,2080)
	check(not ai.can_transform(g),"endless threshold")
	ai.damage(ai.fighters[0],g,1)
	ai.step(0,SUPER)
	check(g.dragon and g.hp==3200,"endless transform")
	for defend in [B.O,B.L]:
		var test=fight(5,1)
		var h=test.fighters[0]
		h.hp=1
		h.power=200
		test.step(SUPER,0)
		advance(test,Sim.Twins.INTRO+14)
		advance(test,22,0,defend|B.RIGHT if defend!=B.O else B.O)
		check(h.act==21 and not h.stun and test.score[0].damage==0,"dodge or perfect guard")
	var lab=fight(5,1)
	lab.step(B.SPEC,0)
	check(lab.fighters[0].spec_cd==240 and lab.fighters[0].invul==5,"ink step")
	advance(lab,10)
	check(lab.fighters[0].x>lab.fighters[1].x,"ink cross")
	lab.fighters[0].dragon=true
	lab.fighters[0].spec_cd=0
	lab.step(B.SPEC,0)
	check(lab.fighters[0].spec_cd==180 and lab.fighters[0].vy<0,"pounce")

func summon()->void:
	for mirrored in [false,true]:
		var s=fight(5,4,Sim.MIN_X,Sim.MAX_X)
		var a=s.fighters[0]
		var d=s.fighters[1]
		if mirrored:
			a.x=Sim.MAX_X
			d.x=Sim.MIN_X
		a.x=1730 if mirrored else 190
		d.y=Sim.FLOOR
		d.x=960
		s.step(B.I,0)
		check(a.power==0 and a.summon_cd==180 and not a.chase,"pay at cast")
		advance(s,23,0,B.RIGHT)
		check(d.hp==2600 and not d.bound,"no damage during descent")
		s.step(0,0)
		check(d.hp==2477 and d.stun==120 and d.bound and a.chase==120,"impact")
		advance(s,s.freeze)
		var snap=s.snapshot()
		advance(s,119)
		check(d.stun==1 and d.bound and a.chase==1,"two seconds")
		s.step(0,0)
		check(not d.stun and not d.bound and not a.chase,"expiry")
		a.power=100
		s.step(B.I,0)
		check(a.power==100 and a.act<0,"cooldown")
		s.restore(snap)
		s.step(B.J,0)
		a=s.fighters[0]
		d=s.fighters[1]
		check(a.crossing and a.x==d.x+365*d.dir and a.y==d.y and not a.chase,"blink")
		advance(s,12)
		check(d.hp==2197 and not d.bound,"full slash damage")
		s.restore(snap)
		s.step(B.J,0)
		advance(s,11)
		s.step(0,B.O)
		check(s.fighters[1].hp==2477 and s.fighters[0].stun==26 and s.score[1].parry==1,"counter during stun")
		s.restore(snap)
		s.step(0,CLEAN)
		check(not s.fighters[1].bound and s.fighters[1].invul,"burst")
	for block in [false,true]:
		var s=fight(5,1)
		s.fighters[1].eye_cd=180
		s.step(B.I,B.O if block else 0)
		advance(s,23,0,B.O if block else 0)
		s.step(0,B.O)
		var a=s.fighters[0]
		var d=s.fighters[1]
		if block:
			check(a.chase and not d.stun and d.hp==2734,"guard still confirms")
			advance(s,s.freeze)
			s.step(B.J,0)
			check(a.crossing,"cancel blocked summon")
		else: check(not a.chase and a.stun and d.hp==2800,"perfect denies follow-up")
	var m=fight(5,5)
	m.step(B.I,B.I)
	advance(m,24)
	check(m.fighters[0].bound and m.fighters[1].bound,"simultaneous slams")
	var parry=fight(5,1)
	parry.step(B.I,B.O)
	advance(parry,24,0,B.O)
	check(not parry.fighters[0].chase and parry.fighters[1].eye_cd==300,"foresight denies blink")
	var second=fight(4,5,740,1650)
	second.step(0,B.I)
	advance(second,24)
	check(second.fighters[0].bound and second.fighters[1].chase,"P2 summon")
	second.step(0,B.J)
	advance(second,second.freeze+1)
	check(second.fighters[1].crossing,"buffered J")
	advance(second,11)
	second.step(B.O,0)
	check(second.fighters[1].stun==26 and second.fighters[0].hp==2477,"P1 parries during stun")
	var recharge=fight(5,1)
	recharge.step(B.I,0)
	advance(recharge,24)
	advance(recharge,recharge.freeze+155)
	recharge.fighters[0].power=100
	check(recharge.fighters[0].summon_cd==1,"last cooldown frame")
	recharge.step(B.I,0)
	check(recharge.fighters[0].summon_cd==180 and not recharge.fighters[0].power,"180th frame")
	var miss=fight(5,1)
	miss.step(B.I,0)
	miss.fighters[1].invul=36
	advance(miss,26)
	check(not miss.fighters[0].chase and miss.fighters[1].hp==2800,"dodge")

func armor()->void:
	for id in 6:
		for age in [0,29,30]:
			var s=fight(id,3)
			var f=s.fighters[0]
			f.power=300
			f.ring=1000
			if id==5: f.hp=1119
			s.step(SUPER,0)
			f.age=age
			f.eye_cd=120 # Test armor independently of automatic parry.
			var hp:int=f.hp
			s.strike(s.fighters[1],f,19)
			var expected:bool=true
			check((f.act==21)==expected and f.hp<hp and (not f.seal)==expected,"interrupt %d / %d"%[id,age])
	var s=fight(5,1,450,1300)
	var v=s.fighters[1]
	v.ring=1000
	v.eye_cd=120
	s.step(B.I,SUPER)
	advance(s,24)
	check(v.act==21 and not v.bound and not v.stun and v.hp==2669,"armor takes slam, resists stun")

func duet()->void:
	for block in [false,true]:
		var s=fight(5,4)
		var f=s.fighters[0]
		f.dragon=true
		f.power=300
		f.ring=1000
		s.step(SUPER,0)
		advance(s,27,0,B.O if block else 0)
		check(s.dance.is_empty()==block,"lock on hit only")
		if not block:
			check(s.armored(f) and s.dance_cues().size()==7,"locked armor")
			advance(s,169)
			check(s.score[0].damage==roundi(160*1.20*3.70*0.90) and s.dance.is_empty(),"3.70 at rank two")
	var s=fight(5,1)
	var f=s.fighters[0]
	f.dragon=true
	s.step(B.U,0)
	check(absi(f.x-s.fighters[1].x)==270 and f.power==100 and f.wrath_cd==300,"wrath warp")
	s.strike(s.fighters[1],f,0)
	check(f.stun and f.act==-1 and not f.summon_cd,"interrupt punch")

func blood()->void:
	var series=Match.new(packs,[5,4],3,Match.SOLO)
	var s=series.sim
	var f=s.fighters[0]
	var d=s.fighters[1]
	f.hp=1120
	f.power=200
	advance(s,60)
	check(f.hp==1120 and not Sim.Twins.blood_rank(f),"no human regeneration")
	f.hp=1119
	s.step(0,0)
	d.x=Sim.MAX_X
	advance(s,Sim.Twins.INTRO+59)
	check(f.hp==1119 and f.regen_ticks==59,"dragon waits a full second")
	s.step(0,0)
	check(f.hp==1151 and s.stats(f).atk==176.0,"first heal and rank one")
	advance(s,90)
	for rank in [2,3,3]:
		f.power=300
		f.ring=1000
		var guard:int=f.dragon_defense
		s.step(SUPER,0)
		var atk:float=160*(100+10*rank)/100.0
		check(f.power==300 and not f.ring and Sim.Twins.blood_rank(f)==rank,"rank on cast")
		check(f.cast_attack==atk and s.stats(f).atk==atk,"new rank applies immediately")
		check(f.dragon_defense==guard-1,"defense not refreshed")
		s.step(0,0)
		advance(s,75)
		check(not s.score[0].damage and s.stats(f).atk==atk,"rank persists after miss")
	advance(s,f.dragon_defense)
	check(s.stats(f).def==20 and s.stats(f).atk==208.0,"attack persists after defense")
	var snap=s.snapshot()
	var hp:int=f.hp
	advance(s,60)
	check(f.hp==hp+32,"regen persists after defense")
	var after=s.snapshot()
	s.restore(snap)
	advance(s,60)
	check(after==s.snapshot(),"rank and regeneration rollback")
	series.begin_round()
	f=series.sim.fighters[0]
	check(not Sim.Twins.blood_rank(f) and not f.blood_upgrades and series.sim.stats(f).atk==175,"rank resets")
	var kit=packs[5].dragon
	for id in 24:
		var base:float=kit.overrides.get(id,{}).get("ratio",Registry.BASE[id][1])
		check(is_equal_approx(kit.moves[id].ratio,snappedf(base*1.25,0.001) if id not in [13,19,21] else base),"dragon multiplier %d"%id)
	check(packs[5].moves[19].ratio==0.75 and packs[5].chase.ratio==1.7,"human ratios intact")
