extends RefCounted
const Oracle=preload("res://combat/oracle.gd")
const Allies=preload("res://combat/allies.gd")
const Critical=preload("res://combat/critical.gd")
var crit_seed:=314159
const RING_MAX=1000
var allies:Array=[{},{}]
const Twins=preload("res://combat/twins.gd")
const Endless=preload("res://modes/endless.gd")
var endless:=false
var elapsed:=0
var recent:={}
const B=preload("res://combat/buttons.gd")
const Registry=preload("res://characters/registry.gd")
const Stage=preload("res://combat/skybridge.gd")
const FLOOR=Stage.FLOOR
const LEDGES=Stage.LEDGES
const MIN_X=Stage.MIN_X
const MAX_X=Stage.MAX_X
const CLOCK=99*60
const MAX_STRING=10
const PARRY_FRAMES=4
const BUFFER_FRAMES=6
const CHORD_GRACE=3
const WALK_COMMIT=3
const ACTIVE_RECOVERY=4
const DANCE_CUES=[0,14,26,42,55,72]
const DANCE_FRAMES=86
const PIPE_CUES=[0,19,35,50,67,83,101,126]
const PIPE_FRAMES=150
const ACID_CUES=[0,28,49,68,87,104,126]
const ACID_FRAMES=138
const WAVES=6
const WAVE_GAP=8
const PROJECTILE_SPEED={"meteor":52,"seal":39,"chalk":46,"acid":44,"excalibur":65,"barrage":61}
const GRADES=["D","C","B","A","S","SS","SSS"]
const THRESHOLDS=[4000,6000,7000,8000,9000,9500]
var roster:Array
var fighters:Array=[]
var events:Array=[]
var frame:=0
var left:=CLOCK
var realm_bounds:=Vector2i(Oracle.LEFT,Oracle.RIGHT)
var freeze:=0
var result:=-1
var training:=false
var training_power:=300
var projectiles:Array=[]
var score: Array=[]
var last_hit:=0
var best_string:=0
var dance:Dictionary={}

func _init(packs:Array=[],a:=0,b:=1,practice:=false):
	roster=Registry.build() if packs.is_empty() else packs
	training=practice
	fighters=[spawn(a,0),spawn(b,1)]
	score=[blank(),blank()]
	seed_crits(crit_seed)

func seed_crits(value:int)->void:
	crit_seed=value
	for f in fighters:
		f.crit_state=1+posmod((value+1)*104729+f.seat*65537,Critical.MOD-1)

func crit_rate(f:Dictionary)->int:
	var p=roster[f.id]
	return Critical.rate(f,profile(f).stats.crit,p.trait)

func roll_crit(a:Dictionary)->bool:
	return Critical.roll(a,crit_rate(a))

func packet_damage(a:Dictionary,victim:Dictionary,amount:int)->int:
	victim.critical=amount>0 and roll_crit(a)
	return roundi(amount*Critical.MULTIPLIER) if victim.critical else amount

# Keep a committed attack on its original target. A dead companion is never
# substituted by another summon with the same owner.
func resolve_target(f:Dictionary,uid:int)->Dictionary:
	var pet=allies[1-f.seat]
	if uid>=0 and pet.get("uid",-1)==uid and pet.hp>0: return pet
	return fighters[1-f.seat]

func target(f:Dictionary)->Dictionary:
	var leader=fighters[1-f.seat]
	var pet=allies[1-f.seat]
	if pet.is_empty() or pet.hp<=0: return leader
	if f.act>=0: return resolve_target(f,f.target_uid)
	if leader.combo and leader.stun: return leader
	var main_dist:=absi(f.x-leader.x)+2*absi(f.y-leader.y)
	var pet_dist:=absi(f.x-pet.x)+2*absi(f.y-pet.y)
	# A small dead band avoids flicker when the two targets overlap.
	var bias:=32 if f.aim_uid==pet.uid else -16
	return pet if pet_dist<main_dist+bias else leader

static func blank()->Dictionary:
	return {"tech":0,"damage":0,"taken":0,"hits":0,"casts":0,"chain":0,"parry":0,"aerial":0,"resource":0,"best":0,"peak":0,"seen":{}}

static func breakdown(s:Dictionary)->Array:
	var damage:=mini(6000,s.damage*3)
	var tech:=mini(1200,s.chain)+mini(1000,s.parry*200)+mini(800,s.aerial)+mini(400,s.resource)+maxi(0,600-s.taken/3)
	var total:=damage+tech
	return [damage,tech,total,GRADES[THRESHOLDS.bsearch(total,false)]]

func spawn(id:int,seat:int)->Dictionary:
	var p=roster[id]
	return {"aim_uid":-1,"target_uid":-1,"chase_uid":-1,"mark_uid":-1,"crit_state":1,"critical":false,"id":id,"seat":seat,"x":610+seat*700,"y":FLOOR,"dir":1-2*seat,"vx":0,"vy":0,
		"beads":1 if id==6 else 0,"bead_clock":0,"empowered":false,"orb_cast":-1,"invert_cd":0,"invert":0,"grace":0,
		"intro_ticks":0,"reveal_ticks":0,"realm":0,"realm_size":0,"spent_beads":0,"warp_exit":0,"true_hits":0,"slow_rest":0,
		"ring":1000 if p.trait=="saber" or training else 0,"burst_cd":0,"wrath_cd":0,"echo_end":Vector2i.ZERO,"pending_form":false,"dragon":false,"blood_upgrades":0,"dragon_defense":0,"bound":false,"summon_cd":0,"splash":0,"drop_at":Vector2i.ZERO,
		"cut_origin":Vector2i.ZERO,"cut_dir":1,
		"descent":false,"landing":FLOOR,"origin_y":0,"cast_attack":0.0,"low_lab":false,
		"eye_cd":0,"eye":false,"reads":0,"regen_ticks":0,"chase":0,"crossing":false,"enemy_side":1-2*seat,
		"ground":true,"air":1,"dash":0,"airdash":true,"drop":0,"hp":p.stats.hp,"guard":100,"spent":0,
		"power":training_power if training and training_power>=0 else p.stats.power,"ammo":p.ammo,"mark":0,"fuse":0,"parry":0,"window":0,
		"act":-1,"age":0,"connected":false,"blocked":false,"defend":false,"stun":0,"invul":0,
		"lock":0,"status":"","held":0,"buffer":0,"ttl":0,"last_j":-99,"last_u":-99,"last_l":-99,"last_o":-99,
		"combo":0,"combo_dmg":0,"bounces":0,"lifts":0,"floor_hit":false,"down":0,"used":false,
		"delay":0,"cancel":false,"intent":0,"walk":0,"glow":0,"last_move":-1,"repeat":0,
		"form_ticks":0,"barrage":false,"wave_cast":-1,"wave_total":0,"wave_count":0,"pre_power":0,"seal":0,"immune_seal":0,"poison":0,"stacks":0,"toxin_due":0,
		"trail":0,"boost":0,"spec_cd":0,"prepared":false,"heavy_used":false,"link_used":false,"received":-1,
		"roar":0,"roar_cd":0,"wave":0,"confirm":0,"float_ticks":0,"guard_cd":0,"follow":0}

