# The ANGER OF ZHICHENG

**[网页版单机](https://henrypandragon.github.io/THE-ANGER-OF-ZHICHENG/)** · **[Windows x64 下载](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest/download/The-ANGER-OF-ZHICHENG.zip)** · [v0.8.3 发布页](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/tag/v0.8.3) · [本版源码](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/tree/v0.8.3)

横版平台格斗游戏，七名角色。单机模式支持自由对战、训练和无尽挑战。手机请横屏打开网页版。**好友联机仅限 Windows 版**，无需单独安装 Tailscale。

[操作与数值表](docs/0.8.3.md) · [好友联机图文指南](docs/online083.md) · [版本记录](CHANGELOG.md) · [许可](LICENSE)

## v0.8.3 · 和好友开房

完整解压 Windows 版，保留同目录的 ZhichengLink.exe、DLL 和随附文件夹，双击 The-ANGER-OF-ZHICHENG.exe。选择「离线游玩」无需账号。

1. 两人各自点「登录联机」，在浏览器用 GitHub 登录 Tailscale。没有 GitHub 账号可用 QQ 邮箱注册。游戏已内置联机组件。
2. 如果两人分属不同的私人网络，房主先点「共享设备」，将游戏设备的共享链接私发给好友。好友在浏览器接受一次即可。
3. 房主在「Tailscale 好友房」创建房间，私发本局 **15 位邀请码**。好友在游戏内点「粘贴并加入」。双方选人、准备，房主点「开始对战」。

[图文联机指南](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/blob/v0.8.3/docs/online083.md) 包含注册、授权、共享、开房和故障排查。Windows 包内的 Online-Guide.html 可离线阅读。

## 快速上手

1. 进入「单机模式 → 训练模式」，左右选择角色，Enter 确认。A / D 移动，W 跳跃，S + W 穿台，J 连击，K 冲刺，L 防御。受击时用 K + L 消耗一格脱困，冷却 8 秒。
2. U 为战技，空格为专属动作，I 消耗一格能量。人形国师 U 召唤奶龙需三格。橙环充满后按 S + I 释放大招。首页「按键招式」和「角色档案」可查看派生与暴击增益。
3. 手机端左侧摇杆移动，攻键右滑重击，技键下滑派生。大招和脱困有独立按钮，设置中可调整位置和尺寸。
4. 「自由对战」可独立指定双方为真人或四档人机。若只有一位真人，无论站在哪边都用第一套按键。两边都选人机可开始观战。

![好友房双人选角](docs/screens/room083.png)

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

使用 Godot 4.8 打开 game/project.godot。Windows 和 Web 共用战斗逻辑。Windows 版的联机组件通过 PowerShell 7 运行 `./link/build.ps1` 构建，Go 版本见 [go.mod](link/go.mod)。完整测试与导出步骤见[发布工作流](.github/workflows/release.yml)。

美术以用户上传的角色图为基础改绘，16 条韩语配音由用户提供。音效和器乐配乐由 Sound 生成，字库为 [Noto Serif SC Bold](game/fonts/OFL.txt)。
