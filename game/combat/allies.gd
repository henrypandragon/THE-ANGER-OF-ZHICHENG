extends RefCounted
const SCALE=0.88
const HEIGHT=195
const HALF_WIDTH=94
const STATS={"crit":0,"hp":2000,"def":8,"pen":5,"atk":120}
const Stage=preload("res://combat/skybridge.gd")

# Companion identity and AI timers live entirely inside the rollback snapshot.
static func create(sim,owner)->void:
	var a=sim.spawn(5,owner.seat)
	a.merge({"uid":2+sim.frame*2+owner.seat,"helper":true,"dragon":true,"hp":2000,"power":0,
		"x":clampi(owner.x+owner.dir*130,Stage.MIN_X,Stage.MAX_X),"y":owner.y,"dir":owner.dir,
		"wait":15,"turn":0,"life":0,"last_cast":-1,"last_wave":-1,"landing_x":owner.x},true)
	sim.allies[owner.seat]=a
	sim.event("pounce",a,0,"由良由良")

static func contact(sim,f,box:Rect2i,shot:Dictionary={})->void:
	var a=sim.allies[1-f.seat]
	if a.is_empty() or a.hp<=0 or not box.intersects(sim.hurtbox(a)): return
	var pet:bool=f.get("helper",false)
	var cast:int=-2-f.turn if pet else shot.get("cast",sim.score[f.seat].casts)
	var wave:int=shot.get("index",-1)
	if a.last_cast==cast and a.last_wave==wave: return
	a.last_cast=cast
	a.last_wave=wave
	var m=sim.move_of(f) if shot.is_empty() else sim.profile(f).moves[shot.id]
	var ratio:float=shot.get("ratio",m.ratio)
	if f.id==6 and f.act==3 and not f.empowered and shot.is_empty(): ratio=0.78
	if shot.get("kind","")=="barrage": ratio/=6.0
	if f.roar and shot.get("id",f.act) not in [15,21]: ratio*=sim.profile(f).roar_multiplier
	var n:=mini(a.hp,sim.packet_damage(f,a,roundi(sim.scaled(f,a,ratio))))
	if pet:
		f.connected=true
	elif f.target_uid==a.uid and (shot.is_empty() or (f.act==shot.id and cast==sim.score[f.seat].casts)):
		f.connected=true
		f.confirm=sim.ACTIVE_RECOVERY
		if f.act==19:
			f.chase_uid=a.uid
			if m.kind=="summon": sim.Twins.confirm(sim,f)
			elif m.kind=="specter": f.chase=120
			elif sim.profile(f).trait=="ammo": f.chase=240
	if m.effect=="mark":
		f.mark_uid=a.uid
		f.mark=210
	elif f.trail and f.act!=21:
		f.trail=0
		f.boost=360
		sim.event("boost",f,360,sim.profile(f).passive.name)
	a.hp-=n
	a.act=-1
	a.stun=120 if m.kind=="summon" else 12
	a.vx=signi(a.x-f.x)*9
	sim.event("pet_hit",a,n)
	if not a.hp: sim.allies[a.seat]={}

static func step(sim)->void:
	for a in sim.allies:
		if a.is_empty(): continue
		a.life+=1
		if a.life%60==0: a.hp-=100
		if a.hp<=0 or sim.fighters[a.seat].hp<=0:
			sim.allies[a.seat]={}
			continue
		var target=sim.target(a)
		var dx:int=target.x-a.x
		var dy:int=target.y-a.y
		a.drop=maxi(0,a.drop-1)
		a.wait=maxi(0,a.wait-1)
		a.walk=0
		if a.stun:
			a.stun-=1
			a.vx=signi(a.vx)*maxi(0,absi(a.vx)-2)
			a.act=-1
		elif a.act>=0:
			a.age+=1
			var m=sim.move_of(a)
			if a.age>=m.start+m.active+m.end:
				a.act=-1
				a.wait=26
		else:
			a.aim_uid=target.get("uid",-1)
			if dx: a.dir=signi(dx)
			a.vx=0
			if a.ground and dy<=-210 and absi(dx)<570:
				a.landing_x=Stage.next_landing(a.x,a.y,target.x)
				if absi(a.landing_x-a.x)<=145:
					a.vy=-36
					a.ground=false
				else: a.vx=signi(a.landing_x-a.x)*9
			elif a.ground and dy>=220 and a.y<Stage.FLOOR: a.drop=14
			if not a.ground and dy<0: a.vx=clampi(a.landing_x-a.x,-9,9)
			elif not a.vx and absi(dx)>132: a.vx=a.dir*9
			if a.vx: a.walk=1
			if not a.wait and absi(dx)<=190 and absi(dy)<130:
				a.act=[0,2,6,15][a.turn%4]
				a.target_uid=a.aim_uid
				a.turn+=1
				a.connected=false
				a.age=0
		sim.motion(a)
		if a.act>=0 and not a.connected and not target.invul and sim.hitbox(a).intersects(sim.hurtbox(target)):
			if target.get("helper",false):
				contact(sim,a,sim.hitbox(a))
				continue
			sim.strike(a,target,a.act)
			if target.stun and not target.bound and not target.seal: target.stun=mini(target.stun,15)
