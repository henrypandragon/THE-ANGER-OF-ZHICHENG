extends SceneTree

const Registry=preload("res://characters/registry.gd")
const Sim=preload("res://combat/simulation.gd")
const Brain=preload("res://combat/brain.gd")
const Match=preload("res://modes/match.gd")
const OUTPUT="../docs/0.6.0-战斗规则.md"

var lines:=PackedStringArray()

func _initialize()->void:
	var packs:=Registry.build()
	if packs.size()!=5:
		push_error("0.6.0 应包含五个角色")
		quit(1)
		return
	header(packs)
	rules()
	for pack in packs:
		if pack.moves.size()!=24:
			push_error("招式数量不符 "+pack.title)
			quit(1)
			return
		character(pack)
	scoring()
	var path:=ProjectSettings.globalize_path("res://").path_join(OUTPUT).simplify_path()
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if not file:
		push_error("无法写入 "+path)
		quit(1)
		return
	file.store_string("\n".join(lines).strip_edges()+"\n")
	file.flush()
	var err:=file.get_error()
	file.close()
	if err!=OK: push_error(error_string(err))
	else: print("Generated ",path," / ",packs.size()*24," moves")
	quit(int(err!=OK))

# Translate internal command tokens in one pass so the new L is never
# mistaken for the legacy dash token.
func keys(command:String)->String:
	var text:=command.replace("上 J","Q").replace("上 U","E").replace("上 I","R")
	return text.replace("K","W").replace("L","K").replace("O","L").replace("下 ","S + ").replace("后 ","后 + ").replace("前 ","前 + ")

func header(packs:Array)->void:
	lines.append("""# The ANGER OF ZHICHENG · 0.6.0 战斗规则

单人和本地双人战先赢两局的一方获胜。每局 99 秒，时间耗尽时比较双方的剩余生命百分比。比例相同或同帧双败都算平局，双方都不加胜场。

## 角色速查

| 角色 | 生命 | 攻击 | 防御 | 开局能量 | 跑速 | 防反帧 | 被动 | 特殊技 | 大招 |
|---|---|---|---|---|---|---|---|---|---|""")
	for p in packs:
		lines.append("| %s | %d | %d | %d | %d 格 | %d | %d | %s | %s | %s |"%[p.title,p.stats.hp,p.stats.atk,p.stats.def,p.stats.power/100,p.speed,p.get("parry_frames",Sim.PARRY_FRAMES),p.passive.name,p.special.name,p.ultimate.name])
		if p.has("forms"):
			var stats=p.forms.royal.stats
			lines.append("| %s · 真名解放 | %d | %d | %d | 局内变身 | %d | %d | %s | %s | %s |"%[p.title,stats.hp,stats.atk,stats.def,p.speed,p.get("parry_frames",Sim.PARRY_FRAMES),p.passive.name,p.special.name,p.awakened.name])
	lines.append("""
每秒 60 个逻辑帧。跑速按每帧移动的场景单位计量。打击停顿和大招特写期间，回合时钟、状态持续时间和技能冷却暂停。

## 默认操作

招式表使用一号玩家的默认键位。前、后以当前朝向为准。二号玩家表中的数字都在小键盘上。

| 动作 | 一号键盘 | 二号键盘 | 手柄 |
|---|---|---|---|
| 左右移动、转身 | A / D | ← / → | 十字键或左摇杆 |
| 跳跃、二段跳、倒地受身 | W | 2 | A |
| 向下穿过平台 | S + W | ↓ + 2 | ↓ + A |
| 冲刺 | K | 3 | B |
| 防御、防反 | L | 6 | LB |
| 受击脱连 | K + L | 3 + 6 | B + LB |
| 普攻、常规技能 | J / U | 1 / 4 | X / Y |
| 破防 | J + U | 1 + 4 | X + Y |
| 挑空、对空 | Q / E | ↑ + 1 / ↑ + 4 | ↑ + X / ↑ + Y |
| 命中后重击派生 | R | ↑ + 5 | ↑ + RB |
| 角色专属动作 | 空格 | 0 | 按下右摇杆 |
| 特殊技 | I | 5 | RB |
| 满能大招 | S + I | ↓ + 5 | ↓ + RB |

按 Tab 查看当前角色的出招表，Esc 返回或暂停，F11 切换全屏。改键后以游戏内说明为准。

### 训练室

| 键位 | 功能 |
|---|---|
| F1 | 切换木桩、防守、跳跃、反击、电脑和已录制的回放 |
| F2 | 显示或隐藏判定框 |
| F3 | 重置站位和状态，保留选中的能量模式 |
| F4 | 开始或结束录制对手动作，最多 600 帧 |
| F5 | 循环播放已录制的动作 |
| F6 | 暂停或继续 |
| F7 | 暂停并推进一帧 |
| F8 | 在自然回能和锁定一格、两格、三格之间循环 |

锁定能量时，双方都会补回指定能量和弹药。切回自然回能时，双方先恢复各自的开局能量。要比较 Excalibur 各档伤害，可固定对手和距离，用 F8 分别选一格、两格和三格再按 I。
""")

