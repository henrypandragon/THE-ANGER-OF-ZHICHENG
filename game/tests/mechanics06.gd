extends "res://tests/combat_test.gd"

const ULT=B.DOWN|B.I

func _initialize()->void:
	kit()
	links()
	toxin()
	seal()
	acid()
	royal()
	duels()
	print("v0.6 checks ",checks," failures ",failed)
	quit(int(failed>0))

func kit()->void:
	check(packs.size()==7,"seven profiles")
	for i in packs.size():
		var p=packs[i]
		var s=fight(i,4)
		var f=s.fighters[0]
		check(f.hp==p.stats.hp and f.power==(300 if i==4 else 100),"initial stats")
		for skill in [p.passive,p.special,p.ultimate]:
			check(skill.name and skill.desc,"skill metadata")
		for j in p.moves.size():
			var m=p.moves[j]
			check(m.ratio is float and not m.has("damage") and m.cost==(100 if j==19 else (300 if i==5 and j==13 else 0)),"scalar cost and damage")
		f.power=299
		f.ring=999
		s.step(ULT,0)
		check(f.power==299 and f.act<0,"full meter required")
		s.step(B.HEAVY,0)
		check(f.act<0,"no raw heavy")
		at_hit(s,B.J)
		f.power=0
		check(at_hit(s,B.HEAVY)==20 and s.fighters[1].heavy_used,"free confirmed heavy")
	var s=fight(4,3,815,975,true)
	for level in [100,200,300,-1]:
		s.set_training_power(level)
		s.step(0,0)
		check(s.fighters[0].power==(level if level>0 else 300) and s.fighters[1].power==(level if level>0 else 100),"lab power")
	s.step(B.I,0)
	check(s.fighters[0].power==200,"natural meter")
	var tie=fight(0,2)
	tie.left=1
	tie.step(0,0)
	check(tie.result==2,"timeout ranks equal health percentages")

func links()->void:
	var s=fight(0,3)
	var a=s.fighters[0]
	var d=s.fighters[1]
	at_hit(s,B.U)
	check(a.mark==210 and not a.boost,"mark without boost")
	s.step(B.SPEC,0)
	check(a.trail==90 and not a.mark,"warp window")
	at_hit(s,B.J)
	check(a.boost==360 and not a.trail,"melee confirms")
	a.poison=300
	a.stacks=1
	a.toxin_due=60
	check(is_equal_approx(s.scaled(a,d,1.0),195*1.15*0.9*0.86),"poison multiplies attack buff")
	advance(s,360)
	check(not a.boost,"boost expires")
	s=fight(2,4)
	a=s.fighters[0]
	d=s.fighters[1]
	a.roar=360
	at_hit(s,B.J)
	at_hit(s,B.J)
	at_hit(s,B.J)
	check(d.link_used and s.last_hit==roundi(165*0.47*1.15*1.20*0.92*0.84),"one fist to ruler bonus, multiplied by roar")
	s.strike(a,d,0)
	s.strike(a,d,2)
	check(s.last_hit==roundi(165*0.47*1.20*0.92*0.68),"no repeated link")
	s.clear_combo(d)
	check(not d.link_used and d.received==-1,"link reset")

	for transformed in [false,true]:
		for buff in [false,true]:
			var duel=fight(2,4)
			var attacker=duel.fighters[0]
			var defender=duel.fighters[1]
			if buff: attacker.roar=360
			if transformed: defender.form_ticks=1200
			duel.strike(attacker,defender,19)
			var expected:int=(325 if buff else 271) if transformed else (364 if buff else 304)
			check(duel.last_hit==expected,"iron fist vs Saber, roar and release")

