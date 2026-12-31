extends RefCounted
const PROFILE={
	"id":"oracle","title":"神算子","tag":"控场  /  追击","hint":"空格聚珠，I 投珠，再按 J 瞬移追斩","accent":Color("68dfff"),
	"speed":11,"range":190,"trait":"oracle","ammo":0,
	"stats":{"crit":29,"hp":2650,"atk":155,"def":18,"pen":12,"power":100},
	"passive":{"name":"珠玑在握","desc":"开局 1 珠，每 3.5 秒聚 1 珠，上限 8。每珠增伤 3%、减伤 2%。算盘普攻第四击有珠时耗 1 珠重砸，无珠时普通收招。"},
	"special":{"name":"算无可逃","desc":"消耗一格能量和 1 珠，立即投出穿透流星，伤害 ×1.50。飞行时按 J 再耗 1 珠，瞬移至流星处，面向对手挥算盘横斩。"},
	"ultimate":{"name":"数域","desc":"耗尽神算珠，展开 3 秒领域，每珠延长 0.5 秒。入场保持水平间距。敌人移速降至 40%，无法替身脱困，每帧受 1 点真伤，血量为质数时再受 4 次，每次 1 点。"},
	"names":["拨珠","逆推","起算","一锤定音","挑珠","拂尘","进算","却步","拨云","旋珠","落子","沉星","破局","数牢","问天","落阵","开门","退算","凌虚","算无可逃","飞盘","数域","反算","截脉"],
	"overrides":{
		3:{"ratio":1.86,"reach":247},
		13:{"kind":"invert","start":24,"active":1,"end":16,"ratio":0.0,"step":0},
		19:{"kind":"meteor","ratio":1.50,"start":0,"active":1,"end":16,"reach":2700,"step":0,"lift":0,"push":5},
		21:{"kind":"realm","ratio":0.0,"start":16,"active":1,"end":20,"step":0}
	}
}