func set_training_power(value:int)->void:
	assert(value in [-1,100,200,300])
	training_power=value
	if training:
		for f in fighters:
			f.power=roster[f.id].stats.power if value<0 else value

func snapshot()->Dictionary:
	return {"realm_bounds":realm_bounds,"crit_seed":crit_seed,"allies":allies.duplicate(true),"endless":endless,"elapsed":elapsed,"recent":recent.duplicate(true),"fighters":fighters.duplicate(true),"left":left,"freeze":freeze,"frame":frame,"result":result,
		"score":score.duplicate(true),"last_hit":last_hit,"best_string":best_string,"training":training,
		"training_power":training_power,"projectiles":projectiles.duplicate(true),"dance":dance.duplicate(true)}

func restore(s:Dictionary)->void:
	for k in s:
		set(k,s[k].duplicate(true) if s[k] is Array or s[k] is Dictionary else s[k])
	events.clear()

func event(kind:String,f:Dictionary,value:=0,tag:="")->void:
	events.append({"crit":f.critical and kind in ["hit","block","flurry","pet_hit","detonate"],"type":kind,"who":f.seat,"at":Vector2(f.x,f.y-117),"n":value,"tag":tag})

func ingest(f:Dictionary,mask:int)->void:
	if f.invert:
		var side:=B.horizontal(mask)
		mask&=~(B.LEFT|B.RIGHT)
		if side: mask|=B.LEFT if side>0 else B.RIGHT
	mask&=~(B.LAUNCH|B.ANTI_AIR)
	var edge:int=mask & ~f.held
	f.held=mask
	if edge&B.HEAVY:
		f.buffer=B.UP|B.I|(mask&(B.LEFT|B.RIGHT))
		f.ttl=BUFFER_FRAMES
		f.last_j=-99
		f.last_u=-99
		return
	if edge&B.J: f.last_j=frame
	if edge&B.U: f.last_u=frame
	if edge&B.L: f.last_l=frame
	if edge&B.O: f.last_o=frame
	if (edge&(B.J|B.U)) and frame-mini(f.last_j,f.last_u)<=CHORD_GRACE:
		edge|=B.J|B.U
	elif (edge&(B.L|B.O)) and (frame-mini(f.last_l,f.last_o)<=CHORD_GRACE or mask&(B.O|B.L)==(B.O|B.L)):
		edge|=B.L|B.O
	elif edge&(B.J|B.U) and mask&B.O:
		edge|=B.O
	if Oracle.trapped(self,f) and edge&(B.L|B.O)==(B.L|B.O):
		edge&=~(B.L|B.O)
		f.ttl=0
	if edge&~B.DIR:
		f.buffer=edge|(mask&B.DIR)
		# A queued strike should survive the crossing's face change on tick 13.
		f.ttl=9 if crossing(f) and f.connected and edge&B.J else BUFFER_FRAMES

# Side changes during a move are consumed only when it ends. Deliberately
# running or dashing past someone, however, is not a cue to turn around.
func face_crossing(f:Dictionary,enemy:Dictionary)->void:
	var side:=signi(enemy.x-f.x)
	if side==0 or (side==f.enemy_side and f.aim_uid==enemy.get("uid",-1)): return
	if f.act>=0 or f.stun or f.down or f.lock: return
	if not f.dash and not f.walk:
		f.dir=side
	f.enemy_side=side
	f.aim_uid=enemy.get("uid",-1)

func presenting()->bool:
	return fighters[0].intro_ticks or fighters[1].intro_ticks or fighters[0].reveal_ticks or fighters[1].reveal_ticks

func step(one:int,two:int)->void:
	events.clear()
	if result>=0: return
	frame+=1
	if not dance.is_empty():
		tick_dance()
		return
	ingest(fighters[0],one)
	ingest(fighters[1],two)
	# Advance both cut-ins together, without spending combat time, buffs or domain ticks.
	if presenting():
		for f in fighters:
			if f.intro_ticks: f.intro_ticks-=1
			elif f.reveal_ticks: f.reveal_ticks-=1
		return
	if freeze>0:
		freeze-=1
		return
	Oracle.tick(self)
	if endless: elapsed+=1
	elif not training: left-=1
	for f in fighters:
		tick_status(f)
	# Respect the last voluntary facing, including after releasing the stick.
	for f in fighters:
		face_crossing(f,target(f))
	for f in fighters:
		var pet=allies[1-f.seat]
		var living:int=pet.uid if pet.get("hp",0)>0 else -1
		if f.mark_uid>=0 and living!=f.mark_uid: f.mark=0
		if f.chase_uid>=0 and living!=f.chase_uid: f.chase=0
		advance(f,target(f))
	for f in fighters: motion(f)
	Allies.step(self)
	separate()
	Oracle.confine(self)
	for f in fighters:
		face_crossing(f,target(f))
	var hits:=[false,false]
	for f in fighters:
		var other=fighters[1-f.seat]
		var box:=hitbox(f)
		if f.act==19 and not f.dragon and f.age==profile(f).moves[19].start and move_of(f).kind=="summon":
			Twins.drop(self,f,target(f))
		if f.act>=0 and not f.connected and not other.invul and box.intersects(hurtbox(other)):
			hits[f.seat]=true
		if f.act>=0: Allies.contact(self,f,box)
	# Snapshot the move IDs before either hit can interrupt its counterpart.
	if hits[0] and hits[1]:
		var first=fighters[0].act
		var second=fighters[1].act
		strike(fighters[0],fighters[1],first)
		strike(fighters[1],fighters[0],second)
	elif hits[0] or hits[1]:
		var i:=int(hits[1])
		strike(fighters[i],fighters[1-i],fighters[i].act)
	tick_projectiles()
	Oracle.confine(self)
	if dance.is_empty(): settle()
	if Oracle.active(self): Oracle.finish_tick(self)

func settle()->void:
	# Simultaneous knockouts, fuses and the round timer settle once all
	# damage from the current logic frame has been applied.
	for f in fighters:
		if f.fuse==1:
			var owner=fighters[1-f.seat]
			if not f.invul:
				var amount:=damage(owner,f,packet_damage(owner,f,roundi(scaled(owner,f,roster[owner.id].get("fuse_ratio",0.58)))))
				event("detonate",f,amount,"引爆")
				f.glow=8
				freeze=maxi(freeze,5)
	for f in fighters:
		if can_transform(f): f.pending_form=true
		if f.pending_form and f.hp>0 and not armored(f) and fighters[1-f.seat].hp>0:
			clear_combo(f)
			for key in ["stun","lock","down","dash","ttl","invul","drop","age","vx","window","parry","chase","splash"]: f[key]=0
			f.status=""
			f.pending_form=false
			f.target_uid=target(f).get("uid",-1)
			f.act=21
			f.crossing=false
			f.defend=false
			f.connected=false
			f.barrage=false
			Twins.descend(self,f,target(f))
			score[f.seat].casts+=1
			event("move",f,21,"王从天降")
		if training:
			if training_power>=0:
				f.ring=1000
				f.power=training_power
				f.ammo=roster[f.id].ammo
			if not Oracle.trapped(self,f) and (not f.low_lab or f.hp<=0) and not f.stun and (not f.poison or f.hp<=0): f.hp=roster[f.id].stats.hp
		elif endless:
			if fighters[0].hp<=0: result=1
		elif f.hp<=0 or left<=0:
			var diff:int=fighters[0].hp*roster[fighters[1].id].stats.hp-fighters[1].hp*roster[fighters[0].id].stats.hp
			result=2 if diff==0 else int(diff<0)

