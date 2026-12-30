extends SceneTree
const Sim=preload("res://combat/simulation.gd")
const Session=preload("res://combat/session.gd")
const Brain=preload("res://combat/brain.gd")
const Registry=preload("res://characters/registry.gd")
const B=preload("res://combat/buttons.gd")
const Match=preload("res://modes/match.gd")

# Fixed damage fixtures exercise the non-critical path. Match, replay,
# multiplayer and critical-specific tests use the production rolls.
class OrdinaryHitSim extends Sim:
	func roll_crit(_attacker:Dictionary)->bool: return false

var packs:=Registry.build()
var checks:=0
var failed:=0
var verbose:=false

func check(ok:bool,caption:String)->void:
	checks+=1
	if not ok:
		if failed<20:
			printerr("FAIL: ", caption)
		failed+=1

func _initialize()->void:
	var options:=OS.get_cmdline_user_args()
	verbose=options.has("trace")
	routes()
	frame_checks()
	movement_checks()
	facing_checks()
	dance_checks()
	roster_checks()
	replay_checks()
	scoring_checks()
	intelligence_checks()
	full_match_checks()
	if options.has("bench"):
		arena(6)
	if options.has("soak"):
		continuous_soak()
		arena(32)
	print("CHECKS ",checks, " FAILED ",failed)
	quit(1 if failed else 0)

func fight(a:=0,b:=1,x1:=815,x2:=976,practice:=false):
	var sim=OrdinaryHitSim.new(packs,a,b,practice)
	sim.fighters[0].x=x1
	sim.fighters[1].x=x2
	return sim

func poses(s)->String:
	var result:=""
	for f in s.fighters:
		result+=" [x%d y%d vy%d m%d:%d stun%d combo%d]"%[f.x,f.y,f.vy,f.act,f.age,f.stun,f.combo]
	return result

func at_hit(s,input:int)->int:
	# Human-style hit-confirm. Input is left released through hit stop and next cancel window.
	var id:=-1
	for tick in 55:
		s.step(input if tick==0 else 0,0)
		for e in s.events:
			if verbose:
				print(s.frame," ",e.type," ",e.tag,poses(s))
			if e.type=="move": id=e.n
			if e.type=="hit":
				while s.freeze>0 and s.result<0: s.step(0,0)
				return id
	return -1

func routes()->void:
	var j:=B.J
	var u:=B.U
	var up:=B.UP
	var fw:=B.RIGHT
	var down:=B.DOWN
	var k:=B.K
	var i:=B.I
	var cases=[
		[[j,j,j,j],[j,j,up|i],[B.O,fw|u,down|i],[u,B.SPEC,j,j]],
		[[j,j,j,j],[j,j,up|i],[B.O,fw|u,down|i],[i,j,j,j]]
	]
	for f in 2:
		for r in cases[f].size():
			var s=fight(f,4 if f==0 else 0)
			s.fighters[0].power=300
			s.fighters[0].ring=1000
			var chain:=[]
			var moves:=0
			for mask in cases[f][r]:
				if mask==B.O:
					s.step(0,B.J)
					for t in packs[s.fighters[1].id].moves[0].start-1: s.step(0,0)
					s.step(B.O,0)
					check(s.score[0].parry==1,"parry")
					while s.freeze>0: s.step(0,0)
				elif mask in [B.K,B.SPEC]:
					s.step(mask,0)
					if verbose: print("SPECIAL ",poses(s))
				else:
					moves+=1
					var move_id:=at_hit(s,mask)
					chain.append(move_id)
					if move_id<0: break
			var caption:String=packs[f].title+" "+packs[f].routes[r]+"  "+str(chain)+" best="+str(s.score[0].best)
			if verbose: print(caption)
			check(s.score[0].best==moves and chain[-1]!=-1,caption)
		# A delayed confirm, basic chain and independent finisher without a reset.
		var extended=fight(f,4 if f==0 else 0)
		extended.fighters[0].power=300
		extended.fighters[0].ring=1000
		var sequence:=[]
		for cmd in [fw|j,j,j,j,down|i]:
			if cmd==k:
				extended.step(k,0)
				continue
			sequence.append(at_hit(extended,cmd))
			if sequence.size()<=3: advance(extended,8)
		check(sequence==[6,0,1,2,21] and extended.score[0].best==5,"extended route "+str(sequence))
		check(extended.frame>=60 and extended.frame<=240,"extended route 1-4 seconds")
		print("Extended route ",packs[f].title, " ",extended.frame, " frames, damage ",extended.score[0].peak)

