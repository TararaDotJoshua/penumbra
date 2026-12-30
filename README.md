<p align="center">
  <img src="Cyanide/Assets.xcassets/AppIcon.appiconset/icon-ios-1024x1024.png" alt="Penumbra icon: a dark disc with a glowing crescent" width="128">
</p>

<h1 align="center">Penumbra</h1>

<p align="center">A semi-jailbreak for iOS 27.0 to 27.2.1.</p>

<p align="center">
  <a href="https://github.com/TararaDotJoshua/penumbra/releases/latest"><img src="https://img.shields.io/github/v/release/TararaDotJoshua/penumbra" alt="Latest release"></a>
  <a href="https://github.com/TararaDotJoshua/penumbra/actions/workflows/build-ipa.yml"><img src="https://github.com/TararaDotJoshua/penumbra/actions/workflows/build-ipa.yml/badge.svg?branch=main" alt="Build status"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0-blue" alt="License: AGPL-3.0"></a>
</p>

<p align="center">English | <a href="README.zh-CN.md">简体中文</a></p>

Penumbra pairs the [Terminus](https://github.com/Revealer-team/Terminus) kernel
read/write primitive with the
[Cyanide](https://github.com/kolbicz/Cyanide-terminus) tweak layer. You get
SpringBoard and live tweaks, App Decrypt, Carrier Alias, CarPlay without Siri,
Powercuff, file tools and system tools in a native SwiftUI app.

Based on Cyanide-terminus Beta 7 (2.0.9) and the rebuilt Terminus core.

> [!WARNING]
> A run can crash or restart your device, and some tools change system files
> that stay changed after a restart. Back up first, and use it only on a device
> you own.

## What it does and doesn't do

| Works on iOS 27 | Not available |
| --- | --- |
| Kernel read/write for the current boot | SPTM/PPL bypass |
| SpringBoard and live tweaks, such as App Switcher Grid and Gravity Lite | Running unsigned code |
| App Decrypt, Carrier Alias, CarPlay without Siri and Powercuff | Bootstrap or package manager |
| Process Viewer, System Info, File Browser and Daemon Manager | Writing to the system volume |
| OTA update blocking | Force Quit and Location Simulator |

A respring or restart ends the kernel session, and you activate again. Live
tweaks need Penumbra open in the background (Keep Alive), so turn them off
before you close it.

Still turned off or limited on iOS 27, with the reason shown in the app:

- **Live tweaks** on the iPhone 11 family and on iOS 27 beta builds
- **CarPlay without Siri** and **Powercuff** on the iPhone 11 family
- **Force Quit** and **Location Simulator**, which need another system process
- **SpringBoard Tools** and font overwrite, which are not adapted yet

## Compatibility

Both the model and the exact iOS build must match a built-in profile. To find
your build, go to Settings → General → About and tap iOS Version.

| Device | iOS | Status |
| --- | --- | --- |
| iPhone 16 (`iPhone17,3`) | 27.0.1 (`24A446`) | Tested with Penumbra; profile unchanged in 2.0.9 |
| iPhone 11 Pro, 12, 12 Pro, 13, 14, 15 Pro Max, 16 family, 17 family and Air, 18 Pro and 18 Pro Max, iPad Air 5 | depending on the model | Tweaks confirmed by upstream in Beta 5 or 6; see the [Beta 7 notes](docs/releases/RELEASE_NOTES_BETA_7.md#supported-devices) and the [support matrix](SUPPORT-MATRIX.md) |
| Other iPhone 13 to 18 models and iPhone Duo | 27.0 to 27.2.1, depending on the model | Enabled per the support matrix; see [Experimental mode](docs/releases/RELEASE_NOTES_BETA_6.md#experimental-mode) for unconfirmed pairs |
| iPhone 12 mini, 12 Pro Max and other unconfirmed pairs | as listed in the support matrix | Experimental mode |
| iPad except iPad Air 5 (`iPad13,17`) | Any | Not supported |
| iOS 27.3 and later, iOS 17 to 26 | Any | Not supported; the app points older iOS to Cyanide 1.x |

## Install

1. Download the IPA from the
   [latest release](https://github.com/TararaDotJoshua/penumbra/releases/latest).
2. The IPA is unsigned. Install it with AltStore or Sideloadly, or sign it with
   your own certificate.
3. Open Penumbra and tap **Activate**.

You can also add this source to AltStore:

```text
https://raw.githubusercontent.com/TararaDotJoshua/penumbra/main/source.json
```

## Build

You need a Mac and Xcode with the iOS 27 SDK.

```sh
git clone https://github.com/TararaDotJoshua/penumbra.git
cd penumbra
./build.sh
```

This writes an unsigned arm64e IPA to `build/Penumbra-<version>.ipa`. To build
in Xcode instead, open `Cyanide.xcodeproj` and use the **Cyanide** scheme.

Run the tests with `./scripts/run-tests.sh`. They don't need a device.

## Project layout

| Path | Contents |
| --- | --- |
| `Cyanide/` | App, tweaks and tools |
| `Cyanide/Penumbra/` | Penumbra's SwiftUI interface |
| `Cyanide/terminus/` | Embedded Terminus kernel read/write and device profiles |
| `Cyanide/kexploit/` | Kernel access glue and the Terminus backend |
| `CyanideControls/` | Control Center extension |
| `scripts/`, `tests/` | Build and release scripts, and host-side tests |
| `docs/` | Past release notes and the upstream README |

The Xcode project and folders keep the Cyanide name so upstream changes are
easier to merge.

## Contributing

Bug reports and device test results are welcome. See
[CONTRIBUTING.md](CONTRIBUTING.md), and [SECURITY.md](SECURITY.md) for private
reports.

## Credits

Penumbra builds on other people's work:

- [Terminus](https://github.com/Revealer-team/Terminus) by the Revealer team:
  kernel read/write
- [Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus) by Kolbicz:
  tweak layer and iOS 27 support
- [Cyanide](https://github.com/zeroxjf/cyanide) by zeroxjf: the original app
- [SemiJB27](https://github.com/mingzi88066/SemiJB27) by mingzi88066: the
  project Penumbra started from
- [Mariaax/penumbra](https://github.com/Mariaax/penumbra): the upstream
  Penumbra repository, with work by soci-art and others

The [upstream README](docs/upstream/README.md) and the
[Beta 7 notes](docs/releases/RELEASE_NOTES_BETA_7.md#credits) credit the authors
of individual tweaks and tools; past credits are in the
[Beta 6](docs/releases/RELEASE_NOTES_BETA_6.md#credits),
[Beta 5](docs/releases/RELEASE_NOTES_BETA_5.md#credits) and
[Beta 4](docs/releases/RELEASE_NOTES_BETA_4.md#credits) notes.

## License

Penumbra is licensed under [AGPL-3.0](LICENSE). The parts derived from Terminus
are under [GPL-3.0](Cyanide/terminus/LICENSE-Terminus-GPL-3.0.txt), as described
in the [Terminus notice](Cyanide/terminus/NOTICE-Terminus.txt). Other
third-party components keep their own licenses.