func unseal(f:Dictionary)->void:
	if not f.seal: return
	f.seal=0
	f.immune_seal=300
	event("unseal",f)

func clear_combo(f:Dictionary)->void:
	f.bound=false
	unseal(f)
	f.heavy_used=false
	f.link_used=false
	f.received=-1
	f.combo=0
	f.combo_dmg=0
	f.lifts=0
	f.bounces=0
	f.floor_hit=false
	f.used=false

func profile(f:Dictionary)->Dictionary:
	if f.get("helper",false): return roster[f.id].companion
	return roster[f.id].dragon if f.dragon else roster[f.id]

func can_transform(f:Dictionary)->bool:
	if f.dragon or roster[f.id].trait!="guoshi": return false
	if immortal(f): return score[f.seat].taken*100>stats(f).hp*65
	return f.hp>0 and f.hp*100<stats(f).hp*35

func ultimate_ready(f:Dictionary)->bool:
	return f.ring>=RING_MAX

func armored(f:Dictionary)->bool:
	return f.act==21 or (f.id==5 and not f.dragon and f.act==13)

func charge(f:Dictionary,id:int,blocked:bool)->void:
	if id==21 or f.get("helper",false): return
	var base:=67 if id==19 else (36 if id<=11 else 54)
	var gain:=base*1.25
	if blocked: gain*=0.3
	if f.form_ticks: gain*=1.5
	f.ring=mini(RING_MAX,f.ring+roundi(gain))

func can_escape(f:Dictionary)->bool:
	return not Oracle.trapped(self,f) and not f.burst_cd and f.power>=100 and f.stun>0 and f.combo>0 and not f.used and dance.is_empty()