func arena(rounds:int)->void:
	var count:=0
	var total:=0
	for tiers in [[0,1],[1,2],[0,2],[2,2],[0,0],[1,1]]:
		var wins:=[0,0,0]
		var pairs:=[0,0]
		var turns:=0
		var stats:=[{"casts":0,"hits":0,"parry":0,"best":0,"damage":0},{"casts":0,"hits":0,"parry":0,"best":0,"damage":0}]
		for i in rounds*2:
			var first:=i%2
			var s=Sim.new(packs,first,1-first,false)
			var l=Brain.new(0,tiers[0],13+i*5)
			var r=Brain.new(1,tiers[1],777+i*31)
			while s.result==-1 and s.frame<13500:
				s.step(l.sample(s),r.sample(s))
			check(s.result!=-1,"round completed")
			wins[s.result]+=1
			if s.result<2: pairs[s.fighters[s.result].id]+=1
			for n in 2:
				for field in stats[n]:
					stats[n][field]+=s.score[n][field]
			turns+=s.frame
			count+=1
		print("LEVEL ",tiers," wins=",wins," characters=",pairs," mean duration=",snappedf(float(turns)/120.0/rounds,0.1),"s ",stats)
		total+=turns
	print("Duels ",count," frames=",total," equivalent minutes=",snappedf(float(total)/3600,0.01))

func advance(s,ticks:int,left:=0,right:=0)->void:
	for i in ticks:
		s.step(left,right)

func frame_checks()->void:
	for first in [B.J,B.U]:
		for offset in [0,1,2,3,4]:
			var s=fight(1,0)
			if offset:
				s.step(first,0)
				advance(s,offset-1)
			s.step((B.J|B.U)^first if offset else B.J|B.U,0)
			check((s.fighters[0].act==12)==(offset<=3),"3-frame chord grace")
			check(s.score[0].casts==1,"chord casts once")
			if offset<=3: check(s.fighters[0].ammo==6,"chord refunds bullet")
	for ticks in [5,6]:
		var s=fight()
		s.fighters[0].lock=ticks
		s.step(B.J,0)
		advance(s,ticks)
		check((s.fighters[0].act==0)==(ticks==5),"6-frame buffer including first input")
	var freeze=fight()
	freeze.freeze=9
	freeze.step(B.J,0)
	advance(freeze,8)
	check(freeze.left==Sim.CLOCK and freeze.fighters[0].act==-1,"hitstop freezes clock and physics")
	freeze.step(0,0)
	check(freeze.fighters[0].act==0,"buffer survives hitstop")
	# A 15-frame bolt lets us vary how long guard has been held on contact.
	for defender in packs.size():
		var limit:=60 if packs[defender].id=="brass" else 4
		for guard_frame in range(1,16):
			var p=fight(0,defender)
			var target=p.fighters[1]
			if defender==1: target.ammo=3
			p.step(B.U,0)
			advance(p,packs[0].moves[13].start-guard_frame)
			advance(p,guard_frame,0,B.O)
			var valid:=guard_frame<=limit
			check((p.score[1].parry==1)==valid,"%s guard frame %d"%[packs[defender].title,guard_frame])
			if valid:
				check(p.freeze==9 and target.window==26,"parry reward and 9 frame stop")
				if defender==1: check(target.ammo==4,"foresight restores one round")
			else:
				check(target.hp<packs[defender].stats.hp and target.guard<100,"hold blocks after parry")
	var block=fight(0,0)
	block.step(B.J|B.U,B.O)
	advance(block,packs[0].moves[12].start,0,B.O)
	check(block.fighters[1].stun==42 and block.fighters[1].hp<2500,"break guard after window")
	var trade=fight(0,0)
	trade.step(B.J,B.J)
	advance(trade,packs[0].moves[0].start)
	check(trade.fighters[1].hp==trade.fighters[0].hp and trade.fighters[0].hp<2500,"same frame trade")
	check(trade.score[1].hits==1 and trade.score[0].hits==1,"same frame hit count")
	var escape=fight(0,3)
	at_hit(escape,B.J)
	escape.step(0,B.O|B.L)
	check(escape.fighters[1].power<100 and escape.fighters[1].combo==0 and escape.fighters[1].invul>0,"breakout ends attacking string")
	advance(escape,30)
	check(not escape.fighters[1].used and not escape.fighters[1].stun,"next combo can burst again")
	var no_energy=fight(0,4)
	no_energy.fighters[0].power=99
	no_energy.step(B.I,0)
	check(no_energy.fighters[0].act==-1 and no_energy.fighters[0].power==99,"deny unaffordable move")
	for count in 3:
		var s=fight(0,4)
		s.fighters[0].power=300
		s.fighters[0].ring=1000
		if count==1: at_hit(s,B.J)
		s.step([B.I,B.HEAVY,B.DOWN|B.I][count],0)
		advance(s,3)
		check(s.fighters[0].power==[200,300,300][count] and s.fighters[0].act==19+count,"super meter cost")
	var dash=fight(0,4)
	at_hit(dash,B.J)
	dash.step(B.L,0)
	advance(dash,3)
	check(dash.fighters[0].dash>0 and dash.fighters[0].act==-1,"dash cancel")
	var dry=fight()
	dry.step(B.J,0)
	dry.fighters[1].x=1680
	advance(dry,8)
	dry.step(B.L,0)
	check(dry.fighters[0].dash==0 and dry.fighters[0].act==0,"whiff cannot cancel")
	print("Frame timing, parry, guard, escape, resources and cancellation tested.")

