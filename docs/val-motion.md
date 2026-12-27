# 瓦伦希娜的关键动作

[动作表](../game/characters/val_motion.gd)引用 [18 张透明图集](../game/art/motions/v3/)，共 8 组、58 个独立姿势，另有开火、跳跃、受击 14 格。当前画面优先参见[武器、握法与逐帧对照](motion-03.md)。原图均朝左。把它们翻向右侧即可与本页坐标对齐。即使角色处于背向镜头的旋身阶段，也要保持同一进攻方向。

## 取帧和定位

从 `CLIPS[动作名][帧号]` 读取前五个值。带第六项的姿势按该数组的拳心坐标和角度生成武器。帧号从 0 开始。

| 字段 | 含义 |
|---|---|
| `Texture2D` | 整张源图，已在脚本中预载 |
| `Rect2` | 像素裁切范围。每一行的分界可不同，不能一律按宽度除以二 |
| `Vector2` | 整张源图上的脚底锚点，直接对准世界坐标中的角色位置。腾空时锚点可以落到裁切框以外 |
| 比例 | 待机从帽尖到鞋底约 470 像素。低姿态保留实际重心变化 |
| 原朝向 | `-1` 代表朝左。与目标朝向相乘即可得到水平缩放符号 |

下表的刃尖数值仅记录调整前的底图。新武器以 [val_weapons.gd](../game/characters/val_weapons.gd) 的网格为准。下面的坐标假设角色**朝右**，以脚底为原点，向前和向下为正，已经乘过每帧独立的比例。转换成场景位置时用 `脚底位置 + Vector2(x * 朝向, y) * 角色缩放`。这些位置用于校对刀光、残影和特效，命中由招式表与战斗模拟决定。

## 待机和移动

- `idle` 依次是手垂在身侧、手抬到嘴边、垂眼吸烟、伸手放下雪茄。建议四格分别保持 2.8、0.15、0.52、0.42 秒。长时间停在第一格，短暂闭眼一次。
- `walk` 是前倾跑步。0 到 3 为跨步、屈膝承重、支撑腿过胯、蹬地提膝。4 到 7 换脚。弯刀手在肩背上方，刺剑手在腰后。A、D 与 K 共用同一组新姿势。

## 单次出招

| 动作 | 逐帧顺序 | 接触帧 | 刃尖或双刃交点 |
|---|---|---:|---|
| `slash` | 伏低抽刀 → 抬过帽顶 → 跨步高起 → 斜下劈 → 压到地面 → 回身收刀 | 3 | 弯刀从 (432, −453) 劈向 (455, −80)，在 (516, −4) 停低 |
| `reverse` | 屈膝低蓄 → 擦地带起 → 腰间扫平 → 抬肩反撩 → 扬刃仰身 → 收过肩 | 3 | 从 (428, −195) 撩向 (493, −297)，再到 (291, −450) |
| `cross` | 提膝双持 → 张臂转髋 → 上下分刃 → 剪合 → 交臂压低 → 分刃起身 | 3 | 两刃交于 (306, −224)，刀剑尖分别指向前下与前上 |
| `air` | 屈膝交叉举刃 → 展臂平扫 → 俯身下劈 → 抬腿收拢 | 2 | 弯刀尖从 (401, −239) 落向 (382, +62)，刺剑在身后平衡 |

## 刀剑乱舞

`dance` 由四段组成。每段都有接续下一段的姿势。用 **粗体** 标出了用于对齐命中停顿和刀光的六个接触点。第 15 格是最后的持剑定势，可用于残心演出。

| 帧 | 姿势 | 弯刀尖 | 转轮刺剑尖 |
|---:|---|---:|---:|
| 0 | 背向镜头，双刃垂在身后 | (-262, -21) | (-358, -14) |
| 1 | 抬膝前压，弯刀高过帽顶 | (-211, -364) | (-348, -123) |
| 2 | **弯刀斜下切，刺剑向后上方展开** | (431, -40) | (-365, -402) |
| 3 | 屈膝贴地，压住弯刀 | (452, -8) | (-345, -295) |
| 4 | 扭腰回看，双刃从身后带起 | (-324, -190) | (-355, -127) |
| 5 | **转背围身平扫，大衣和两刃同时张开** | (400, -203) | (-408, -193) |
| 6 | **抬身反撩，弯刀从腰高升至头顶** | (305, -453) | (-342, -119) |
| 7 | 立刀于眼前，刺剑回落 | (69, -538) | (-295, -75) |
| 8 | 双臂高举张开，重心居中 | (366, -482) | (-310, -477) |
| 9 | **跨步交叉剪斩，两刃交于约 (325, −240)** | (461, -86) | (443, -386) |
| 10 | 前脚踏实，后腿蹬直，双臂屈肘蓄刺 | (394, -200) | (361, -167) |
| 11 | **弓步压身，刺剑直线贯出，弯刀甩向后方** | (-286, -282) | (490, -211) |
| 12 | 开步拧腰，弯刀反卷过肩 | (-254, -438) | (-363, -52) |
| 13 | **压身环斩，刀尖掠过前腿高度** | (452, -174) | (-353, -431) |
| 14 | 错身压至最低，长发和衣片继续翻起 | (-284, -385) | (-354, -125) |
| 15 | 落步定势，刺剑在前，弯刀垂在身后 | (-352, -61) | (470, -321) |

### 对照的录像

两段录像由用户提供。以下帧号按本次抽取版本从 0 起算。动作按格斗游戏的六个打点重新编排，录像里的火花、红弧、光环、文字与 HUD 均留在源录像中。

