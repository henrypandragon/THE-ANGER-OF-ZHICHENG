extends RefCounted
const B=preload("res://combat/buttons.gd")
const Sim=preload("res://combat/simulation.gd")
const REACTION=[[24,36],[14,22],[8,14],[4,7]]
var seat:int
var level:int
var seed_value:int
var memory:Array=[]
var hold:=0
var mask:=0
var delay:=0
var climbing:=false
var landing_x:=0

func _init(slot:=1,tier:=1,start:=71):
	seat=slot
	level=clampi(tier,0,REACTION.size()-1)
	seed_value=maxi(1,posmod(start,2147483647))
	delay=roll_delay()

func roll(n:int)->int:
	seed_value=(seed_value*48271)%2147483647
	return seed_value%n

func roll_delay()->int:
	var range_ticks=REACTION[level]
	return range_ticks[0]+roll(range_ticks[1]-range_ticks[0]+1)

# Replays consume logged masks. Save this companion state only to branch from a
# snapshot and let the same bot generate future inputs instead of replaying them.
func snapshot()->Dictionary:
	return {"seat":seat,"level":level,"seed_value":seed_value,"memory":memory.duplicate(true),
		"hold":hold,"mask":mask,"delay":delay,"climbing":climbing,"landing_x":landing_x}

func restore(state:Dictionary)->void:
	seat=state.seat
	level=state.level
	seed_value=state.seed_value
	memory=state.memory.duplicate(true)
	hold=state.hold
	mask=state.mask
	delay=state.delay
	climbing=state.get("climbing",false)
	landing_x=state.get("landing_x",0)

func sample(sim)->int:
	var f=sim.fighters[seat]
	var foe=sim.target(f)
	# Perception stores only past visible state. No held buttons or command buffers.
	var threat:=""
	for shot in sim.projectiles:
		if shot.who!=seat and (f.x-shot.x)*shot.dir>0 and absi(f.y-110-shot.y)<142:
			threat=shot.kind
			break
	if foe.act==21 and foe.barrage: threat="barrage"
	var until_impact:=999
	var kind:=""
	if level>=2 and foe.act>=0:
		var move=sim.move_of(foe)
		until_impact=move.start-foe.age
		kind=move.kind
	memory.append([foe.x,foe.y,foe.act,foe.defend,foe.repeat,foe.stun,foe.hp,foe.vy,
		foe.seal,foe.immune_seal,threat,foe.form_ticks,until_impact,kind,sim.stats(foe).hp])
	if memory.size()>37: memory.pop_front()
	if memory.size()<=delay: return 0
	var view=memory[memory.size()-delay-1]
	if sim.freeze>0 or sim.presenting() or not sim.dance.is_empty(): return mask
	if hold>0:
		hold-=1
		return mask
	var old:=mask
	var answer:=choose(f,view,sim.profile(f))
	if f.bound and level in [1,2] and f.power>=100 and f.stun<120-delay and roll(100)<10*level:
		answer=B.O|B.L
	if (f.burst_cd or Sim.Oracle.trapped(sim,f)) and answer==(B.O|B.L): answer=0
	if not (f.stun or f.down or f.lock or f.dash) and f.act<0:
		var gap:=absi(f.x-view[0])
		if f.ring>=1000 and gap<275 and absi(f.y-view[1])<135 and (level>=2 or roll(100)<34): answer=B.DOWN|B.I
		elif f.id==5 and not f.dragon and f.power==300 and f.ground and sim.allies[seat].is_empty() and gap>300: answer=B.U
		elif f.id==5 and f.dragon and gap>370 and not f.wrath_cd and not f.chase: answer=B.U
	if f.id==5 and answer&B.U and not answer&B.J and not f.window:
		if (f.dragon and f.wrath_cd) or (not f.dragon and (f.power<300 or not sim.allies[seat].is_empty())):
			answer=(B.J if absi(f.x-view[0])<210 else (B.RIGHT if view[0]>f.x else B.LEFT))
	if f.id==5 and answer&B.I and not answer&(B.DOWN|B.UP):
		if f.summon_cd or (not f.dragon and (not f.ground or not Sim.Twins.in_range(f,view[0],view[1]))):
			answer=B.J if absi(f.x-view[0])<175 else (B.RIGHT if view[0]>f.x else B.LEFT)
	if f.id==6 and not (f.stun or f.lock or f.down or f.dash):
		var dx:int=view[0]-f.x
		var walk:int=B.RIGHT if dx>0 else B.LEFT
		if f.chase and f.beads and (f.act==19 or f.act<0):
			var orb:Dictionary=sim.Oracle.orb(sim,f)
			if orb and absi(orb.x-view[0])<230: answer=B.J
		elif f.act<0 and not f.spec_cd and (f.beads<3 or f.hp<2200): answer=B.SPEC
		elif f.act<0 and f.ring>=1000 and not f.realm: answer=B.DOWN|B.I
		elif f.act<0 and f.beads>=3 and not f.invert_cd and absi(dx)>300: answer=B.U
		elif f.act<0 and f.beads>=2 and f.power>=100 and absi(dx)>340 and absi(view[1]-f.y)<115: answer=B.I
		elif (answer&B.U and not answer&B.J and (f.invert_cd or f.beads<3)) or (answer==B.I and not f.beads):
			answer=B.J if absi(dx)<195 else walk
	# Guarantee a release frame between repeated attack inputs.
	if answer&old&(B.ATTACK|B.K|B.L|B.SPEC):
		hold=0
		mask=0
	else: mask=answer
	return mask

