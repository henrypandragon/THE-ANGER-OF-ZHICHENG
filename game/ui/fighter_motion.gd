extends RefCounted

# Local presentation clocks, driven by the same 60 Hz steps as replay.
# A timeline points to real drawings. Position, recoil and ribbon trails are separate.
const Tong=preload("res://characters/tong.gd")
const Fresh=preload("res://characters/fresh_frames.gd")
const LABELS={"chalk":"教案与投掷","wind":"风王疾步","boxing":"拳击","ruler":"戒尺","roar":"战吼","flame":"我放火","pipes":"万管归宗","airbox":"空中追击","idle":"待机","walk":"奔跑","slash":"正手斜斩","reverse":"反撩回斩","cross":"交叉斩","air":"空中追击","jump":"起跳与落地","hurt":"受击","fire":"刺剑开火","dance":"刀剑乱舞","execution":"处置",
	"lesson":"戒掌与点名","discipline":"训诫与重压","seal":"试卷封印","acid":"硫酸倾覆",
	"knight":"骑士剑术","aura":"升风与破阵","excalibur":"Excalibur","awaken":"真名解放","barrage":"圣剑连斩"}
const CUES=[0,14,26,42,55,72]
# Body order follows the clean clip. Entries 16+ select the new grip sheets.
const DANCE_KEYS=[[0,16],[4,17],[7,2],[10,3],[14,18],[20,19],[23,5],
	[26,13],[30,19],[33,18],[37,8],[40,9],[42,20],[45,21],[49,19],
	[52,10],[55,22],[59,11],[62,12],[65,23],[69,15],[72,23]]
var cel:=0
var facing:=1
var walk_distance:=0.0
var last_x:=0
var was_grounded:=true
var was_moving:=false
var last_dir:=0
var landed:=0
var rest:=0
var hurt_age:=0
var brake:=0
var previous_hp:=1000
var settle:=0
var step_phase:=-1

static func at(pack:Dictionary,key:String,i:int,fallback:int)->int:
	var a:Array=pack.sequences.get(key,[])
	return a[clampi(i,0,a.size()-1)] if not a.is_empty() else fallback

static func action_key(pack:Dictionary,id:int)->String:
	if pack.trait=="ammo":
		if id in [13,16,17,18,22]: return "fire"
		if id in [3,12,19,20,21]: return "cross"
	if id in [8,9,10,11,18]: return "air"
	if id in [1,4,7,14,20]: return "reverse"
	if id in [2,3,12,19,21]: return "cross"
	if id in [0,5,6,15,23]: return "slash"
	return ""

static func dance_cel(pack:Dictionary,tick:int)->int:
	var index:=0
	for key in DANCE_KEYS:
		if key[0]>tick: break
		index=key[1]
	if index>=16: return at(pack,"execution",index-16,5)
	return at(pack,"dance",index,[12,12,13,11,11,13,14,10,12,17,1,3,10,14,11,5][index])

static func attack(f:Dictionary,pack:Dictionary,completed:bool=false)->int:
	if f.act==6 and f.get("crossing",false):
		if f.age<5: return at(pack,"execution",3,3)
		if f.age<13: return at(pack,"slash",2+mini(3,(f.age-5)/2),15)
		return at(pack,"reverse",mini(5,3+(f.age-13)/3),14) if f.age<22 else 5
	var m=pack.moves[f.act]
	if pack.trait=="roar": return Tong.pose(f,m)
	if pack.trait in ["saber","shengjun"]: return Fresh.attack(f,m,pack.trait=="saber")
	var age:int=f.age
	var t:int=age-m.start
	var key:=action_key(pack,f.act)
	if pack.sequences.has("execution"):
		# The old last fire cel threw the head and shoulders behind the hips.
		# Let the thrust unwind at the wrist and return to guard on the same
		# recovery clock. An airborne shot returns to the falling pose.
		if key=="fire" and t>=0:
			if f.act==18:
				if t<m.active: return at(pack,"fire",2,3)
				return at(pack,"jump",4,8) if not f.ground else 5
			if t>=m.active+2:
				var recovery:int=t-m.active-2
				if f.act==16 and recovery<6: return at(pack,"fire",2 if recovery<3 else 1,3)
				if recovery<10: return at(pack,"fire",0,1) if f.act==16 else 17
				return 5
		if f.act==16 and t>=-5 and t<m.active+2:
			return at(pack,"execution",3 if t<0 else 6,3)
		if f.act in [13,17,22] and t>=-3 and t<m.active+2:
			return at(pack,"execution",7,3)
		if f.act==0 and t>=4 and t<m.active+8:
			return at(pack,"execution",2,2)
		if f.act==6 and t< -2: return at(pack,"execution",3,1)
		if f.act==19 and t>=0 and t<6: return at(pack,"execution",6,3)
	if pack.trait=="ammo" and pack.sequences.has("dance") and f.act in [3,15,19,20]:
		# The fourth cut turns through the target. Supers switch the leading hand.
		var chain:Array
		match f.act:
			3: chain=[8,9,10,12,13,14,15]
			15: chain=[0,1,3,4,5,6,7]
			19: chain=[7,8,9,10,11,12,15]
			_: chain=[0,4,5,6,7,8,9]
		if t<0: return at(pack,"dance",chain[mini(3,int(4.0*age/m.start))],12)
		if t<m.active+4: return at(pack,"dance",chain[4 if t<3 else (5 if t<6 else 6)],13)
		return 5 if t>m.active+10 else at(pack,"dance",chain[6],5)
	if f.act==21 and pack.trait=="ammo":
		if t<0: return at(pack,"dance",0 if age<m.start*0.54 else 1,12)
		if completed or f.connected:
			return dance_cel(pack,85) if t<m.active+9 else 5
	if key!="" and pack.sequences.has(key):
		var cells:Array=pack.sequences[key]
		var impact:int=pack.contacts[key]
		if t<0:
			var fraction:float=float(age)/m.start
			if key=="fire" and f.act==22 and age==0: return 2
			return cells[clampi(int(fraction*impact),0,impact-1)]
		var tail:int=t-m.active
		if tail>=m.end*0.77: return 5 if f.ground else 8
		if t<=1: return cells[impact]
		if f.act in [5,15] and t>=2 and tail<4: return at(pack,"execution",4,11)
		if f.act in [4,14] and t>=3 and tail<3: return at(pack,"execution",2,10)
		# Fast follow-through, longer recovery. Keep the point of contact during hit-stop.
		var span:=cells.size()-1-impact
		var k:=ceili(clampf(float(t-1)/(m.active+3),0,1)*span)
		return cells[mini(impact+k,cells.size()-1)]
	if t<0: return 2 if f.act==22 else (12 if age<m.start*0.32 else 1)
	if t<m.active+2: return m.pose
	return 4 if t<m.active+9 else (5 if f.ground else 8)

