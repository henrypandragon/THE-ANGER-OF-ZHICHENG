extends "res://tests/combat_test.gd"

func _initialize()->void:
	var s=fight(6,0)
	var a=s.fighters[0]
	var d=s.fighters[1]
	check(a.beads==1,"initial bead")
	advance(s,209)
	check(a.beads==1,"no early gain")
	s.step(0,0)
	check(a.beads==2,"gain at 210")
	s.step(B.U,0)
	check(a.act<0 and not a.invert_cd and a.beads==2,"requires three")
	a.hp=1000
	s.step(B.SPEC,0)
	check(a.beads==4 and a.hp==1398 and a.grace==600 and a.spec_cd==600,"grace")
	check(is_equal_approx(s.attack(a,1),155.0*1.27) and is_equal_approx(s.damage_factor(d,a),0.82),"additive rates")
	advance(s,18)
	s.step(B.U,0)
	check(a.beads==1 and a.invert_cd==480,"invert spend")
	advance(s,23)
	check(not d.invert,"incantation")
	s.step(0,0)
	check(d.invert==180,"invert start")
	advance(s,180,0,B.RIGHT)
	check(not d.invert and d.held&B.LEFT,"invert entire interval")
	s.step(0,B.RIGHT)
	check(d.held&B.RIGHT,"held input returns")
	advance(s,275)
	check(not a.invert_cd,"8s cd")
	advance(s,101)
	check(not a.grace and not a.spec_cd,"10s cooldown")
	advance(s,1400)
	check(a.beads==8,"bead cap")
	for count in [0,1]:
		s=fight(6,4)
		a=s.fighters[0]
		a.beads=count
		for i in 4: check(at_hit(s,B.J)==i,"chain %d"%i)
		print("last hit ",s.last_hit)
		check(a.beads==0 and (s.last_hit>=200 and s.last_hit<=250 if count else s.last_hit<120),"fourth hit")
	s=fight(6,4,420,1210)
	a=s.fighters[0]
	d=s.fighters[1]
	a.beads=2
	s.step(B.I,0)
	check(s.projectiles.size()==1 and a.age==0 and not a.power and a.beads==1,"launch on input tick")
	check(s.projectiles[0].x==472 and a.chase>0,"instant meteor already moving")
	advance(s,16)
	while s.freeze: s.step(0,0)
	advance(s,3)
	check(d.hp==2600-220 and s.projectiles.size()==1 and s.projectiles[0].x>d.x,"pierce once")
	while s.freeze: s.step(0,0)
	var x:int=s.projectiles[0].x
	s.step(B.J,0)
	check(s.crossing(a) and a.dir==-1 and a.x==x and not a.beads,"blink at orb and face enemy")
	advance(s,12)
	check(d.hp<2361,"pursuit hit")
	s=fight(6,4,-1050,2890)
	a=s.fighters[0]
	d=s.fighters[1]
	a.ring=1000
	a.beads=8
	d.hp=997
	s.step(B.DOWN|B.I,0)
	var clock:int=s.left
	advance(s,Sim.Oracle.INTRO)
	check(s.left==clock and a.age==0 and not a.realm and d.hp==997,"portrait spends no combat time")
	advance(s,16)
	var snap=s.snapshot()
	advance(s,Sim.Oracle.REVEAL)
	var resumed=fight(6,4)
	resumed.restore(snap)
	advance(resumed,Sim.Oracle.REVEAL)
	check(s.snapshot()==resumed.snapshot() and s.left==clock-16 and d.hp==997 and a.true_hits==0,"warp settles before damage, replay agrees")
	check(a.realm==420 and not a.beads and not a.ring and a.x==-1050 and d.x==2890,"realm extent and duration")
	d.x=1600
	s.step(0,B.LEFT)
	check(d.hp==992 and a.true_hits==5 and s.last_hit==1,"five independent true hits")
	advance(s,4,0,B.LEFT)
	check(d.x==1600-2*packs[4].speed,"40% horizontal speed")
	var clone=fight(6,4)
	clone.restore(s.snapshot())
	advance(s,415)
	advance(clone,415)
	check(s.snapshot()==clone.snapshot(),"replay restore")
	check(not a.realm and a.warp_exit==24 and a.true_hits==997-d.hp,"exit after 420")
	s=fight(6,6)
	for f in s.fighters:
		f.ring=1000
		f.beads=f.seat
	s.step(B.DOWN|B.I,B.DOWN|B.I)
	advance(s,Sim.Oracle.INTRO+16+Sim.Oracle.REVEAL+180)
	check(s.Oracle.active(s) and s.fighters[1].realm==30 and not s.fighters[0].realm,"overlap")
	advance(s,30)
	check(not s.Oracle.active(s),"both expired")
	print("SUMMARY sage ",checks," failures ",failed)
	quit(int(failed>0))
