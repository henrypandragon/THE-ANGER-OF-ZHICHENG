extends RefCounted
const B=preload("res://combat/buttons.gd")
const Sim=preload("res://combat/simulation.gd")
const REACTION=[[24,36],[14,22],[8,14]]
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
	var foe=sim.fighters[1-seat]
	# Perception stores only past visible state. No held buttons or command buffers.
	var threat:=""
	for shot in sim.projectiles:
		if shot.who!=seat and (f.x-shot.x)*shot.dir>0 and absi(f.y-110-shot.y)<142:
			threat=shot.kind
			break
	if foe.act==21 and foe.barrage: threat="barrage"
	memory.append([foe.x,foe.y,foe.act,foe.defend,foe.repeat,foe.stun,foe.hp,foe.vy,
		foe.seal,foe.immune_seal,threat,foe.form_ticks])
	if memory.size()>37: memory.pop_front()
	if memory.size()<=delay: return 0
	var view=memory[memory.size()-delay-1]
	if sim.freeze>0 or not sim.dance.is_empty(): return mask
	if hold>0:
		hold-=1
		return mask
	var old:=mask
	var answer:=choose(f,view,sim.roster[f.id])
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
	if level==2 and v[7]>0:
		# Extrapolate a falling opponent using only the last observed trajectory.
		above=f.y-mini(Sim.FLOOR,v[1]+v[7]*delay)
	var toward:=B.RIGHT if dx>=0 else B.LEFT
	var back:=B.LEFT if dx>=0 else B.RIGHT
	hold=[8,5,3][level]
	if f.ground or f.stun or f.down: climbing=false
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
	if f.window: return toward|B.U
	if f.act>=0:
		if not f.connected or f.blocked or f.act in [19,20,21]: return 0
		if level==0: return B.J if f.act==0 and roll(2)==0 else 0
		hold=2
		var reserve:=100 if level==2 and v[6]>195 and f.hp>130 else 0
		var budget:int=f.power-reserve
		if f.power==300 and p.trait in ["roar","saber","shengjun"]: budget=300
		if f.mark and f.act==13: return B.SPEC
		if p.trait=="roar" and f.act==1: return B.J
		if p.trait=="shengjun" and (v[8] or v[9]) and budget<300: budget=0
		if f.act in [2,14,16,22] and budget<100: return B.UP|B.I
		if budget>=100 and (f.act in [2,16,22,14] or (level==2 and f.act==1)):
			return B.I|(B.DOWN if budget>=300 else 0)
		if p.trait=="roar" and f.act==6: return B.DOWN|B.U
		if p.trait=="roar" and f.act==15 and dist<300: return B.U
		if f.act==4: return B.K
		if f.act==2 and level==2 and (not p.ammo or f.ammo>0): return B.U|toward
		if f.act==1 and level==2 and f.ground and roll(100)<50: return B.UP|B.J
		if f.act==9: return B.DOWN|B.J
		return B.J
	delay=roll_delay()
	var r:=roll(100)
	if level and v[10] and r<level*39:
		hold=6
		if v[10]=="barrage": return B.K|toward if f.ground or f.air else B.L|toward
		return B.O if r<45 else B.K|toward
	if v[2]>=0 and dist<355 and r<[13,48,78][level] and v[2]!=12:
		hold=[9,13,11][level]
		return B.O
	if level==2 and v[2]==12 and dist<320 and f.delay==0:
		return B.L|back
	if p.trait=="shengjun" and absi(above)<114 and not f.lock:
		if f.power==300 and dist<=895 and (v[8] or r<45): return B.DOWN|B.I
		if v[8]:
			if dist>248: return toward|(B.L if not f.delay and dist>380 else 0)
			return B.J
		if f.power>=100 and not v[9] and dist<775 and r<[32,57,79][level]: return B.I
		if dist>418:
			if f.ground and not f.prepared and not f.spec_cd and dist>610 and r<58: return B.SPEC
			if dist<=(1040 if f.prepared else 740) and r<63: return B.U
	if p.trait=="saber" and absi(above)<127:
		if f.power==300 and (f.form_ticks or dist>370) and r<[25,47,84][level]: return B.DOWN|B.I
		if f.power>=100 and dist>505 and dist<1490 and r<[22,39,64][level]: return B.I
		if dist>472 and not f.spec_cd and r<71: return B.SPEC
		if dist>295 and dist<464 and r<59: return B.U
	if p.trait=="roar" and f.ground and not f.lock:
		if dist>540 and not f.roar_cd and r<[25,49,72][level]: return B.SPEC
		if above==0 and dist>265 and dist<=Sim.Stage.fire_limit(f.x,f.y,f.dir,780 if f.roar else 600) and r<[24,48,69][level]:
			return B.DOWN|B.U
	if f.mark and level>0 and dist>235: return B.SPEC
	if p.ammo>0 and f.ammo==0 and dist>355: return B.SPEC
	if above>155:
		if dist<222 and above<354 and level: return B.UP|B.U
		if f.ground or (f.air and f.vy>=0): return B.K|toward
		return toward
	if above< -180 and f.ground: return B.DOWN|B.K
	if level and dist<465 and p.ammo and f.ammo==0:
		if dist>272 or f.x<Sim.MIN_X+86 or f.x>Sim.MAX_X-86:
			return B.SPEC
		if not f.delay: return B.L|back
	if dist>p.range+86:
		if level==2 and v[4]>=2 and dist<650 and r<30:
			return B.K|toward
		if (dist<690 and r<[13,32,49][level] and f.ammo>0) or (dist<607 and p.trait=="mark" and r<level*15):
			return B.U
		if dist<515 and r<57: return toward|B.U
		return toward|(B.L if level and r<50 else 0)
	if dist>216: return (B.U if r<62 else B.J)|toward
	if v[3] and r<level*43: return B.J|B.U
	if level==0 and r<33:
		hold=19
		return 0
	if f.power>=100 and r<9+level*4 and (level<2 or f.power>=200 or v[6]<145): return B.I
	if level==2 and v[4]>=2 and r<54:
		hold=14
		return B.O
	if r<26 and not v[5]:
		hold=12
		return B.O
	if r<39: return B.DOWN|B.U
	if r<47 and f.delay==0: return B.L|back
	if r<55: return B.UP|B.J
	if r<64: return B.U|toward
	return B.J