func movement_checks()->void:
	for side in 2:
		var s=fight()
		var f=s.fighters[0]
		f.x=Sim.LEDGES[side].get_center().x
		s.step(B.K,0)
		advance(s,42)
		check(f.ground and f.y==Sim.LEDGES[side].position.y,"reach platform "+str(side))
		s.step(B.DOWN|B.K,0)
		advance(s,26)
		check(f.ground and f.y==Sim.FLOOR,"drop through platform")
	var s=fight()
	var f=s.fighters[0]
	s.step(B.K,0)
	advance(s,7)
	s.step(B.K,0)
	check(f.air==0 and f.vy< -20,"second jump")
	advance(s,5)
	var vy:int=f.vy
	s.step(B.K,0)
	check(f.vy>vy,"reject third jump")
	s.step(B.L,0)
	check(f.dash and not f.airdash,"airdash consumed")
	advance(s,11)
	s.step(B.DOWN,0)
	check(f.vy>=21,"fast fall")
	advance(s,27)
	check(f.airdash and f.air==1,"jump and dash restored")
	var floating=fight(0,1,250,1730)
	floating.step(B.K|B.RIGHT,0)
	for t in 120:
		floating.step(B.J if t%7==0 else 0,0)
	check(floating.fighters[0].ground,"air jab cannot hover indefinitely")
	var wall=fight(0,4,Sim.MAX_X-179,Sim.MAX_X)
	at_hit(wall,B.I)
	wall.step(0,0)
	check(wall.fighters[1].bounces==1 and wall.fighters[1].vx<0,"one wall bounce")
	advance(wall,10)
	check(wall.fighters[1].bounces==1,"no repeat bounce")
	var tech=fight(0,4)
	tech.fighters[0].y=Sim.FLOOR-9
	tech.fighters[0].vy=33
	tech.fighters[0].ground=false
	tech.fighters[0].stun=9
	tech.step(0,0)
	check(tech.fighters[0].down>0,"landing knockdown")
	tech.step(B.K,0)
	check(tech.fighters[0].down==0 and tech.fighters[0].invul>0,"tech")
	var collide=fight(0,1,121,1458)
	for tick in 180:
		collide.step(B.RIGHT,B.LEFT)
		check(collide.fighters[1].x-collide.fighters[0].x>=123,"walk pushboxes stay separated")
	print("Both platforms, jump budget, air dash, crossing, wall and tech tested.")