- 清晰版《技能演出》以 30 fps 抽帧。0940–1035 展示了从静止到伏低的过程，重点看 0975、1005 和 1035 的低重心与衣摆方向。1240 是平行突刺，1265、1278 展示转髋和立刀，1320 展示前倾收势。1408 展示背身藏刃，1421 将刀举过帽顶，1434 收成竖直刀线，1473 到 1486 有迅速的转体，1577 是刺剑前伸、弯刀低垂的收尾。
- 战斗录像《「曾几何时……我也像你这样趾高气扬」拇指父辈战斗》检查了 664–703 及 744–805 的连续画面。671 的大弧线、688 的水平锋线、753 和 765 的纵横变化、784 的贴身特写用于区分剑刺和挥砍，并决定哪里需要把剑尖与衣摆分开。
- [角色与动作参考](visual-reference.md)记录了用户原始立绘、双刃和刀鞘的辨识依据。本组重绘保留酒红宽檐帽、单眼覆发、浅色衣摆内衬、橙色弯刀鞘与红色刺剑鞘。转轮位于剑的护手位置。个别格的护手纹样、刀身曲度和衣襟金扣有细微差异。

## 复核记录

在独立临时 Godot 4.8 项目导入 15 张图集，使用项目的角色绘制函数在无窗口模式下调用全部 50 帧的两个朝向，检查字段、原图边界和锚点。另按源图透明通道逐格核对，避开重叠位置。此检查不涉及游戏的技能判定、音效或时停。

随后增加第 16 张图集 `val_dance_ground.png`，替换乱舞第 10、11 帧腾空的腿部姿势。校准时取鞋底支撑区域内不透明度至少 180/255 的轮廓，将最低的支撑点贴到脚下基线。两格的前脚中心均保持在角色前方约 228 单位，后腿蹬直。

<details>
<summary>内置 imagegen 绘制记录与最终提示词</summary>

每张图都请求透明背景。下表保留输入顺序。重绘用于修正间距的原稿保存在工作目录下的 `.tools/val-source/`，不随游戏导出。下方同名条目列出完整提示词，表内有前置段的，先按顺序拼入对应通用段，段之间以空格分隔。

| 保存位置 | 输入图片 | 前置段 |
|---|---|---|
| `game/art/motions/v3/val_stride_a.png` | `game/art/motions/valencina_extra.png` | 基础 |
| `.tools/val-source/val_stride_b.png` | `game/art/motions/valencina_extra.png` | 基础 |
| `game/art/motions/v3/val_slash_a.png` | `game/art/motions/val_edges.png` | 基础 |
| `game/art/motions/v3/val_slash_b.png` | `game/art/motions/val_edges.png` | 基础 |
| `game/art/motions/v3/val_reverse_a.png` | `game/art/motions/val_edges.png` | 基础 |
| `game/art/motions/v3/val_reverse_b.png` | `game/art/motions/val_edges.png` | 基础 |
| `game/art/motions/v3/val_cross_a.png` | `game/art/motions/val_edges.png` | 基础 + 双持 |
| `game/art/motions/v3/val_cross_b.png` | `game/art/motions/val_edges.png` | 基础 + 双持 |
| `game/art/motions/v3/val_air.png` | `game/art/motions/val_edges.png` | 基础 + 双持 |
| `game/art/motions/v3/val_air_guard.png` | `game/art/motions/v3/val_air.png` | 基础 + 双持 |
| `game/art/motions/v3/val_stride_c.png` | `.tools/val-source/val_stride_b.png` | 无 |
| `game/art/motions/v3/val_breath.png` | `game/art/motions/valencina.png` | 无 |
| `game/art/motions/v3/val_dance_a.png` | `game/art/motions/v3/val_breath.png`<br>`game/art/motions/v3/val_cross_a.png`<br>`.tools/val-clear/1408.jpg`<br>`.tools/val-clear/1421.jpg`<br>`.tools/val-clear/1320.jpg` | 乱舞 |
| `.tools/val-source/val_dance_b.png` | `game/art/motions/v3/val_breath.png`<br>`game/art/motions/v3/val_cross_a.png`<br>`.tools/val-clear/1408.jpg`<br>`.tools/val-clear/1265.jpg`<br>`.tools/val-clear/1278.jpg` | 乱舞 |
| `.tools/val-source/val_dance_c.png` | `game/art/motions/v3/val_breath.png`<br>`game/art/motions/v3/val_cross_a.png`<br>`.tools/val-clear/1240.jpg`<br>`.tools/val-clear/1320.jpg`<br>`.tools/val-clear/1577.jpg` | 乱舞 |
| `game/art/motions/v3/val_dance_d.png` | `game/art/motions/v3/val_breath.png`<br>`game/art/motions/v3/val_cross_a.png`<br>`.tools/val-clear/1265.jpg`<br>`.tools/val-clear/1320.jpg`<br>`.tools/val-clear/1577.jpg` | 乱舞 |
| `game/art/motions/v3/val_dance_e.png` | `.tools/val-source/val_dance_b.png` | 无 |
| `game/art/motions/v3/val_dance_f.png` | `.tools/val-source/val_dance_c.png` | 无 |
| `game/art/motions/v3/val_dance_ground.png` | `game/art/motions/v3/val_dance_f.png`<br>`game/art/motions/v3/val_dance_a.png`<br>`game/art/motions/v3/val_breath.png` | 无 |

#### 基础

