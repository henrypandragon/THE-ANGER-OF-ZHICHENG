# The ANGER OF ZHICHENG

**[在线游玩](https://henrypandragon.github.io/THE-ANGER-OF-ZHICHENG/)** · **[Windows x64 下载](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest/download/The-ANGER-OF-ZHICHENG.zip)** · [v0.8.1 发布页](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/tag/v0.8.1) · [本版源码](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/tree/v0.8.1)

横版平台格斗游戏，七名角色，支持四档 AI、训练、本地双人、无尽挑战和好友房。Windows 请完整解压，保留同目录 DLL，双击 The-ANGER-OF-ZHICHENG.exe。单机可离线运行，无需安装开发环境。手机请横屏打开网页版，首次加载约 160 MiB。

[操作、角色与联机说明](docs/0.8.md) · [版本记录](CHANGELOG.md) · [许可](LICENSE)

## v0.8.1 · 神算子登场

在训练模式选「神算子」，按空格聚珠，按 I 投出流星，等它穿过对手后按 J 瞬移追斩。满橙环时按 S + I 展开「数域」。[查看技能与领域规则](docs/0.8.md#神算子)

## 快速上手

1. 进入「单机模式 → 训练模式」，左右选择角色，Enter 确认。A / D 移动，W 跳跃，S + W 穿台，J 连击，K 冲刺，L 防御。受击时用 K + L 消耗一格脱困，冷却 8 秒。
2. U 为战技，空格为专属动作，I 消耗一格能量。人形国师 U 召唤奶龙需三格。橙环充满后按 S + I 释放大招。首页「按键招式」和「角色档案」可查看派生与暴击增益。
3. 手机端左侧摇杆移动，攻键右滑重击，技键下滑派生。大招和脱困有独立按钮，设置中可调整位置和尺寸。
4. 好友房由一方运行随包的房间服务。局域网可运行 Host-LAN.cmd，双方在「联机模式」填写同一服务地址。Windows 进入联机时必须能验证最新正式版。公网需要可达的信令服务，部分网络还需要 TURN。GitHub Pages 使用 HTTPS，需要 WSS 服务。详见[开房步骤](docs/0.8.md)。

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