func facing_checks()->void:
	for hero in 2:
		for side in [-1,1]:
			var hor:=B.LEFT if side<0 else B.RIGHT
			var opposite:=B.RIGHT if side<0 else B.LEFT
			for button in [B.J,B.U]:
				for delay in [0,1,2,3,8]:
					# Target is *behind* the intended walk so enemy-facing
					# logic cannot accidentally pass a direction check.
					var s=fight(hero,4 if hero==0 else 0,960,960-side*520)
					var f=s.fighters[0]
					s.step(0,0)
					check(f.dir==-side,"initial stance toward opponent")
					advance(s,delay,hor)
					if delay>0:
						check(f.dir==side and f.walk==side and signi(f.vx)==side,"walk turns immediately")
					s.step(hor|button,0)
					var facing:int=side
					var move_index: int=6 if button==B.J else 16
					check(f.act==move_index and f.dir==facing,"immediate directional attack regardless of delay")
					check(signi(f.vx)==side,"forward displacement")
					var move=packs[hero].moves[move_index]
					advance(s,move.start,opposite)
					var strike:Rect2i=s.hitbox(f)
					check(f.dir==facing and strike.has_point(Vector2i(f.x+facing*120,f.y-115)),"locked facing matches active side")
					check(not strike.has_point(Vector2i(f.x-facing*120,f.y-115)),"no reverse hitbox")
					advance(s,move.active-1,opposite)
					check(f.dir==facing,"opposite input during active frames cannot flip move")
					check(s.score[0].hits==0,"attack away from foe must whiff")
				for lead in [0,2,20]:
					var s=fight(hero,4 if hero==0 else 0,960,960-side*520)
					s.step(0,0)
					advance(s,lead,B.O)
					s.step(B.O|hor|button,0)
					var f=s.fighters[0]
					var rear:=7 if button==B.J else 17
					check(f.act==rear and f.dir==-side and signi(f.vx)==side,"guard chord preserves retreat")
					advance(s,packs[hero].moves[rear].start,hor)
					check(s.hitbox(f).has_point(Vector2i(f.x-side*100,f.y-115)) and f.dir==-side,"retreat hitbox and facing")
				var cancel=fight(hero,4 if hero==0 else 0,960,960-side*520)
				cancel.step(opposite|B.L,0)
				cancel.step(hor|button,0)
				var body=cancel.fighters[0]
				check(not body.dash and not body.invul and body.dir==side and signi(body.vx)==side,"first tick reversal cancels dash")
				for neutral in [0,1,12,60]:
					var s=fight(hero,4 if hero==0 else 0,960,960-side*420)
					advance(s,6,hor)
					advance(s,neutral)
					var f=s.fighters[0]
					check(f.dir==side,"released facing persists")
					s.step(button,0)
					var move_index:=0 if button==B.J else 13
					check(f.act==move_index and f.dir==side,"released direction gives neutral move on walked side")
					advance(s,packs[hero].moves[move_index].start)
					check(s.hitbox(f).has_point(Vector2i(f.x+side*100,f.y-115)) and not s.score[0].hits,"neutral hitbox matches direction")
			var dash=fight(hero,4 if hero==0 else 0,960,960-side*415)
			dash.step(hor|B.L,0)
			check(dash.fighters[0].dir==side and signi(dash.fighters[0].vx)==side,"dash direction")
			advance(dash,16)
			dash.step(B.J,0)
			check(dash.fighters[0].dir==side and signi(dash.fighters[0].vx)==side,"dash ends without enemy snap")
			var confirm=fight(hero,4 if hero==0 else 0,960,960-side*415)
			advance(confirm,6,hor)
			var a=confirm.fighters[0]
			confirm.step(B.J,0)
			# A target entering the active side after launch should be struck.
			confirm.fighters[1].x=a.x+side*182
			advance(confirm,packs[hero].moves[0].start,opposite)
			check(confirm.score[0].hits==1 and signi(confirm.fighters[1].vx)==side,"actual hit and knockback face the same way")
			advance(confirm,confirm.freeze)
			check(at_hit(confirm,B.J)==1 and a.dir==side and confirm.score[0].best==2,"facing survives chain")
			var run=fight(hero,4 if hero==0 else 0,960,960+side*160)
			run.step(hor|B.L,0)
			advance(run,10)
			check(run.fighters[0].dir==side and run.fighters[1].dir==side,"dash-through turns idle opponent only")
			var during=fight(hero,4 if hero==0 else 0,960,960+side*160)
			during.step(B.J,0)
			during.fighters[1].x=960-side*210
			advance(during,8)
			check(during.fighters[0].dir==side and during.score[0].hits==0,"cross-up during attack cannot flip attacker")
			advance(during,24)
			check(during.fighters[0].dir==-side,"turn to crossed opponent after recovery")
	var local=Session.new(packs,0,1,false)
	for i in 2: local.submit(B.O,B.O)
	var branch=local.sim.snapshot()
	local.submit(B.LEFT|B.J|B.O,B.RIGHT|B.U|B.O)
	check(local.sim.fighters[0].act==7 and local.sim.fighters[1].act==17,"local two-sided rear chord")
	var expected=local.sim.snapshot()
	local.sim.restore(branch)
	local.sim.step(B.LEFT|B.J|B.O,B.RIGHT|B.U|B.O)
	check(local.sim.snapshot()==expected,"replay restores held guard")
	local.sim.restore(branch)
	local.sim.step(B.LEFT|B.J,B.RIGHT|B.U)
	check(local.sim.fighters[0].act==6 and local.sim.fighters[1].act==16,"same-frame turn commits both directions")
	local.correct(1,Vector2i.ZERO)
	local.correct(1,Vector2i(B.O,B.O))
	check(local.sim.snapshot()==expected,"rollback recalculates facing and turn history")
	var riposte=fight()
	riposte.fighters[0].window=10
	riposte.step(B.RIGHT|B.O|B.U,0)
	check(riposte.fighters[0].act==22,"parry forward U precedes guard attack")
	print("Facing: both slots, attack lock, relative chords, hit side, dash, crossing and snapshot tested.")

