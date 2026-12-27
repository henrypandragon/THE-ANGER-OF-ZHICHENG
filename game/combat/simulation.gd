extends RefCounted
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
const GRADES=["D","C","B","A","S","SS","SSS"]
const THRESHOLDS=[4000,6000,7000,8000,9000,9500]
var roster:Array
var fighters:Array=[]
var events:Array=[]
var frame:=0
var left:=CLOCK
var freeze:=0
var result:=-1
var training:=false
var score: Array=[]
var last_hit:=0
var best_string:=0
var dance:Dictionary={}

func _init(packs:Array=[],a:=0,b:=1,practice:=false):
	roster=Registry.build() if packs.is_empty() else packs
	training=practice
	fighters=[spawn(a,0),spawn(b,1)]
	score=[blank(),blank()]

static func blank()->Dictionary:
	return {"damage":0,"taken":0,"hits":0,"casts":0,"chain":0,"parry":0,"aerial":0,"resource":0,"best":0,"peak":0,"seen":{}}

static func breakdown(s:Dictionary)->Array:
	var damage:=mini(6000,s.damage*3)
	var tech:=mini(1200,s.chain)+mini(1000,s.parry*200)+mini(800,s.aerial)+mini(400,s.resource)+maxi(0,600-s.taken/3)
	var total:=damage+tech
	return [damage,tech,total,GRADES[THRESHOLDS.bsearch(total,false)]]

func spawn(id:int,seat:int)->Dictionary:
	var p=roster[id]
	return {"id":id,"seat":seat,"x":610+seat*700,"y":FLOOR,"dir":1-2*seat,"vx":0,"vy":0,
		"enemy_side":1-2*seat,
		"ground":true,"air":1,"dash":0,"airdash":true,"drop":0,"hp":1000,"guard":100,"spent":0,
		"power":300 if training else 100,"ammo":p.ammo,"mark":0,"fuse":0,"parry":0,"window":0,
		"act":-1,"age":0,"connected":false,"blocked":false,"defend":false,"stun":0,"invul":0,
		"lock":0,"status":"","held":0,"buffer":0,"ttl":0,"last_j":-99,"last_u":-99,"last_l":-99,"last_o":-99,
		"combo":0,"combo_dmg":0,"bounces":0,"lifts":0,"floor_hit":false,"down":0,"used":false,
		"delay":0,"cancel":false,"intent":0,"walk":0,"glow":0,"last_move":-1,"repeat":0,
		"roar":0,"roar_cd":0,"wave":0,"confirm":0,"float_ticks":0,"guard_cd":0,"follow":0}

func snapshot()->Dictionary:
	return {"fighters":fighters.duplicate(true),"left":left,"freeze":freeze,"frame":frame,"result":result,
		"score":score.duplicate(true),"last_hit":last_hit,"best_string":best_string,"training":training,
		"dance":dance.duplicate(true)}

func restore(s:Dictionary)->void:
	for k in s:
		set(k,s[k].duplicate(true) if s[k] is Array or s[k] is Dictionary else s[k])
	events.clear()

func event(kind:String,f:Dictionary,value:=0,tag:="")->void:
	events.append({"type":kind,"who":f.seat,"at":Vector2(f.x,f.y-117),"n":value,"tag":tag})

func ingest(f:Dictionary,mask:int)->void:
	var edge:int=mask & ~f.held
	f.held=mask
	if edge&B.SHORTCUTS:
		# An explicit shortcut never becomes a J+U guard break or a down move.
		var action:=B.I if edge&B.TWO_BAR else (B.U if edge&B.ANTI_AIR else B.J)
		f.buffer=B.UP|action|(mask&(B.LEFT|B.RIGHT))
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
	if edge&~B.DIR:
		f.buffer=edge|(mask&B.DIR)
		f.ttl=BUFFER_FRAMES

# Side changes during a move are consumed only when it ends. Deliberately
# running or dashing past someone, however, is not a cue to turn around.
func face_crossing(f:Dictionary,enemy:Dictionary)->void:
	var side:=signi(enemy.x-f.x)
	if side==0 or side==f.enemy_side: return
	if f.act>=0 or f.stun or f.down or f.lock: return
	if not f.dash and not f.walk:
		f.dir=side
	f.enemy_side=side