func advance(f:Dictionary,enemy:Dictionary)->void:
	var p=profile(f)
	var key:int=f.buffer if f.ttl>0 else 0
	# The stun allows a fresh guard input against the telegraphed follow-up.
	# Burst still takes precedence, and a held button cannot auto-parry.
	if f.bound: enemy=fighters[1-f.seat]
	if f.bound and crossing(enemy) and enemy.id==5 and key&B.O and not key&B.L:
		f.stun=0
		clear_combo(f)
	var axis:=B.horizontal(f.held)
	for k in ["drop","invul","mark","fuse","delay","glow","spent","window","parry","ttl","confirm","guard_cd","follow","roar","roar_cd"]:
		if f[k]>0: f[k]-=1
	f.walk=0
	f.defend=false
	if not (f.held&B.O) or key&(B.ATTACK|B.K|B.L|B.SPEC) or f.stun or f.lock or f.down:
		f.parry=0
		f.eye=false
	if f.stun>0 or f.down>0:
		if key&(B.L|B.O)==(B.L|B.O) and can_escape(f):
			# Burst ends the old string. The following invulnerability outlasts lockout.
			clear_combo(f)
			f.used=true
			f.burst_cd=480
			f.ttl=0
			f.stun=0
			f.invul=24
			f.power-=100
			f.vx=-17*f.dir
			f.vy=-13
			f.lock=10
			f.status="escape"
			if not armored(enemy): enemy.vx=-enemy.dir*19
			event("escape",f,0,"脱困")
			score[f.seat].resource+=60
			if endless: score[f.seat].tech+=80
			return
		if f.down:
			f.down-=1
			if key&B.K:
				f.down=0
				f.ttl=0
				f.invul=13
				f.vx=axis*18
				event("tech",f,0,"受身")
		else:
			f.stun-=1
			if f.seal and f.stun: f.seal=f.stun
		if not f.stun and not f.down:
			clear_combo(f)
		return
	if f.lock:
		f.lock-=1
		if f.status=="roar" and f.lock in [30,24,18]: event("drum",f)
		if f.lock==0:
			if f.status=="roar":
				f.roar=360
				f.roar_cd=900
				event("roar",f,0,"战吼")
			if f.status=="prepare":
				f.prepared=true
				f.spec_cd=600
				event("prepared",f,0,"粉笔强化")
			if f.status=="reload": f.ammo=p.ammo
			if f.status=="escape": f.used=false
			f.status=""
		return
	if f.dash:
		f.dash-=1
		if not (key&B.ATTACK) and (f.dash>3 or not (key&B.K)): return
		f.dash=0
		f.invul=0
	if f.act>=0:
		var old=move_of(f)
		f.age+=1
		if old.kind in ["summon","call"] and f.age==Twins.PALM: event("palm",f,0,"通灵")
		if crossing(f) and f.age==(Twins.CUT_TURN if old.kind=="ink_cut" else 13) and enemy.x!=f.x:
			f.dir=signi(enemy.x-f.x)
			f.enemy_side=f.dir
		if f.age==old.start:
			if old.kind=="realm": Oracle.begin(self,f)
			elif old.kind=="invert":
				fighters[1-f.seat].invert=180
				event("invert",f,180,"倒错")
			elif old.kind=="call": Allies.create(self,f)
			elif old.kind in PROJECTILE_SPEED:
				launch(f,old)
			elif old.kind=="release":
				if not f.barrage:
					f.form_ticks=roster[f.id].release_seconds*60
					f.regen_ticks=0
					score[f.seat].resource+=150
					event("transform",f,f.form_ticks,"真名解放")
			elif old.kind=="flame":
				f.wave=Stage.fire_limit(f.x,f.y,f.dir,780 if f.roar else 600)
				event("ignite",f)
			event("swing",f,f.act)
		var extra:=0
		if old.kind=="release" and f.barrage:
			extra=(WAVES-1)*WAVE_GAP
			var age:int=f.age-old.start
			if age>=0 and age<=extra and age%WAVE_GAP==0:
				launch(f,old,age/WAVE_GAP)
		if f.age>=old.start+old.active+old.end+extra:
			f.act=-1
			f.descent=false
		elif not armored(f) and old.kind!="wrath" and not crossing(f) and key&(B.J|B.U)==(B.J|B.U) and f.age<=CHORD_GRACE and not f.connected and f.act in [0,4,5,6,7,13,14,15,16,17,23]:
			if old.kind=="invert":
				f.beads=mini(Oracle.MAX_BEADS,f.beads+3)
				f.invert_cd=0
			f.ammo=mini(f.ammo+old.rounds,p.ammo)
			score[f.seat].casts-=1
			start_move(f,12)
			return
		elif not (key and cancel_ok(f,key)):
			return
	if f.spent==0 and f.guard<100 and not (f.held&B.O) and frame%2==0:
		f.guard+=1
	if key&B.K:
		if key&B.DOWN and f.ground and f.y!=FLOOR:
			# Only ignore the launch deck. Fast fall crosses the next deck
			# in ten ticks and must still be able to land on it.
			f.drop=1
			f.y+=3
			f.vy=8
		elif f.ground or f.air>0:
			if not f.ground: f.air-=1
			f.vy=-36 if f.ground else -31
			# Let the jump clear the ground before hit-confirming into an aerial chain.
			f.follow=5
			if enemy.stun and enemy.vy<0:
				f.vx=f.dir*7
				f.follow=10
			event("jump",f)
		else: return
		f.act=-1
		f.ttl=0
		f.ground=false
		f.cancel=false
	elif key&B.L and not (key&B.O) and not f.delay and (f.ground or f.airdash):
		f.dash=10
		var dash_axis:=B.horizontal(key)
		if dash_axis: f.dir=dash_axis
		f.vx=f.dir*29
		f.vy=0
		f.invul=5
		f.delay=20
		if not f.ground: f.airdash=false
		f.act=-1
		f.ttl=0
		f.cancel=false
		event("dash",f)
		return
	elif key&B.SPEC:
		f.ttl=0
		if p.trait=="oracle":
			if f.spec_cd:
				event("hint",f,0,"道法自然冷却中")
				return
			f.beads=mini(Oracle.MAX_BEADS,f.beads+2)
			f.spec_cd=600
			f.grace=600
			f.lock=16
			f.status="grace"
			f.vx=0
			heal(f,roundi(p.stats.hp*0.15))
			event("boost",f,600,"道法自然")
		elif p.trait=="mark" and f.mark>0:
			enemy=resolve_target(f,f.mark_uid)
			f.x=clampi(enemy.x+signi(enemy.x-f.x)*143,MIN_X,MAX_X)
			# Leave space at the wall instead of placing both fighters on top of one another.
			if absi(f.x-enemy.x)<123 and (enemy.bound or armored(enemy)):
				f.x=enemy.x+(-123 if enemy.x>MAX_X-123 else 123)
			elif absi(f.x-enemy.x)<123:
				enemy.x=f.x-signi(f.x-enemy.x if f.x!=enemy.x else f.dir)*123
			f.y=enemy.y
			f.ground=enemy.ground
			f.dir=1 if enemy.x>f.x else -1
			f.vx=0
			f.vy=0
			f.invul=9
			f.mark=0
			f.trail=90
			f.act=-1
			f.cancel=false
			score[f.seat].resource+=50
			event("warp",f,0,"易位")
		elif p.trait=="roar":
			if f.ground and not f.roar_cd:
				f.lock=36
				f.vx=0
				f.status="roar"
				f.act=-1
				event("beat",f,0,"捶胸")
			else: event("hint",f,0,"战吼冷却中" if f.roar_cd else "落地后战吼")
		elif p.trait=="shengjun":
			if f.prepared: event("hint",f,0,"粉笔已强化")
			elif f.spec_cd: event("hint",f,0,"教案冷却中")
			elif not f.ground: event("hint",f,0,"落地后整理教案")
			else:
				f.lock=20
				f.status="prepare"
				f.vx=0
				event("prepare",f,0,"整理教案")
		elif p.trait=="guoshi":
			if f.spec_cd: event("hint",f,0,"专属冷却中")
			elif f.dragon:
				f.spec_cd=180
				f.ground=false
				f.vx=17*f.dir
				f.vy=-23
				f.dash=6
				event("pounce",f,0,"弹跳扑进")
			else:
				f.spec_cd=240
				f.invul=5
				f.dash=10
				f.vx=46*f.dir
				f.vy=0
				event("inkstep",f,0,"穿身墨步")
		elif p.trait=="saber":
			if f.spec_cd: event("hint",f,0,"疾步冷却中")
			else:
				f.dash=8
				f.invul=5
				f.spec_cd=300
				f.vx=f.dir*41
				f.vy=0
				event("wind",f,0,"风王疾步")
		elif p.trait=="ammo":
			f.lock=32
			f.status="reload"
			f.act=-1
			f.vx=0
			event("load",f,0,"装弹")
		else: event("hint",f,0,"先用技能留印")
		return
	elif key&B.ATTACK:
		# Read the direction at the press, including buffered and dash inputs.
		# Only an explicit guard chord preserves the stance for a retreat.
		var target_dir:=B.horizontal(key)
		var retreat:bool=f.ground and key&B.O and key&(B.J|B.U) and target_dir==-f.dir
		if f.act<0 and target_dir and not retreat: f.dir=target_dir
		if wants_chase(f,key):
			if f.id==6: Oracle.blink(self,f)
			enemy=resolve_target(f,f.chase_uid)
			f.dir=signi(enemy.x-f.x) if enemy.x!=f.x else f.dir
			f.chase=0
			start_move(f,6,true)
			return
		var id:=command(f,key)
		if id==20 and (f.act<0 or not f.connected or f.blocked or not enemy.combo or enemy.heavy_used):
			event("hint",f,0,"普攻或常规技能命中后派生")
			f.ttl=0
			return
		if id==21 and not ultimate_ready(f):
			event("hint",f,0,"大招环尚未充满")
			f.ttl=0
			return
		if f.id==6 and ((id==13 and (f.invert_cd or f.beads<3)) or (id==19 and not f.beads)):
			event("hint",f,0,"数牢冷却中" if id==13 and f.invert_cd else "神算珠不足")
			f.ttl=0
			return
		if id==13 and p.trait=="guoshi":
			if f.dragon and f.wrath_cd or not f.dragon and (not allies[f.seat].is_empty() or not f.ground):
				event("hint",f,0,"冲拳冷却中" if f.dragon else ("落地后召唤" if not f.ground else "奶龙已在场"))
				f.ttl=0
				return
		if id==19 and f.id==5 and f.summon_cd:
			event("hint",f,0,"剑拳追袭冷却中" if f.dragon else "通灵冷却中")
			f.ttl=0
			return
		if id==19 and p.moves[id].kind=="summon" and (not f.ground or not Twins.in_range(f,enemy.x,enemy.y)):
			event("hint",f,0,"落地后通灵" if not f.ground else "通灵距离不足 · 靠近至半屏内")
			f.ttl=0
			return
		if p.moves[id].cost>f.power:
			event("hint",f,0,"能量不足")
			f.ttl=0
			return
		if p.moves[id].rounds>f.ammo:
			id=23
			event("hint",f,0,"空膛 · 专属键装弹")
		start_move(f,id)
		return
	elif f.act>=0: return
	elif f.held&B.O or key&B.O:
		f.defend=true
		f.vx=0
		if key&B.O:
			f.eye=p.trait=="ammo" and not f.eye_cd
			if f.eye: f.parry=p.parry_frames
			elif f.guard_cd==0: f.parry=PARRY_FRAMES
			f.guard_cd=14
			f.ttl=0
		return
	f.walk=axis
	if axis:
		f.dir=axis
	f.vx=axis*(p.speed+int(f.roar>0))
	if immortal(f): f.vx=roundi(f.vx*Endless.speed(elapsed))
	if not f.ground and f.held&B.DOWN:
		f.vy=maxi(21,f.vy)