func dance_checks()->void:
	var finish:=B.DOWN|B.I
	var start:int=packs[1].moves[21].start
	var cues:=[0,14,26,42,55,72]
	var lethal:=roundi(145*3.25*100/82)
	for hp in [950,lethal,89,1]:
		var s=fight(1,0)
		var a=s.fighters[0]
		var d=s.fighters[1]
		a.power=300
		a.ring=1000
		d.hp=hp
		s.step(finish,0)
		advance(s,start-1)
		check(s.dance.is_empty() and d.hp==hp,"no dance before hit")
		s.step(0,0)
		var clock:int=s.left
		var frozen:Array=[a.x,a.y,d.x,d.y,d.vx,d.vy,a.age,d.stun,a.power,d.power,a.held,d.held,a.ttl,d.ttl,s.freeze]
		var total:=mini(lethal,hp)
		var amounts:=[]
		var payout:=0
		var branch:Dictionary
		var expected:Dictionary
		for tick in 86:
			if tick>0: s.step(B.RIGHT|B.J,B.L|B.O)
			if s.dance.is_empty():
				check(false,"dance timeline unexpectedly empty")
				return
			check(s.dance.tick==tick and s.dance.who==0 and s.dance.victim==1,"dance cursor")
			check(frozen==[a.x,a.y,d.x,d.y,d.vx,d.vy,a.age,d.stun,a.power,d.power,a.held,d.held,a.ttl,d.ttl,s.freeze] and s.left==clock and s.result==-1,"motion, meter, input and clock locked")
			if tick in cues:
				var contact:Dictionary={}
				var cut_in:=false
				for e in s.events:
					if e.type==("hit" if tick==0 else "flurry"): contact=e
					if e.type=="finish": cut_in=true
				check(not contact.is_empty() and contact.who==1 and cut_in==(tick==0),"one cut-in with six impact events")
				amounts.append(contact.n)
				payout+=contact.n
				check(s.dance.index==cues.find(tick) and payout==total*amounts.size()/6,"actual cumulative split")
			else:
				check(s.events.is_empty(),"no extra strike")
			check(d.hp==hp-payout and s.score[0].damage==payout and s.score[1].taken==payout and d.combo_dmg==payout,"live HP and damage bookkeeping")
			if tick<72: check(d.hp>0,"last hit carries lethal damage")
			if tick==32: branch=s.snapshot()
			if tick==79: expected=s.snapshot()
		check(amounts.size()==6 and payout==total and s.score[0].casts==1 and s.score[0].hits==1 and s.score[0].peak==total,"single accuracy credit and no overkill")
		s.step(0,0)
		check(s.dance.is_empty() and s.freeze==15 and s.left==clock,"original hitstop resumes after tick 85")
		if hp<=lethal:
			check(s.result==0,"deferred KO")
		else:
			advance(s,16)
			check(d.x>frozen[2] and d.y<frozen[3] and s.result==-1,"knockback after cut-in")
		s.restore(branch)
		advance(s,47)
		check(s.snapshot()==expected and branch.dance.tick==32,"snapshot restores the remaining cuts independently")
	var reduced=fight(1,0)
	reduced.fighters[0].power=300
	reduced.fighters[0].ring=1000
	at_hit(reduced,B.J)
	at_hit(reduced,finish)
	check(reduced.score[0].damage==roundi(145*0.32*100/82)+roundi(145*3.25*92/82) and reduced.score[0].hits==2,"scale once before split")
	var whiff=fight(1,0,150,1750)
	whiff.fighters[0].power=300
	whiff.fighters[0].ring=1000
	whiff.step(finish,0)
	advance(whiff,42)
	check(whiff.dance.is_empty() and whiff.score[0].hits==0 and whiff.fighters[1].hp==2500,"out of range")
	var guarded=fight(1,0)
	guarded.fighters[0].power=300
	guarded.fighters[0].ring=1000
	guarded.step(finish,B.O)
	advance(guarded,start,0,B.O)
	check(guarded.dance.is_empty() and guarded.fighters[1].hp<2500 and guarded.fighters[1].guard<100,"block prevents dance")
	var counter=fight(1,0)
	counter.fighters[0].power=300
	counter.fighters[0].ring=1000
	counter.step(finish,0)
	advance(counter,start-1)
	counter.step(0,B.O)
	check(counter.dance.is_empty() and counter.score[1].parry==1,"parry prevents dance")
	var duel=fight(1,1)
	for f in duel.fighters:
		f.power=300
		f.ring=1000
		f.hp=217
		f.eye_cd=240
	duel.step(finish,finish)
	advance(duel,start+86)
	check(duel.result==2 and duel.score[0].damage==217 and duel.score[1].damage==217,"simultaneous lethal exchanges")
	var session=Session.new(packs,0,1,true)
	session.submit(0,finish)
	for i in 120: session.submit(0,0)
	var baseline=session.sim.snapshot()
	check(session.snapshots[60].dance.who==1 and session.snapshots[60].dance.tick==43,"seat two replay checkpoint during dance")
	session.correct(64,Vector2i(B.L|B.O,B.J))
	check(session.sim.snapshot()==baseline and session.sim.events.is_empty(),"rollback during dance ignores inputs without duplicate damage")
	print("Flurry: six live damage cues, hit confirmation, resources, block, counter, KO, snapshot and rollback tested.")

