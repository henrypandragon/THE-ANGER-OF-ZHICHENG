extends RefCounted
const PACKS=[preload("res://characters/volt.gd").PROFILE,preload("res://characters/brass.gd").PROFILE,preload("res://characters/tong.gd").PROFILE,
	preload("res://characters/shengjun.gd").PROFILE,preload("res://characters/saber.gd").PROFILE,preload("res://characters/guoshi.gd").PROFILE,preload("res://characters/oracle.gd").PROFILE]
# Command, attack multiplier, startup, active, recovery, reach, push speed, launch, step, shape, animation cel.
const BASE=[
	["J",0.32,6,4,14,168,4,0,5,"cut",13],
	["J²",0.36,7,5,15,180,5,0,6,"cut",14],
	["J³",0.47,8,5,16,194,7,0,6,"cut",15],
	["J⁴",0.78,10,6,22,219,30,-16,8,"wall",17],
	["上 J",0.58,9,6,17,181,5,-31,5,"rise",10],
	["下 J",0.51,8,6,16,209,6,0,4,"low",11],
	["前 J",0.53,10,6,17,183,6,0,13,"cut",15],
	["O + 后 J",0.52,8,6,18,250,9,0,-9,"cut",14],
	["空 J",0.37,6,6,12,193,3,-9,6,"air",13],
	["空 J²",0.44,6,6,13,208,4,-6,6,"air",14],
	["空 J³",0.66,8,6,18,235,19,20,5,"slam",16],
	["空 下 J",0.80,8,9,17,182,6,32,5,"slam",16],
	["J + U",0.86,19,7,25,234,12,-6,5,"break",17],
	["U",0.50,15,5,23,620,5,0,0,"bolt",3],
	["上 U",0.78,11,8,20,220,4,-27,5,"rise",10],
	["下 U",0.73,14,8,22,240,3,-11,3,"ring",11],
	["前 U",0.85,13,7,22,228,10,-5,17,"thrust",3],
	["O + 后 U",0.69,11,7,21,330,9,-8,-10,"fade",4],
	["空 U",0.72,9,8,21,350,14,10,6,"air",16],
	["I",1.36,10,8,25,372,27,-15,12,"wall",15],
	["上 I",1.18,12,11,29,395,21,-34,10,"storm",10],
	["下 I",3.25,16,10,34,545,36,-23,12,"final",17],
	["防反 前 U",1.26,3,8,16,315,8,-5,18,"counter",3],
	["O + U",0.40,6,5,17,167,7,0,4,"cut",15]
]

const UTILITY={
	"oracle":["道法自然","获得 2 珠并回复 15% 最大生命。10 秒内增伤 15%、减伤 10%。冷却 10 秒。"],
	"mark":["易位","命中留印后瞬移至对手身后，1.5 秒内追击命中，6 秒内攻击 ×1.15、暴击率升至 50%。"],
	"ammo":["装填","补满枪剑弹药，远程射击消耗弹药。"],
	"roar":["战吼","地面蓄势 0.6 秒，可打断。6 秒内拳尺攻击力 +20%、跑速 +10%、暴击率升至 30%，火浪更远。冷却 15 秒。"],
	"shengjun":["整理教案","强化下次粉笔投掷，射程增加 300。冷却 10 秒。"],
	"saber":["风王疾步","向前快速突进，短暂无敌。冷却 5 秒。"],
	"guoshi":["穿身墨步","穿过对手切换位置，短暂无敌。冷却 4 秒。"]
}
const BASIC={
	"oracle":"消耗 3 珠，单手结印 0.4 秒。使对手倒错 3 秒，左右输入互换。冷却 8 秒。",
	"mark":"释放雷印攻击。命中后可按空格易位，也可继续攻击带印目标回血。",
	"ammo":"消耗一发弹药远程射击。弹药耗尽时按空格装填。",
	"roar":"召出戒尺横扫。下 + U 使出「我放火」，火浪沿平台向前推进。",
	"shengjun":"向前掷出粉笔，命中叠毒。先整理教案可扩大威胁范围。",
	"saber":"以风刃切入中距离，命中后可衔接特殊技。",
	"guoshi":"地面拍地召出一只奶龙，召唤全程霸体。生命 2000，每秒流失 100，可被攻击，不回血。可被敌人锁定，己方限一只，变身后保留。"
}
static func configure(pack:Dictionary)->void:
	var dragon:bool=pack.has("move_multiplier")
	var utility:Array=["弹跳扑进","弹跳向前扑进。冷却 3 秒。"] if dragon else UTILITY[pack.trait]
	pack.utility={"name":utility[0],"desc":utility[1]}
	pack.basic={"name":pack.moves[13].name,"desc":"瞬移至对手面前，蓄力冲拳，可被打断。冷却 5 秒。" if dragon else BASIC[pack.trait]}
	pack.visible_moves=[]
	for skill in [pack.ultimate,pack.get("awakened",{})]:
		if skill and not "霸体" in skill.desc: skill.desc+=" 施放全程霸体，仍会受到伤害。"
	for id in pack.moves.size():
		if id in [4,5,14] or (pack.trait in ["guoshi","oracle"] and id in [15,16,17,18,23]): continue
		pack.visible_moves.append(id)
	pack.routes=["J → J → J → J","J → J → 上 I","防反 → 前 U → 下 I"]
	match pack.trait:
		"oracle": pack.routes.append("空格 → I → J  星轨横断")
		"mark": pack.routes.append("U → 空格 → J → J")
		"ammo": pack.routes.append("I → J → J → J")
		"roar": pack.routes.append("空格 → J → J → 前 U → I")
		"shengjun": pack.routes.append("I → J → J → 下 I")
		"saber": pack.routes.append("下 I → 前 U → J")
		"guoshi": pack.routes.append("I → J  瞬身崩拳" if dragon else "I → J  瞬身横斩")