func wants_chase(f:Dictionary,k:int)->bool:
	if f.id==6 and (not f.beads or Oracle.orb(self,f).is_empty()): return false
	return f.chase>0 and (k&~(B.LEFT|B.RIGHT|B.DOWN))==B.J

static func crossing(f:Dictionary)->bool:
	return f.act==6 and f.crossing

func move_of(f:Dictionary)->Dictionary:
	if f.descent and f.act==21: return roster[f.id].dive
	return profile(f).chase if crossing(f) else profile(f).moves[f.act]

func cancel_ok(f:Dictionary,k:int)->bool:
	if armored(f): return false
	if f.act==19 and wants_chase(f,k) and (f.connected or f.id==6):
		if f.dragon and f.age<19:
			f.ttl=maxi(2,f.ttl)
			return false
		return true
	if not f.connected or f.blocked: return false
	var m=move_of(f)
	if m.kind=="ink_cut": return false
	if crossing(f): return f.age>=13 and not f.confirm and bool(k&B.ATTACK)
	if f.age>m.start+(m.active+6 if m.kind=="flame" else 16): return false
	if f.act in [19,20,21]: return false
	var tong:bool=roster[f.id].trait=="roar"
	if k&B.SPEC and f.mark>0: return true
	if f.confirm>0 and not (k&B.K and f.act in [4,14]): return false
	if tong and f.act==16 and k&B.J: return true
	if k&B.I: return true
	if k&B.L: return not f.delay and (f.airdash or f.ground)
	if k&B.K: return f.act in [0,1,4,8,9,14] and (f.air or f.ground)
	if k&B.U: return f.act in [0,1,2,4,5,6,7,8,9,12,22,15] and not (f.act==15 and k&B.DOWN)
	if k&B.J: return f.act in [0,1,2,6,8,9,22] and not (f.act==6 and B.horizontal(k)!=0 and not k&B.O)
	return false

func command(f:Dictionary,key:int)->int:
	var axis:=B.horizontal(key)*int(f.dir)
	if (key&B.I): return 21 if key&B.DOWN else (20 if key&B.UP else 19)
	if key&(B.J|B.U)==(B.J|B.U): return 12
	if key&B.U and f.id in [5,6]:
		return 22 if f.window and axis>0 else 13
	if f.ground and axis<0 and key&B.O: return 17 if key&B.U else 7
	if key&B.U:
		if f.window and axis>0: return 22
		if key&B.O: return 23
		if not f.ground: return 18
		if key&B.DOWN: return 15
		return 16 if axis!=0 else 13
	if not f.ground:
		if key&B.DOWN: return 11
		return f.act+1 if f.act in [8,9] else 8
	if f.act in [0,1,2]: return f.act+1
	return 6 if axis!=0 else 0

func start_move(f:Dictionary,id:int,chasing:=false)->void:
	f.target_uid=f.chase_uid if chasing else target(f).get("uid",-1)
	f.crossing=chasing
	var m=profile(f).chase if chasing else profile(f).moves[id]
	if f.id==6: Oracle.spend(f,id)
	f.cancel=f.act>=0
	f.act=id
	f.age=0
	f.ttl=0
	f.connected=false
	f.blocked=false
	f.confirm=0
	f.pre_power=f.power
	f.barrage=id==21 and f.form_ticks>0
	# Spend all meter and extend immediately, even if little time remains.
	if f.barrage: f.form_ticks+=360
	if id==20: target(f).heavy_used=true
	if id==21: f.ring=0
	f.power-=m.cost
	f.ammo-=m.rounds
	f.vx=0
	if f.last_move==id: f.repeat+=1
	else: f.repeat=0
	f.last_move=id
	if id==22: f.window=0
	if id==11: f.vy=23
	elif not f.ground and not f.follow and f.float_ticks<12: f.vy=mini(f.vy,0)
	match m.kind:
		"realm": f.intro_ticks=Oracle.INTRO
		"descent": Twins.descend(self,f,target(f))
		"summon": f.summon_cd=180
		"ink_cut": Twins.begin_cut(f,target(f))
		"wrath":
			f.wrath_cd=300
			Twins.warp(f,target(f))
		"specter":
			f.summon_cd=Twins.SPECTER_CD
			f.chase=0
			Twins.phantom(f,target(f))
		"follow_fist":
			f.x=f.echo_end.x
			f.y=f.echo_end.y
			f.vy=0
			f.dir=1 if target(f).x>=f.x else -1
			f.enemy_side=f.dir
		"twins": Twins.begin_duet(self,f)
	score[f.seat].casts+=1
	event("move",f,id,roster[f.id].awakened.name if f.barrage else m.name)
	# The active move clock increments before checking startup on later ticks.
	if m.kind in PROJECTILE_SPEED and m.start==0:
		launch(f,m)
		event("swing",f,id)

func motion(f:Dictionary)->void:
	if f.seal or f.bound: return
	if roster[f.id].trait=="guoshi" and Twins.motion(self,f): return
	var old:int=f.y
	if f.act>=0:
		var m=move_of(f)
		f.vx=f.dir*m.step if f.age<=m.start and not f.connected else 0
		if crossing(f) and not f.dragon:
			var gap:int=(target(f).x-f.x)*f.dir
			f.vx=f.dir*clampi(gap+154,0,m.step) if f.age>=1 and f.age<=12 else 0
	if f.dash==0:
		# A whiff can briefly hang, never reset gravity indefinitely on repeated inputs.
		if not f.ground and f.act in [8,9,10,18] and not f.connected and not f.follow and f.float_ticks<12:
			f.vy=0
			f.float_ticks+=1
		else: f.vy=mini(39,f.vy+2)
	if Oracle.trapped(self,f) and not f.stun and f.act<0:
		var delta:int=f.vx*2+f.slow_rest
		f.x+=delta/5
		f.slow_rest=delta%5
	else:
		f.slow_rest=0
		f.x+=f.vx
	if f.x<MIN_X or f.x>MAX_X:
		if f.stun and absi(f.vx)>=14 and f.bounces==0:
			f.vx=-f.vx/2
			f.vy=-16
			f.bounces=1
			f.stun=maxi(f.stun,18)
			event("wall",f,0,"反弹")
		f.x=clampi(f.x,MIN_X,MAX_X)
	if f.stun or f.lock or f.down: f.vx=move_toward_int(f.vx)
	f.y+=f.vy
	if f.y<Stage.CEILING:
		f.y=Stage.CEILING
		f.vy=maxi(0,f.vy)
	var ground:=FLOOR
	if not f.drop and not Oracle.active(self):
		for r in LEDGES:
			if f.x>=r.position.x and f.x<=r.end.x and old<=r.position.y and f.y>=r.position.y:
				ground=mini(ground,r.position.y)
	var landed:bool=not f.ground and f.y>=ground
	f.ground=f.y>=ground
	if f.ground:
		f.y=ground
		if landed and f.stun and f.vy>=24 and not f.floor_hit:
			f.down=16
			f.stun=0
			f.floor_hit=true
			event("floor",f)
		f.vy=0
		f.air=1
		f.airdash=true
		f.float_ticks=0
		f.follow=0
		if landed: event("land",f)