func roster_checks()->void:
	var fixture:Dictionary=Registry.PACKS[0].duplicate(true)
	fixture.id="third_test"
	fixture.overrides={0:{"ratio":0.42}}
	var trio:=Registry.build(Registry.PACKS+[fixture])
	var demo=OrdinaryHitSim.new(trio,trio.size()-1,4)
	demo.fighters[0].x=1150
	at_hit(demo,B.J)
	check(trio.size()==Registry.PACKS.size()+1 and demo.score[0].damage==82 and trio[0].moves[0].ratio!=0.42,"third pack override independent")
	var ammo=fight(1,0)
	at_hit(ammo,B.U)
	check(ammo.fighters[0].ammo==5,"spend round")
	advance(ammo,36)
	ammo.fighters[0].ammo=0
	ammo.step(B.U,0)
	check(ammo.fighters[0].act==23 and ammo.fighters[0].ammo==0,"empty gun switches to melee")
	advance(ammo,34)
	ammo.step(B.SPEC,0)
	advance(ammo,32)
	check(ammo.fighters[0].ammo==6,"reload to maximum")
	var fire=fight(1,0)
	at_hit(fire,B.DOWN|B.U)
	var hp:int=fire.fighters[1].hp
	advance(fire,54)
	check(fire.fighters[1].hp==hp-roundi(145*0.58*100/82) and fire.fighters[1].fuse==0,"fuse explodes exactly once")
	var warp=fight(0,4,Sim.MAX_X-175,Sim.MAX_X)
	at_hit(warp,B.U)
	warp.step(B.SPEC,0)
	check(warp.fighters[0].x>warp.fighters[1].x and warp.fighters[0].x<=Sim.MAX_X and warp.fighters[0].mark==0,"mark consumed near wall")
	for variant in packs.size()+1:
		var dragon:bool=variant==packs.size()
		var seat:int=5 if dragon else variant
		var seen:={}
		var active:Array=(packs[seat].dragon if dragon else packs[seat]).visible_moves
		for id in active:
			var test=fight(seat,4 if seat==0 else 0)
			test.fighters[0].dragon=dragon
			test.fighters[0].power=300
			test.fighters[0].ring=1000
			if id in [8,9,10,11,18]:
				test.step(B.K,0)
				if id==18:
					test.fighters[1].y-=144
					test.fighters[1].ground=false
			if id in [1,2,3,9,10]:
				for prev in (id-8 if id>=9 else id):
					at_hit(test,B.J)
			if id==20: at_hit(test,B.J)
			if seat==6 and id in [13,21]:
				test.fighters[0].beads=3
				test.step(B.U if id==13 else B.DOWN|B.I,0)
				advance(test,packs[seat].moves[id].start+(Sim.Oracle.INTRO if id==21 else 0))
				check(test.fighters[1].invert==180 if id==13 else test.fighters[0].realm==270,"oracle control move %d"%id)
				seen[id]=true
				continue
			if id==13 and seat==5 and not dragon:
				test.step(B.U,0)
				advance(test,12)
				check(not test.allies[0].is_empty(),"summoner calls ally")
				seen[id]=true
				continue
			if id==21 and seat==4: test.fighters[0].form_ticks=1200
			if id==22:
				test.fighters[0].window=12
			var masks=[B.J,B.J,B.J,B.J,B.UP|B.J,B.DOWN|B.J,B.RIGHT|B.J,B.O|B.LEFT|B.J,B.J,B.J,B.J,B.DOWN|B.J,
				B.J|B.U,B.U,B.UP|B.U,B.DOWN|B.U,B.RIGHT|B.U,B.O|B.LEFT|B.U,B.U,B.I,B.UP|B.I,B.DOWN|B.I,B.RIGHT|B.U,B.O|B.U]
			var connected:=at_hit(test,masks[id])
			seen[connected]=true
			check(connected==id,"move %d of fighter %d got %d"%[id,seat,connected])
		check(seen.size()==active.size(),"all visible commands reachable")
	print("Move sets, third pack registration, mark, reload and detonation tested.")

