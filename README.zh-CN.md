<p align="center">
  <img src="Cyanide/Assets.xcassets/AppIcon.appiconset/icon-ios-1024x1024.png" alt="Penumbra 图标：带发光弧线的深色圆盘" width="128">
</p>

<h1 align="center">Penumbra</h1>

<p align="center">面向 iOS 27.0 至 27.2.1 的半越狱工具。</p>

<p align="center">
  <a href="https://github.com/TararaDotJoshua/penumbra/releases/latest"><img src="https://img.shields.io/github/v/release/TararaDotJoshua/penumbra" alt="最新版本"></a>
  <a href="https://github.com/TararaDotJoshua/penumbra/actions/workflows/build-ipa.yml"><img src="https://github.com/TararaDotJoshua/penumbra/actions/workflows/build-ipa.yml/badge.svg?branch=main" alt="构建状态"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0-blue" alt="许可证：AGPL-3.0"></a>
</p>

<p align="center"><a href="README.md">English</a> | 简体中文</p>

Penumbra 把 [Terminus](https://github.com/Revealer-team/Terminus) 的内核读写原语与
[Cyanide](https://github.com/kolbicz/Cyanide-terminus) 的插件层结合起来，在原生
SwiftUI 应用中提供 SpringBoard 与实时插件、App Decrypt、Carrier Alias、
CarPlay without Siri、Powercuff，以及文件工具和系统工具。

**当前版本：2.0.9**，基于 Cyanide-terminus Beta 7（2.0.9）与重建后的 Terminus
内核核心。完整说明见 [2.0.9 发布说明](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.9.md)。

> [!WARNING]
> 仍处于早期测试阶段。运行时可能导致设备崩溃或重启，部分工具修改的系统文件或设置在撤销前会一直有效。
> 请先备份，并且只在自己的设备上使用。

## 2.0.9 新功能

- **实时插件回归 iOS 27：** StatBar、NSBar、NiceBar Lite、Axon Lite、Gravity Lite、
  Themer、SnowBoard Lite、LiveWP、Stage Strip、QuickLoader 和 repo 插件可以重新启用。
  Penumbra 需要在后台保持运行（Keep Alive），请先从一个插件开始，关闭 Penumbra 前先关掉实时插件。
- **App Decrypt：** 为已安装的 App Store 应用制作解密副本（IPA），并显示每一步、进度和结果。
- **CarPlay without Siri** 和 **Powercuff** 现已在 iOS 27 上可用。Powercuff 请单独应用，效果持续到重启。
- **Carrier Alias：** 新插件，可用一行或两行显示自定义的运营商名称。
- **主屏幕插件：** Hide Dock Background、Hide Page Dots、Parallax、AirDrop for Everyone
  和 Remove Update Notice。
- **插件队列：** 点击队列中的插件可修改设置，可只应用单个插件而不清空队列，Cancel 不再显示为禁用。
- **实验模式：** 可在“不支持”界面直接尝试兼容但尚未确认的机型和 build。
- **重建的 Terminus 核心：** 运行更快更稳定；从精确 kernelcache 在运行时推导内核布局；
  动态解析 RemoteCall 布局；干净地移除 SpringBoard handler；更可靠的 kernelcache 下载。
- **更多设备：** iPhone 16 系列（27.2.1）、iPhone 15 Pro Max（27.2 与 27.2.1）、
  iPhone 11 系列（初步支持）、iPad Air 5（iPadOS 27.0 与 27.0.1），以及 iOS 27.2 beta 上的文件工具。
  iPad Dock 支持 iOS 27，并新增捷克语（Čeština）。
- **修复：** iPhone 15 Pro / 15 Pro Max 在 27.0.1 上的重启问题、安装应用后 Double-Tap to Lock 失效、
  Supervision 与 MobileGestalt 写入、3-App Limit 逐应用授权、FastLockX Lite 在 27.2.1 上的应用、
  File Browser 从 `/` 开始，以及 iPhone Duo 的 Dock 与队列布局。

应用内的“新功能”列表见 [RELEASE_NOTES_2.0.9.md](RELEASE_NOTES_2.0.9.md)，
完整变更见 [完整发布说明](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.9.md)。

## 功能范围

| iOS 27 上可用 | 不提供 |
| --- | --- |
| 当前启动期间的内核读写 | 绕过 SPTM/PPL |
| SpringBoard 插件与实时插件，例如 App Switcher Grid 和 Gravity Lite | 运行未签名代码 |
| App Decrypt、Carrier Alias、CarPlay without Siri、Powercuff | bootstrap 或包管理器 |
| Process Viewer、System Info、File Browser、Daemon Manager | 写入系统分区 |
| 屏蔽 OTA 更新 | Force Quit 和 Location Simulator |

注销（respring）或重启后内核会话结束，需要重新激活。实时插件需要 Penumbra
在后台保持运行（Keep Alive），关闭前请先关掉实时插件。

以下功能在 iOS 27 上仍不可用或受限，应用内会显示原因：

- **实时插件**：iPhone 11 系列和 iOS 27 beta 构建上不可用
- **CarPlay without Siri** 和 **Powercuff**：iPhone 11 系列上不可用
- **Force Quit** 和 **Location Simulator**：需要其他系统进程
- **SpringBoard Tools** 和字体覆盖：尚未适配

## 兼容性

机型和 iOS build 都必须与内置的 Terminus profile 完全匹配。可在“设置 → 通用 → 关于本机”中
点按 iOS 版本查看 build。[支持矩阵](SUPPORT-MATRIX.md)列出了所有机型与 build。

| 设备 | iOS | 状态 |
| --- | --- | --- |
| iPhone 16（`iPhone17,3`） | 27.0.1（`24A446`） | 已用 Penumbra 测试；2.0.9 中 profile 未变 |
| iPhone 11 Pro、12、12 Pro、13、14、15 Pro Max、16、16 Pro、16 Pro Max、17、17 Pro、17 Pro Max、Air、18 Pro、18 Pro Max、iPad Air 5 | 见 Beta 7 说明 | 上游在 Beta 5 或 6 中确认插件可用 |
| iPhone 16 系列、iPhone 15 Pro Max、iPhone 11（27.2） | 因机型而异，27.2 与 27.2.1 | 已启用内核访问与插件；并非所有组合都已确认 |
| 其他 iPhone 13 至 18 机型和 iPhone Duo | 因机型而异，27.0 至 27.2.1 | 按支持矩阵启用 |
| iPhone 12 mini、12 Pro Max 及其他未确认组合 | 见支持矩阵 | 仅实验模式 |
| iPad Air 5（`iPad13,17`） | 27.0（`24A437`）、27.0.1（`24A446`） | 支持 |
| 其他 iPad | 所有版本 | 不支持 |
| iOS 27.3 及以上 | 所有设备 | 不支持；Apple 已修复漏洞 |
| iOS 17 至 26 | 所有设备 | 不支持；应用会提示改用 Cyanide 1.x |

完整的已确认机型表见上游 [Beta 7 说明](docs/releases/RELEASE_NOTES_BETA_7.md#supported-devices)。

## 安装

1. 从[最新版本](https://github.com/TararaDotJoshua/penumbra/releases/latest)下载 IPA。
2. IPA 未签名。请用 AltStore 或 Sideloadly 安装，或使用自己的证书签名。
3. 打开 Penumbra 并激活。

也可以在 AltStore 中添加此源：

```text
https://raw.githubusercontent.com/TararaDotJoshua/penumbra/main/source.json
```

## 构建

需要 Mac 和带 iOS 27 SDK 的 Xcode。应用最低安装版本为 iOS 17.0，但仅在 iOS 27.0 至 27.2.1 上运行。

```sh
git clone https://github.com/TararaDotJoshua/penumbra.git
cd penumbra
./build.sh
```

未签名的 arm64e IPA 会写入 `build/Penumbra-<version>.ipa`。也可以在 Xcode 中打开
`Cyanide.xcodeproj`，使用 **Cyanide** scheme 构建。

运行主机端测试：`./scripts/run-tests.sh`，不需要设备。

## 项目结构

| 路径 | 内容 |
| --- | --- |
| `Cyanide/` | 应用、插件与工具 |
| `Cyanide/Penumbra/` | Penumbra 的 SwiftUI 界面 |
| `Cyanide/terminus/` | 内嵌的 Terminus 内核读写核心与设备 profile |
| `Cyanide/kexploit/` | 内核访问衔接、Terminus 后端与 RemoteCall 会话 |
| `CyanideControls/` | 控制中心扩展 |
| `tools/terminus/` | 内核 profile 数据以及 manifest / 支持矩阵生成脚本 |
| `scripts/`、`tests/` | 构建与发布脚本，以及主机端测试 |
| `docs/` | 往期与当前发布说明，以及上游 README |
| `SUPPORT-MATRIX.md` | 所有具有内置内核 profile 的机型与 build |

Xcode 工程与目录保留 Cyanide 名称，便于合并上游更新。

## 参与贡献

欢迎提交问题和设备测试结果。请参阅 [CONTRIBUTING.md](CONTRIBUTING.md)；
私密报告请参阅 [SECURITY.md](SECURITY.md)。

## 致谢

- [Terminus](https://github.com/Revealer-team/Terminus)（Revealer 团队）：内核读写
- [Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus)（Kolbicz）：插件层与 iOS 27 支持
- [Cyanide](https://github.com/zeroxjf/cyanide)（zeroxjf）：原始应用
- [SemiJB27](https://github.com/mingzi88066/SemiJB27)（mingzi88066）：Penumbra 的起点
- [Mariaax/penumbra](https://github.com/Mariaax/penumbra)：上游 Penumbra 仓库，包含 soci-art 等人的工作

各插件和工具的作者见[上游 README](docs/upstream/README.md) 和
[Beta 7 说明](docs/releases/RELEASE_NOTES_BETA_7.md#credits)；
往期致谢见 [Beta 6](docs/releases/RELEASE_NOTES_BETA_6.md#credits)、
[Beta 5](docs/releases/RELEASE_NOTES_BETA_5.md#credits) 和
[Beta 4 说明](docs/releases/RELEASE_NOTES_BETA_4.md#credits)。

## 许可证

Penumbra 采用 [AGPL-3.0](LICENSE)。源自 Terminus 的部分采用
[GPL-3.0](Cyanide/terminus/LICENSE-Terminus-GPL-3.0.txt)，详见
[Terminus 声明](Cyanide/terminus/NOTICE-Terminus.txt)。其他第三方组件保留各自的许可证。