func move_toward_int(v:int)->int:
	return v-signi(v)*mini(2,absi(v))

func separate()->void:
	if fighters[0].reveal_ticks or fighters[1].reveal_ticks: return
	var a=fighters[0]
	var b=fighters[1]
	if (a.descent and not a.ground) or (b.descent and not b.ground): return
	if (crossing(a) and a.age<(Twins.CUT_TURN if a.id==5 else 13)) or (crossing(b) and b.age<(Twins.CUT_TURN if b.id==5 else 13)): return
	if absi(a.y-b.y)>157 or a.dash or b.dash: return
	if a.x>b.x:
		a=fighters[1]
		b=fighters[0]
	var gap:int=123-(b.x-a.x)
	if gap<=0: return
	# After the pass, keep the dash endpoint fixed while restoring body separation.
	if crossing(a) and a.connected and not a.blocked and not b.seal and not b.bound and not armored(b) and a.x<=MAX_X-123:
		b.x=a.x+123
		return
	if crossing(b) and b.connected and not b.blocked and not a.seal and not a.bound and not armored(a) and b.x>=MIN_X+123:
		a.x=b.x-123
		return
	if a.seal or a.bound or armored(a):
		b.x=a.x+(123 if a.x<=MAX_X-123 else -123)
		return
	if b.seal or b.bound or armored(b):
		a.x=b.x+(-123 if b.x>=MIN_X+123 else 123)
		return
	a.x=clampi(a.x-gap/2,MIN_X,MAX_X-123)
	b.x=a.x+123

func hurtbox(f:Dictionary)->Rect2i:
	if f.get("helper",false): return Rect2i(f.x-Allies.HALF_WIDTH,f.y-Allies.HEIGHT,2*Allies.HALF_WIDTH,Allies.HEIGHT+2)
	var height:=98 if f.down else (167 if f.act in [5,11,15] else 225)
	return Rect2i(f.x-61,f.y-height,122,height)

# Return the advancing front, in world units along facing. The tail
# dissipates at the platform lip instead of travelling across empty space.
static func front(f:Dictionary,m:Dictionary)->int:
	var t:int=f.age-m.start
	if m.kind=="flame": return mini(f.wave,150+32*t)
	return mini(m.reach,126+55*t)

func hitbox(f:Dictionary)->Rect2i:
	if f.act<0: return Rect2i()
	var m=move_of(f)
	if f.age<m.start or f.age>=m.start+m.active: return Rect2i()
	if m.kind=="call": return Rect2i()
	if m.kind=="specter":
		var pos:=Twins.echo_at(f,f.age)
		return Rect2i(pos.x-228,pos.y-230,456,235)
	if m.kind=="descent": return Rect2i(f.x-196,f.y-184,392,235)
	if m.kind=="summon":
		var foe=target(f)
		return Rect2i(foe.x-140,foe.y-237,280,246)
	if m.kind in PROJECTILE_SPEED or m.kind in ["release","invert","realm"]: return Rect2i()
	var top:=188
	var bottom:=-49
	var back:=10
	match m.kind:
		"flame","pipes":
			var fire:bool=m.kind=="flame"
			var tip:=front(f,m)
			var tail:=maxi(0,(150+32*(f.age-m.start) if fire else tip)-(150 if fire else 126))
			if tip<=tail: return Rect2i()
			return Rect2i(f.x+(tail if f.dir>0 else -tip),f.y-(116 if fire else 163),tip-tail,116 if fire else 62)
		"ink_cut":
			back=223
			top=232
			bottom=8
		"crossing":
			back=192
			top=276
			bottom=5
		"rise","storm":
			top=399
			bottom=2
			back=84
		"slam","air":
			bottom=173
		"low":
			top=81
			bottom=9
		"ring","final":
			back=m.reach
			top=323
			bottom=119
		"wall","break","counter":
			top=258
			bottom=25
		"shot","bolt":
			top=154
			bottom=-82
	return Rect2i(f.x-(back if f.dir==1 else m.reach),f.y-top,m.reach+back,top+bottom)

func immortal(f:Dictionary)->bool:
	return endless and f.seat==1 and not f.get("helper",false)

# Recovery is rounded once, after damage mitigation, and never revives a KO.
func heal(f:Dictionary,amount:int)->int:
	if f.get("helper",false) or f.hp<=0 or immortal(f): return 0
	var gain:=mini(amount,roster[f.id].stats.hp-f.hp)
	if gain<=0: return 0
	f.hp+=gain
	event("heal",f,gain)
	return gain

func damage(a:Dictionary,d:Dictionary,amount:int)->int:
	var actual:=amount if immortal(d) else mini(d.hp,amount)
	if not immortal(d): d.hp-=actual
	score[a.seat].damage+=actual
	score[d.seat].taken+=actual
	last_hit=actual
	return actual

func apply_contact(a:Dictionary,d:Dictionary,amount:int)->int:
	var n:=damage(a,d,packet_damage(a,d,amount))
	d.combo_dmg+=n
	best_string=maxi(best_string,d.combo_dmg)
	if not a.get("helper",false): score[a.seat].peak=maxi(score[a.seat].peak,d.combo_dmg)
	return n

func dance_contact(cut:Dictionary,index:int)->int:
	# Split the base first. Each cue rolls once and is capped by remaining HP.
	var count:int=dance_cues().size()
	var amount:int=cut.total*(index+1)/count-cut.total*index/count
	if dance.get("twins",false):
		var parts=Twins.PERCENT
		amount=roundi(cut.total*parts[index+1]/325.0)-roundi(cut.total*parts[index]/325.0)
	return apply_contact(fighters[cut.who],fighters[cut.victim],amount)

func dance_cues()->Array:
	if dance.get("twins",false): return Twins.CUES
	if dance.get("acid",false): return ACID_CUES
	return PIPE_CUES if dance.get("pipes",false) else DANCE_CUES

func tick_dance()->void:
	# Preserve hitstop, knockback, meters, pending inputs and timers until
	# the cut-in is over. The replay cursor still advances every tick.
	dance.tick+=1
	var pipes:bool=dance.get("pipes",false)
	if dance.tick>=(Twins.LENGTH if dance.get("twins",false) else ACID_FRAMES if dance.get("acid",false) else (PIPE_FRAMES if pipes else DANCE_FRAMES)):
		dance={}
		settle()
		return
	var index:=dance_cues().find(dance.tick)
	if index<0: return
	dance.index=index
	for cut in dance.cuts:
		var n:=dance_contact(cut,index)
		event("flurry",fighters[cut.victim],n,cut.label)