func replay_checks()->void:
	var provider=Session.new(packs,0,1,true)
	var left=Brain.new(0,2,913)
	var right=Brain.new(1,1,987)
	provider.providers=[left.sample,right.sample]
	for tick in 1380: provider.advance()
	var expected=provider.sim.snapshot()
	check(provider.snapshots.size()<=10,"bounded rollback snapshots")
	var repaired=Session.new(packs,0,1,true)
	for tick in provider.inputs.size():
		var pair:Vector2i=provider.inputs[tick]
		repaired.submit(pair.x if tick!=1282 else B.DOWN,pair.y)
	repaired.correct(1282,provider.inputs[1282])
	check(repaired.sim.snapshot()==expected and repaired.sim.events.is_empty(),"rollback latest corrected input")
	repaired.correct(1,Vector2i(B.J,0))
	check(repaired.sim.snapshot()!=expected,"correction changes sim history")
	repaired.correct(1,provider.inputs[1])
	check(repaired.sim.snapshot()==expected,"recover from base when old checkpoint was evicted")
	check(repaired.snapshots.size()<=10,"restore does not retain obsolete snapshots")
	var snap:Dictionary=provider.snapshots[1320]
	var anchor:Dictionary=snap.duplicate(true)
	for hz in [30,60,120,144]:
		var sim=Sim.new(packs,0,1,true)
		var acc:=0
		var i:=0
		while i<provider.inputs.size():
			acc+=60
			while acc>=hz and i<provider.inputs.size():
				sim.step(provider.inputs[i].x,provider.inputs[i].y)
				acc-=hz
				i+=1
		check(sim.snapshot()==expected,"input replay under "+str(hz)+"Hz tick batching")
		if hz==60:
			sim.restore(snap)
			for tick in range(1320,1380):
				sim.step(provider.inputs[tick].x,provider.inputs[tick].y)
			check(sim.snapshot()==expected and snap==anchor,"snapshot restores independently")
	print("Replay, old and recent input corrections, independent snapshots and 30/60/120/144 Hz batching tested.")

func scoring_checks()->void:
	var blank=Sim.blank()
	var score=Sim.breakdown(blank)
	check(score[0]==0 and score[3]=="D","empty record")
	var record=Sim.blank()
	for k in ["chain","aerial","parry","resource","damage"]: record[k]=99999
	check(Sim.breakdown(record)==[6000,4000,10000,"SSS"],"maximum score and caps")
	var grades:={0:"D",4000:"C",6000:"B",7000:"A",8000:"S",9000:"SS",9500:"SSS",10000:"SSS"}
	for grade in grades:
		var s=Sim.blank()
		s.taken=1800 if grade<=9400 else 3*(10000-grade)
		s.damage=mini(2000,grade/3)
		var remain:int=grade-s.damage*3
		s.chain=mini(1200,remain)
		s.aerial=clampi(remain-1200,0,800)
		s.parry=clampi((remain-2000)/200,0,5)
		s.resource=clampi(remain-3000,0,400)
		check(Sim.breakdown(s)[2]==grade and Sim.breakdown(s)[3]==grades[grade],"score and grade "+str(grade))
	var timer=fight()
	advance(timer,Sim.CLOCK-1)
	check(timer.left==1 and timer.result==-1,"timer not early")
	timer.step(0,0)
	check(timer.result==2 and timer.frame==99*60,"timer tie")
	var other=fight()
	other.fighters[0].hp-=1
	other.left=1
	other.step(0,0)
	check(other.result==1,"timeout decided by health")
	var ko=fight(0,4)
	ko.fighters[1].hp=12
	ko.step(B.J,0)
	advance(ko,10)
	check(ko.result==0 and ko.fighters[1].hp==0 and ko.score[0].damage==12,"overkill clipped")
	var final=ko.snapshot()
	ko.step(B.U,B.K)
	check(ko.snapshot()==final and not ko.events,"ended simulation immutable")
	var draw=fight(0,4)
	for f in draw.fighters: f.hp=1
	draw.step(B.J,B.J)
	advance(draw,8)
	check(draw.result==2,"double knock-out")
	var train=fight(1,0,819,987,true)
	for i in 8:
		train.step(B.U,0)
		advance(train,65)
	check(train.result==-1 and train.left==Sim.CLOCK and train.fighters[1].hp==2500 and train.fighters[0].ammo==6 and train.fighters[0].power==300,"infinite practice")
	check(train.score[0].chain<train.score[0].hits*85,"repeated hits yield diminishing points")
	var limit=fight(0,4)
	var target=limit.fighters[1]
	for i in Sim.MAX_STRING:
		limit.strike(limit.fighters[0],target,0)
	check(target.invul>target.stun and target.combo==Sim.MAX_STRING,"forced break at combo bound")
	print("Health caps, grades, timeout, damage score and training tested.")

