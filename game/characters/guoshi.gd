extends RefCounted

const PASSIVE="生命低于 35% 自动解控，王从天降霸体俯冲 ×3.00。龙形每秒回复 1% 最大生命，前 15 秒防御从 20 提至 21。暴血、二度暴血、三度爆血分别提升龙形攻击力 10%、20%、30%。龙形开大升阶，持续至回合结束。"
const DUET={"name":"双重连打","desc":"全程霸体。首击可躲可防，命中后锁定七段剑拳合击，总倍率 4.20。龙形合击为 ×3.70，发动时升阶，落空也保留。"}
const DUET_MOVE={"kind":"twins","ratio":4.20,"start":26,"active":7,"end":27,"reach":328,"step":0}
const DIVE={"name":"王从天降","kind":"descent","ratio":3.00,"cost":0,"start":23,"active":16,"end":20,"step":0,"reach":196,"lift":-23,"push":36,"effect":"","rounds":0}
const FOLLOW={"name":"瞬身崩拳","kind":"follow_fist","ratio":1.45,"start":5,"active":6,"end":18,"step":22,"reach":295,"lift":-17,"push":35,"effect":"","cost":0,"rounds":0}
const DRAGON={
	"move_multiplier":1.25,"regen_rate":0.01,"chase":FOLLOW,
	"stats":{"crit":18,"hp":3200,"atk":160,"def":20,"pen":10,"power":100},
	"speed":9,"range":195,"tag":"龙形  /  强袭","hint":"空格弹跳扑进，U 冲拳，I → J 剑拳追袭",
	"passive":{"name":"人龙双生","desc":PASSIVE},
	"special":{"name":"剑拳追袭","desc":"国师现身突进横斩 ×0.75，冷却 5 秒。命中后 2 秒内按 J，奶龙瞬移到国师消失处使出崩拳 ×1.45。"},
	"ultimate":{"name":"双重连打","desc":"全程霸体。施放时暴血升阶，落空也保留。首击可躲可防，命中锁定七段合击，总倍率 3.70。"},
	"names":["直拳","摆拳","腹震","崩拳","升龙拳","扫腿","铁山靠","后撤摆拳","空中直拳","空中摆拳","双拳重扣","坠腹","碎甲头槌","愤怒狰狞","冲天顶","震地","奔袭","反身腹撞","空中扑击","剑拳追袭","蛮力重拳","双重连打","愤怒反击","推掌"],
	"routes":["J → J → J → J","前 J → 上 I","上 J → K → J → J → 下 J","空格 → J → 下 J","防反 → 前 U → I","J → J → 下 I"],
	"overrides":{
		0:{"start":5,"reach":165},1:{"ratio":0.41},2:{"ratio":0.56,"step":8},3:{"ratio":0.89},
		6:{"step":15,"ratio":0.64},11:{"ratio":0.88},12:{"ratio":0.94},
		13:{"kind":"wrath","ratio":1.05,"start":15,"active":7,"end":26,"step":0,"reach":198,"push":38,"lift":-19},15:{"reach":325,"ratio":0.86},16:{"step":22},
		19:{"kind":"specter","ratio":0.75,"start":12,"active":5,"end":17,"step":0,"reach":235,"push":2,"lift":0},
		21:{"kind":"twins","ratio":3.70,"start":26,"active":7,"end":27,"reach":328,"step":0}
	}
}
const PROFILE={
	"id":"guoshi","title":"国师","trait":"guoshi","tag":"墨剑  /  双生","hint":"U 三格召唤，I 通灵接 J，残血自动降临",
	"accent":Color("f3cf7c"),"speed":11,"range":249,"ammo":0,"original_axis":1,
	"dive":DIVE,"stats":{"crit":22,"hp":3200,"atk":175,"def":22,"pen":14,"power":100},"alternate":DRAGON,
	"passive":{"name":"人龙双生","desc":PASSIVE},
	"special":{"name":"通灵","desc":"半屏内单膝拍地，召唤奶龙追砸。伤害 ×0.75，眩晕 2 秒，冷却 3 秒。命中或被普通格挡后，2 秒内按 J 瞬身横斩 ×1.70。两段都可防反。"},
	"ultimate":DUET,
	"names":["断墨","回锋","裂纸","十字裁断","挑月","扫墨","贯笔","退锋","掠影","折刃","坠星","落笔","破律","不琉部 由良由良","逆书","墨池","穿卷","留墨","飞墨","通灵","终笔","双重连打","逆命","剑柄击"],
	"routes":["J → J → J → J","J → J → 上 I","上 J → K → J → J → 下 J","I → J  瞬身横斩  170%","前 J → 前 U → I","防反 → 前 U → 下 I"],
	"overrides":{
		0:{"reach":221},1:{"reach":239},2:{"reach":251},3:{"reach":266},4:{"reach":227},
		5:{"reach":254},6:{"reach":232},7:{"reach":277},8:{"reach":229},9:{"reach":251},
		13:{"kind":"call","ratio":0.0,"cost":300,"start":12,"active":1,"end":19,"step":0},14:{"reach":271},16:{"step":20},
		19:{"kind":"summon","ratio":0.75,"start":24,"active":1,"end":15,"step":0,"reach":0,"push":0,"lift":0},
		21:DUET_MOVE
	}
}