func step(one:int,two:int)->void:
	events.clear()
	if result>=0: return
	frame+=1
	if not dance.is_empty():
		tick_dance()
		return
	ingest(fighters[0],one)
	ingest(fighters[1],two)
	if freeze>0:
		freeze-=1
		return
	if not training: left-=1
	# Respect the last voluntary facing, including after releasing the stick.
	for f in fighters:
		face_crossing(f,fighters[1-f.seat])
	for f in fighters:
		advance(f,fighters[1-f.seat])
	for f in fighters:
		motion(f)
	separate()
	for f in fighters:
		face_crossing(f,fighters[1-f.seat])
	var hits:=[false,false]
	for f in fighters:
		var other=fighters[1-f.seat]
		if f.act>=0 and not f.connected and not other.invul and hitbox(f).intersects(hurtbox(other)):
			hits[f.seat]=true
	# Snapshot the move IDs before either hit can interrupt its counterpart.
	if hits[0] and hits[1]:
		var first=fighters[0].act
		var second=fighters[1].act
		strike(fighters[0],fighters[1],first)
		strike(fighters[1],fighters[0],second)
	elif hits[0] or hits[1]:
		var i:=int(hits[1])
		strike(fighters[i],fighters[1-i],fighters[i].act)
	if dance.is_empty(): settle()

func settle()->void:
	# Simultaneous knockouts, fuses and the round timer settle once all
	# damage from the current logic frame has been applied.
	for f in fighters:
		if f.fuse==1:
			var owner=fighters[1-f.seat]
			if not f.invul:
				damage(owner,f,58)
				event("detonate",f,58,"引爆")
				f.glow=8
				freeze=maxi(freeze,5)
	for f in fighters:
		if training:
			f.power=300
			f.ammo=roster[f.id].ammo
			if not f.stun: f.hp=1000
		elif f.hp<=0 or left<=0:
			var diff:int=fighters[0].hp-fighters[1].hp
			result=2 if diff==0 else int(diff<0)

func clear_combo(f:Dictionary)->void:
	f.combo=0
	f.combo_dmg=0
	f.lifts=0
	f.bounces=0
	f.floor_hit=false
	f.used=false

func advance(f:Dictionary,enemy:Dictionary)->void:
	var p=roster[f.id]
	var key:int=f.buffer if f.ttl>0 else 0
	var axis:=B.horizontal(f.held)
	for k in ["drop","invul","mark","fuse","delay","glow","spent","window","parry","ttl","confirm","guard_cd","follow","roar","roar_cd"]:
		if f[k]>0: f[k]-=1
	f.walk=0
	f.defend=false
	if f.stun>0 or f.down>0:
		if key&(B.L|B.O)==(B.L|B.O) and f.stun and f.combo and f.power>=100 and not f.used:
			# Burst ends the old string. The following invulnerability outlasts lockout.
			clear_combo(f)
			f.used=true
			f.ttl=0
			f.stun=0
			f.invul=24
			f.power-=100
			f.vx=-17*f.dir
			f.vy=-13
			f.lock=10
			f.status="escape"
			enemy.vx=-enemy.dir*19
			event("escape",f,0,"脱连")
			score[f.seat].resource+=60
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
		var old=p.moves[f.act]
		f.age+=1
		if f.age==old.start:
			if old.kind=="flame":
				f.wave=Stage.fire_limit(f.x,f.y,f.dir,780 if f.roar else 600)
				event("ignite",f)
			event("swing",f,f.act)
		if f.age>=old.start+old.active+old.end:
			f.act=-1
		elif key&(B.J|B.U)==(B.J|B.U) and f.age<=CHORD_GRACE and not f.connected and f.act in [0,4,5,6,7,13,14,15,16,17,23]:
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
		if p.trait=="mark" and f.mark>0:
			f.x=clampi(enemy.x+signi(enemy.x-f.x)*143,MIN_X,MAX_X)
			# Leave space at the wall instead of placing both fighters on top of one another.
			if absi(f.x-enemy.x)<123:
				enemy.x=f.x-signi(f.x-enemy.x if f.x!=enemy.x else f.dir)*123
			f.y=enemy.y
			f.ground=enemy.ground
			f.dir=1 if enemy.x>f.x else -1
			f.vx=0
			f.vy=0
			f.invul=9
			f.mark=0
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
		var id:=command(f,key)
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
			if f.guard_cd==0: f.parry=p.get("parry_frames",PARRY_FRAMES)
			f.guard_cd=14
			f.ttl=0
		return
	f.walk=axis
	if axis:
		f.dir=axis
	f.vx=axis*(p.speed+int(f.roar>0))
	if not f.ground and f.held&B.DOWN:
		f.vy=maxi(21,f.vy)

