extends "res://tests/combat_test.gd"
const Pad=preload("res://ui/touch_pad.gd")
const Profile=preload("res://data/profile.gd")

func _initialize()->void:
	for age in [1,4,5,59,60,61]:
		var s=fight(0,1)
		var v=s.fighters[1]
		advance(s,age,0,B.O)
		s.strike(s.fighters[0],v,0)
		check(v.eye_cd==(300 if age<=60 else 540),"eye frame "+str(age))
		check(v.hp==2800 and v.reads==1,"manual or automatic")
		if age<=60:
			check(s.fighters[0].stun==26,"eye stuns")
			advance(s,10)
			s.step(0,B.O)
			check(v.parry==4 and v.eye_cd==298,"ordinary parry during CD")
			s.strike(s.fighters[0],v,0)
			check(v.hp==2800 and s.fighters[0].stun==26 and v.eye_cd==298,"ordinary stun")
			advance(s,14,0,B.O)
			s.strike(s.fighters[0],v,0)
			check(v.hp==2800-roundi(195*0.32*50/94),"chip in CD")
			advance(s,4+293)
			check(v.eye_cd==0,"CD expiry")
	var eye=fight()
	eye.step(0,B.O)
	eye.step(0,0)
	eye.step(0,B.O)
	check(eye.fighters[1].parry==60,"rearm after whiff")
	for attacker in 5:
		var block=fight(attacker,0)
		advance(block,7,0,B.O)
		var d=block.fighters[1]
		d.hp=1
		block.strike(block.fighters[0],d,19)
		block.settle()
		check(block.result==0 and not d.seal and not d.poison and not block.fighters[0].chase and not block.score[0].hits,"chip KO without on-hit")
	for distance in [123,260,450,560]:
		var s=fight(1,0,500,500+distance)
		var a=s.fighters[0]
		check(at_hit(s,B.I)==19 and a.chase==240,"charge")
		var x:int=a.x
		check(at_hit(s,B.LEFT|B.J)==6 and a.crossing and not a.chase,"cancel into cross")
		while a.age<13 and a.act==6: s.step(0,0)
		check(a.x>s.fighters[1].x and a.dir==-1 and a.y==Sim.FLOOR and a.x-x<=480,"cross %d "%distance+poses(s))
		check(at_hit(s,B.J)==0 and s.fighters[1].combo==3,"continue J "+poses(s))
	var expiry=fight(1,0)
	at_hit(expiry,B.I)
	advance(expiry,240)
	check(not expiry.fighters[0].chase,"charge expires")
	var miss=fight(1,0,500,1600)
	miss.step(B.I,0)
	advance(miss,60)
	check(not miss.fighters[0].chase,"miss")
	var m=Match.new(packs,[3,3],0,Match.ENDLESS)
	m.intro=0
	var sim=m.sim
	var bot=sim.fighters[1]
	check(m.tier==2 and bot.power==300,"hard full meter")
	check(is_equal_approx(sim.scaled(bot,sim.fighters[0],1.0),sim.stats(bot).atk*150.0/sim.stats(sim.fighters[0]).def),"scaling")
	sim.damage(sim.fighters[0],bot,55555)
	check(bot.hp==packs[3].stats.hp and sim.score[0].damage==55555,"uncapped")
	# Simulate an extended standoff and then let the real AI finish the run.
	bot.lock=18110
	for i in 18100: m.step(0,0)
	check(sim.elapsed==18100 and sim.left==Sim.CLOCK and m.archive.size()==30,"bounded recording")
	check(Sim.Endless.attack(sim.elapsed)==3.0 and Sim.Endless.defense(sim.elapsed)==2.0,"growth caps")
	for i in 10000:
		m.step(0,0)
		if m.done: break
	check(m.done and m.round_no==1 and m.wins==[0,1],"single life")
	if m.done:
		var replay=Match.new(packs,m.ids,m.tier,Match.REPLAY,m.archive)
		for i in 18500:
			replay.step(0,0)
			if replay.done: break
		check(replay.done and replay.sim.snapshot()==sim.snapshot() and m.stats==replay.stats,"bounded replay exact")
	var h:={}
	for i in 5:
		check(Sim.Endless.hit(h,i,19,2,true,true)==[330,247,165,82,82][i],"repetition")
	check(Sim.Endless.hit(h,610,19,2,true,true)==330,"rolling reset")
	var pad=Pad.new()
	pad.press(1,pad.STICK+Vector2.RIGHT*110)
	pad.press(4,pad.center(0))
	pad.drag(4,pad.center(0)+Vector2.RIGHT*90)
	check(pad.sample()==(B.RIGHT|B.HEAVY),"multitouch swipe")
	pad.release(4)
	check(pad.sample()==B.RIGHT,"independent release")
	pad.clear()
	for i in 9:
		pad.press(2,pad.center(i))
		pad.release(2)
		check(pad.sample()==pad.ACTIONS[i] and not pad.sample(),"quick tap "+str(i))
	pad.press(1,pad.STICK+Vector2.DOWN*110)
	pad.press(2,pad.center(6))
	check(pad.sample()==B.I,"independent special, no accidental ult")
	pad.clear()
	pad.press(10,pad.center(0))
	pad.press(11,pad.center(1))
	for i in 3: pad.sample()
	check(pad.sample()==(B.J|B.U),"touch break chord")
	pad.clear()
	var file:="user://test07-"+str(Time.get_ticks_usec())+".cfg"
	var store=Profile.new(file)
	store.record("volt",2,8850)
	store.record_run("volt_brass",{"points":1234567,"elapsed":33,"best":2,"damage":1234567,"tech":0})
	store=Profile.new(file)
	check(store.best("volt",2)==8850 and store.endurance.volt_brass.points==1234567,"separate board")
	DirAccess.remove_absolute(file)
	print("v0.7 checks ",checks," failures ",failed)
	quit(int(failed>0))