```text
Use case: stylized-concept. Draw NEW production animation keyframe poses of the exact woman in the provided reference. Sprite sheet for hand-inked anime 2D side-view fighting game. Exactly FOUR full body poses, same woman repeated FOUR times in a perfect 2 by 2 grid, TWO COLUMNS by TWO ROWS. WIDESCREEN 16:9 PNG true transparent background with absolutely clean alpha. EACH pose strictly in its own WIDE rectangular quarter. Align four centers, equal top-bottom split. Draw no grid, borders, labels, text, ground, shadows or FX. 30 px of clear transparent area on ALL sides of each independent silhouette. Do not crop ANY part, soles, heels, hair, or weapon tips. All posing directly towards screen LEFT. Strictly match her battle sprite style: hard edged black outlines, subtle cross-hatching, ink cel shadows and vibrant authentic colors.
Use the reference image ONLY for character and outfit design, disregard the poses. Same hero proportions throughout, same sized face in ALL FOUR poses, same close covered mouth with a little dark cigar, same tipped burgundy dark wine wide brim hat sloping down in front curled up at back with a creamy ribbon, single sharp sea green eye showing beneath long olive grey ash-blonde wavy hair masking her other eye. Keep detailed golden round lapel pin, large pointed ivory collar with opened neckline, long burgundy tailcoat split to the waist with button rows and pale gold piping, ivory pleated lining and grey shadow folds, high waisted dark wine pants, black belt black gloves, plain dark brown pointed shoes with thin cream soles. Keep her very cool, athletic and stylish exactly as in reference.
```

#### 双持

```text
Dual-wielding! Always ONE long slender straight golden rapier with a SMALL BRASS REVOLVER CYLINDER at the guard in the left hand, ONE long curving golden katana with simple golden guard and short yellow ribbon at hilt in right hand. Pure sword action, no separate guns. Both blades diagonally ribbed and sharp just like reference, proportion of golden blade is more than half her standing height like the length from her hips to her feet. Use wide space to ensure BOTH FULL LENGTH BLADES VISIBLE IN EVERY POSE. The narrow red and orange empty scabbards hang behind her, angled towards bottom right corner, no extra hilts. Show dynamic, very DISTINCT movement phases, hand-animated arc with pronounced rotation of the torso, flowing hair and overlapping follow-through in her coat.
```

#### 乱舞

```text
Use case: stylized-concept. Draw NEW production animation keyframe poses of the exact woman in the provided reference. Sprite sheet for hand-inked anime 2D side-view fighting game. Exactly FOUR full body poses, same woman repeated FOUR times in a perfect 2 by 2 grid, TWO COLUMNS by TWO ROWS. WIDESCREEN 16:9 PNG true transparent background with absolutely clean alpha. EACH pose strictly in its own WIDE rectangular quarter. Align four centers, equal top-bottom split. Draw no grid, borders, labels, text, ground, shadows or FX. 30 px of clear transparent area on ALL sides of each independent silhouette. Do not crop ANY part, soles, heels, hair, or weapon tips. All posing directly towards screen LEFT. Strictly match her battle sprite style: hard edged black outlines, subtle cross-hatching, ink cel shadows and vibrant authentic colors.
First two reference sheets are for art, face, outfit design and proportions. The video stills following them are for distinct stances ONLY, ignore absolutely ALL effects and text. Adapt the poses for a target on screen LEFT, in some stills you need to mirror. TRANSPARENT SPRITES ONLY, NO sword trails, no glow, NO watermarks, no text, no ring, no motion lines, no particles, NO ground shadows.  Same hero proportions throughout, same sized face in ALL FOUR poses, same close covered mouth with a little dark cigar, same tipped burgundy dark wine wide brim hat sloping down in front curled up at back with a creamy ribbon, single sharp sea green eye showing beneath long olive grey ash-blonde wavy hair masking her other eye. Keep detailed golden round lapel pin, large pointed ivory collar with opened neckline, long burgundy tailcoat split to the waist with button rows and pale gold piping, ivory pleated lining and grey shadow folds, high waisted dark wine pants, black belt black gloves, plain dark brown pointed shoes with thin cream soles. Keep her very cool, athletic and stylish exactly as in reference. Dual-wielding! Always ONE long slender straight golden rapier with a SMALL BRASS REVOLVER CYLINDER at the guard in the left hand, ONE long curving golden katana with simple golden guard and short yellow ribbon at hilt in right hand. Pure sword action, no separate guns. Both blades diagonally ribbed and sharp just like reference, proportion of golden blade is more than half her standing height like the length from her hips to her feet. Use wide space to ensure BOTH FULL LENGTH BLADES VISIBLE IN EVERY POSE. The narrow red and orange empty scabbards hang behind her, angled towards bottom right corner, no extra hilts. Show dynamic, very DISTINCT movement phases, hand-animated arc with pronounced rotation of the torso, flowing hair and overlapping follow-through in her coat.  Her signature technique is the sword dance. Dramatic dance-like twisting pirouette poses; distinct leg planting, lunges and full-body gestures. Lean build. Retain exaggerated split flared burgundy coat panels, dark shadow, triangular off-white lining and high waist. Never hide a hand. Swords must be complete.
```

#### val_stride_a

