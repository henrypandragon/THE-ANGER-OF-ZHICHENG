## v0.8.2 · 快捷联机

**房主**进入「联机模式 → 快捷联机」，点「创建房间」，把邀请链接或六位房间码发给好友。**好友**打开链接，点「进入游戏 → 加入」，或直接把链接或房间码粘进游戏。双方选人并准备，由房主点「开始对战」。

Windows 与网页可互联，手机请横屏。快捷联机无需自行启动服务，使用 PeerJS 公共配对和 WebRTC 直连。部分网络会限制直连，未预置 TURN 中继。只与可信好友分享房间码。

**[完整联机说明](https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/blob/v0.8.2/docs/online.md)** · 两个压缩包均附 Online-Guide.txt，包含局域网开房、手机操作、断线重连与故障排查。

- Windows x64 请完整解压 The-ANGER-OF-ZHICHENG.zip，保留同目录 DLL，再双击游戏。旧版需更新后联机。
- 手机和电脑可以直接打开在线游玩页。Zhicheng-Web.zip 用于本地架设网页，包含 Preview-Local.cmd 和 Host-LAN.cmd。
- 自建服务入口保留在「局域网 / 自建」，可以直接输入房主 IP。连接失败可取消或重试。对战短时断线请保留窗口，等待约 15 秒自动重连。
