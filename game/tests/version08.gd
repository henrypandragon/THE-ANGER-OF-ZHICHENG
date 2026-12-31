extends "res://tests/combat_test.gd"
func _initialize():
	for i in packs.size():
		var s=fight(i,0)
		var f=s.fighters[0]
		check(f.ring==(1000 if i==4 else 0),"opening meter")
		check(s.command(f,B.DOWN|B.J)==0,"ground sweep removed")
		s.step(B.LAUNCH|B.ANTI_AIR,0)
		check(f.act==-1,"no retired command")
		check(packs[i].moves[19].cost==100 and packs[i].moves[21].cost==0,"power")
		f.ring=999
		f.power=300
		s.step(B.DOWN|B.I,0)
		check(f.act==-1,"three bars cannot buy a super")
		s.step(0,0)
		f.power=0
		f.ring=1000
		s.step(B.DOWN|B.I,0)
		check(s.armored(f) and f.ring==0 and f.power==0,"super paid %d"%i)
		if i==1: f.eye_cd=120 # isolate super armor from the automatic counter
		s.strike(s.fighters[1],f,0)
		check(f.act==21 and not f.stun and f.hp<packs[i].stats.hp,"armor takes damage %d"%i)
		var before=f.ring
		advance(s,100)
		check(before==f.ring,"no super recharge")
	var sim=fight(0,5)
	var user=sim.fighters[0]
	var foe=sim.fighters[1]
	sim.strike(foe,user,0)
	check(foe.ring==45 and user.ring==0,"active charge only")
	var meter=user.power
	sim.freeze=0
	sim.step(B.O|B.L,0)
	check(user.burst_cd==480 and user.power==meter-100,"escape")
	for i in 479: sim.tick_status(user)
	user.combo=2
	user.stun=8
	user.used=false
	user.power=100
	check(not sim.can_escape(user),"still cooling")
	sim.tick_status(user)
	check(sim.can_escape(user),"8 seconds")
	sim=fight(5,0,520,1300)
	user=sim.fighters[0]
	foe=sim.fighters[1]
	user.power=300
	user.ring=444
	sim.step(B.U,0)
	check(sim.armored(user) and user.power==0 and user.ring==444,"call")
	advance(sim,12)
	var ally=sim.allies[0]
	check(not ally.is_empty() and ally.hp==2000,"summon")
	if not ally.is_empty():
		var snap=sim.snapshot()
		advance(sim,350)
		check(ally.hp<2000 and sim.heal(ally,90)==0,"self drain and heal rejection")
		check(foe.hp<2500 and user.ring==444 and user.power==0,"independent pursuit")
		var goal=sim.snapshot()
		sim.restore(snap)
		advance(sim,350)
		check(goal==sim.snapshot(),"deterministic companion")
		sim.restore(snap)
		ally=sim.allies[0]
		sim.Allies.contact(sim,sim.fighters[1],Rect2i(ally.x-5,ally.y-75,50,50),{"id":0,"ratio":0.9,"cast":11})
		check(ally.hp<2000,"enemy can strike helper")
		sim.restore(snap)
		ally=sim.allies[0]
		ally.wait=99999
		for i in 1200: sim.Allies.step(sim)
		check(sim.allies[0].is_empty(),"expiry")
	sim=fight(5,2,610,1430)
	user=sim.fighters[0]
	foe=sim.fighters[1]
	user.hp=1120
	sim.step(0,0)
	check(not user.dragon,"strict threshold")
	user.hp-=1
	user.stun=20
	sim.step(0,0)
	check(user.dragon and user.descent and user.hp==1119 and not user.stun,"auto conversion")
	for i in 60: sim.tick_status(user)
	check(user.hp==1151,"regen")
	advance(sim,110)
	check(user.act==-1 and not user.descent,"landing")
	user.x=510
	foe.x=1330
	user.power=100
	sim.step(B.I,0)
	advance(sim,12)
	check(user.chase==120 and user.power==0 and user.summon_cd==288,"phantom hit")
	var hp=foe.hp
	var end=user.echo_end
	sim.step(B.J,0)
	advance(sim,24)
	print("SUMMARY fist damage ",hp-foe.hp," end ",end," pos ",user.x)
	check(hp-foe.hp==roundi(176 * 1.45 * 0.84 * 0.92) and user.chase==0,"chase hit")
	advance(sim,80)
	var pre=foe.hp
	sim.step(B.U,0)
	advance(sim,24)
	print("SUMMARY U damage ",pre-foe.hp)
	check(pre-foe.hp==roundi(176 * 1.05 * 0.84) and user.wrath_cd>0,"free U")
	advance(sim,65)
	user.ring=1000
	sim.step(B.DOWN|B.I,0)
	check(user.blood_upgrades==1 and sim.move_of(user).kind=="twins","stage up")
	sim=fight(5,2)
	user=sim.fighters[0]
	user.ring=1000
	sim.step(B.DOWN|B.I,0)
	check(not user.dragon and sim.move_of(user).kind=="twins","human duo")
	user.hp=500
	sim.step(0,0)
	check(user.pending_form and not user.dragon,"queue during attack")
	advance(sim,320)
	check(user.dragon,"deferred transform")
	var pad=preload("res://ui/touch_pad.gd").new()
	pad.press(2,pad.STICK+Vector2.DOWN*110)
	pad.press(3,pad.center(6))
	check(pad.sample()==B.I,"dedicated special ignores stick")
	pad.release(3)
	pad.press(3,pad.center(7))
	check(pad.sample()==(B.DOWN|B.I),"dedicated super")
	pad.clear()
	pad.press(1,pad.center(8))
	check(pad.sample()==(B.O|B.L),"mobile escape")
	pad.clear()
	pad.press(1,pad.center(0))
	pad.drag(1,pad.center(0)+Vector2.UP*95)
	check(pad.sample()==B.J,"swipe up no longer launches")
	print("SUMMARY checks ",checks," failures ",failed)
	quit(int(failed>0))