func toxin()->void:
	var s=fight(3,4)
	var a=s.fighters[0]
	var d=s.fighters[1]
	at_hit(s,B.J)
	check(d.poison==300 and d.toxin_due==60 and d.stacks==1,"poison application")
	advance(s,48)
	for i in 10:
		s.clear_combo(d)
		s.strike(a,d,0)
		check(d.stacks==mini(i+2,10),"each direct hit adds one layer up to ten")
	check(d.poison==300 and d.toxin_due==12 and d.stacks==10,"refresh keeps tick, stacks capped")
	check(is_equal_approx(s.scaled(d,a,1.0),140.0*0.9*0.80),"single outgoing debuff")
	var hp:int=d.hp
	var power:int=a.power
	var combo:int=d.combo
	advance(s,s.freeze+12)
	check(d.hp==hp-113 and d.stun==12 and d.combo==combo and a.power==power,"independent tick, no stun, meter or combo")
	advance(s,287)
	check(d.poison==1 and d.stacks==10 and d.hp==hp-565,"five ticks with one frame remaining")
	advance(s,1)
	check(not d.poison and not d.stacks and d.hp==hp-565,"five seconds then expire")
	check(s.score[0].damage==2600-d.hp and s.score[1].taken==s.score[0].damage,"toxin scored")
	s.strike(a,d,0)
	d.hp=1
	advance(s,67)
	check(s.result==0 and d.hp==0,"toxin can KO")
	for prep in [false,true]:
		var chalk=fight(3,4,0,950)
		if prep:
			chalk.step(B.SPEC,0)
			advance(chalk,20)
			check(chalk.fighters[0].prepared and chalk.fighters[0].spec_cd==600,"prepared chalk")
		chalk.step(B.U,0)
		advance(chalk,38)
		check(bool(chalk.score[0].hits)==prep and not chalk.fighters[0].prepared,"prepared range spent once")

func seal()->void:
	var s=fight(3,4)
	var a=s.fighters[0]
	var d=s.fighters[1]
	check(at_hit(s,B.I)==19 and a.power==0 and d.seal==150 and d.stun==150,"one bar seal")
	var snap=s.snapshot()
	var point:=Vector2i(d.x,d.y)
	advance(s,32)
	at_hit(s,B.LAUNCH)
	check(d.seal<118 and d.seal==d.stun and point==Vector2i(d.x,d.y) and not d.vy,"pursuit preserves lock and expiry")
	advance(s,d.seal)
	check(not d.seal and not d.stun and d.immune_seal==300,"natural release grants immunity")
	a.power=100
	at_hit(s,B.I)
	check(not d.seal and d.immune_seal>0,"no immediate reseal")
	s.restore(snap)
	d=s.fighters[1]
	var before:int=d.power
	s.step(0,B.L|B.O)
	check(not d.seal and not d.stun and d.invul and d.immune_seal==300 and d.power==before-100 and d.poison,"burst clears seal only")
	s.restore(snap)
	d=s.fighters[1]
	d.power=99
	s.step(0,B.L|B.O)
	check(d.seal==149,"burst needs meter")
	for i in 9: s.strike(s.fighters[0],d,0)
	check(not d.seal and d.invul and d.immune_seal,"combo cap frees victim")
	for cmd in [B.I,ULT]:
		for defense in [B.O,B.K,B.L,0]:
			var test=fight(3,4)
			test.fighters[0].ring=1000
			for tick in 65:
				var key:int=defense if defense==B.O or tick==(18 if defense==B.K else 23) else 0
				if not defense and tick>=24: key=B.O
				test.step(cmd if not tick else 0,key)
			check(not test.score[0].hits and not test.fighters[1].poison and test.dance.is_empty(),"defended projectile %s %s"%[cmd,defense])

func acid()->void:
	var s=fight(3,4,200,910)
	s.fighters[0].ring=1000
	s.step(ULT,0)
	advance(s,25)
	var snap=s.snapshot()
	check(s.projectiles.size()==1,"acid travelling")
	var cues:=[]
	for i in 151:
		s.step(0,0)
		for e in s.events:
			if e.type in ["flurry","hit"]: cues.append(s.dance.tick)
	var after=s.snapshot()
	check(cues==Sim.ACID_CUES and s.score[0].damage==360 and s.score[0].hits==1,"acid split including cumulative rounding")
	check(s.fighters[1].poison==300 and s.fighters[1].stacks==3 and s.dance.is_empty(),"acid adds three stacks and pauses timers")
	s.restore(snap)
	advance(s,151)
	check(s.snapshot()==after,"acid projectile and cinematic rollback")
	for layers in [4,9]:
		s.restore(snap)
		var victim=s.fighters[1]
		victim.stacks=layers
		victim.poison=120
		victim.toxin_due=60
		advance(s,151)
		check(victim.stacks==mini(10,layers+3) and victim.poison==300,"acid adds to existing poison and caps at ten")

