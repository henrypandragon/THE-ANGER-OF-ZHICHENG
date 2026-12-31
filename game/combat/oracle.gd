extends RefCounted
const INTRO=48
const REVEAL=18
const MAX_BEADS=8
const LEFT=-480
const RIGHT=2400
static var primes:=PackedByteArray()

static func prepare_primes(limit:int)->void:
	if primes.size()>limit: return
	primes.resize(maxi(8192,limit+1))
	primes.fill(1)
	primes[0]=0
	primes[1]=0
	for n in range(2,int(sqrt(primes.size()))+1):
		if primes[n]:
			for k in range(n*n,primes.size(),n): primes[k]=0

static func active(sim)->bool:
	return sim.fighters[0].realm>0 or sim.fighters[1].realm>0

static func trapped(sim,f:Dictionary)->bool:
	return sim.fighters[1-f.seat].realm>0

static func confine(sim,entering:=false)->void:
	if not active(sim): return
	for f in sim.fighters+sim.allies:
		if f.is_empty(): continue
		f.x=clampi(f.x,sim.realm_bounds.x,sim.realm_bounds.y)
		if entering:
			f.y=sim.FLOOR
			f.vy=0
			f.ground=true
			f.landing=sim.FLOOR

static func tick(sim)->void:
	for f in sim.fighters:
		if f.invert: f.invert-=1
		if f.id!=6: continue
		for key in ["invert_cd","grace","warp_exit"]:
			if f[key]>0: f[key]-=1
		f.bead_clock+=1
		if f.bead_clock==210:
			f.bead_clock=0
			f.beads=mini(MAX_BEADS,f.beads+1)
		if not f.realm: continue
		var d:Dictionary=sim.fighters[1-f.seat]
		# Decide once from pre-tick HP. Bonus ticks never trigger another primality lookup.
		if d.hp>0:
			prepare_primes(d.hp)
			var packets:=5 if primes[d.hp] else 1
			for i in packets:
				if d.hp<=0: break
				f.true_hits+=sim.damage(f,d,1)
# Keep the movement and escape rules active through the last damage tick.
static func finish_tick(sim)->void:
	for f in sim.fighters:
		if not f.realm or f.reveal_ticks: continue
		f.realm-=1
		if not active(sim):
			f.warp_exit=24
			sim.event("realm_end",f,f.true_hits,"数域消散")

static func begin(sim,f:Dictionary)->void:
	var entering:=not active(sim)
	f.realm_size=180+30*f.spent_beads
	f.realm=f.realm_size
	f.reveal_ticks=REVEAL
	f.true_hits=0
	if entering:
		# Slide the usual arena under the pair. Widen only for unusually long gaps.
		var lo:=mini(sim.fighters[0].x,sim.fighters[1].x)
		var hi:=maxi(sim.fighters[0].x,sim.fighters[1].x)
		var span:=maxi(RIGHT-LEFT,hi-lo)
		var start:=clampi(LEFT,hi-span,lo)
		sim.realm_bounds=Vector2i(start,start+span)
	confine(sim,entering)
	sim.event("realm_start",f,f.realm,"数域")

static func spend(f:Dictionary,id:int)->void:
	f.empowered=id==3 and f.beads>0
	if f.empowered: f.beads-=1
	if id==13:
		f.beads-=3
		f.invert_cd=480
	elif id==19:
		f.chase=0
		f.beads-=1
	elif id==21:
		f.spent_beads=f.beads
		f.beads=0

static func orb(sim,f:Dictionary)->Dictionary:
	for shot in sim.projectiles:
		if shot.kind=="meteor" and shot.who==f.seat and shot.cast==f.orb_cast: return shot
	return {}

static func blink(sim,f:Dictionary)->void:
	var shot:=orb(sim,f)
	f.beads-=1
	f.x=clampi(shot.x,sim.MIN_X,sim.MAX_X)
	f.y=mini(sim.FLOOR,shot.y+110)
	f.ground=f.y==sim.FLOOR or (not active(sim) and sim.LEDGES.any(func(r):return r.position.y==f.y and f.x>=r.position.x and f.x<=r.end.x))
	f.vy=0
	sim.event("blink",f)
