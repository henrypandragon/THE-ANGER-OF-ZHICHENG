extends RefCounted
const Stage=preload("res://combat/skybridge.gd")
const CUES=[0,19,38,59,82,108,139]
const PERCENT=[0,30,65,100,140,185,235,325]
const LENGTH=169
const INTRO=36
const BLOOD_NAMES=["暴血","二度暴血","三度爆血"]
const BLOOD_BONUS=10
const SUMMON_RADIUS=960
const SPECTER_CD=300

static func in_range(f:Dictionary,x:int,y:int)->bool:
	var dx:int=f.x-x
	var dy:int=f.y-y
	return dx*dx+dy*dy<=SUMMON_RADIUS*SUMMON_RADIUS

# Dragon entry grants the first rank. Only subsequent paid casts add ranks.
static func blood_rank(f:Dictionary)->int:
	return 1+f.blood_upgrades if f.dragon else 0

static func blood_bonus(f:Dictionary)->int:
	return BLOOD_BONUS*blood_rank(f)

static func begin_duet(sim,f:Dictionary)->void:
	if f.dragon: f.blood_upgrades=mini(f.blood_upgrades+1,BLOOD_NAMES.size()-1)
	f.cast_attack=sim.attack(f,1.0)

static func warp(f:Dictionary,enemy:Dictionary)->void:
	var side:int=enemy.dir
	if enemy.x+side*270<Stage.MIN_X or enemy.x+side*270>Stage.MAX_X: side=-side
	f.x=enemy.x+side*270
	f.dir=-side
	f.enemy_side=f.dir
	f.y=enemy.y
	f.vy=0
	f.ground=enemy.ground

static func descend(sim,f:Dictionary,enemy:Dictionary)->void:
	f.dragon=true
	f.regen_ticks=0
	f.chase=0
	f.descent=true
	f.intro_ticks=INTRO
	f.dragon_defense=900
	f.spec_cd=0
	f.summon_cd=0
	var restored:=0
	f.x=enemy.x
	f.y=enemy.y-520
	f.vy=0
	f.ground=false
	f.landing=Stage.FLOOR
	for ledge in ([] if sim.Oracle.active(sim) else Stage.LEDGES):
		if f.x>=ledge.position.x and f.x<=ledge.end.x and enemy.y<=ledge.position.y:
			f.landing=mini(f.landing,ledge.position.y)
	f.origin_y=f.y
	sim.event("wings",f,restored,"王从天降")

static func motion(sim,f:Dictionary)->bool:
	if sim.crossing(f) and not f.dragon: return cut_motion(f)
	if f.act==21 and f.descent:
		if f.age>=22 and not f.ground:
			f.y=mini(f.landing,f.origin_y+85*(f.age-21))
			if f.y==f.landing:
				f.ground=true
				f.air=1
				f.airdash=true
				sim.event("impact",f)
		return true
	if f.act==13 and f.dragon:
		if f.age>=15 and f.age<22 and not f.connected:
			f.x=clampi(f.x+43*f.dir,Stage.MIN_X,Stage.MAX_X)
		return f.age<22
	if f.act==21 and not f.descent and f.age>=20 and f.age<=26:
		f.x=clampi(f.x+34*f.dir,Stage.MIN_X,Stage.MAX_X)
	return false

const PALM=12
const STUN=120
const CUT_TURN=20
# From the enemy's front, accelerate across the strike, then skid to a stop.
const CUT_PATH=[0,0,0,0,0,0,0,0,15,44,101,169,251,353,470,584,652,691,714,724]

static func phantom(f:Dictionary,enemy:Dictionary)->void:
	var side:int=enemy.dir
	if enemy.x+side*365<Stage.MIN_X or enemy.x+side*365>Stage.MAX_X: side=-side
	f.cut_origin=Vector2i(enemy.x+side*365,enemy.y)
	f.cut_dir=-side
	f.echo_end=echo_at(f,19)

static func echo_at(f:Dictionary,age:int)->Vector2i:
	return Vector2i(clampi(f.cut_origin.x+f.cut_dir*CUT_PATH[clampi(age,0,19)],Stage.MIN_X,Stage.MAX_X),f.cut_origin.y)

static func begin_cut(f:Dictionary,enemy:Dictionary)->void:
	var side:int=enemy.dir
	if enemy.x+side*365<Stage.MIN_X or enemy.x+side*365>Stage.MAX_X:
		side=-side
	f.x=enemy.x+side*365
	f.y=enemy.y
	f.ground=enemy.ground
	f.vy=0
	f.dir=-side
	f.enemy_side=f.dir
	f.cut_origin=Vector2i(f.x,f.y)
	f.cut_dir=f.dir

static func cut_motion(f:Dictionary)->bool:
	if f.age>=CUT_TURN: return false
	var x:=clampi(f.cut_origin.x+f.cut_dir*CUT_PATH[f.age],Stage.MIN_X,Stage.MAX_X)
	f.vx=x-f.x
	f.x=x
	f.vy=0
	return true

static func drop(sim,f:Dictionary,enemy:Dictionary)->void:
	f.drop_at=Vector2i(enemy.x,enemy.y)
	f.splash=15
	sim.event("slam",enemy,0,"通灵")

static func confirm(sim,a:Dictionary)->void:
	a.chase=STUN
	sim.event("chase",a,STUN,"瞬身横斩")