```text
This sheet is four DISTINCT keyframes of a natural RUN CYCLE. She sprints with pronounced forward lean towards the LEFT in side view. Never face right. Both red and orange full sword scabbards are strapped to her hip at all times with the handles of sheathed swords visible behind her at the right. NO unsheathed sword. Wind sweeps her hair, coat and scabbards behind her. Make each keyframe an EXTREMELY DIFFERENT leg position as specified below, visible legs emerging from the open coat, all different shapes like a professional Disney animation breakdown, front leg darker. Keep head approximately in the same spot. No jumping in place. Same size and style of figure in all four poses. NEAR arm bent forward at jaw with clenched fist. FAR arm reaches back to the right. 
TOP LEFT: contact. Far leg reaches WAY FORWARD to the LEFT with its heel about to land and toe pointed up. Near leg appears trailing towards screen right with back knee bent high; classic EXTENDED sprint.
TOP RIGHT: down. Bending forward leg absorbing weight under torso, other foot curled way up almost touching her backside, compressing. 
BOTTOM LEFT: pass. Weight directly over ONE straight standing leg, the other knee now bent RIGHT UNDER the torso, foot tucked near supporting leg's knee. Show the two shins nearly side by side, no wide step. Both elbows near her ribs as her arms are changing sides.
BOTTOM RIGHT: up. Bent near knee lifts high and forward to left, foot tucked under knee, planting leg thrusts behind body, toe touching the ground to the right. Near arm swung far BACK behind her to the right. 
Ensure four clearly distinct phases! Show the foot reaching forwards on top left.
```

#### val_stride_b

```text
This sheet is four DISTINCT keyframes of a natural RUN CYCLE. She sprints with pronounced forward lean towards the LEFT in side view. Never face right. Both red and orange full sword scabbards are strapped to her hip at all times with the handles of sheathed swords visible behind her at the right. NO unsheathed sword. Wind sweeps her hair, coat and scabbards behind her. Make each keyframe an EXTREMELY DIFFERENT leg position as specified below, visible legs emerging from the open coat, all different shapes like a professional Disney animation breakdown, front leg darker. Keep head approximately in the same spot. No jumping in place. Same size and style of figure in all four poses. NEAR arm swinging far backwards behind body to the right. FAR arm bent at her mouth.
TOP LEFT: flight. Near leg reaches WAY FORWARDS to left across centerline, extending shin and knee, foot near but above ground, far leg stretched behind towards the right with toe pointing down. Full stretched-out sprint LEAP, both feet clearly airborne. 
TOP RIGHT: contact. Near foot comes down prominently as a bent front leg just forward of centerline toward left, rear knee bends to bring foot up and behind to the right. Her nearside arm extended straight back.
BOTTOM LEFT: pass. Bent planted leg directly under torso, other shin tucked up behind it in preparation to pass. Two thighs nearly touching, not a long stride! Arms pass close to sides.
BOTTOM RIGHT: launch. Far knee driven WAY UP in front of her folded against her chest with shin pulled back. Stretched near leg extended backwards towards right already off the ground with toes hanging low. Near arm bent forward now, fist by jaw. 
Ensure four clearly distinct phases! Show the foot reaching forwards on top left and the bent planted leg on bottom left.
```

#### val_slash_a

```text
The woman holds a single very long gold curved katana with a yellow wrap ribbon and diagonal ribbing in her nearside hand, kept throughout these 4 shots. Blade stretches from hilt to point about 60% of the hero's standing height, at least twice the length of her whole head, 1.5 arms long: take advantage of the wide composition to maintain this FULL LENGTH. Other hand free with black glove. Her other weapon (gold revolver rapier) is FULLY SHEATHED in its red scabbard hanging beside an empty orange scabbard, the pair attached to her hip extending to screen right, only hilt of rapier visible. No guns, no extra props, no additional blades. Each panel must show an extremely DIFFERENT keyframe of a skilled, heavy melee weapon attack toward the left, graceful forceful poses with expressive legs. NO STABBING, draw a powerful FULL CRESCENT SWING. Keep entire golden sword inside frame. These four keyframes show the PREPARATION for a downward sword SLASH from high over her head. Blade fully visible. Forceful intent, very different levels of compression and weapon angles:
TOP LEFT: crouching in anticipation, leaning way down towards left in a wide stance, reaches across her belt and is drawing her golden katana from the orange scabbard, partially unsheathed, her other arm anchors the scabbard. 
TOP RIGHT: Now sword is unsheathed and she is standing braced, sword hand at hip level. Hold the full long curved blade LOW, tip to the LEFT and pointing down to the floor. 
BOTTOM LEFT: load. Torso turned out and bent back, fully upright, nearside hand up at her forehead. Saber raised up BEHIND her in a backswing, blade tip reaching horizontally BACK to the RIGHT above her hat. Other empty arm reaching to the LEFT for balance. Make the raised sword strong.
BOTTOM RIGHT: launch. Lean HARD towards the left and step forward. The hilt of the long saber is way ABOVE her face at the top of her hat, and blade stretches high DIAGONALLY UP, moving from right to left. Her other arm braces the sheath at her waist. Do NOT put the edge near the ground. The hat has wind blowing the brim up.
```

#### val_slash_b

