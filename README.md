# The ANGER OF ZHICHENG

**[在线游玩](https://henrypandragon.github.io/THE-ANGER-OF-ZHICHENG/)** · **[Windows x64 下载](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest/download/The-ANGER-OF-ZHICHENG.zip)** · [v0.8.2 发布页](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/tag/v0.8.2) · [本版源码](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/tree/v0.8.2)

横版平台格斗游戏，七名角色，支持四档 AI、训练、本地双人、无尽挑战和好友房。Windows 请完整解压，保留同目录 DLL，双击 The-ANGER-OF-ZHICHENG.exe。单机可离线运行，无需安装开发环境。手机请横屏打开网页版，首次加载约 160 MiB。

[操作、角色与联机说明](docs/0.8.md) · [版本记录](CHANGELOG.md) · [许可](LICENSE)

## v0.8.2 · 快捷联机

**房主**进入「联机模式 → 快捷联机」，点「创建房间」，把邀请链接或六位房间码发给好友。**好友**打开链接，点「进入游戏 → 加入」，或直接把链接或房间码粘进游戏。双方选人并准备，由房主点「开始对战」。

Windows 与网页可互联，手机请横屏。快捷联机无需自行启动服务，使用 PeerJS 公共配对和 WebRTC 直连。部分网络会限制直连，未预置 TURN 中继。只与可信好友分享房间码。

**[完整联机说明](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/blob/v0.8.2/docs/online.md)** · 两个压缩包均附 Online-Guide.txt，包含局域网开房、手机操作、断线重连与故障排查。

## 快速上手

1. 进入「单机模式 → 训练模式」，左右选择角色，Enter 确认。A / D 移动，W 跳跃，S + W 穿台，J 连击，K 冲刺，L 防御。受击时用 K + L 消耗一格脱困，冷却 8 秒。
2. U 为战技，空格为专属动作，I 消耗一格能量。人形国师 U 召唤奶龙需三格。橙环充满后按 S + I 释放大招。首页「按键招式」和「角色档案」可查看派生与暴击增益。
3. 手机端左侧摇杆移动，攻键右滑重击，技键下滑派生。大招和脱困有独立按钮，设置中可调整位置和尺寸。
4. 按 N 进入好友房。Windows 需通过最新正式版检查。需要局域网服务时切换至「局域网 / 自建」，按[指南](docs/online.md)操作。

![好友房双人选角](docs/screens/friends08.png)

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

## 开发与复测

使用 Godot 4.8 打开 game/project.godot。Windows 和 Web 共用战斗逻辑。打包依赖、测试入口和房间服务说明见[开发与复测](docs/0.8.md#开发与复测)。

美术以用户上传的角色图为基础改绘，16 条韩语配音由用户提供。音效和器乐配乐由 Sound 生成，字库为 [Noto Serif SC Bold](game/fonts/OFL.txt)。