# Durations count active simulation frames. Hitstop and cinematic cuts are
# intentionally excluded, and a refreshed poison never postpones its next tick.
func tick_status(f:Dictionary)->void:
	for key in ["burst_cd","wrath_cd","dragon_defense","summon_cd","splash","trail","boost","spec_cd","immune_seal","eye_cd","chase"]:
		if f[key]: f[key]-=1
	if f.form_ticks or f.dragon:
		f.regen_ticks+=1
		if f.regen_ticks>=60:
			f.regen_ticks=0
			heal(f,roundi(roster[f.id].stats.hp*profile(f).regen_rate))
	if f.form_ticks:
		f.form_ticks-=1
		if not f.form_ticks: event("revert",f)
	if not f.poison: return
	f.poison-=1
	f.toxin_due-=1
	if not f.toxin_due:
		var owner=fighters[1-f.seat]
		var n:=damage(owner,f,roundi(scaled(owner,f,roster[owner.id].toxin_ratio*f.stacks)))
		event("toxin",f,n,"慢性侵蚀")
		f.toxin_due=60
	if not f.poison:
		f.stacks=0
		f.toxin_due=0

func stats(f:Dictionary)->Dictionary:
	var p=roster[f.id]
	if f.get("helper",false): return Allies.STATS
	if f.dragon:
		p=p.dragon
		return p.stats.merged({"atk":p.stats.atk*(100+Twins.blood_bonus(f))/100.0,
			"def":p.stats.def*(1.05 if f.dragon_defense else 1.0)},true)
	if f.reads: return p.stats.merged({"atk":p.stats.atk*(1+0.07*f.reads)},true)
	return p.forms.royal.stats if f.form_ticks else p.stats

func scaled(a:Dictionary,d:Dictionary,ratio:float)->float:
	return attack(a,ratio)*damage_factor(a,d)

# Both stats are points. Penetration cancels defense before separate damage reductions.
static func armor_factor(armor:float,penetration:float)->float:
	return (100.0-clampf(armor-penetration,0.0,100.0))/100.0

func defense(d:Dictionary)->float:
	return stats(d).def*(Endless.defense(elapsed) if immortal(d) else 1.0)

func damage_factor(a:Dictionary,d:Dictionary)->float:
	var reduction:float=(d.beads*0.02+(0.10 if d.grace else 0.0)) if d.id==6 else 0.0
	return armor_factor(defense(d),stats(a).pen)*(1.0-reduction)

func attack(a:Dictionary,ratio:float)->float:
	var value:float=stats(a).atk*ratio
	if a.id==6: value*=1.0+a.beads*0.03+(0.15 if a.grace else 0.0)
	if immortal(a): value*=Endless.attack(elapsed)
	if a.boost: value*=1.15
	if a.poison: value*=0.90
	return value

func launch(f:Dictionary,m:Dictionary,index:=0)->void:
	var p=roster[f.id]
	var kind:String="barrage" if m.kind=="release" else m.kind
	var ratio:float=m.ratio
	var reach:int=m.reach
	if kind=="excalibur": ratio=p.beam_ratios[clampi(f.pre_power/100-1,0,2)]
	if kind=="barrage": ratio=p.barrage_ratio
	if kind=="chalk" and f.prepared:
		reach+=300
		f.prepared=false
	projectiles.append({"x":f.x,"y":f.y-(76 if f.act==18 else 110),"dir":f.dir,"who":f.seat,"kind":kind,
		"index":index,"age":0,"cast":score[f.seat].casts,"id":f.act,"reach":reach,"ratio":ratio})
	if kind=="meteor":
		f.orb_cast=score[f.seat].casts
		f.chase=60
		f.chase_uid=-1
	event("launch",f,index,kind)

func tick_projectiles()->void:
	var remaining:Array=[]
	for shot in projectiles:
		var speed:int=PROJECTILE_SPEED[shot.kind]
		var distance:=mini(shot.reach,speed)
		var previous:int=shot.x
		shot.x+=distance*shot.dir
		if shot.id==18: shot.y+=17
		shot.reach-=distance
		shot.age+=1
		var d=fighters[1-shot.who]
		var half_height:=21 if shot.kind=="chalk" else 69
		var box:=Rect2i(mini(previous,shot.x),shot.y-half_height,distance,half_height*2)
		Allies.contact(self,fighters[shot.who],box,shot)
		if shot.kind=="meteor":
			if not shot.get("pierced",false) and not d.invul and box.intersects(hurtbox(d)):
				shot.pierced=true
				strike(fighters[shot.who],d,shot.id,shot)
			var inside:bool=shot.x>=MIN_X and shot.x<=MAX_X
			if Oracle.active(self): inside=shot.x>=realm_bounds.x and shot.x<=realm_bounds.y
			if shot.reach>0 and inside: remaining.append(shot)
			elif fighters[shot.who].orb_cast==shot.cast: fighters[shot.who].chase=0
		elif box.intersects(hurtbox(d)):
			if not d.invul:
				strike(fighters[shot.who],d,shot.id,shot)
			# A successful evasive step passes through this wave, not the rest.
		elif shot.reach>0 and shot.x>=MIN_X-61 and shot.x<=MAX_X+61:
			remaining.append(shot)
	projectiles=remaining