```text
The woman holds a single very long gold curved katana with a yellow wrap ribbon and diagonal ribbing in her nearside hand, kept throughout these 4 shots. Blade stretches from hilt to point about 60% of the hero's standing height, at least twice the length of her whole head, 1.5 arms long: take advantage of the wide composition to maintain this FULL LENGTH. Other hand free with black glove. Her other weapon (gold revolver rapier) is FULLY SHEATHED in its red scabbard hanging beside an empty orange scabbard, the pair attached to her hip extending to screen right, only hilt of rapier visible. No guns, no extra props, no additional blades. Each panel must show an extremely DIFFERENT keyframe of a skilled, heavy melee weapon attack toward the left, graceful forceful poses with expressive legs. NO STABBING, draw a powerful FULL CRESCENT SWING. Keep entire golden sword inside frame. Continuation of a giant overhead diagonal downward crescent swing towards screen LEFT, beginning ABOVE and ending BELOW:
TOP LEFT: high cut. Front leg bent, rear leg straight. Leading arm arched forward and UP, firmly holding sword high and out in front, long golden blade pointing DIAGONALLY UP 45 DEGREES to upper LEFT corner far above her head.
TOP RIGHT: hit. Wide-legged lunge with powerful downward motion. Sword arm extended forwards to LEFT at shoulder height and angled down, long blade sweeps across chest height, TIP in front to LEFT AND SLIGHTLY BELOW HER WAIST. 
BOTTOM LEFT: impact on ground. Very deep low crouching posture, rear leg stretched far back, shoulder nearly meeting front knee as her sword swings all the way down. Blade tip touching ground at the left, sword arm stretched out downwards. 
BOTTOM RIGHT: follow-through. She has completed the whole powerful swing, turning her back 3/4 to the viewer still looking to LEFT, long saber held diagonally behind her towards LOWER RIGHT. Hair and cloak blown around. 
Full power from overhead to ground, common silhouette size, blade never shortens.
```

#### val_reverse_a

```text
The woman holds a single very long gold curved katana with a yellow wrap ribbon and diagonal ribbing in her nearside hand, kept throughout these 4 shots. Blade stretches from hilt to point about 60% of the hero's standing height, at least twice the length of her whole head, 1.5 arms long: take advantage of the wide composition to maintain this FULL LENGTH. Other hand free with black glove. Her other weapon (gold revolver rapier) is FULLY SHEATHED in its red scabbard hanging beside an empty orange scabbard, the pair attached to her hip extending to screen right, only hilt of rapier visible. No guns, no extra props, no additional blades. Each panel must show an extremely DIFFERENT keyframe of a skilled, heavy melee weapon attack toward the left, graceful forceful poses with expressive legs. NO STABBING, draw a powerful FULL CRESCENT SWING. Keep entire golden sword inside frame. Four poses of a LOW TELEGRAPH AND AN UPWARDS BACKHAND SWORD CUT to the LEFT:
TOP LEFT: windup twisting deeply away from the viewer, facing left looking over shoulder. Near hand gripping the curved saber in front of her belt, blade tip pointing far to screen RIGHT tucked behind her coat tail, low and near floor, knees bent. 
TOP RIGHT: crouch coiling very low and bending at the waist, nearside hand close towards the feet, blade tip tracing the ground underneath her and pointing toward lower left; still wound up like a spring. Don't cut the sword tip!
BOTTOM LEFT: beginning of swing. Wide stance almost kneeling. Bringing the sword up FROM THE GROUND, with the sword hand extending fully to the LEFT at shin height. Blade stretched LOW towards screen LEFT, tip just above floor.
BOTTOM RIGHT: horizontal contact. Weight shifted forward to her front foot, striking a powerful sideways slash. Arm extended across her body, hilt pulled up to belly height already, blade tip arcing toward screen LEFT at same height as her own diaphragm. Hair fanning back.
```

#### val_reverse_b

```text
The woman holds a single very long gold curved katana with a yellow wrap ribbon and diagonal ribbing in her nearside hand, kept throughout these 4 shots. Blade stretches from hilt to point about 60% of the hero's standing height, at least twice the length of her whole head, 1.5 arms long: take advantage of the wide composition to maintain this FULL LENGTH. Other hand free with black glove. Her other weapon (gold revolver rapier) is FULLY SHEATHED in its red scabbard hanging beside an empty orange scabbard, the pair attached to her hip extending to screen right, only hilt of rapier visible. No guns, no extra props, no additional blades. Each panel must show an extremely DIFFERENT keyframe of a skilled, heavy melee weapon attack toward the left, graceful forceful poses with expressive legs. NO STABBING, draw a powerful FULL CRESCENT SWING. Keep entire golden sword inside frame. Four frames of the RELEASE and recovery of an extremely strong UPWARDS BACKHAND SWEEP. 
TOP LEFT: stepping forward in a lunge towards screen left, her lower legs are facing left, but we see her swinging arm crossing in front of her torso and the palm facing the sky, holding her golden saber. Swinging it powerfully leftwards almost horizontal full extension of blade at shoulder height with the tip just slightly raised to upper left above her face. 
TOP RIGHT: rising up out of that lunge while pivoting, lean body backwards and throw back the head, swing the arm up towards the top LEFT corner, arm stretched and slightly angled up, blade emerging at 50 degree angle from the hand to the upper LEFT. Full body, long blade.
BOTTOM LEFT: rotational follow-through. Torso turned away from viewer showing back of coat, head still looking left, blade raised HIGH behind her above her head. Gesture transitioning above head and blade points backwards towards the top RIGHT now.
BOTTOM RIGHT: winding down after swing, facing left upright. Near hand bringing sword down held to the right of her hip, blade trails backward and curves down on the right. Left foot is landing with heel down.
```

#### val_cross_a