func choose(f:Dictionary,v:Array,p:Dictionary)->int:
	var dx:int=v[0]-f.x
	var dist:=absi(dx)
	var above:int=f.y-v[1]
	if level>=2 and v[7]>0:
		# Extrapolate a falling opponent using only the last observed trajectory.
		above=f.y-mini(Sim.FLOOR,v[1]+v[7]*delay)
	var toward:=B.RIGHT if dx>=0 else B.LEFT
	var back:=B.LEFT if dx>=0 else B.RIGHT
	hold=[8,5,3,2][level]
	if f.ground or f.stun or f.down: climbing=false
	if level>=2 and not (f.lock or f.down or f.dash or climbing) and (level==3 or roll(100)<68):
		var decision:=master(f,v,p,toward,dist,above)
		if decision>=0: return decision
	if f.chase and p.trait=="guoshi" and not f.stun and not f.down and (f.act==19 or f.act<0): return B.J
	if f.down: return B.K|back if level else 0
	if f.stun:
		if f.seal and level and f.power>=100 and f.seal<=150-delay and roll(100)<level*20: return B.O|B.L
		if level and f.power>=100 and f.combo>=(4 if level==1 else 3) and roll(100)<level*24: return B.O|B.L
		if level and f.stun<=5 and dist<320 and roll(100)<level*32:
			hold=11
			return B.O
		return 0
	if climbing and f.act<0:
		hold=1
		if absi(landing_x-f.x)<15: return 0
		return B.LEFT if landing_x<f.x else B.RIGHT
	if f.ground and f.act<0 and not (f.dash or f.lock) and above>=Sim.Stage.STEP-18 and f.y>Sim.Stage.TOP:
		if dist>580: return toward|(B.L if level and not f.delay else 0)
		landing_x=Sim.Stage.next_landing(f.x,f.y,v[0])
		var dx_land:int=landing_x-f.x
		var run:=B.RIGHT if dx_land>0 else B.LEFT
		hold=2
		if absi(dx_land)>180: return run
		climbing=true
		return B.K|(run if absi(dx_land)>20 else 0)
	# After retreating, take a genuine forward step before attempting an
	# attack. Use only the opponent's delayed position, just like pursuit.
	if f.act<0 and dx and f.dir!=signi(dx) and not (f.dash or f.lock):
		hold=Sim.WALK_COMMIT-1
		return toward
	if f.chase and level and (f.act==19 or (f.act<0 and dist<530)): return B.J
	if f.window: return toward|B.U
	if f.act>=0:
		if not f.connected or f.blocked or f.act in [19,20,21]: return 0
		if level==0: return B.J if f.act==0 and roll(2)==0 else 0
		hold=2
		var reserve:=100 if level>=2 and v[6]*5>v[14] and f.hp*8>p.stats.hp else 0
		var budget:int=f.power-reserve
		if f.ring==1000 and f.act in [1,2,6,16,22]: return B.DOWN|B.I
		if p.trait=="guoshi" and not f.dragon:
			budget=0 if f.summon_cd or f.hp*2<p.stats.hp else mini(budget,100)
		if f.mark and f.act==13: return B.SPEC
		if p.trait=="roar" and f.act==1: return B.J
		if p.trait=="shengjun" and (v[8] or v[9]) and budget<300: budget=0
		if f.act in [2,14,16,22] and budget<100: return B.UP|B.I
		if budget>=100 and (f.act in [2,16,22,14] or (level>=2 and f.act==1)):
			return B.I
		if p.trait=="roar" and f.act==6: return B.DOWN|B.U
		if p.trait=="roar" and f.act==15 and dist<300: return B.U
		if f.act==4: return B.K
		if f.act==2 and level>=2 and (not p.ammo or f.ammo>0): return B.U|toward
		if f.act==1 and level>=2 and f.ground and roll(100)<50: return B.J
		if f.act==9: return B.DOWN|B.J
		return B.J
	delay=roll_delay()
	var r:=roll(100)
	if level and v[10] and r<level*39:
		hold=6
		if v[10]=="barrage": return B.K|toward if f.ground or f.air else B.L|toward
		return B.O if r<45 else B.K|toward
	if v[2]>=0 and dist<355 and r<[13,48,78,82][level] and v[2]!=12:
		hold=[9,13,11,7][level]
		return B.O
	if level>=2 and v[2]==12 and dist<320 and f.delay==0:
		return B.L|back
	if p.trait=="guoshi":
		if f.dragon and f.ring==1000 and dist<510 and absi(above)<130: return B.DOWN|B.I
		if f.power>=100 and r<[24,45,75,88][level]:
			if f.ground and not f.dragon and not f.summon_cd and f.hp*2>p.stats.hp: return B.I
			if f.dragon and not f.summon_cd and dist>380 and f.power<260: return B.I
		if not f.spec_cd and dist>360 and dist<690 and r<38: return B.SPEC
	if p.trait=="shengjun" and absi(above)<114 and not f.lock:
		if f.ring==1000 and dist<=895 and (v[8] or r<45): return B.DOWN|B.I
		if v[8]:
			if dist>248: return toward|(B.L if not f.delay and dist>380 else 0)
			return B.J
		if f.power>=100 and not v[9] and dist<775 and r<[32,57,79,92][level]: return B.I
		if dist>418:
			if f.ground and not f.prepared and not f.spec_cd and dist>610 and r<58: return B.SPEC
			if dist<=(1040 if f.prepared else 740) and r<63: return B.U
	if p.trait=="saber" and absi(above)<127:
		if f.ring==1000 and (f.form_ticks or dist>370) and r<[25,47,84,95][level]: return B.DOWN|B.I
		if f.power>=100 and dist>505 and dist<1490 and r<[22,39,64,80][level]: return B.I
		if dist>472 and not f.spec_cd and r<71: return B.SPEC
		if dist>295 and dist<464 and r<59: return B.U
	if p.trait=="roar" and f.ground and not f.lock:
		if dist>540 and not f.roar_cd and r<[25,49,72,85][level]: return B.SPEC
		if above==0 and dist>265 and dist<=Sim.Stage.fire_limit(f.x,f.y,f.dir,780 if f.roar else 600) and r<[24,48,69,85][level]:
			return B.DOWN|B.U
	if f.mark and level>0 and dist>235: return B.SPEC
	if p.ammo>0 and f.ammo==0 and dist>355: return B.SPEC
	if above>155:
		if dist<222 and above<354 and level: return B.K|toward
		if f.ground or (f.air and f.vy>=0): return B.K|toward
		return toward
	if above< -180 and f.ground: return B.DOWN|B.K
	if level and dist<465 and p.ammo and f.ammo==0:
		if dist>272 or f.x<Sim.MIN_X+86 or f.x>Sim.MAX_X-86:
			return B.SPEC
		if not f.delay: return B.L|back
	if dist>p.range+86:
		if level>=2 and v[4]>=2 and dist<650 and r<30:
			return B.K|toward
		if (dist<690 and r<[13,32,49,59][level] and f.ammo>0) or (dist<607 and p.trait=="mark" and r<level*15):
			return B.U
		if dist<515 and r<57: return toward|B.U
		return toward|(B.L if level and r<50 else 0)
	if dist>216: return (B.U if r<62 else B.J)|toward
	if v[3] and r<level*43: return B.J|B.U
	if level==0 and r<33:
		hold=19
		return 0
	if p.trait!="guoshi" and f.power>=100 and r<9+level*4 and (level<2 or f.power>=200 or v[6]*7<v[14]): return B.I
	if level>=2 and v[4]>=2 and r<54:
		hold=14
		return B.O
	if r<26 and not v[5]:
		hold=12
		return B.O
	if r<39: return B.DOWN|B.U
	if r<47 and f.delay==0: return B.L|back
	if r<55: return B.J
	if r<64: return B.U|toward
	return B.J