static func build(packs:Array=PACKS)->Array:
	var result: Array=[]
	var ids: Dictionary={}
	for profile in packs:
		assert(not ids.has(profile.id) and profile.names.size()==BASE.size())
		ids[profile.id]=true
		var pack:Dictionary=profile.duplicate(true)
		pack.cels=[]
		pack.body_ratios=[]
		pack.sequences={}
		var clips:Dictionary=pack.get("clips",{}).duplicate()
		clips.merge(pack.get("support",{}),true)
		for action in clips:
			pack.sequences[action]=[]
			var ratios:Array=pack.get("body_fit",{}).get(action,[])
			assert(ratios.is_empty() or ratios.size()==clips[action].size())
			for frame in clips[action]:
				pack.body_ratios.append(1.0 if ratios.is_empty() else ratios[pack.sequences[action].size()])
				pack.sequences[action].append(18+pack.cels.size())
				pack.cels.append(frame)
		pack.moves=[]
		assert(pack.stats.hp>0 and pack.stats.atk>0 and pack.stats.def>=0 and pack.stats.def<=100 and pack.stats.pen>=0 and pack.stats.power in [100,300])
		assert(pack.names[19]==pack.special.name and pack.names[21]==pack.ultimate.name)
		for skill in [pack.passive, pack.special, pack.ultimate]:
			assert(not skill.desc.is_empty() and not skill.name.is_empty())
		for i in BASE.size():
			var r=BASE[i]
			var move={"name":pack.names[i],"cmd":r[0],"ratio":r[1],"start":r[2],"active":r[3],
				"end":r[4],"reach":r[5],"push":r[6],"lift":r[7],"step":r[8],"kind":r[9],"pose":r[10],
				"cost":100 if i==19 else 0,"rounds":0,"effect":""}
			if pack.trait=="ammo":
				if i in [13,16,17,18]:
					move.rounds=1
					move.ratio=snappedf(move.ratio+0.19,0.01)
					move.reach+=165
					move.kind="shot"
					move.pose=3
				if i==15:
					move.effect="fuse"
				if i==16:
					move.step=15
				if i==22:
					move.ratio=1.52
			elif pack.trait=="mark" and i in [13,15,17,18]:
				move.effect="mark"
			if i in pack.get("overrides",{}):
				move.merge(pack.overrides[i],true)
			# Apply form scaling once so the command list and simulation share the same ratios.
			move.resource="ultimate" if i==21 else ("power" if move.cost else "free")
			if pack.has("move_multiplier") and i not in [13,19,21]:
				move.ratio=snappedf(move.ratio*pack.move_multiplier,0.001)
			assert(move.ratio>=0.0 and not move.has("damage"))
			pack.moves.append(move)
		if pack.trait=="ammo":
			pack.chase=pack.moves[6].merged({"name":"越界横断","ratio":1.15,"start":5,"active":8,"end":16,"reach":318,"push":-18,"lift":0,"step":40,"kind":"crossing"},true)
		if pack.trait=="oracle":
			pack.chase=pack.moves[6].merged({"name":"星轨横断","kind":"crossing","ratio":1.72,"step":41,"start":5,"active":9,"end":15,"reach":322,"push":18},true)
		if pack.trait=="guoshi" and pack.has("alternate"):
			pack.chase=pack.moves[6].merged({"name":"瞬身横斩","ratio":1.70,"start":12,"active":5,"end":14,"reach":292,"push":12,"lift":-8,"step":0,"kind":"ink_cut","cmd":"通灵命中 → J"},true)
		if pack.has("alternate"):
			var alt:Dictionary=profile.merged(profile.alternate,true)
			alt.erase("alternate")
			pack.dragon=build([alt])[0]
			# The summoned companion keeps its own v0.8.2 attacks.
			pack.companion=pack.dragon.duplicate()
			pack.companion.moves=pack.dragon.moves.duplicate(true)
			for i in [0,2,6,15]:
				var base:float=alt.overrides.get(i,{}).get("ratio",BASE[i][1])
				pack.companion.moves[i].ratio=snappedf(base*1.50,0.001)
		configure(pack)
		result.append(pack)
	return result