```text
Preparation for double sword X-shaped scissor slash. 
TOP LEFT: medium wide stance, weight on rear leg, her two swords both drawn with arms slightly apart down and to her sides, both tips angled in opposite directions diagonally out and down, forming an inverted V with her hips in the middle.
TOP RIGHT: compressing inward with elbows tucked, two distinct blades sheathed in front of the chest in a V shape pointing both up left and up right, knees bent, she has just lifted a foot about to step forward, cigar in mouth. 
BOTTOM LEFT: burst open as she steps towards screen LEFT, BOTH ARMS OUTSTRETCHED opposite to each other, one sword reaching far out toward TOP LEFT and one toward BOTTOM RIGHT, body sweeping sideward. 
BOTTOM RIGHT: Adopting low lunging stance, bringing both blades towards the LEFT. The two separated hands are to screen left of her body. The curved blade in upper hand is pointing up and LEFT, the straight blade in her lower hand is pointing down and LEFT like an open pair of scissors.
```

#### val_cross_b

```text
A scissor X slash closing in on a target screen left. Strictly both long blades, tips completely visible in each quadrant.
TOP LEFT: both swords CROSS in front of her body at the extreme LEFT as she leans forward towards the left with both arms extended to the LEFT and bracing. An X made of two long swords, reaching far in front of her, meeting at chest level. Keep the two blades crossing, one starting from bottom and sweeping UP and the other in higher hand sweeping DOWN.
TOP RIGHT: closer to the ground as she lunges ending on one knee and crosses her arms, with both swords splaying out widely toward top left and bottom left. Her body is on the right side of the panel, hair flying. 
BOTTOM LEFT: kneeling in a low follow-through, sword in near hand now sweeping in a wide arc all the way low out behind her to lower right, sword in far hand also low pointing to lower left, so her arms are spread out opening wide.
BOTTOM RIGHT: fierce final pose, arresting her momentum, plants her forward foot and straightens up, blades pointing outward in opposite directions, both slightly raised, bent elbows, confident gaze towards the LEFT.
```

#### val_air

```text
Four consecutive animation keyframes of an AERIAL DOWNWARD SLASH towards lower LEFT. Both legs clearly OFF THE GROUND in all poses. Preserve both full long swords, no clipping, large margins.
TOP LEFT: jumping upwards, knees curled and lifted, both arms reaching back above and behind her head with the saber raised high and point toward the upper right as she prepares the swing toward the LEFT.
TOP RIGHT: airborne and leaning forward, both knees bent and trailing behind as she swings the nearside sword forward and down, long golden blade aimed horizontally LEFT at her waist height while the other trails out to the right.
BOTTOM LEFT: STRIKE! Falling pose as she dives towards the left, plunging with the sword diagonally down and left, head lowered and tilted toward the target, feet gathered up behind, her hair blown towards the upper right. Sword tip far below her feet and knees. 
BOTTOM RIGHT: in midair preparing to land after the strike, both knees pulled up to her chest, both arms out to the sides with swords pointing down, hair flowing upwards. Screen LEFT. No ground under her.
```

#### val_air_guard

```text
Four aerial mid-flight poses carefully SEPARATED with 80px clear transparent padding between each frame. Leave completely blank space around each pose. Top row of the reference had overlapping sprites - these must be well separated! ALL are facing screen LEFT and mid-air in a jump, folded knees beneath them, hair flying.
TOP LEFT: crossing the two swords overhead like an X, legs gathered about to strike LEFT, thighs lifted high.
TOP RIGHT: both swords lift skyward in a V shape over her head for a powerful downward swing. Front knee high almost at chest.
BOTTOM LEFT: arm sweeping from behind to bring the curved sword forward and high pointing diagonally up LEFT. Dramatic wind, brandishing her blades high in the air, preparing to swing down. 
BOTTOM RIGHT: previous motion continued, nearside curved sword sweeping forward toward screen LEFT at face height blade tip same as her waist height, other blade lifted behind her, both feet tucked behind.
Ensure four different silhouettes and lots of empty transparent padding at the center!
```

#### val_stride_c

```text
Use case: precise-object-edit. Preserve exact layout of this running animation sprite sheet. Same 4 isolated sprites in 2x2 16:9 transparent atlas. Keep each figure in the exact same position facing LEFT, same hair, mouth cigar, burgundy coat, one eye covered and the hat. Change just the ARM AND LEG POSITIONS ON THE OPPOSITE SIDE for the second step of the run cycle. The arm that you see now on the RIGHT stretched back should now cross IN FRONT of the chest, flexed at elbow with the black-gloved fist raised towards lower face. The arm that is currently up by the jaw must now be BEHIND the torso, so we can just see a little of the elbow behind the near shoulder. You should see a sleeve running across the chest from shoulder up towards her chin in all four figures. Arm must cover the lapel pin. Maintain cigar. Keep the legs in these same running phases but simply change which leg is nearer the camera. Legs in front to viewer LEFT should have shaded burgundy as they are in the background. The legs posted behind towards RIGHT edge of panel should overlap them near hips and be lighter red. Keep both scabbards at her hip and NO visible blades. NO other changes. Four sprite images. Transparent background, NO drop shadows. Do NOT crop hats and feet.
```

#### val_breath

