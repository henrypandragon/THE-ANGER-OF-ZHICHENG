extends RefCounted

const Frames=preload("res://characters/fresh_frames.gd")
const PROFILE={
	"id":"saber","title":"Saber","tag":"剑术  /  解放","hint":"空格风王疾步，解放时再次下 I 连斩","accent":Color("f9da83"),
	"clips":Frames.SABER,"original_axis":1,"base_labels":Frames.LABELS,
	"speed":11,"range":251,"trait":"saber","ammo":0,
	"stats":{"crit":20,"hp":2600,"atk":140,"def":20,"pen":14,"power":300},
	"release_seconds":20,"regen_rate":0.015,
	"forms":{"royal":{"stats":{"crit":20,"hp":2600,"atk":189,"def":30,"pen":14,"power":300}}},
	"passive":{"name":"龙之炉心","desc":"开局三格与橙环全满。真名解放持续 20 秒，每秒回复最大生命的 1.5%（39 点），暴击率从 20% 提至 30%，主动命中回能与橙环充能提高 50%。圣剑连斩延长解放 6 秒，期间继续回血。受击回能不变。"},
	"special":{"name":"Excalibur","desc":"誓约胜利之剑释放金色剑气。按出招前的完整能量格数，伤害倍率为 1.00 / 1.45 / 1.85。固定消耗一格。"},
	"ultimate":{"name":"真名解放","desc":"解除风王结界，圣剑显形 20 秒。攻击力 ×1.35，防御力 ×1.50（20 → 30），暴击率提升 10 个百分点。解放期间橙环再满可发动圣剑连斩。"},
	"awakened":{"name":"圣剑连斩","desc":"连续释放六道剑气，总倍率 2.80。无法格挡或防反，可跳跃或闪避。消耗橙环，延长解放 6 秒。"},
	"beam_ratios":[1.00,1.45,1.85],"barrage_ratio":2.80,
	"names":["平斩","回斩","突刺","斜断","上撩","低扫","挺进","撤步斩","空切","旋斩","落剑","俯冲","破阵","风刃","升风","回旋斩","贯风","回身斩","空中突刺","Excalibur","裂空斩","真名解放","骑士反击","剑柄"],
	"routes":["J → J → J → J","J → J → 上 I","上 J → K → J → J → 下 J","前 J → 前 U → I","下 I → 前 U → J","防反 → 前 U → I"],
	"overrides":{
		0:{"reach":202},1:{"reach":223},2:{"reach":253,"step":9},3:{"reach":244},
		4:{"reach":222},5:{"reach":255},6:{"step":15},7:{"reach":279},
		8:{"reach":211},9:{"reach":224},12:{"reach":245},
		13:{"kind":"wind","start":12,"reach":437,"ratio":0.62,"step":2},
		14:{"reach":242},15:{"reach":271,"ratio":0.76},16:{"reach":261,"step":18},
		17:{"reach":340},18:{"reach":386},
		19:{"kind":"excalibur","start":23,"active":9,"end":26,"reach":1650,"ratio":1.00,"step":0},
		20:{"ratio":1.21,"reach":365},
		21:{"kind":"release","start":30,"active":1,"end":23,"step":0,"reach":1650,"push":0,"lift":0,"ratio":0.0},
		23:{"reach":175}
	}
}