func strike(a:Dictionary,d:Dictionary,id:int,shot:Dictionary={})->void:
	var p=roster[a.id] if id==21 and a.descent else profile(a)
	var protected:bool=armored(d)
	var follows_slam:bool=d.bound and id==6 and a.crossing and p.trait=="guoshi"
	var chase:bool=id==6 and a.crossing
	var m=p.dive if id==21 and a.descent else (p.chase if chase else p.moves[id])
	var book=score[a.seat]
	var dir:int=a.cut_dir if m.kind=="specter" else shot.get("dir",a.dir)
	var barrage:bool=shot.get("kind","")=="barrage"
	var current:bool=shot.is_empty() or (a.act==id and shot.cast==book.casts)
	var credit:bool=not a.get("helper",false) and (not barrage or a.wave_cast!=shot.cast)
	var label:String=p.awakened.name if barrage else m.name
	var airborne:bool=not a.ground or not d.ground
	var ratio:float=shot.get("ratio",m.ratio)
	if a.id==6 and id==3 and not a.empowered: ratio=0.78
	if a.roar and id not in [15,21]: ratio*=p.roar_multiplier
	var link:bool=p.trait=="roar" and not d.link_used and d.received in p.fist_moves and id in p.ruler_moves
	if link: ratio*=1.15
	var broke:=false
	if current:
		if id==19: a.chase_uid=-1
		a.connected=true
		a.confirm=ACTIVE_RECOVERY
	# The passive covers an idle fighter, an attack and a late guard alike.
	# The timed manual window wins the shared cooldown on the same contact.
	var ready_eye:bool=roster[d.id].trait=="ammo" and d.eye_cd==0
	var manual_eye:bool=ready_eye and d.defend and d.eye and d.parry>0
	if (d.defend or ready_eye) and not barrage:
		if d.defend and d.x!=a.x: d.dir=signi(a.x-d.x)
		if ready_eye or d.parry>0:
			if m.kind=="summon": a.chase=0
			d.parry=0
			d.window=26
			d.power=mini(300,d.power+38)
			d.ammo=mini(roster[d.id].ammo,d.ammo+1)
			if not a.seal and not armored(a) and not a.bound:
				a.act=-1
				a.stun=26
				a.vx=-a.dir*6
			score[d.seat].parry+=1
			if endless: score[d.seat].tech+=200
			if ready_eye:
				d.eye_cd=300 if manual_eye else 540
				d.guard_cd=0
				d.reads+=1
				heal(d,roundi(roster[d.id].stats.hp*0.06))
			event("parry",d,0,"预知眼" if ready_eye else "完美防反")
			d.eye=false
			freeze=9
			return
		d.guard=maxi(0,d.guard-(110 if id==12 else 15+roundi(m.ratio*100)/6))
		d.spent=47
		if d.guard:
			if current: a.blocked=true
			if m.kind=="summon": Twins.confirm(self,a)
			d.vx=dir*9
			d.x=clampi(d.x+dir*26,MIN_X,MAX_X)
			d.power=mini(300,d.power+8)
			var raw:=scaled(a,d,ratio)*maxi(48,100-d.combo*8)/100.0
			if a.trail and not a.boost and m.effect!="mark" and id!=21: raw*=1.15
			var chip:=damage(a,d,packet_damage(a,d,maxi(1,roundi(raw*0.5))))
			charge(a,id,true)
			event("block",d,chip)
			freeze=4
			return
		d.guard=60
		broke=true
		event("break",d,0,"破防")
	if m.kind=="summon": Twins.confirm(self,a)
	if m.kind=="specter":
		a.chase=120
		event("chase",a,120,"瞬身崩拳")
	if not protected:
		d.bound=m.kind=="summon"
		d.stun=42 if d.defend and not barrage else (30 if m.lift<0 else 24)
		d.defend=false
		d.parry=0
		d.eye=false
		d.down=0
		d.dash=0
		d.act=-1
		d.status=""
		d.lock=0
		d.ttl=0
		d.glow=6
		d.vx=dir*m.push
		if chase and (d.x-a.x)*dir<170: d.vx=0
		d.vy=m.lift
		if d.bound: d.stun=Twins.STUN
		if barrage:
			d.stun=13
			if shot.index==WAVES-1:
				d.vx=dir*28
				d.vy=-17
				d.stun=30
	if p.trait=="shengjun":
		if not d.poison: d.toxin_due=60
		d.poison=p.toxin_ticks
		d.stacks=mini(p.toxin_limit,d.stacks+(p.acid_stacks if id==21 else 1))
		event("poison",d,d.stacks,"慢性侵蚀")
		if not protected and m.kind=="seal" and not d.immune_seal and not d.seal:
			d.seal=150
			event("seal",d,d.seal,"试卷封印")
	if not protected:
		if d.seal:
			d.stun=d.seal
			d.vx=0
			d.vy=0
		elif d.vy<0:
			d.lifts+=1
			d.ground=false
			if d.lifts>3: d.vy=14
		d.combo+=1
		if d.combo>=MAX_STRING or d.lifts>4:
			d.bound=false
			unseal(d)
			d.stun=16
			d.invul=32
			d.vx=dir*27
			d.vy=18
	if a.trail and m.effect!="mark" and id!=21:
		a.boost=360
		a.trail=0
		event("boost",a,a.boost,p.passive.name)
	if p.trait=="ammo" and id==19:
		a.chase=240
		event("chase",a,240,"越界横断")
	if link:
		d.link_used=true
		event("link",a,0,p.passive.name)
	d.received=id
	var base:float=a.cast_attack*ratio*damage_factor(a,d) if m.kind=="twins" else scaled(a,d,ratio)
	var combo_count:int=d.combo-int(follows_slam)
	var total:=roundi(base*maxi(48,108-maxi(1,combo_count)*8)/100.0)
	if barrage:
		if credit:
			a.wave_cast=shot.cast
			a.wave_total=total
			a.wave_count=0
		# One combo multiplier per barrage. Missed waves forfeit their share.
		a.wave_count+=1
		total=a.wave_total*a.wave_count/WAVES-a.wave_total*(a.wave_count-1)/WAVES
	var n:int
	if id==21 and not a.descent and not protected and (p.trait in ["ammo","roar","shengjun"] or m.kind=="twins"):
		# Simultaneous finishers share a timeline without losing either hit.
		if dance.is_empty():
			dance={"twins":m.kind=="twins","pipes":m.kind=="pipes","acid":m.kind=="acid","who":a.seat,"victim":d.seat,"tick":0,"index":0,"cuts":[]}
		if not immortal(d): total=mini(d.hp,total)
		var cut:={"who":a.seat,"victim":d.seat,"label":label,"total":total}
		dance.cuts.append(cut)
		n=dance_contact(cut,0)
	else:
		n=apply_contact(a,d,total)
	if not a.get("helper",false): book.best=maxi(book.best,d.combo)
	if credit:
		book.hits+=1
		if endless and a.seat==0: book.tech+=Endless.hit(recent,elapsed,24 if chase else id,maxi(1,d.combo),airborne,broke)
		var seen:int=book.seen.get(id,0)
		book.seen[id]=seen+1
		book.chain+=maxi(0,85-20*seen)+clampi(d.combo-1,0,5)*maxi(0,17-4*seen)
		if a.cancel or not a.ground:
			book.aerial+=maxi(0,90-15*seen)
		if id==21: book.resource+=150
		elif m.cost>0: book.resource+=maxi(0,m.cost/2-seen*20)
	if credit: charge(a,id,false)
	if m.cost==0 and id!=21 and not a.get("helper",false):
		var gain:=18+total/6
		if a.form_ticks: gain=roundi(gain*1.5)
		a.power=mini(300,a.power+gain)
	d.power=mini(300,d.power+(12 if credit else 0)+total/4)
	if n>0:
		if p.trait in ["roar","shengjun"] and id>=0 and id<=11:
			heal(a,roundi(n*0.10))
		if p.trait=="mark" and a.mark>0 and a.mark_uid==-1:
			heal(a,roundi(p.stats.hp*0.15))
	if m.effect=="mark":
		a.mark=210
		a.mark_uid=-1
	if m.effect=="fuse": d.fuse=47
	freeze=maxi(freeze,3 if barrage else (15 if id==21 else (9 if m.cost else (6 if id>=12 else (4 if m.ratio>=0.6 else 2)))))
	event("hit",d,n,label)
	if id==21 and credit: event("finish",a,n,label)