```text
Use case: precise-object-edit. Take the exact top left first standing still woman as the only reference for an idle breathing and cigar loop. Only repeat this ONE first character, FOUR times, side by side. Wide transparent landscape image in FOUR equal width COLUMNS across in ONE ROW of figures, 2.6:1 ultrawide banner. All standing at ease with hats on, all her equipment, swords stay fully sheathed and in EXACTLY the same position at her waist, confident sea-green eye under the hat with other eye covered by her bangs. Maintain the precise face, hairstyle and outfit. Same golden buttons and cream striped piping at the coat edges, same split long wine coat, same two orange and red sheaths and the same sword hilts. Preserve all the ink lines and vivid authentic colors. Keep exact height and same shoe positions in all 4. All look slightly towards screen left. They are NOT fighting, idling. Slight variation of posture, long ash-blonde hair billowing gently with wind in each. Preserve her face exactly as reference. Leave 32 px of transparent padding around each figure, all full body including shoes and hat. Completely isolated PNG cutout sprites. No labels, no numbers, no shadows, no scenery.
FROM LEFT TO RIGHT:
FIRST full body exactly like reference, one hand on hip and other at her side. Holding narrow brown cigar in her mouth. 
SECOND still standing the same breathing in, but raising her hand towards her mouth, brows drawn a little lower. 
THIRD closes eyes and touches the cigar in her mouth with black gloved hand, head tilts backwards just a few degrees, hair blows gently toward right in wind. 
FOURTH she opens eyes, lowers hand near chest holding cigar and relaxes her shoulders. Keep everything perfectly on model.
```

#### val_dance_a

```text
Opening phase of the ultimate dance. Four stepped frames of an enormous diagonal overhead saber cut. Very important she turns away completely in first and looks LEFT in all others. TOP LEFT: match video still 1408, she stands facing BACK to viewer, face entirely hidden, huge curtain of cascading hair. Narrow leg stance. Both long swords aiming towards bottom right near the floor behind her. TOP RIGHT: mirror 1421, burst into a full leftward run with forward knee lifted, saber hand HIGH ABOVE HER HAT with long curved blade trailing behind her to screen right, straight sword kept low at hip angled back. BOTTOM LEFT: saber cuts DOWN through a foe to the LEFT. Wide very long low left lunge, rear leg stretched out, one arm fully extended towards left at shoulder height, curved saber crossing in front of her pointing down-left about 25 degrees under horizontal, tip to far LEFT, second arm extended far behind with straight sword pointing up toward RIGHT. BOTTOM RIGHT: saber cut follows through to under the left ankle, compressed to a deep crouch, torso low. Blade nearly touches ground on her left, hair fanned upward, second sword points behind her towards right.
```

#### val_dance_b

```text
Second phrase, four poses of wild spin slash from a LOW back-view sweep to a HIGH vertical rising uppercut! Ensure her torso faces a dramatically different direction in each pose. TOP LEFT: very important BACK TO VIEWER as video still 1408, in a low crouch with head turned over shoulder toward left, we see flowing hair on the back, long burgundy coat flies horizontally out in a circular arc. Both long swords are held behind, points to RIGHT. TOP RIGHT: back of her head towards us and body turning away. Low spinning sweeping kick pose with BOTH arms extended straight sideways and BOTH sword blades fanned out in full along horizontal aiming to left and right a little above the floor, like a windmill. Big flare of white lined coat spinning out. BOTTOM LEFT: facing to LEFT again in a powerful rising saber slash, matching 1265 but the right arm is extended toward the upper LEFT with curved saber TIP to UPPER LEFT, left arm behind with straight blade to lower RIGHT. Legs spread out, leaning BACK and lifting her chin. BOTTOM RIGHT: finishes bolt upright with bent sword arm in front of her eyes, curved sword pointing VERTICALLY UP parallel to body, second hand at hip with straight sword pointing to lower right behind her. Match 1278. Feet planted in narrow proud stance, hair and tailcoat whirling past across her back.
```

#### val_dance_c

```text
Third phrase. All four attacking left. TOP LEFT: loading for a X double cut, feet spread, arms drawn back spread fully apart with blades forming wide V pointing upper left and upper right. Long dark hair billows in front. TOP RIGHT: explosive X scissor slash; both arms extended directly to front LEFT, double blades CROSS IN AN X on the left of the picture entirely outside her body, blades tip to upper left and lower left, dynamic deep forward lunge. BOTTOM LEFT: a flying dash with legs out behind her in a midair skipping run; torso leaning down horizontally, both hands holding swords parallel to each other drawn CLOSE to her waist like coiled springs ready for a thrust, both sword tips pointing FORWARD LEFT. BOTTOM RIGHT: match 1240, very long fully committed piercing lunge with feet off the floor. Her arm is completely extended in an absolutely straight line holding the revolver-guard rapier pointed perfectly horizontally to the far left edge at shoulder height, other arm stretched behind with curved blade completely back towards right. Her hair and coat stream straight out behind her to screen right. Make a strong visual contrast in all 4, use all the horizontal width.
```

#### val_dance_d

```text
Finishing whirling horizontal blade cut followed by two recovery poses. All towards screen left. TOP LEFT: like video still 1265, both feet planted wide, hips twisting wildly, turned front to us with face angled left, right forearm crossing chest holding curved saber with the blade pointing diagonally away behind her to upper right, left hand low with straight sword to lower right. The long heavy coat flares up in a circle. TOP RIGHT: A huge following half spin swing. Leaning low, right arm extends fully outwards to screen LEFT as she swings the curved saber HORIZONTALLY at kneecap height, tip far LEFT. Upper body twisting, her left arm reaching behind with straight sword angled high to upper RIGHT, rear leg bent and raised, coat flaring upside down in a wide circle. BOTTOM LEFT: EXACT pose 1320, extremely low crouched follow through, body nearly horizontal, one leg bent other leg straight behind. BOTH arms swung BEHIND her to screen RIGHT, one curved saber up and back, the other sword low and back parallel to the ground her giant turned up coat and hair fly behind her. BOTTOM RIGHT: like the video still 1577, the proud final composed pose. She stands upright, straight legs shoulder width apart, calmly extends the rapier forward toward the left horizontally with one gloved hand, other hand by her hip with saber tip directed behind her to lower right near ground. Her hair and coat now hang down still.
```

