extends RefCounted

const Frames=preload("res://characters/fresh_frames.gd")
const PROFILE={
	"id":"shengjun","title":"圣君","tag":"封印  /  中毒","hint":"空格整理教案，I 封印后可近身追击","accent":Color("c5de83"),
	"clips":Frames.SHENG,"original_axis":1,"base_labels":Frames.LABELS,
	"speed":9,"range":250,"trait":"shengjun","ammo":0,
	"stats":{"crit":15,"hp":3500,"atk":128,"def":34,"pen":8,"power":100},
	"passive":{"name":"慢性侵蚀","desc":"普攻吸取实际伤害的 10% 回复生命。直击叠毒，最多 10 层，每次刷新至 5 秒。每层每秒造成攻击力 10% 的伤害，受防御影响，可致死。中毒者攻击力 ×0.9，降攻不叠加。"},
	"special":{"name":"试卷封印","desc":"召唤试卷定住目标 2.5 秒，可继续追击。起手可格挡或防反，被封者可耗一格脱困。解除后免疫封印 5 秒。"},
	"ultimate":{"name":"硫酸倾覆","desc":"召来巨型烧杯。酸浪命中后引发七次冲击并追加 3 层中毒。躲开或格挡酸浪可阻止后续冲击。"},
	"toxin_ratio":0.10,"toxin_limit":10,"toxin_ticks":300,"acid_stacks":3,
	"names":["戒掌","翻掌","点名","下课","扬鞭","扫堂腿","进步掌","回身鞭","凌空掌","飞踢","劈鞭","坠肘","课本重压","粉笔飞掷","指天鞭","横扫讲台","快步点穴","退步投掷","空中飞掷","试卷封印","落雷鞭","硫酸倾覆","训诫","书脊"],
	"routes":["J → J → J → J","J → J → 上 I","J → 上 J → K → J → J → 下 J","I → 前 J → J → J → J","空格 → U → I","防反 → 前 U → 下 I"],
	"overrides":{
		0:{"start":7,"reach":170},1:{"reach":183},2:{"reach":245},3:{"reach":275},
		4:{"reach":214},6:{"step":14},7:{"reach":304},
		12:{"reach":212,"ratio":0.93},
		13:{"kind":"chalk","start":13,"active":4,"end":23,"ratio":0.47,"reach":740,"step":0},
		14:{"reach":275},15:{"reach":295,"ratio":0.72},
		16:{"reach":226,"step":16,"lift":0,"push":7},
		17:{"kind":"chalk","reach":470,"ratio":0.56},
		18:{"kind":"chalk","reach":555,"ratio":0.60,"step":0},
		19:{"kind":"seal","start":24,"active":6,"end":22,"step":0,"reach":850,"lift":0,"push":0,"ratio":0.42},
		20:{"kind":"wall","reach":320,"ratio":1.15},
		21:{"kind":"acid","start":22,"active":14,"end":31,"step":0,"reach":970,"ratio":3.20},
		23:{"reach":178}
	}
}