func cancel_ok(f:Dictionary,k:int)->bool:
	if not f.connected or f.blocked: return false
	var m=roster[f.id].moves[f.act]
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
	if f.ground and axis<0 and key&B.O: return 17 if key&B.U else 7
	if key&B.U:
		if f.window and axis>0: return 22
		if key&B.O: return 23
		if not f.ground: return 18
		if key&B.UP: return 14
		if key&B.DOWN: return 15
		return 16 if axis!=0 else 13
	if not f.ground:
		if key&B.DOWN: return 11
		return f.act+1 if f.act in [8,9] else 8
	if key&B.UP: return 4
	if key&B.DOWN: return 5
	if f.act in [0,1,2]: return f.act+1
	return 6 if axis!=0 else 0

func start_move(f:Dictionary,id:int)->void:
	var m=roster[f.id].moves[id]
	f.cancel=f.act>=0
	f.act=id
	f.age=0
	f.ttl=0
	f.connected=false
	f.blocked=false
	f.confirm=0
	f.power-=m.cost
	f.ammo-=m.rounds
	f.vx=0
	if f.last_move==id: f.repeat+=1
	else: f.repeat=0
	f.last_move=id
	if id==22: f.window=0
	if id==11: f.vy=23
	elif not f.ground and not f.follow and f.float_ticks<12: f.vy=mini(f.vy,0)
	score[f.seat].casts+=1
	event("move",f,id,m.name)

func motion(f:Dictionary)->void:
	var old:int=f.y
	if f.act>=0:
		var m=roster[f.id].moves[f.act]
		f.vx=f.dir*m.step if f.age<=m.start and not f.connected else 0
	if f.dash==0:
		# A whiff can briefly hang, never reset gravity indefinitely on repeated inputs.
		if not f.ground and f.act in [8,9,10,18] and not f.connected and not f.follow and f.float_ticks<12:
			f.vy=0
			f.float_ticks+=1
		else: f.vy=mini(39,f.vy+2)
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
	if not f.drop:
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
	var a=fighters[0]
	var b=fighters[1]
	if absi(a.y-b.y)>157 or a.dash or b.dash: return
	if a.x>b.x:
		a=fighters[1]
		b=fighters[0]
	var gap:int=123-(b.x-a.x)
	if gap<=0: return
	a.x=clampi(a.x-gap/2,MIN_X,MAX_X-123)
	b.x=a.x+123

func hurtbox(f:Dictionary)->Rect2i:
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
	var m=roster[f.id].moves[f.act]
	if f.age<m.start or f.age>=m.start+m.active: return Rect2i()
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

func damage(a:Dictionary,d:Dictionary,amount:int)->int:
	var actual:=mini(d.hp,amount)
	d.hp-=actual
	score[a.seat].damage+=actual
	score[d.seat].taken+=actual
	last_hit=actual
	return actual

func apply_contact(a:Dictionary,d:Dictionary,amount:int)->int:
	var n:=damage(a,d,amount)
	d.combo_dmg+=n
	best_string=maxi(best_string,d.combo_dmg)
	score[a.seat].peak=maxi(score[a.seat].peak,d.combo_dmg)
	return n

func dance_contact(cut:Dictionary,index:int)->int:
	# Round cumulative damage, not individual hits. Even at one HP the
	# finishing blow is the last cue, and the six amounts add up exactly.
	var count:int=PIPE_CUES.size() if dance.get("pipes",false) else DANCE_CUES.size()
	var amount:int=cut.total*(index+1)/count-cut.total*index/count
	return apply_contact(fighters[cut.who],fighters[cut.victim],amount)

