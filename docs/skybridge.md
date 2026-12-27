# 0.4.0　五层战场与人物比例

[Windows 试玩版](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest) · [实机录像](../builds/五层战场与镜头.mp4) · [固定倍率动作对照](../builds/qa/body_scale.png) · [刀剑乱舞录像拆解](motion-03.md)

## 走一遍地图

开局往左挪到左木台右端正下方。用 W 跳上去，站在木台与上一层相交的窄段，每次落稳再按 W，沿同一列可一直往上。S + W 向下穿台，脚下有平台时先落在最近的一层。空中按 W 可再跳一次，按 K 冲刺。站在平台外缘向外跳，可以绕开下方平台。

[五层战场与镜头](../builds/五层战场与镜头.mp4) 为 60 帧实机录制。开头双方从地面连跳四次，约 4 秒时在最高层打出六段刀剑乱舞。约 6.5 秒重置站位，接着连续落台。约 12 秒两人跑到两端，再冲回近身。录像脚本预设双方初始位置和满能量，移动、伤害、动画与镜头使用游戏逻辑。

| 位置 | 高度坐标 | 平台数 |
|---|---:|---:|
| 底层地面 | 917 | 连续地面 |
| 木台 | 621 | 4 |
| 灯笼长廊 | 325 | 3 |
| 铁桥 | 29 | 4 |
| 顶层长廊 | −267 | 3 |

[场地数据](../game/combat/skybridge.gd) 把水平活动范围从 1,760 扩至 4,320。坐标从 −1,200 到 3,120。层间距 296，单跳可上升 306。[战斗逻辑](../game/combat/simulation.gd) 逐帧检查脚底向下穿过的台面。落台时只在请求当帧忽略脚下平台，避免按住向下时直接穿两层。[三档 AI](../game/combat/brain.gd) 根据延迟观察到的对手位置和平台边界选择起跳点，空中修正落点。录像快照保留攀登状态和目标横坐标。

![地图全景](../builds/qa/camera_whole.png)

## 人物大小与取景

[角色绘制](../game/data/actors.gd) 以 0.51 将校准后的原画换算到场景单位。普通动作、残影、受击和六连斩共享这一数值。以站姿约 472 的原画高度计，站立时约占 241 个场景单位。镜头移动会同时缩放双方和脚下平台，血条与角色标签保持屏幕字号。靠近后能看清手和护手，跑到地图两端时，人物会随视野扩大而缩小。

- [瓦伦希娜](../game/characters/brass.gd) 和[宇智波佐助](../game/characters/volt.gd) 的 `body_fit` 记录各组动作的逐帧修正倍率。比较帽冠、脸、头发、肩宽和躯干。刀尖、飘带与展开的衣摆不计入身高。屈膝、前倾和低斩保留重心变化。
- [双刃绘制](../game/characters/val_weapons.gd) 让握点跟随拳头，把刃长与身体的逐帧修正分开。低扫时保留刀尖短暂掠过地面线的画面。
- [镜头](../game/ui/duel_camera.gd) 同时检查宽度和高度。两人一起上台时跟随高度，一人在上、一人在下时扩大取景。命中[刀剑乱舞](../game/ui/sword_dance.gd) 后整段推进一次，最后收回，取消逐刀局部放大。平台上保留实际水平站位，地面允许穿身。
- [固定倍率对照图](../builds/qa/body_scale.png) 取消运镜、残影和光效。横线标出站姿头顶和鞋底。各帧是独立绘制的，轮廓仍有细微区别。脚底定位测试检查的是投影锚点。

| 同层水平间距 | 实测镜头倍率 | 画面 |
|---:|---:|---|
| 245 | 1.178 | [近身](../builds/qa/camera_near.png) |
| 1,050 | 1.005 | [中距离](../builds/qa/camera_mid.png) |
| 1,920 | 0.732 | [远距离](../builds/qa/camera_far.png) |
| 4,320 | 0.362 | [两端](../builds/qa/camera_whole.png) |

## 复测记录

- [场地测试](../game/tests/skybridge_test.gd) 共 5,944 项通过。包括 14 座平台的跳上和落台、5,832 个镜头边界检查及 84 次跨层追击，后者覆盖两个角色、三档 AI 和全部平台。
- [连续对战演示](../game/tests/skybridge_show.gd) 核对四次上升、顶层六次命中、四次下降、最大间距和冲回近景。用[脚底定位测试](../game/tests/ground_check.gd) 检查五个高度、左右两个方向共 1,230 帧，攻击者锚点垂直误差最大为 0。该组测试内相邻帧镜头倍率差最大为 0.01361。
- [固定倍率出图](../game/tests/size_review.gd)、[动作镜像测试](../game/tests/pose_check.gd) 和[界面测试](../game/tests/ui_run.gd) 使用 Godot 实际渲染。战斗检查 3,662 项通过。导出的 Windows x64 单文件复制到空目录后能正常启动，演示终局 2 比 0，回放结果一致。

## 平台素材

使用内置 ImageGen，以[原场景](../game/art/menu/stage.png)作为配色和笔触参考。生成的透明图集保存在 [game/art/menu/pier_ledges.png](../game/art/menu/pier_ledges.png)。[场景脚本](../game/ui/arena.gd) 分区取样并对齐碰撞台面。生成提示词如下。

```text
For an expanded side-scrolling 2D game set above this city use the attached art as a strict style guide. Draw a transparent PNG sprite atlas containing exactly THREE isolated long horizontal ledges / bridges, stacked vertically in three rows on a SQUARE canvas. Each is a separately usable complete floating side view slim fighting-game platform with exposed ends, cut-out against transparency. Flat top, straight perfectly horizontal walking edge, front elevation, small amount of visible top surface. They MUST run across 91% of the width, no clipping. No sky, ground, people, words or background. Blank transparent borders between objects and on each side. The three platform silhouettes are long, narrow and visually distinct, each made of a substantial dark ebon steel frame with weathered vermilion lacquer and rivets, thin golden-brass cap along the flat TOP, sparse warm lights, and cool bluish shadows like the reference artwork. Readable outline, graphic shaded anime inks and painterly chipped edges. No parts protrude above the perfectly flat deck. 
Top row: level dark timber catwalk on a vermilion iron beam with three segments of low triangular iron bracing beneath, amber light at either end, held together with gold bolts. 
Middle row: Japanese castle wood balcony, beam with worn red lacquer and gold corners and dark teal tiled awning tucked just below the leading edge. Pair of tiny warm orange glowing paper lanterns hanging below it, one toward each end, red tassels. No railings. 
Bottom row: a high iron viaduct span with gunmetal blue steel and riveted bronze corners, one very small tattered crimson pennant below either end, open angular struts tapering into a short triangle underneath. 
Three separated standalone horizontal platform asset cutouts, ready for layering over the supplied scene. Very wide and slender silhouettes, all details in lower half of each asset. No columns to the ground. True transparent background.
```
