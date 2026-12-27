extends RefCounted
const PACKS=[preload("res://characters/volt.gd").PROFILE,preload("res://characters/brass.gd").PROFILE,preload("res://characters/tong.gd").PROFILE]
# Command, damage, startup, active, recovery, reach, push speed, launch, step, shape, animation cel.
const BASE=[
	["J",32,6,4,14,168,4,0,5,"cut",13],
	["J²",36,7,5,15,180,5,0,6,"cut",14],
	["J³",47,8,5,16,194,7,0,6,"cut",15],
	["J⁴",78,10,6,22,219,30,-16,8,"wall",17],
	["上 J",58,9,6,17,181,5,-31,5,"rise",10],
	["下 J",51,8,6,16,209,6,0,4,"low",11],
	["前 J",53,10,6,17,183,6,0,13,"cut",15],
	["O + 后 J",52,8,6,18,250,9,0,-9,"cut",14],
	["空 J",37,6,6,12,193,3,-9,6,"air",13],
	["空 J²",44,6,6,13,208,4,-6,6,"air",14],
	["空 J³",66,8,6,18,235,19,20,5,"slam",16],
	["空 下 J",80,8,9,17,182,6,32,5,"slam",16],
	["J + U",86,19,7,25,234,12,-6,5,"break",17],
	["U",50,15,5,23,620,5,0,0,"bolt",3],
	["上 U",78,11,8,20,220,4,-27,5,"rise",10],
	["下 U",73,14,8,22,240,3,-11,3,"ring",11],
	["前 U",85,13,7,22,228,10,-5,17,"thrust",3],
	["O + 后 U",69,11,7,21,330,9,-8,-10,"fade",4],
	["空 U",72,9,8,21,350,14,10,6,"air",16],
	["I",136,10,8,25,372,27,-15,12,"wall",15],
	["上 I",212,12,11,29,395,21,-34,10,"storm",10],
	["下 I",325,16,10,34,545,36,-23,12,"final",17],
	["防反 前 U",126,3,8,16,315,8,-5,18,"counter",3],
	["O + U",40,6,5,17,167,7,0,4,"cut",15]
]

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
		for i in BASE.size():
			var r=BASE[i]
			var move={"name":pack.names[i],"cmd":r[0],"damage":r[1],"start":r[2],"active":r[3],
				"end":r[4],"reach":r[5],"push":r[6],"lift":r[7],"step":r[8],"kind":r[9],"pose":r[10],
				"cost":100*(i-18) if i in [19,20,21] else 0,"rounds":0,"effect":""}
			if pack.trait=="ammo":
				if i in [13,16,17,18]:
					move.rounds=1
					move.damage+=19
					move.reach+=165
					move.kind="shot"
					move.pose=3
				if i==15:
					move.effect="fuse"
				if i==16:
					move.step=15
				if i==22:
					move.damage=152
			elif pack.trait=="mark" and i in [13,15,17,18]:
				move.effect="mark"
			if i in pack.get("overrides",{}):
				move.merge(pack.overrides[i],true)
			pack.moves.append(move)
		result.append(pack)
	return result