#### val_dance_e

```text
Use case: stylized-concept. Carefully correct this frame sheet for production. Preserve the EXACT SAME character design, costume, proportions and battle poses in reference, but this time make four silhouettes much smaller and put at least 100 transparent pixels gap between the top and bottom rows or they will collide! WIDE 16:9. True transparency. Absolutely no glow or FX or shadows. Crisp battle sprite linework. Each of the 4 women must stand completely within its own isolated quadrant with empty breathable margins top, bottom, left and right. Maximum height for each pose 39 percent of full sheet. Keep all sword tips entirely visible. Clean pure black outlines. Four characters in 2x2 arrangement. Left top crouched two blades drawn BACK, right top sharp pirouette swing, with back to viewer, swords extended to both sides as in reference; left bottom rising from low crouch with arm extended upper left swords split apart. Right bottom standing upright, saber held vertical as in sample, rapier points away behind her. Keep her face, tipped hat, tan hair, black gloves, burgundy coat, dark red trousers, pants, black shoes, cigar and gold weapons exactly as visible in reference.
```

#### val_dance_f

```text
Use case: stylized-concept. Carefully correct this frame sheet for production. Preserve the EXACT SAME character design, costume, proportions and battle poses in reference, but this time put at least 100 transparent pixels gap BETWEEN LEFT and RIGHT COLUMNS especially on bottom row poses or they will collide! WIDE 16:9. True transparency. Absolutely NO glow or FX or shadows. Crisp battle sprite linework. Each of the 4 women must sit completely within its own isolated quadrant with empty breathable margins top, bottom, left and right. Maximum width of pose 39 percent of full sheet. Scale them DOWN if needed. Keep all sword tips entirely visible. Clean black outlines. 4 characters in 2x2 arrangement. Left top two arms raised, both blades held high, right top both arms crossing in a forward scissor X cut to screen left as in reference; left bottom dash with knees bent and held back, two swords drawn back but tips pointing forward left. Right bottom flying perfectly horizontal thrust to front left with the straight rapier blade with round revolver brass guard, other hand extended back towards right holding curved saber blade above the shoulder just as in sample. Keep the same exact face, tipped hat, tan hair, black gloves, burgundy coat, dark red trousers, pants, black shoes, cigar and gold weapons as visible in reference.
```

#### val_dance_ground

```text
Use case: precise-object-edit. Re-draw exactly TWO characters, specifically the bottom-left and bottom-right poses from the FIRST sprite sheet, with a single specific correction: their feet must be flat firmly planted on the GROUND in a long low lunge. The second reference shows the desired leg stance at bottom left. Do not draw airborne jumping or running figures. DO NOT DRAW ANY FLOOR OR SHADOW. Preserve the two original attack poses from the waist up, gold weapons, arm placement and authentic outfit. Sprites for the exact same stylized anime woman from all three reference images.

Composition: two LONG horizontal poses STACKED VERTICALLY on a SQUARE PNG with actual transparent background, one full body subject in the top half, ONE in the bottom half, each horizontally oriented pose faces the LEFT edge of the image. NO OTHER POSES. Include every sword tip entirely. At least 30 clear transparent pixels around all four sides of EACH pose. Wide gap in middle. Clean PNG transparency, no FX or aura or ground or visible lines or backgrounds or text. Both legs of each character are visible. Feet flat, front shoe at left with whole sole touching the same horizontal invisible baseline as back shoe at right. Keep the exact two arms and two separate weapons visible in each pose.

TOP HALF: same as first sheet bottom left but with ground support. Low coiled lunge aiming LEFT with front knee bent at 90 degrees, the foot is directly below the knee and fully flat on the ground, and the rear leg fully extended straight back diagonally down-right to the ground. Both feet far apart, flat on ground. Torso leaning forward with both elbows bent, both hands at her ribcage, a pair of distinct long golden swords held parallel to each other at slightly different elevations with both tips pointing to screen left. Posed to BEGIN an explosive straight thrust.
BOTTOM HALF: same as first sheet bottom right, but GROUNDED extended fencing lunge. Front knee bent 90 degrees, front shin vertical, whole front foot flat on the ground. Rear leg straight and behind her, touching ground far to the right. Chest very low, body stretched forwards, facing LEFT. One arm thrust forwards holding the gold revolver-guard straight rapier aimed exactly horizontally to screen LEFT, absolutely straight and fully extended, the other arm straight behind her reaching back to screen RIGHT holding the long thin curved gold saber, preserving all of both blades. Emphasize actual lunge with deep forward stance and pointed shoes flat on floor.

Identical scale and matching face and costume. Keep the strong clean black cel-anime ink outlines from the references and stylized battle sprite proportions, semi-chibi head. Long pale ash blond hair covering one eye and swept backwards by motion, single sea green eye, dark cigar between lips, burgundy tipped wide brim hat with a cream band, burgundy split calf-length longcoat with double row of brass buttons and gold piping, cream pleated lining, ivory collar, round golden lapel brooch, high waist belt and dark wine pants, black gloves, dark shoes with cream soles, long orange and red sword scabbards at waist. Absolutely NO text or visible ground or shadows or FX. Transparent background.
```

</details>