func royal()->void:
	for power in [100,199,200,299,300]:
		var s=fight(4,4,0,1300)
		var a=s.fighters[0]
		a.power=power
		s.step(B.I,0)
		check(a.pre_power==power and a.power==power-100,"Excalibur snapshot")
		a.power=0
		advance(s,48)
		check(s.score[0].damage==[132,191,243][power/100-1],"Excalibur range and tier")
	var duel=fight(4,4)
	var f=duel.fighters[0]
	duel.step(ULT,0)
	advance(duel,29)
	check(not f.form_ticks and not f.ring and f.power==300,"transform startup")
	duel.step(0,0)
	check(f.form_ticks==1200 and duel.stats(f).atk==189 and duel.stats(f).def==30,"transformed stats")
	var snap=duel.snapshot()
	advance(duel,1200)
	check(not f.form_ticks and duel.stats(f).atk==140 and duel.stats(f).def==20,"revert at 20s")
	duel.restore(snap)
	advance(duel,24)
	f=duel.fighters[0]
	f.power=0
	at_hit(duel,B.J)
	check(f.power==41 and duel.score[0].damage==57,"royal active meter gain")
	var sprint=fight(4,4,0,1110)
	sprint.step(B.SPEC,0)
	check(sprint.fighters[0].dash>0 and sprint.fighters[0].spec_cd==300,"wind step")
	for dodge in [false,true]:
		var s=fight(4,4,200,910)
		var a=s.fighters[0]
		var d=s.fighters[1]
		a.form_ticks=900
		var emissions:=[]
		var hit_count:=0
		for tick in 137:
			var key:=B.O if not dodge else (B.K if tick in [32,56] else 0)
			s.step(ULT if tick==0 else 0,key)
			for e in s.events:
				if e.type=="launch": emissions.append(e.n)
				if e.type=="hit": hit_count+=1
			if tick==45:
				var checkpoint=s.snapshot()
				advance(s,42)
				var end=s.snapshot()
				s.restore(checkpoint)
				advance(s,42)
				check(s.snapshot()==end,"barrage rollback")
				s.restore(checkpoint)
				a=s.fighters[0]
				d=s.fighters[1]
		check(emissions==[0,1,2,3,4,5] and not a.ring and a.power==300 and a.form_ticks==900+360-(Sim.CLOCK-s.left),"six waves and six second extension")
		if dodge:
			check(hit_count<6 and s.score[0].damage<497,"independent jumps")
		else:
			check(hit_count==6 and not s.score[1].parry and d.guard==100 and s.score[0].damage==497,"unblockable six waves")
			check(s.score[0].casts==1 and s.score[0].hits==1 and s.score[0].best==6,"barrage counted once")

func duels()->void:
	for i in packs.size():
		for j in packs.size():
			var a=Brain.new(0,(i+j)%4,13+i)
			var b=Brain.new(1,(i+j+1)%4,71+j)
			var s=Sim.new(packs,i,j)
			var tape:=[]
			var healed:=[0,0]
			for t in 10000:
				if s.result>=0: break
				var input:=Vector2i(a.sample(s),b.sample(s))
				tape.append(input)
				s.step(input.x,input.y)
				for e in s.events:
					if e.type=="heal": healed[e.who]+=e.n
			check(s.result>=0 and s.score[0].damage+s.score[1].damage>0,"AI bout %d/%d"%[i,j])
			for seat in 2:
				check(s.score[seat].damage==packs[s.fighters[1-seat].id].stats.hp+healed[1-seat]-s.fighters[1-seat].hp,"scoring %d/%d"%[i,j])
				check(s.score[seat].hits<=s.score[seat].casts,"accuracy")
			var replay=Sim.new(packs,i,j)
			for input in tape: replay.step(input.x,input.y)
			check(replay.snapshot()==s.snapshot(),"AI replay %d/%d"%[i,j])
