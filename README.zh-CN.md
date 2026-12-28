# Penumbra

[English](README.md) | 简体中文

Penumbra 是面向 iOS 27 的半越狱工具：把 Terminus 的内核读写原语和
Cyanide 的插件层组合起来，提供内置 SpringBoard 插件、文件与系统工具以及
日志，界面使用原生 SwiftUI。

它**不**绕过 SPTM/PPL，不运行未签名代码，不安装 bootstrap，也不写入系统
分区。内核访问只存在于当前启动的内存中；注销（respring）或重启后会话结束，
需要重新激活。

## 当前状态

基于 [Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus)
Beta 4（2.0.3）。已在 iPhone 16（`iPhone17,3`）、iOS 27.0.1（`24A446`）
上验证可用：

- Terminus ANE 内核读写
- 一次性 SpringBoard RemoteCall 插件（例如 App Switcher Grid）
- Process Viewer、System Info、File Browser 等 iOS 27 上开放的工具

iOS 27 上仍处于禁用状态（应用内会显示原因）：

- 实时插件：StatBar、NSBar、NiceBar Lite、Axon Lite、Gravity Lite、
  Themer、SnowBoard Lite、LiveWP、Dynamic Stage Lite、FastLockX Lite、
  QuickLoader、RepoTweaks
- 需要 launchd 或其他进程的功能（Force Quit、Location Simulator、JIT、
  App Decrypt 等）
- iPad Dock 与 SpringBoard Tools

其它机型和系统 build 以 `Cyanide/terminus/sources/krw/` 与
`Cyanide/terminus/device_profiles/` 中自带的 Terminus profile 为准。

## 构建

需要带 iOS 27 SDK 的 Xcode。

生成未签名 IPA（arm64e）：

```sh
./build.sh
# build/Penumbra-2.0.3.ipa
```

也可以在 Xcode 中构建：scheme 选 **Cyanide**，Bundle ID 为
`com.sociart.penumbra`。请使用自己的证书签名，或用 AltStore/Sideloadly
侧载未签名 IPA。

## 目录

- `Cyanide/` — 应用、界面（`Cyanide/Penumbra/`）、插件与工具
- `Cyanide/terminus/` — 内嵌的 Terminus 内核读写
- `Cyanide/kexploit/` — 漏洞利用胶水与 Terminus 后端

## 致谢

- [Terminus](https://github.com/Revealer-team/Terminus) — 内核读写
- [Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus) — 插件层与 iOS 27 支持

Cyanide 的 Terminus 相关代码遵循 GPL-3.0，其余部分遵循 AGPL-3.0；
Penumbra 沿用相同的许可证。
