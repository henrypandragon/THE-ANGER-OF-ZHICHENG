extends RefCounted
const Frames=preload("res://characters/tong_frames.gd")
const PROFILE={
	"roar_multiplier":1.20,
	"stats":{"crit":18,"hp":4000,"atk":165,"def":26,"pen":12,"power":100},
	"passive":{"name":"拳尺相接","desc":"地面与空中普攻吸取实际伤害的 10% 回复生命。拳击后接戒尺，该击伤害 ×1.15，每段连击限一次，与战吼乘算。战吼期间暴击率从 18% 提至 30%。"},
	"special":{"name":"铁拳制裁","desc":"挥出攻击力 200% 的铁拳，将敌人击飞。可接在冲撞之后，享受战吼强化。"},
	"ultimate":{"name":"万管归宗","desc":"召唤水管列阵。首管命中后锁定敌人，群管交错穿袭，最后齐射。"},
	"fist_moves":[0,1,4,6,8,9,11,12,19,22],
	"ruler_moves":[2,3,5,7,10,13,14,17,18,20,23],
	"voice":preload("res://characters/tong_voice.gd"),
	"id":"tong_zhicheng","title":"童志诚","tag":"拳尺  /  战吼","hint":"地面空格战吼强化六秒，下 U 放火","accent":Color("ffb34d"),
	"portrait":preload("res://art/motions/tong/portrait.png"),"atlas":Frames.BASE,"clips":Frames.CLIPS,
	"base_labels":["待机","预备","格挡","直拳","摆拳","收势","奔跑","跨步","腾空","受击","挑拳","低拳","虚晃","引拳","勾拳","转身","蓄力","上挑"],
	"original_axis":-1,"speed":10,"range":230,"trait":"roar","ammo":0,
	"names":["直拳","摆拳","戒尺抽击","体罚","升龙拳","扫堂尺","冲拳","退步抽击","空中直拳","回旋拳","凌空重尺","坠地拳","纪律处分","戒尺横扫","罚站","我放火","野蛮冲撞","回马尺","空中飞尺","铁拳制裁","雷霆体罚","万管归宗","不许还手","尺背"],
	"routes":["J → J → 前 U → I","J → 上 J → K → J → J → 下 J","前 J → 下 U → U","J → J → J → 上 I","防反 → 前 U → 下 I","空格 → 前 U → J → J → 下 U"],
	"overrides":{
		0:{"start":5,"reach":143},1:{"reach":160},2:{"reach":231},3:{"reach":260},
		5:{"reach":246},7:{"reach":287},10:{"reach":257},
		13:{"kind":"cut","start":10,"reach":305,"ratio":0.68,"step":4},
		14:{"reach":246},15:{"kind":"flame","start":18,"active":23,"end":12,"step":0,"push":4,"lift":0,"reach":600,"ratio":0.85},
		16:{"kind":"thrust","step":20,"start":11,"push":6,"lift":0,"reach":187},
		17:{"reach":320},18:{"reach":415},19:{"reach":275,"ratio":2.00},
		21:{"kind":"pipes","start":22,"active":12,"step":0,"reach":720,"end":31},
		23:{"reach":204}
	}
}
# Wind-up, anticipation, contact, follow-through and recovery indices in the atlas.
const TIMELINES=[
	[1,5,3,3,5],[13,14,4,15,5],[48,49,50,51,48],[49,52,53,54,55],
	[16,17,10,42,5],[48,56,57,58,56],[44,45,46,11,5],[47,49,50,51,47],
	[8,33,78,35,34],[33,8,79,33,34],[80,52,54,55,34],[80,81,82,83,36],
	[48,52,53,54,55],[48,49,50,51,48],[56,58,59,59,48],[71,66,68,69,70],
	[44,6,45,46,5],[47,52,50,51,47],[80,49,78,35,34],[13,44,46,4,5],
	[58,52,59,54,55],[72,73,75,76,77],[2,44,46,3,5],[2,48,51,50,48]
]
static func pose(f:Dictionary,m:Dictionary)->int:
	var track:Array=TIMELINES[f.act]
	var t:int=f.age-m.start
	if f.act==15 and t in [-3,-2,-1]: return 67
	if f.act==21 and f.connected and not f.blocked: return 77
	if t<0: return track[0 if f.age*2<m.start else 1]
	if t<m.active: return track[2 if t<maxi(3,m.active/2) else 3]
	if t<m.active+m.end*0.62: return track[4]
	return 5 if f.ground else 34
