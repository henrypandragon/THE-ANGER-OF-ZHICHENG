extends "res://tests/combat_test.gd"

func _initialize()->void:
	for id in packs.size():
		var s:=Sim.new(packs,id,5)
		var a=s.fighters[0]
		var rate:int=[30,24,18,15,20,22,29][id]
		check(s.crit_rate(a)==rate,"base rate "+str(id))
		var count:=0
		for i in 10000:
			if s.roll_crit(a): count+=1
		check(absi(count-rate*100)<220,"roll distribution "+str(id))
		a.boost=1
		a.roar=1
		a.form_ticks=1 if id==4 else 0
		check(s.crit_rate(a)==[50,24,30,15,30,22,29][id],"active bonus "+str(id))
		s.step(0,0)
		check(s.crit_rate(a)==rate,"bonus expiration "+str(id))
	roll_checks()
	target_checks()
	print("SUMMARY critical / targeting ",checks," failures ",failed)
	quit(int(failed>0))

func roll_checks()->void:
	var s:=Sim.new(packs,0,3)
	var a=s.fighters[0]
	var d=s.fighters[1]
	a.crit_state=10
	check(s.apply_contact(a,d,100)==175 and d.critical,"single multiplier")
	check(s.score[0].damage==175 and d.combo_dmg==175,"damage credit")
	a.crit_state=1
	check(s.apply_contact(a,d,100)==100 and not d.critical,"per hit reset")
	d.combo=0
	d.defend=true
	a.crit_state=10
	s.strike(a,d,0)
	var base:=roundi(s.scaled(a,d,s.profile(a).moves[0].ratio)*0.5)
	check(s.events.back().crit and s.last_hit==roundi(base*1.75),"chip crit")
	d.parry=1
	a.crit_state=10
	s.strike(a,d,0)
	check(s.events.back().type=="parry" and not s.events.back().crit and a.crit_state==10,"no parry roll")
	s=Sim.new(packs,1,3)
	s.fighters[0].crit_state=10
	s.strike(s.fighters[0],s.fighters[1],21)
	check(s.fighters[1].critical and s.fighters[0].crit_state==482710,"one roll on opening cut")
	var saved=s.snapshot()
	for i in 260: s.step(0,0)
	var final_state=s.snapshot()
	check(s.fighters[0].crit_state!=482710,"independent subsequent hits")
	s.restore(saved)
	for i in 260: s.step(0,0)
	check(s.snapshot()==final_state,"restore random stream")
	var m=Match.new(packs,[1,0],1,Match.LOCAL,[],1234567)
	var replay=Match.new(packs,[1,0],1,Match.REPLAY,[{"seed":m.sim.crit_seed,"inputs":[]}])
	for i in 100:
		check(m.sim.roll_crit(m.sim.fighters[0])==replay.sim.roll_crit(replay.sim.fighters[0]),"replay stream")

func target_checks()->void:
	var s:=Sim.new(packs,5,5)
	var hero=s.fighters[0]
	var owner=s.fighters[1]
	hero.x=900
	owner.x=1600
	s.Allies.create(s,owner)
	var pet=s.allies[1]
	pet.x=735
	pet.wait=500
	s.step(0,0)
	check(s.target(hero)==pet and hero.dir==-1,"turn to closest companion behind")
	var bot=Brain.new(0,3,731)
	bot.sample(s)
	check(bot.memory.back()[0]==pet.x and bot.memory.back()[14]==2000,"bot sees companion")
	s.step(B.I,0)
	check(hero.target_uid==pet.uid,"summon tracks companion")
	owner.x=1130
	pet.x=470
	check(s.target(hero)==pet,"no mid-attack switching")
	owner.x=1600
	for i in 40:
		s.step(0,0)
		if pet.stun: break
	check(pet.stun==120 and pet.hp<2000 and owner.hp==3200 and hero.chase_uid==pet.uid and hero.chase>0,"tracking damage, stun and chase")
	pet.hp=0
	s.step(0,0)
	check(s.target(hero)==owner and not hero.chase,"retarget owner on death")
	s=Sim.new(packs,0,5)
	hero=s.fighters[0]
	owner=s.fighters[1]
	s.Allies.create(s,owner)
	pet=s.allies[1]
	pet.x=hero.x+145
	pet.wait=500
	hero.crit_state=10
	s.step(B.U,0)
	for i in 35:
		s.step(0,0)
		if hero.mark: break
	check(hero.mark_uid==pet.uid and hero.mark>0 and pet.critical,"lightning marks and crits companion")
	s.step(B.SPEC,0)
	for i in 15: s.step(0,0)
	check(hero.trail and absi(hero.x-pet.x)<220,"warp to marked companion")
	s=Sim.new(packs,5,5)
	for f in s.fighters: s.Allies.create(s,f)
	s.allies[0].x=900
	s.allies[1].x=1030
	s.allies[1].wait=600
	for i in 52: s.step(0,0)
	check(s.allies[1].hp<2000 and s.fighters[1].hp==3200,"companions can fight each other")
