# The ANGER OF ZHICHENG

**[下载 Windows x64 试玩版](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest/download/The-ANGER-OF-ZHICHENG.exe)** · [全部版本](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases)

一款横版平台格斗游戏。下载 EXE 后双击即可离线游玩，无需安装 Godot、Python 或 .NET。窗口初始为 1280 × 720，F11 切换全屏。

[版本记录](CHANGELOG.md) · [新版按键](docs/screens/guide051.png) · [招式表示例](docs/screens/tong-moves.png) · [童志诚招式](docs/tong.md) · [语音触发条件](docs/voices.md) · [地图与镜头](docs/skybridge.md)

![选人界面](docs/screens/tong-pick.png)

开发机的单文件版本位于 `builds/The-ANGER-OF-ZHICHENG.exe`。录像、历史截图、差分包和原始参考资料不随源码提交，早期设计文档中的相关链接仅在开发机可用。开发机上的 `preview/本地素材索引.md` 保留了原有的预览入口。

## 第一次游玩

1. 用鼠标或方向键选「训练模式」。左右切换角色，上下切换项目，Enter 确认。两边可选同一人物。
2. 选择宇智波佐助，试着用 U 命中，再按空格闪到对手身后。近身依次按 J、Q、W、J、J、S + J，体验挑空追击。每次出招都需松开攻击键再按，留意命中停顿。
3. 选择瓦伦希娜，按 L 开始防御的前 12 帧可触发「预知眼」，出现「完美防反」后按前 + U。有三格能量时近身按 S + I，命中后触发刀剑乱舞。按住 A 或 D 即可双刃后拖跑动，K 加速冲刺。单人对战中她的射击会消耗弹药，空格可装填。
4. 选择童志诚，地面空格捶胸战吼，S + U 让戒尺拍地放火。三格时用 S + I 召唤水管，第一管命中才会触发群管穿袭。
5. 单人对战有简单、普通、困难三档，先赢两局的一方获胜。结算页可重赛、换人、看回放或回大厅。最高分按角色和难度留在本机，上一场录像保留到关闭游戏为止。

要快速登上最高层，开局让 1P 往左挪到左侧木台右端的正下方。找准木台和上方长台重叠的部分，按 W 起跳，站稳后再按 W。连续登上四层后，用 S + W 逐层下降。空中再按一次 W 可二段跳。镜头按双方距离和高差自动调整。

## 默认操作

| 功能 | 玩家一 | 本地玩家二 | 手柄 |
|---|---|---|---|
| 移动与方向派生 | A D S | 方向键 | 左摇杆或十字键 |
| 攻击、跳跃、冲刺 | J W K | 小键盘 1 2 3 | X A B |
| 技能、必杀、防御 | U I L | 小键盘 4 5 6 | Y RB LB |
| 挑空、对空技能、两格必杀 | Q E R | ↑ 配合小键盘 1、4、5 | ↑ 配合 X、Y、RB |
| 角色专属 | 空格 | 小键盘 0 | 按下右摇杆 |

- W 起跳，再按一次 W 二段跳，S + W 向下穿台，空中按 S 加速下落。横向移动立即转身，同时按 J 或 U 就向该方向攻击。按住 L + 后方向，再按 J 或 U 执行退步攻击。J + U 破防，K + L 消耗一格能量脱连，倒地时按 W 受身。I、R、S + I 依次消耗一、二、三格能量。
- 1P 键盘按 Q 挑空，按 W 跳起追击。E 是对空技能，R 直接发动两格必杀。O 默认空闲。旧版默认键位会自动更新。
- 对战中 Esc 暂停，Tab 查招式。在招式表内左右换人，Enter 查看基础操作，F8 打开动作分解。动作分解内上下选动作组，左右逐帧，Tab 换人，R 转向，空格自动播放。瓦伦希娜的「处置」分组可查看八个按录像改绘的关键姿势。
- 训练时 F1 换假人，F2 显示判定，F3 复位。按 F4 操作假人并录制最多 10 秒，再按一次结束，F5 循环播放。F6 暂停与继续，F7 单帧推进。
- 双人模式接一个手柄时由玩家二使用，接两个时依次分配。游戏设置可修改两位玩家的键位，以及音效、音乐、角色语音、震屏和闪光强度。设备支持的同时按键数量可能影响同键盘对打。
- 大厅按 L 查看引擎和字体许可。存档位于 `%APPDATA%\Godot\app_userdata\格斗测试版\battle-v1.cfg`。

## 开发与复测

[设计与模块](docs/design.md) · [转向与连斩测试](docs/facing.md) · [旧版战斗测试](docs/combat-tests.md) · [实机场景生成记录](docs/beta-art.md) · [佐助动作](docs/sasuke.md) · [瓦伦希娜动作](docs/sprites.md)

Godot 4 是用来编辑场景、编写脚本和导出游戏的开发引擎。本项目用 Godot 4.8 标准版和 GDScript。开发时在编辑器打开 [game/project.godot](game/project.godot)。本机工具与发布模板位于 `.tools/godot-4.8`。更换开发机时需准备同版编辑器和 Windows x64 模板，并调整 [导出预设](game/export_presets.cfg) 的模板路径。

在项目根目录使用 PowerShell 执行以下命令。测试覆盖战斗逻辑、跨层追击、镜头取景、角色比例、图形界面、动作镜像和脚底定位。

```powershell
New-Item -ItemType Directory -Force -Path 'builds/qa' | Out-Null
$godot = '.\.tools\godot-4.8\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path game --import
& $godot --headless --path game --script res://tests/combat_test.gd -- soak
& $godot --headless --path game --script res://tests/skybridge_test.gd
& $godot --headless --path game --script res://tests/voice_test.gd
& $godot --path game --resolution 320x180 --audio-driver Dummy --script res://tests/size_review.gd --quit-after 60
& $godot --path game --resolution 1280x720 --audio-driver Dummy --script res://tests/ui_run.gd --quit-after 220
& $godot --path game --resolution 320x180 --audio-driver Dummy --script res://tests/pose_check.gd --quit-after 1050
& $godot --path game --resolution 960x540 --audio-driver Dummy --fixed-fps 60 --script res://tests/ground_check.gd --quit-after 1950
& $godot --headless --path game --export-release Windows
& '.\builds\The-ANGER-OF-ZHICHENG.exe' -- --demo
```

最后一条直接播放演示，开局使用预录指令，后半由两名电脑对战。默认双击仍进入大厅。`preview/动作预览.exe` 是早期动作样片，保留用于回溯。

本版含一张场景，动作分解中佐助有 67 个姿势，瓦伦希娜有 86 个姿势，童志诚有 84 个姿势。每人有 24 条攻击指令，部分招式复用姿势。联机仅保留输入与回滚接口。美术以用户上传的角色图为基础改绘，细节存在变化。16 条韩语配音由用户提供。音效和器乐配乐由 Sound 生成，字库为 [Noto Serif SC Bold](game/fonts/OFL.txt)。