func tick_dance()->void:
	# Preserve hitstop, knockback, meters, pending inputs and timers until
	# the cut-in is over. The replay cursor still advances every tick.
	dance.tick+=1
	var pipes:bool=dance.get("pipes",false)
	if dance.tick>=(PIPE_FRAMES if pipes else DANCE_FRAMES):
		dance={}
		settle()
		return
	var index:=(PIPE_CUES if pipes else DANCE_CUES).find(dance.tick)
	if index<0: return
	dance.index=index
	for cut in dance.cuts:
		var n:=dance_contact(cut,index)
		event("flurry",fighters[cut.victim],n,cut.label)

func strike(a:Dictionary,d:Dictionary,id:int)->void:
	var m=roster[a.id].moves[id]
	var book=score[a.seat]
	a.connected=true
	a.confirm=ACTIVE_RECOVERY
	if d.defend:
		if d.x!=a.x: d.dir=signi(a.x-d.x)
		if d.parry>0:
			d.parry=0
			d.window=26
			d.power=mini(300,d.power+38)
			d.ammo=mini(roster[d.id].ammo,d.ammo+1)
			a.act=-1
			a.stun=26
			a.vx=-a.dir*6
			score[d.seat].parry+=1
			event("parry",d,0,"完美防反")
			freeze=9
			return
		d.guard=maxi(0,d.guard-(110 if id==12 else 15+m.damage/6))
		d.spent=47
		if d.guard:
			a.blocked=true
			d.vx=a.dir*9
			d.x=clampi(d.x+a.dir*26,MIN_X,MAX_X)
			d.power=mini(300,d.power+8)
			event("block",d)
			freeze=4
			return
		d.guard=60
		event("break",d,0,"破防")
	d.stun=42 if d.defend else (30 if m.lift<0 else 24)
	d.defend=false
	d.down=0
	d.dash=0
	d.act=-1
	d.status=""
	d.lock=0
	d.ttl=0
	d.glow=6
	d.vx=a.dir*m.push
	d.vy=m.lift
	if m.lift<0:
		d.lifts+=1
		d.ground=false
		if d.lifts>3: d.vy=14
	d.combo+=1
	if d.combo>=MAX_STRING or d.lifts>4:
		d.stun=16
		d.invul=32
		d.vx=a.dir*27
		d.vy=18
	var raw:int=m.damage
	if a.roar and id not in [15,21]: raw=roundi(raw*1.12)
	var total:=mini(d.hp,raw*maxi(48,108-d.combo*8)/100)
	var n:int
	if id==21 and roster[a.id].trait in ["ammo","roar"]:
		# Two simultaneous finishers can share the same time line without
		# overwriting the other fighter's damage or deciding a winner early.
		if dance.is_empty():
			dance={"pipes":m.kind=="pipes","who":a.seat,"victim":d.seat,"tick":0,"index":0,"cuts":[]}
		var cut:={"who":a.seat,"victim":d.seat,"label":m.name,"total":total}
		dance.cuts.append(cut)
		n=dance_contact(cut,0)
	else:
		n=apply_contact(a,d,total)
	book.best=maxi(book.best,d.combo)
	book.hits+=1
	var seen:int=book.seen.get(id,0)
	book.seen[id]=seen+1
	book.chain+=maxi(0,85-20*seen)+mini(d.combo-1,5)*maxi(0,17-4*seen)
	if a.cancel or not a.ground:
		book.aerial+=maxi(0,90-15*seen)
	if m.cost>0: book.resource+=maxi(0,m.cost/2-seen*20)
	if m.cost==0: a.power=mini(300,a.power+18+total/6)
	d.power=mini(300,d.power+12+total/4)
	if m.effect=="mark": a.mark=210
	if m.effect=="fuse": d.fuse=47
	freeze=maxi(freeze,15 if id==21 else (9 if m.cost else (6 if id>=12 else (4 if m.damage>=60 else 2))))
	event("hit",d,n,m.name)
	if id==21: event("finish",a,n,m.name)