func rules()->void:
	lines.append("""## 攻防与连携

- 输入可缓存 6 帧。J 与 U、K 与 L 的组合按键有 3 帧容差。普通冲刺持续 10 帧，开头有 5 帧无敌，间隔 20 帧。每次离地可空中冲刺一次。
- 按住 L 防御。起手的 4 帧可防反，瓦伦希娜为 12 帧。防反成功可在 26 帧内按前 + U 反击。每次重新按防御都会重设 14 帧的防反冷却。
- 防御槽上限 100。普通格挡扣除 15 加上招式基础倍率百分数除以 6 的整数部分。J + U 扣除 110，能直接打破普通防御，但仍可被防反。破防后防御槽回到 60，通常硬直 42 帧。
- 命中后可按招式允许的路线取消收招，接攻击、跳跃、冲刺或耗能招式。多数派生要等命中后 4 帧。挑空和对空后可直接按 W 追击。挥空或被格挡时无法用命中派生。
- R 只能接在已命中的普通招式或常规技能之后，每段连击限一次，不耗能。I、R、S + I 打中后均不能继续取消收招。
- 受击硬直中按 K + L 消耗一格脱连，获得 24 帧无敌，前 10 帧处于脱离动作。倒地后可按 W 受身。连击达到 10 次或浮空次数超过 4 次时强制击退，给予 32 帧无敌。

### 能量和伤害

每格 100 点，最多三格。I 在出招时扣 100 点。S + I 要求满三格，出招时扣 300 点。挥空、被防或被打断均不返还能量。空格动作不消耗能量。

- 无能量消耗的招式命中，回能为 18 加上当次伤害除以 6 的整数部分。真名解放期间，该回能额乘 1.5 后四舍五入。
- 受击回能为 12 加上当次伤害除以 4 的整数部分。圣剑连斩的固定 12 点只计一次。普通格挡回 8 点，防反回 38 点。
- 直击伤害按 `当前攻击 × 招式倍率 × 增减伤系数 × 100 ÷ 当前防御 × 连击系数` 计算。增益与中毒降攻分别乘算，伤害四舍五入，最高为对方剩余生命。
- 连击第一击为 100%，之后每击降低 8 个百分点，最低 48%。中毒和埋火引爆独立结算，计入伤害分，不延长硬直、不增加连击数、不额外回能。
- 刀剑乱舞、万管归宗和硫酸倾覆在起手命中时锁定总伤害，再按累计比例拆分。一次施放只记一次命中，最后一击才结算剩余伤害。锁定特写中不能脱连。

例如，佐助以攻击 108 的第一段疾切命中防御 100 的瓦伦希娜，伤害为 35。若同时处于雷印追斩和中毒状态，伤害变为 `108 × 0.32 × 1.15 × 0.9 ≈ 36`。

### 招式表读法

下表的编号从 0 开始，对应角色数据中的招式下标。J²、J³、J⁴ 代表连按 J 的后续段。空表示需要在空中输入。每个角色列出 24 个指令，Saber 两种形态共用同一套指令。

- 倍率按攻击力的百分比显示。多段大招列出全部命中时的总倍率。消耗列中的数字按能量格计算，弹表示一发弹药。
- 帧数依次为前摇、有效期和收招。飞行物在前摇结束时发射，飞行时间独立于角色动作。变身行的有效期指形态切换时点。
- 距离使用场景单位，表示招式配置的基础触及范围。人物前移、对手受击框、平台边缘和强化状态都会影响实际命中距离。
""")

