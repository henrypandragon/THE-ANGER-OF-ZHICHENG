# The ANGER OF ZHICHENG

**[在线游玩](https://henrypandragon.github.io/THE-ANGER-OF-ZHICHENG/)** · **[Windows x64 下载](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest/download/The-ANGER-OF-ZHICHENG.exe)** · [v0.7.0 更新说明](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/tag/v0.7.0) · [全部版本](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases)

六名角色，四档 AI，支持训练、本地双人和无尽挑战。手机请用浏览器横屏打开在线版。首次加载约 154 MiB，建议使用 Wi-Fi。

[角色数值与被动、手机操作及无尽计分](docs/0.7.0-战斗规则.md) · [本版源码](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/tree/v0.7.0) · [许可](LICENSE)

一款横版平台格斗游戏。下载 EXE 后双击即可离线游玩，无需安装 Godot、Python 或 .NET。窗口初始为 1280 × 720，F11 切换全屏。

[版本记录](CHANGELOG.md) · [招式表示例](docs/screens/moves06.png) · [童志诚招式](docs/tong.md) · [语音触发条件](docs/voices.md) · [地图与镜头](docs/skybridge.md)

![国师与暴血机制](docs/screens/guoshi07.png)

## 角色演示

先看 **[佐助对决瓦伦希娜 · 三局两胜](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/00-Sasuke-vs-Valencina.mp4)**，约 58 秒，采用早期版本的战斗规则。

接下来是五支角色演示，每支 60 秒，1080p60。每人 12 段独立对局，覆盖 24 条招式。为了展示连招，各段预设站位和能量，终结段另外设置剩余血量。画面下方显示最近三次出招输入。

| 下载 MP4 | 看点 |
|---|---|
| [宇智波佐助](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/01-Sasuke.mp4) | 雷印、易位、空中追击 |
| [瓦伦希娜](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/02-Valencina.mp4) | 预知眼、装弹与枪剑连携 |
| [童志诚](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/03-Tong-Zhicheng.mp4) | 战吼、拳尺相接、平台火浪 |
| [圣君](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/04-Shengjun.mp4) | 三层中毒、试卷封印与追击 |
| [Saber](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/05-Saber.mp4) | 三档剑气、真名解放与圣剑连斩 |

把 [离线播放页](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/download/v0.6.0/Showcase.html) 和六个 MP4 放在同一文件夹，保留原文件名，用浏览器打开 Showcase.html 即可跳转、慢放或循环观看。

以上演示录制于早期版本，当前战斗规则请以游戏内档案为准。

## 第一次游玩

1. 用鼠标或方向键选「训练模式」。左右切换角色，上下切换项目，Enter 确认。两边可选同一人物。
2. 选择宇智波佐助，试着用 U 命中，再按空格闪到对手身后。近身依次按 J、Q、W、J、J、S + J，体验挑空追击。每次出招都需松开攻击键再按，留意命中停顿。
3. 选择瓦伦希娜，预知眼就绪时会自动防反，冷却 9 秒。起防 1 秒内手动触发仅冷却 5 秒。每次成功回复 6% 生命，叠加 7% 基础攻击至本回合结束。冷却期间起防前 4 帧仍可完美格挡并眩晕对手。防反后按前 + U 反击。I 命中后 4 秒内按 J 穿身追斩。有三格能量时近身按 S + I，命中后触发刀剑乱舞。按住 A 或 D 即可双刃后拖跑动，K 加速冲刺。单人对战中她的射击会消耗弹药，空格可装填。
4. 选择童志诚，地面空格捶胸战吼，S + U 让戒尺拍地放火。三格时用 S + I 召唤水管，第一管命中才会触发群管穿袭。
5. 选择圣君，按 I 发射试卷，命中后对手保持受击姿势 2.5 秒。连续命中可以叠三层毒。防守方可用 K + L 脱连。满能量按 S + I 释放「硫酸倾覆」。
6. Saber 开局满能量。I 只花一格，能量越充足，发出的金色剑气伤害越高。满能量按 S + I 进入「真名解放」，期间每秒回复 1.5% 最大生命。20 秒内再次攒满并发动大招会打出六道无法格挡的剑气，解放时间延长 6 秒。
7. 在「角色档案」左右滑动或按方向键切换角色，右侧点击图标、按 1 / 2 / 3 或上下滑动查看被动、特殊技和大招。按 H 查看无遮挡原画，点画面或按 Esc 返回档案。档案里的 Saber 可按 F 预览解放形态。选人时只有基础形态。
8. 单人对战有简单、普通、困难、大师四档，先赢两局的一方获胜。结算页可重赛、换人、看回放或回大厅。最高分按角色和难度留在本机，上一场录像保留到关闭游戏为止。
9. 无尽挑战自选对手，一条命对抗持续增强的困难 AI。普通格挡承受 50% 伤害且可致死，完美格挡免伤。战斗记录中可以切换到无尽纪录。

10. 国师按 I 通灵，命中后接 J 瞬身横斩。生命低于 50% 时用两格能量按 S + I 变身。奶龙每秒回复 1% 最大生命，之后消耗三格发动合击，暴血最多叠至三阶。

要快速登上最高层，开局让 1P 往左挪到左侧木台右端的正下方。找准木台和上方长台重叠的部分，按 W 起跳，站稳后再按 W。连续登上四层后，用 S + W 逐层下降。空中再按一次 W 可二段跳。镜头按双方距离和高差自动调整。

## 默认操作

| 功能 | 玩家一 | 本地玩家二 | 手柄 |
|---|---|---|---|
| 移动与方向派生 | A D S | 方向键 | 左摇杆或十字键 |
| 攻击、跳跃、冲刺 | J W K | 小键盘 1 2 3 | X A B |
| 常规技能、特殊技、防御 | U I L | 小键盘 4 5 6 | Y RB LB |
| 挑空、对空技能、重击派生 | Q E R | ↑ 配合小键盘 1、4、5 | ↑ 配合 X、Y、RB |
| 角色专属 | 空格 | 小键盘 0 | 按下右摇杆 |

- W 起跳，再按一次 W 二段跳，S + W 向下穿台，空中按 S 加速下落。横向移动立即转身，同时按 J 或 U 就向该方向攻击。按住 L + 后方向，再按 J 或 U 执行退步攻击。J + U 破防，K + L 消耗一格能量脱连，倒地时按 W 受身。I 消耗一格。S + I 需要满三格并清空能量，国师人形变身仅需两格。
- 1P 键盘按 Q 挑空，按 W 跳起追击。E 是对空技能，R 在普通攻击或常规技能命中后派生重击，每段连击限一次，不消耗能量。O 默认空闲。旧版默认键位会自动更新。
- 对战中 Esc 暂停，Tab 查招式。在招式表内左右换人，Enter 查看基础操作，F8 打开动作分解。动作分解内上下选动作组，左右逐帧，Tab 换人，R 转向，空格自动播放。瓦伦希娜的「处置」分组可查看八个按录像改绘的关键姿势。
- 训练国师可按 F9 切换残血预设。训练时 F1 换假人，F2 显示判定，F3 复位。按 F4 操作假人并录制最多 10 秒，再按一次结束，F5 循环播放。F6 暂停与继续，F7 单帧推进，F8 切换自然回能或锁定一至三格。
- 双人模式接一个手柄时由玩家二使用，接两个时依次分配。游戏设置可修改两位玩家的键位，以及音效、音乐、角色语音、震屏和闪光强度。设备支持的同时按键数量可能影响同键盘对打。
- 大厅按 L 查看引擎和字体许可。存档位于 `%APPDATA%\Godot\app_userdata\格斗测试版\battle-v1.cfg`。

## 开发与复测

[设计与模块](docs/design.md) · [转向与连斩测试](docs/facing.md) · [旧版战斗测试](docs/combat-tests.md) · [实机场景生成记录](docs/beta-art.md) · [佐助动作](docs/sasuke.md) · [瓦伦希娜动作](docs/sprites.md)

Godot 4 是用来编辑场景、编写脚本和导出游戏的开发引擎。本项目用 Godot 4.8 标准版和 GDScript。开发时在编辑器打开 [game/project.godot](game/project.godot)。本机工具与发布模板位于 `.tools/godot-4.8`。更换开发机时需准备同版编辑器、Windows x64 模板和 Web 无线程模板，并调整 [导出预设](game/export_presets.cfg) 的模板路径。

在项目根目录使用 PowerShell 执行以下命令。测试覆盖战斗逻辑、跨层追击、镜头取景、角色比例、图形界面、动作镜像和脚底定位。

```powershell
New-Item -ItemType Directory -Force -Path 'builds/qa','builds/v0.7.0/web' | Out-Null
$godot = '.\.tools\godot-4.8\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path game --import
& $godot --headless --path game --script res://tests/mechanics07.gd
& $godot --headless --path game --script res://tests/menu07.gd
& $godot --headless --path game --script res://tests/mechanics06.gd
& $godot --headless --path game --script res://tests/combat_test.gd -- soak
& $godot --path game --audio-driver Dummy --script res://tests/menu06.gd
& $godot --path game --audio-driver Dummy --script res://tests/ink_test.gd
& $godot --headless --path game --script res://tests/skybridge_test.gd
& $godot --headless --path game --script res://tests/voice_test.gd
& $godot --path game --resolution 320x180 --audio-driver Dummy --script res://tests/size_review.gd --quit-after 60
& $godot --path game --resolution 1280x720 --audio-driver Dummy --script res://tests/ui_run.gd --quit-after 220
& $godot --path game --resolution 320x180 --audio-driver Dummy --script res://tests/pose_check.gd --quit-after 1050
& $godot --path game --resolution 960x540 --audio-driver Dummy --fixed-fps 60 --script res://tests/ground_check.gd --quit-after 1950
& $godot --headless --path game --export-release Windows
& $godot --headless --path game --export-release Web
& '.\builds\v0.7.0\The-ANGER-OF-ZHICHENG.exe' -- --demo
```

最后一条直接播放演示，开局使用预录指令，后半由两名电脑对战。默认双击仍进入大厅。

本版含一张场景，动作分解中佐助有 67 个姿势，瓦伦希娜有 86 个姿势，童志诚有 84 个姿势。圣君、Saber 和真名解放形态采用独立的全身动作图，剑身轮廓依据每帧的握持点和剑尖方向绘制。每人有 24 条攻击指令，部分招式复用姿势。联机仅保留输入与回滚接口。美术以用户上传的角色图为基础改绘，细节存在变化。16 条韩语配音由用户提供。音效和器乐配乐由 Sound 生成，字库为 [Noto Serif SC Bold](game/fonts/OFL.txt)。
