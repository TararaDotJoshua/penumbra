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
SwiftUI 应用中提供 SpringBoard 插件、Cylinder 翻页特效、App Decrypt、Carrier Alias、
CarPlay without Siri、Powercuff，以及文件工具和系统工具。

**当前版本：2.0.13**，基于 Cyanide-terminus Beta 11（2.0.13）及其内置的 Terminus
内核核心。完整说明见 [2.0.13 发布说明](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.13.md)。

> [!WARNING]
> 仍处于早期测试阶段。运行时可能导致设备崩溃或重启，部分工具修改的系统文件或设置在撤销前会一直有效。
> 请先备份，并且只在自己的设备上使用。

## 2.0.13 新功能

此版本包含 Cyanide-terminus Beta 10 和 Beta 11，并内置了 jinsb 的实时插件引擎。**更新后请注销或重启一次。**

- **内置实时插件（jinsb）：** **工具 → 实时插件** 现在直接打开 34306 的 jinsb 引擎，无需再安装第二个应用。
  新增 **NetHUD**（状态栏网速）、**MilkyWay**（悬浮窗口运行应用）、**2nd**（时钟下方日期）、**Atria**、
  **Dock5**、**DuoMirror**、**RealActionButton**、**ClipLog**、**Themes**、**Fonts** 和 **KeyboardStyle**，
  以及内置源（ClearDock、LabelFade、NoPageDots）和 Apps 页。Cylinder 仍使用 Penumbra 自带的版本。
- **Icon Layout Backup：** 注销或重启后图标位置改变时，可恢复原来的布局。
- **Circle Icons：** 将应用和文件夹图标变为圆形，圆度可调。
- **Disable Today View：** 移除主屏幕左侧的小组件页面。
- **Hotspot TTL / Hop Limit：** 设置中的新实验性工具。
- **每次启动可多次运行：** 无需关闭 Penumbra 即可再次应用插件。
- **SnowBoard Lite** 只需设置一次图标，不再持续运行。
- **更多选项：** iPad Dock 与 Hide Page Dots 新增选项，Cylinder 支持 iPhone Duo 的两块屏幕。
- **更多设备：** 几乎所有运行 iOS 27 的 iPad 都可以尝试实验模式。
- **Terminus：** 改进 iOS 27.0 beta、M1 iPad 和 iPhone 11 系列上的内核访问，尚未在设备上确认。
- **检查更新**现在查找 Penumbra 的版本，而不是 Cyanide 的版本。

**已移除：** StatBar、NSBar、NiceBar Lite、Axon Lite、Gravity Lite 和 Dynamic Stage Lite。
它们需要应用在后台保持运行，并可能导致设备卡死或重启。如需类似插件，请改用内置的
**工具 → 实时插件（jinsb）** 引擎。

jinsb 引擎及其插件是本次新加入 Penumbra 的，此构建尚未在设备上运行验证；Cyanide 自带的实时插件
不能与 jinsb 的插件同时运行。在两者之间切换前，请先关闭并重新打开 Penumbra。

其中部分功能尚未在设备上确认，详见[完整发布说明](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.13.md)。
应用内的“新功能”列表见 [RELEASE_NOTES_2.0.13.md](RELEASE_NOTES_2.0.13.md)，
上一版本见 [2.0.11 发布说明](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.11.md)。

## 功能范围

| iOS 27 上可用 | 不提供 |
| --- | --- |
| 当前启动期间的内核读写 | 绕过 SPTM/PPL |
| SpringBoard 插件，例如 Cylinder、Circle Icons 和 Hide Home Bar | 运行未签名代码 |
| App Decrypt、Carrier Alias、Font Overwrite、CarPlay without Siri、Powercuff | bootstrap 或包管理器 |
| Process Viewer、System Info、File Browser、Daemon Manager | 写入系统分区 |
| 屏蔽 OTA 更新 | Force Quit 和 Location Simulator |

注销（respring）或重启后内核会话结束，需要重新激活。带定时器的 QuickLoader 和 repo 脚本需要
Penumbra 在后台保持运行（Keep Alive），关闭前请先将其关掉。

以下功能在 iOS 27 上仍不可用或受限，应用内会显示原因：

- **LiveWP、QuickLoader 和 repo 插件**：iPhone 11 系列、iPhone SE（第 2 代）、iPad 9、
  iOS 27 beta 构建和 iPhone 13 Pro（27.0.1）上不可用
- **Force Quit** 和 **Location Simulator**：需要其他系统进程
- **SpringBoard Tools**：尚未适配

## 兼容性

机型和 iOS build 都必须与内置的 Terminus profile 完全匹配。可在“设置 → 通用 → 关于本机”中
点按 iOS 版本查看 build。[支持矩阵](SUPPORT-MATRIX.md)列出了所有机型与 build。

| 设备 | iOS | 状态 |
| --- | --- | --- |
| iPhone 16（`iPhone17,3`） | 27.0.1（`24A446`） | 已用 Penumbra 2.0.3 测试；2.0.13 尚未在设备上运行 |
| iPhone 11 Pro、12 至 12 Pro Max、13、13 Pro Max、14、15 Pro、15 Pro Max、16、16 Pro、16 Pro Max、17、17 Pro、17 Pro Max、Air、18 Pro、18 Pro Max、iPad Air 5（`iPad13,17`） | 见 Beta 9 说明 | 上游在 Beta 5 至 8 中确认插件可用 |
| iPhone 12 系列 | 27.0（`24A435`、`24A437`） | 已启用；尚未确认 |
| 其他 iPhone 11 至 18 机型和 iPhone Duo | 因机型而异，27.0 至 27.2.1 | 见支持矩阵；部分需要实验模式 |
| 几乎所有其他运行 iOS 27 的 iPad | 见支持矩阵中的具体 build | 仅实验模式；大多未经测试 |
| iPad Pro 11 英寸（第 2 代）和 12.9 英寸（第 4 代） | 所有版本 | 不支持 |
| iOS 27.3 及以上 | 所有设备 | 不支持；Apple 已修复漏洞 |
| iOS 17 至 26 | 所有设备 | 不支持；应用会提示改用 Cyanide 1.x |

完整的已确认机型表见上游 [Beta 9](docs/releases/RELEASE_NOTES_BETA_9.md#supported-devices) 和
[Beta 10 说明](docs/releases/RELEASE_NOTES_BETA_10.md#supported-devices)。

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
| `Cyanide/Jinsb/` | 内置的 jinsb 实时插件引擎、界面与已编译的插件 |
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
[Beta 11 说明](docs/releases/RELEASE_NOTES_BETA_11.md#credits)；
往期致谢见 [Beta 10](docs/releases/RELEASE_NOTES_BETA_10.md#credits)、
[Beta 9](docs/releases/RELEASE_NOTES_BETA_9.md#credits)、
[Beta 8](docs/releases/RELEASE_NOTES_BETA_8.md#credits)、
[Beta 7](docs/releases/RELEASE_NOTES_BETA_7.md#credits)、
[Beta 6](docs/releases/RELEASE_NOTES_BETA_6.md#credits)、
[Beta 5](docs/releases/RELEASE_NOTES_BETA_5.md#credits) 和
[Beta 4 说明](docs/releases/RELEASE_NOTES_BETA_4.md#credits)。

## 许可证

Penumbra 采用 [AGPL-3.0](LICENSE)。源自 Terminus 的部分采用
[GPL-3.0](Cyanide/terminus/LICENSE-Terminus-GPL-3.0.txt)，详见
[Terminus 声明](Cyanide/terminus/NOTICE-Terminus.txt)。其他第三方组件保留各自的许可证。