func percent(ratio:float)->String:
	return "%d%%"%roundi(ratio*100.0)

func character(p:Dictionary)->void:
	lines.append("## "+p.title+"\n")
	for pair in [["被动",p.passive],["特殊技",p.special],["大招",p.ultimate]]:
		lines.append("- **%s · %s**　%s"%[pair[0],pair[1].name,pair[1].desc])
	if p.has("awakened"):
		lines.append("- **解放后大招 · %s**　%s"%[p.awakened.name,p.awakened.desc])
	match p.trait:
		"mark":
			lines.append("- **空格 · 易位**　雷印、脉冲、残影或空雷命中后留印 210 帧。消耗印记闪至对方身后，获得 9 帧无敌。追击的近战命中当次即享受强化，留印技和大招不能触发强化。")
		"ammo":
			lines.append("- **空格 · 装弹**　用 32 帧补满 %d 发。空膛时，耗弹招式会改成刀背。埋火命中后在目标身上留下引信，延时引爆造成 %s 攻击力的额外伤害。引爆时无敌可躲开。"%[p.ammo,percent(p.fuse_ratio)])
		"roar":
			lines.append("- **空格 · 战吼**　地面捶胸 36 帧，可被打断。生效后 6 秒内拳尺伤害 ×1.12，跑速从 10 提高至 11。我放火的最远距离从 600 提高至 780，到达平台边缘即停止。战吼不提高火浪和大招伤害，生效后冷却 15 秒。")
			var groups:=[]
			for ids in [p.fist_moves,p.ruler_moves]:
				var names:=PackedStringArray()
				for id in ids: names.append(p.moves[id].name)
				groups.append("、".join(names))
			lines.append("- **拳击判定**　"+groups[0]+"。")
			lines.append("- **戒尺判定**　"+groups[1]+"。")
		"shengjun":
			lines.append("- **空格 · 整理教案**　地面准备 20 帧，下次粉笔飞掷、退步投掷或空中飞掷的最大距离增加 300，发射时消耗强化。准备完成后冷却 10 秒。")
			lines.append("- 封印期间对手保持受击姿势，空中也会定在原处。追加攻击不改变位置，不刷新封印。自然解除、主动脱连和连击保护都会触发 300 帧封印免疫。免疫期仍会受伤和中毒。")
			lines.append("- 直击刷新中毒的 240 帧持续时间，但不推迟下一次毒伤。第一次命中后每 60 帧结算一次。三层中毒时，攻击 92 的圣君对防御 100 的对手每秒造成 14 点伤害。")
		"saber":
			lines.append("- **空格 · 风王疾步**　向面朝方向疾进 8 帧，开头 5 帧无敌，冷却 5 秒。")
			lines.append("- Excalibur 在按键时记录完整能量格数，199 点按一格计算，200 点按两格计算。基础形态下，以一格、两格、三格起手，对防御 100 的对手可分别造成 130、165、200 点伤害。")
			var m=p.moves[21]
			lines.append("- 首次大招在第 %d 帧变身，无直接伤害。解放期间再次发动大招，扣能时立即延长 360 帧。第 %d 帧开始，每隔 %d 帧发射一道剑气，最后一道在第 %d 帧发射。每道独立判定，躲过首道后仍可能被后续剑气命中。"%[m.start,m.start,Sim.WAVE_GAP,m.start+Sim.WAVE_GAP*(Sim.WAVES-1)])
			lines.append("- 连斩首次命中时锁定总伤害，六道均命中记六连击，命中率只记一次。首击对防御 100 的对手打满六道可造成 378 点伤害。")
	lines.append("\n**练习路线**　"+keys(p.routes[0])+"　/　"+keys(p.routes[1])+"\n")
	lines.append("| 编号 | 默认指令 | 招式 | 倍率 | 消耗 | 前摇 / 有效 / 收招 | 距离 |")
	lines.append("|---|---|---|---|---|---|---|")
	for i in p.moves.size():
		var m=p.moves[i]
		var title:String=m.name
		var ratio:=percent(m.ratio)
		var cost:="—"
		var reach:=str(m.reach)
		var duration:=str(m.active)
		if m.rounds: cost="%d 弹"%m.rounds
		if m.cost: cost="%d 格"%(m.cost/100)
		if i==19 and p.has("beam_ratios"):
			var values:=PackedStringArray()
			for rate in p.beam_ratios: values.append(percent(rate))
			ratio=" / ".join(values)
		if i==21 and p.has("awakened"):
			title+=" / "+p.awakened.name
			ratio="变身 / "+percent(p.barrage_ratio)
			reach="— / "+reach
			duration+=" 或 "+str(m.active+(Sim.WAVES-1)*Sim.WAVE_GAP)
		lines.append("| %02d | %s | %s | %s | %s | %d / %s / %d | %s |"%[i,keys(m.cmd),title,ratio,cost,m.start,duration,m.end,reach])
	lines.append("")