func update(f:Dictionary,pack:Dictionary,sim,seat:int)->void:
	facing=f.dir
	if pack.trait=="oracle":
		cel=preload("res://ui/sage_art.gd").pose(f,sim)
		previous_hp=f.hp
		return
	if pack.trait=="guoshi":
		cel=preload("res://ui/twin_motion.gd").pose(f,sim)
		previous_hp=f.hp
		return
	if not sim.dance.is_empty():
		var d=sim.dance
		if d.who==seat:
			if d.get("pipes",false): cel=[75,73,74,75,76,72,74,77][d.index]
			elif d.get("acid",false): cel=Fresh.acid(d.tick)
			else: cel=dance_cel(pack,d.tick)
		elif f.get("seal",0):
			cel=at(pack,"hurt",1,9)
		else:
			cel=at(pack,"hurt",[0,1,2,1,0,2,0,2][d.index],9)
		previous_hp=f.hp
		settle=10
		return
	if f.hp<previous_hp: hurt_age=0
	elif not sim.freeze: hurt_age+=1
	previous_hp=f.hp
	var moving:bool=f.walk!=0 and f.ground and f.act<0 and not f.stun
	if f.ground and not was_grounded: landed=6
	if was_moving and not moving: brake=4
	if not sim.freeze:
		landed=maxi(0,landed-1)
		brake=maxi(0,brake-1)
		settle=maxi(0,settle-1)
		if moving:
			if not was_moving or last_dir!=f.dir: walk_distance=0
			else: walk_distance+=absi(f.x-last_x)
			step_phase=int(walk_distance/24.0)%(9 if pack.trait in ["shengjun","saber"] else 8)
		else: step_phase=-1
		if f.act>=0 or moving or f.stun or f.dash or not f.ground or f.defend: rest=0
		else: rest+=1
	last_x=f.x
	last_dir=f.dir
	was_moving=moving
	was_grounded=f.ground
	if f.down or f.hp<=0:
		cel=at(pack,"hurt",3,9)
	elif f.get("seal",0):
		cel=at(pack,"hurt",1,9)
	elif f.stun:
		cel=at(pack,"hurt",2 if not f.ground else (1 if hurt_age<6 else 0),9)
	elif f.status=="roar": cel=[60,61,60,61,62,62][clampi((36-f.lock)/6,0,5)]
	elif f.roar>335 and f.act<0 and not moving and f.ground and not f.dash and not f.defend: cel=63+(360-f.roar)/9
	elif f.status=="reload": cel=5 if f.lock>14 else 1
	elif f.status=="prepare": cel=[21,72,73,74,24][clampi((20-f.lock)/4,0,4)]
	elif f.defend or (f.window and f.act<0):
		cel=at(pack,"hurt",7 if f.window else 6,2) if pack.trait in ["shengjun","saber"] else 2
		if pack.trait=="saber" and not f.window and not f.ground: cel=20
	elif f.act>=0: cel=attack(f,pack,settle>0)
	elif f.dash:
		cel=(25 if f.dash>2 else 26) if pack.trait=="saber" else at(pack,"walk",clampi(int((10-f.dash)*0.8),0,7),6)
	elif not f.ground:
		var phase:=1 if f.vy< -23 else (2 if f.vy< -7 else (3 if f.vy<8 else 4))
		if pack.trait in ["shengjun","saber"] and f.vy>18: phase=5
		cel=at(pack,"jump",phase,8)
	elif landed: cel=at(pack,"jump",(6 if landed>2 else 7) if pack.trait in ["roar","saber","shengjun"] else 5,5)
	elif moving: cel=at(pack,"walk",step_phase,6)
	elif brake: cel=at(pack,"jump",0,5)
	elif pack.sequences.has("idle"):
		if pack.trait in ["saber","shengjun"]:
			cel=at(pack,"idle",0 if rest%200<160 else 1,0)
		elif pack.trait in ["ammo","roar"]:
			var tick:=rest%224
			cel=at(pack,"idle",0 if tick<158 else (1 if tick<168 else (2 if tick<200 else 3)),0)
		else:
			var tick:=rest%132
			cel=at(pack,"idle",0 if tick<68 else (1 if tick<126 else (2 if tick<129 else 3)),0)
	else: cel=0
