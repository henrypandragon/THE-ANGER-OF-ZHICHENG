extends RefCounted

const PASSIVE="生命低于 50% 时消耗两格变身，立即回复 20% 最大生命，前 15 秒防御 +10%。奶龙每秒回复 1% 最大生命。变身进入暴血，发动合击即升阶。暴血、二度暴血、三度爆血分别增加 15%、30%、45% 攻击，持续至回合结束。"
const DRAGON={
	"move_multiplier":1.50,"regen_rate":0.01,
	"speed":10,"range":195,"tag":"龙形  /  强袭","hint":"空格弹跳扑进，I 瞬身冲拳",
	"passive":{"name":"人龙双生","desc":PASSIVE},
	"special":{"name":"愤怒狰狞","desc":"瞬移至对手正面，蓄力后冲拳。倍率 2.55，前摇可打断，无额外冷却。"},
	"ultimate":{"name":"SOMETHING FOR NOTHING","desc":"消耗三格即升一阶，最高三度爆血。此次合击立即享受加成，落空也保留。首击可躲可防，命中后锁定七段剑拳合击，总倍率 4.20。"},
	"names":["直拳","摆拳","腹震","崩拳","升龙拳","扫腿","铁山靠","后撤摆拳","空中直拳","空中摆拳","双拳重扣","坠腹","碎甲头槌","气震拳","冲天顶","震地","奔袭","反身腹撞","空中扑击","愤怒狰狞","蛮力重拳","SOMETHING FOR NOTHING","愤怒反击","推掌"],
	"routes":["J → J → J → J","前 J → 上 I","上 J → K → J → J → 下 J","空格 → J → 下 J","防反 → 前 U → I","J → J → 下 I"],
	"overrides":{
		0:{"start":5,"reach":165},1:{"ratio":0.41},2:{"ratio":0.56,"step":8},3:{"ratio":0.89},
		6:{"step":15,"ratio":0.64},11:{"ratio":0.88},12:{"ratio":0.94},
		13:{"kind":"ring","reach":282,"ratio":0.67},15:{"reach":325,"ratio":0.86},16:{"step":22},
		19:{"kind":"wrath","ratio":1.70,"start":15,"active":7,"end":26,"step":0,"reach":198,"push":38,"lift":-19},
		21:{"kind":"twins","ratio":2.80,"start":26,"active":7,"end":27,"reach":328,"step":0}
	}
}
const PROFILE={
	"id":"guoshi","title":"国师","trait":"guoshi","tag":"墨剑  /  双生","hint":"I 通灵 → J 瞬身横斩，残血下 I 降临",
	"accent":Color("f3cf7c"),"speed":11,"range":249,"ammo":0,"original_axis":1,
	"stats":{"hp":3200,"atk":175,"def":106,"power":100},"alternate":DRAGON,
	"passive":{"name":"人龙双生","desc":PASSIVE},
	"special":{"name":"通灵","desc":"单膝拍地，召唤奶龙全场追砸。伤害 ×0.75，眩晕 2 秒，冷却 6 秒。命中或被普通格挡后，2 秒内按 J 瞬身横斩 ×1.70。两段都可防反。"},
	"ultimate":{"name":"王从天降","desc":"生命低于 50% 时发动，进入暴血并回复 20% 最大生命。展翼俯冲，全程霸体，倍率 3.50。奶龙形态每秒回复 1% 最大生命。"},
	"names":["断墨","回锋","裂纸","十字裁断","挑月","扫墨","贯笔","退锋","掠影","折刃","坠星","落笔","破律","墨刃","逆书","墨池","穿卷","留墨","飞墨","通灵","终笔","王从天降","逆命","剑柄击"],
	"routes":["J → J → J → J","J → J → 上 I","上 J → K → J → J → 下 J","I → J  瞬身横斩  170%","前 J → 前 U → I","防反 → 前 U → 下 I"],
	"overrides":{
		0:{"reach":221},1:{"reach":239},2:{"reach":251},3:{"reach":266},4:{"reach":227},
		5:{"reach":254},6:{"reach":232},7:{"reach":277},8:{"reach":229},9:{"reach":251},
		13:{"kind":"bolt","reach":645,"ratio":0.62},14:{"reach":271},16:{"step":20},
		19:{"kind":"summon","ratio":0.75,"start":24,"active":1,"end":15,"step":0,"reach":0,"push":0,"lift":0},
		21:{"kind":"descent","ratio":3.50,"cost":200,"start":23,"active":16,"end":20,"step":0,"reach":196}
	}
}