func scoring()->void:
	lines.append("""## 飞行物和特写时序

飞行物从出手帧起沿角色面朝方向移动。冲刺无敌能避开当次接触，下一道攻击会单独判定。\n""")
	lines.append("| 飞行物 | 水平速度 |")
	lines.append("|---|---|")
	var names:={"chalk":"粉笔","seal":"试卷","acid":"酸浪","excalibur":"Excalibur","barrage":"圣剑连斩"}
	for kind in names:
		lines.append("| %s | 每帧 %d 单位 |"%[names[kind],Sim.PROJECTILE_SPEED[kind]])
	lines.append("\n空中投掷的粉笔每帧还会下落 17 单位。万管归宗的首管和我放火的火浪沿出招方向推进，使用招式自身的判定时序。")
	lines.append("\n起手命中的一帧记为第 0 帧。下表列出锁定特写的各次扣血时间。\n")
	lines.append("| 大招 | 特写总帧数 | 伤害发生帧 |")
	lines.append("|---|---|---|")
	for entry in [["刀剑乱舞",Sim.DANCE_FRAMES,Sim.DANCE_CUES],["万管归宗",Sim.PIPE_FRAMES,Sim.PIPE_CUES],["硫酸倾覆",Sim.ACID_FRAMES,Sim.ACID_CUES]]:
		lines.append("| %s | %d | %s |"%[entry[0],entry[1],"、".join(PackedStringArray(entry[2]))])
	lines.append("""
## 结算与评分

整场各局数据合并后评分。伤害分最多 6000，操作分最多 4000。分数只用于评级，胜负由回合结果决定。

| 项目 | 上限 | 计算方式 |
|---|---|---|
| 伤害 | 6000 | 实际造成的总伤害 × 3 |
| 连携 | 1200 | 首次命中该招得 85 分，每多一段连击再加 17 分，最多加五段。重复命中同一招时，基础分每次减 20，每段加分每次减 4 |
| 防反 | 1000 | 每次成功防反加 200 分 |
| 空中或取消 | 800 | 空中命中或取消上一招后命中加 90 分，同一招每重复一次少 15 分 |
| 资源运用 | 400 | 耗能招式命中加所耗点数的一半，同一招每重复一次少 20 分。脱连加 60 分，易位加 50 分，成功变身加 150 分 |
| 避伤 | 600 | 600 减去承受总伤害除以 3 的整数部分 |

重复次数每局重置，各项奖励最低为零。最高连击数和最高连段伤害取各局最大值。

| 评级 | 最低总分 |
|---|---|""")
	for i in Sim.GRADES.size():
		lines.append("| %s | %d |"%[Sim.GRADES[i],Sim.THRESHOLDS[i-1] if i else 0])
	lines.append("\n## 电脑对手\n")
	lines.append("电脑只观察已发生的公开战斗状态。难度影响反应延迟、连携、资源预留和脱连选择，双方共用同一套命中与伤害规则。\n")
	for i in Brain.REACTION.size():
		var interval=Brain.REACTION[i]
		lines.append("- %s的观察延迟为 %d 到 %d 帧。"%[Match.TIERS[i],interval[0],interval[1]])
	lines.append("""
## 数据维护

角色属性、技能文字和招式表由 `game/characters/registry.gd` 的 `build()` 汇总。帧数、距离、倍率和消耗包含角色专属覆盖值。规则说明与实例由生成脚本维护，变更战斗逻辑后请同步核对。

在已导入资源的开发环境中，从仓库根目录运行以下命令即可重新生成本文档。

```
godot --headless --path game --script tests/write_moves06.gd
```""")