func intelligence_checks()->void:
	for level in Brain.REACTION.size():
		var ai=Brain.new(1,level,111)
		var twin=Brain.new(1,level,111)
		var s=fight()
		var other=fight()
		for t in 100:
			other.fighters[0].held=B.J|B.DOWN
			other.fighters[0].buffer=B.O
			var key:int=ai.sample(s)
			var expected:int=twin.sample(other)
			check(key==expected,"hidden opposing inputs never read")
			if t<Brain.REACTION[level][0]:
				check(key==0,"reaction lower bound")
			check(ai.delay>=Brain.REACTION[level][0] and ai.delay<=Brain.REACTION[level][1],"delay range")
		var training=Sim.new(packs,1,0,true)
		var bot=Brain.new(0,level,99)
		var defender=Brain.new(1,level,35)
		for t in 650:
			training.step(bot.sample(training),defender.sample(training))
		check(training.score[0].damage+training.score[1].damage>0,"bots can fight")
		var bot_state=bot.snapshot()
		var defender_state=defender.snapshot()
		var saved=training.snapshot()
		for t in 240: training.step(bot.sample(training),defender.sample(training))
		var result=training.snapshot()
		training.restore(saved)
		bot.restore(bot_state)
		defender.restore(defender_state)
		for t in 240: training.step(bot.sample(training),defender.sample(training))
		check(training.snapshot()==result,"AI snapshot restores private RNG and delayed memory")
	print("Three decision delays, bounded strategy, public view and deterministic seeds tested.")

func full_match_checks()->void:
	for kind in [Match.SOLO,Match.LOCAL]:
		for tier in Match.TIERS.size():
			var series=Match.new(packs,[tier%2,1-tier%2],tier,kind)
			series.seed_base=51+tier
			series.brain=Brain.new(1,tier,series.seed_base+1)
			var one=Brain.new(0,1,55+tier)
			var two=Brain.new(1,tier,1071)
			while not series.done and series.serial<50000:
				series.step(one.sample(series.sim),two.sample(series.sim))
			check(series.done and 2 in series.wins,"best of three decided")
			check(series.archive.size()==series.round_no,"record all rounds")
			var replay=Match.new(packs,series.ids,tier,Match.REPLAY,series.archive)
			while not replay.done and replay.serial<50000:
				replay.step(B.J,B.J|B.K)
			check(replay.done and replay.wins==series.wins and replay.stats==series.stats,"match result replay")
			check(replay.sim.snapshot()==series.sim.snapshot(),"last round replay state")
	var lab=Match.new(packs,[4,0],1,Match.LAB)
	lab.training_key(KEY_F4)
	for tick in 45: lab.step(B.U if tick==0 else 0,0)
	lab.training_key(KEY_F4)
	check(not lab.recording and lab.tape.size()==45 and lab.dummy==5,"record opponent command tape")
	lab.training_key(KEY_F3)
	lab.training_key(KEY_F5)
	for tick in 45: lab.step(0,0)
	check(lab.sim.score[1].hits==1,"replayed dummy action")
	lab.training_key(KEY_F6)
	var snap=lab.sim.snapshot()
	lab.step(B.K,B.J)
	check(lab.sim.snapshot()==snap,"frame pause")
	lab.step(B.K,0,true)
	check(lab.sim.frame==snap.frame+1,"single step")
	lab.training_key(KEY_F2)
	check(lab.box_view,"box display flag")
	lab.training_key(KEY_F3)
	check(lab.sim.frame==0 and lab.history.size()==0,"lab resets")
	print("Four tiers x two modes, best-of-three archives, replay, lab recording and stepping tested.")

func continuous_soak()->void:
	var sim=Sim.new(packs,0,1,true)
	var alpha=Brain.new(0,2,712)
	var beta=Brain.new(1,2,1313)
	var last_damage:=0
	var max_combo:=0
	for tick in 108000:
		sim.step(alpha.sample(sim),beta.sample(sim))
		if tick%3600==3599:
			var sum:int=sim.score[0].damage+sim.score[1].damage
			check(sum>last_damage and sim.result==-1,"continuous practice progressing")
			last_damage=sum
		for f in sim.fighters:
			max_combo=maxi(max_combo,f.combo)
			if f.x<Sim.MIN_X or f.x>Sim.MAX_X or f.y<Sim.Stage.CEILING or f.y>Sim.FLOOR or f.hp<0 or f.hp>packs[f.id].stats.hp or f.guard<0 or f.guard>100 or f.power!=300 or f.ammo!=packs[f.id].ammo:
				check(false,"out of range state at tick "+str(tick))
				return
	check(max_combo<=Sim.MAX_STRING,"anti-infinite cap")
	check(alpha.memory.size()==37 and beta.memory.size()==37,"bounded opponent memory")
	print("Continuous lab frames=",sim.frame," equivalent minutes=30 max combo=",max_combo," cumulative damage=",last_damage)
