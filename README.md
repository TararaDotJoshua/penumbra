# SemiJB27 — iOS 27 半越狱工具

基于 [Terminus](https://github.com/Revealer-team/Terminus)（ANE 内核读写原语）与 [Cyanide](https://github.com/kolbicz/Cyanide)（用户空间 tweak 注入 / Installer / RemoteCall）打造的 **iOS 27 半越狱（semi-jailbreak）** 一键工具。

> **半越狱定义**：通过内核读写临时绕过代码签名与沙盒限制，实现 SpringBoard / App 的用户空间 tweak 注入；**不绕过 SPTM/PPL，不写系统分区，不安装 bootstrap，重启后失效，需重新激活**。这是 A14 及以上机型在 iOS 27 上目前唯一现实的越狱形态。

## 功能

- **一键启用 / 关闭半越狱**：`SemiJB/SemiJBManager` 自动做漏洞窗口、精确 profile 匹配、Terminus 初始化与 KRW 校验
- **实时状态面板**：显示设备型号、系统 build、命中 profile、kernel base/slide、激活状态
- **应用用户空间注入**：触发已启用的 tweak / SpringBoard 注入动作，复用 Cyanide 的 Installer、文件浏览器、RemoteCall 等工具箱
- **启动自动激活**开关（仅保存偏好，不持久化内核态）

## 支持范围

| 系统版本 | 后端 | 状态 |
|---|---|---|
| iOS/iPadOS 27.0 – 27.2.1 | Terminus（ANE） | ✅ 半越狱，仅精确机型/build |
| iOS/iPadOS 27.3 及以上 | — | ❌ 苹果已修复 ANE 解析器漏洞 |

内置精确 profile 见 [`Cyanide/terminus/device_profiles`](Cyanide/terminus/device_profiles/)：

| 机型 | build | 对应系统 |
|---|---|---|
| `iPhone12,1`（iPhone 11） | `24B156` / `24B119` | iOS 27.2.1 / 27.2 |
| `iPhone12,3`（iPhone 11 Pro） | `24B156` | iOS 27.2.1 |
| `iPhone12,8`（iPhone SE 2） | `24A446` / `24B156` | iOS 27.0.1 / 27.2.1 |
| `iPad16,1`（iPad mini A17 Pro） | `24B156` | iOS 27.2.1 |
| `iPhone15,3`（iPhone 14 Pro Max） | `24B156` / `24B5089g` | iOS 27.2.1 / 27.2 beta 2 |
| `iPhone16,1`（iPhone 15 Pro） | `24B156` | iOS 27.2.1 |
| `iPhone16,2`（iPhone 15 Pro Max） | `24A446` | iOS 27.0.1 |
| `iPhone17,5`（iPhone 16e） | `24A446` | iOS 27.0.1 |
| `iPhone18,1`（iPhone 17 Pro） | `24A446` | iOS 27.0.1 |
| `iPhone18,2`（iPhone 17 Pro Max） | `24B156` | iOS 27.2.1 |
| `iPhone19,2`（iPhone 18 Pro） | `24A446` | iOS 27.0.1 |
| `iPhone19,4`（iPhone Duo） | `24A94425` / `24A94232` / `24B91034` | iOS 27.1 / 27.1 / 27.2.1 |

以上 17 条均为可读写的已验证 profile（只保留可用项）。其余未知机型/build 组合会在 ANE 初始化前直接失败；27.3 及以上不做支持（ANE 解析器已修复，仅保留 fail-closed 逻辑，不内置 27.3 的 profile）。

## 半越狱能做到 / 做不到

| 能做 | 不能做 |
|---|---|
| 内核 R/W 与 AMFI / codesign 临时绕过 | 绕过 SPTM / PPL（A14+ 无公开方案） |
| SpringBoard / App 用户空间 tweak 注入 | 安装 bootstrap、持久 rootfs |
| 主题、UI 修改、越狱检测绕过等无 root 需求插件 | Sileo / Zebra 及需要真实 root 的完整插件 |
| 复用 Cyanide 的 Installer / 文件浏览器 / RemoteCall | 重启后保持激活（需重跑） |

> A12/A13（iPhone XS/XR/11 系列/SE2）可搭配公开的 Momentarius 硬件级 SPTM 绕过实现完整越狱；A14+ 请使用本工具的半越狱形态。

## 构建

GitHub Actions 已配置 `macos-26-intel` 自动编译无签名 IPA（含 iOS 27 `HOST_VM_INFO64` ABI 兼容层）。本地构建需要 macOS + Xcode：

```sh
SDK=iphoneos ARCHS=arm64e ./build.sh
```

产物：`build/SemiJB27-<version>.ipa`（arm64e 无签名，需自行签名侧载）。

## 已知限制

- **偏移需按真机核对**：`offsets_init()` 沿用上游扫描逻辑，iOS 27 内核结构偏移可能在部分 profile 上漂移。
- **写入约束**：Terminus 单次公开写入上限 1 MiB、单次 socket 访问 ≤8 字节且限于单个 16 KiB 内核页；首次运行需从 Apple 固件 CDN 下载对应 build 的 kernelcache（或内置离线文件）。
- **稳定性**：半越狱为内存级修改，系统升级 / 重启后自动失效，属预期行为。

## 致谢

- Terminus：[Revealer Project](https://github.com/Revealer-team/Terminus) — 0xjohnny、@ecc521、forcequit、htrowii、weezerOSINT
- Cyanide：[kolbicz/Cyanide](https://github.com/kolbicz/Cyanide) / [@zeroxjf](https://github.com/zeroxjf)
- 许可：AGPL-3.0（Cyanide）+ GPL-3.0（Terminus，含 Dopamine 例外）