# Only use delayed observations. A negative answer falls back to the common
# platform movement, command selection and recovery policy.
func master(f:Dictionary,v:Array,p:Dictionary,toward:int,dist:int,above:int)->int:
	var aligned:=absi(above)<142
	var incoming:int=v[12]-delay
	var summon:bool=v[13]=="summon"
	var blade:bool=v[13]=="ink_cut"
	var ready_eye:bool=p.trait=="ammo" and not f.eye_cd
	if f.bound:
		if blade and incoming<=3 and incoming>=0: return B.O
		if f.power>=100 and f.stun<80 and not blade: return B.O|B.L
		hold=0
		return 0
	if f.stun:
		if f.power>=100 and not f.used and (f.seal or f.combo>=3 or (f.combo>=2 and f.hp*3<p.stats.hp)): return B.O|B.L
		return -1
	if f.act>=0:
		if not f.connected: return 0
		if f.chase and f.act==19: return B.J
		if f.blocked or f.act in [19,20,21]: return 0
		if f.act==4: return B.K
		if f.confirm: return 0
		if p.trait=="mark" and f.mark and f.act in [13,16] and dist>265: return B.SPEC
		if f.ring==1000 and dist<316 and f.act in [1,2,6,14,16,22]: return B.DOWN|B.I
		if f.act in [0,1,8,9] and dist<226: return B.J
		if f.act==2 and p.trait=="roar": return B.J
		if f.act in [2,6,16,22] and f.power>=100:
			if p.trait!="guoshi" or f.dragon or (f.ground and not f.summon_cd and f.hp*2>p.stats.hp): return B.I
		return -1
	if f.chase and (p.trait=="guoshi" or dist<529): return B.J
	if f.window and dist<288: return toward|B.U
	if v[10]=="barrage" and f.ground: return B.K|toward
	if summon or blade or (aligned and dist<=355 and v[2]>=0):
		if incoming>=-1 and incoming<=12:
			if v[2]==12 and not f.delay: return B.L|toward
			hold=0
			if incoming>3 and not ready_eye: return 0
			return B.O
	if f.ground and p.trait=="guoshi" and not f.dragon and f.power>=100 and not f.summon_cd and f.hp*2>p.stats.hp:
		if dist>378 or v[5]>20: return B.I
	if not aligned: return -1
	if p.trait=="saber" and f.ring==1000 and not f.form_ticks and dist>365: return B.DOWN|B.I
	if p.trait=="saber" and f.form_ticks and f.ring==1000 and dist<1230: return B.DOWN|B.I
	if v[3] and dist<215: return B.J|B.U
	if f.dir!=B.horizontal(toward): return -1
	if p.trait=="ammo" and f.power>=100 and dist>238 and dist<512 and not v[3]: return B.I
	if p.trait=="mark" and f.mark and dist>270: return B.SPEC
	if dist<=195 and not v[3]: return B.J
	if v[4]>=2 and dist<330 and v[2]<0 and not f.guard_cd and roll(100)<42: return B.O
	if dist>410 and dist<575 and p.trait=="mark": return B.U
	if dist>200 and dist<385 and (v[2]<0 or incoming< -3): return toward|B.U
	return -1
