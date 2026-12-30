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
SpringBoard and live tweaks, Cylinder page effects, App Decrypt, Carrier Alias,
CarPlay without Siri, Powercuff, file tools and system tools in a native SwiftUI app.

**Current release: 2.0.11**, based on Cyanide-terminus Beta 9 (2.0.11) and the
Terminus core it ships. Read the
[full 2.0.11 release notes](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.11.md).

> [!WARNING]
> Still an early beta. A run can crash or restart your device, and some tools
> change system files or settings that stay changed until you undo them. Back
> up first, and use it only on a device you own.

## What's new in 2.0.11

This release includes Cyanide-terminus Beta 8 and Beta 9. **If you use live
tweaks on 2.0.9, please update:** 2.0.9 can heat up or restart your device while
one runs in the background.

- **Cylinder:** 3D effects while you swipe between Home Screen pages, with 71
  effects you can search, preview and combine.
- **Hide Home Bar** works on iOS 27, at once and without a respring.
- **Font Overwrite** is available on iOS 27. A restart always brings Apple's font
  back.
- **Home Screen margins** can go below 0 to use more of the screen.
- **Live tweaks:** no more busy waiting in the background, a faster SnowBoard
  Lite, icon dragging in Gravity Lite (experimental), and LiveWP should keep
  playing after you close Penumbra.
- **iPhone 11 models and iPhone SE (2nd generation):** Powercuff and CarPlay
  without Siri can be used.
- **More devices:** all iPhone 12 models on 27.0 and 27.0.1, and many more iPads
  in Experimental mode.
- **Safer runs:** on devices without all the values tweaks need, a run stops
  before it changes anything.
- **Interface:** the queue opens as a sheet, the Log has colors and a share
  button, and the Cyanide screens are fully translated into Simplified Chinese.

Several of these are not confirmed on a device yet; the
[full notes](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.11.md) say which. The
[What's New list](RELEASE_NOTES_2.0.11.md) is shown in the app, and the
[2.0.9 notes](docs/releases/RELEASE_NOTES_PENUMBRA_2.0.9.md) cover the previous
release.

## What it does and doesn't do

| Works on iOS 27 | Not available |
| --- | --- |
| Kernel read/write for the current boot | SPTM/PPL bypass |
| SpringBoard and live tweaks, such as Cylinder, Hide Home Bar and Gravity Lite | Running unsigned code |
| App Decrypt, Carrier Alias, Font Overwrite, CarPlay without Siri and Powercuff | Bootstrap or package manager |
| Process Viewer, System Info, File Browser and Daemon Manager | Writing to the system volume |
| OTA update blocking | Force Quit and Location Simulator |

A respring or restart ends the kernel session, and you activate again. Live
tweaks other than LiveWP need Penumbra open in the background (Keep Alive), so
turn them off before you close it.

Still turned off or limited on iOS 27, with the reason shown in the app:

- **Live tweaks, QuickLoader and repo tweaks** on the iPhone 11 models, iPhone SE
  (2nd generation) and iPad 9, and live tweaks on iOS 27 beta builds and on the
  iPhone 13 Pro with 27.0.1
- **Force Quit** and **Location Simulator**, which need another system process
- **SpringBoard Tools**, which is not adapted yet

## Compatibility

Both the model and the exact iOS build must match an included Terminus
profile. To find your build, go to Settings → General → About and tap iOS
Version. The [support matrix](SUPPORT-MATRIX.md) lists every device and build.

| Device | iOS | Status |
| --- | --- | --- |
| iPhone 16 (`iPhone17,3`) | 27.0.1 (`24A446`) | Tested with Penumbra 2.0.3; 2.0.11 not run on a device yet |
| iPhone 11 Pro, 12 to 12 Pro Max, 13, 13 Pro Max, 14, 15 Pro, 15 Pro Max, 16, 16 Pro, 16 Pro Max, 17, 17 Pro, 17 Pro Max, Air, 18 Pro, 18 Pro Max, iPad Air 5 (`iPad13,17`) | as listed in the Beta 9 notes | Tweaks confirmed by upstream in Beta 5 to 8 |
| iPhone 12 models | 27.0 (`24A435`, `24A437`) | Enabled; not confirmed yet |
| Other iPhone 11 to 18 models and iPhone Duo | 27.0 to 27.2.1, depending on the model | Per the support matrix; some need Experimental mode |
| iPad 9, 10 and A16, iPad mini 6 and A17 Pro, and several iPad Air and iPad Pro models | exact builds in the support matrix | Experimental mode only; mostly untested |
| Other iPads | Any | Not supported |
| iOS 27.3 and later | Any | Not supported; Apple fixed the bug |
| iOS 17 to 26 | Any | Not supported; the app points you to Cyanide 1.x |

The upstream [Beta 9 notes](docs/releases/RELEASE_NOTES_BETA_9.md#supported-devices)
have the full confirmed-device table.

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

You need a Mac and Xcode with the iOS 27 SDK. The app installs from iOS 17.0,
but only runs on iOS 27.0 to 27.2.1.

```sh
git clone https://github.com/TararaDotJoshua/penumbra.git
cd penumbra
./build.sh
```

This writes an unsigned arm64e IPA to `build/Penumbra-<version>.ipa`. To build
in Xcode instead, open `Cyanide.xcodeproj` and use the **Cyanide** scheme.

Run the host-side tests with `./scripts/run-tests.sh`. They don't need a device.

## Project layout

| Path | Contents |
| --- | --- |
| `Cyanide/` | App, tweaks and tools |
| `Cyanide/Penumbra/` | Penumbra's SwiftUI interface |
| `Cyanide/terminus/` | Embedded Terminus kernel read/write core and device profiles |
| `Cyanide/kexploit/` | Kernel access glue, Terminus backend and RemoteCall session |
| `CyanideControls/` | Control Center extension |
| `tools/terminus/` | Kernel profile data and manifest / support-matrix generators |
| `scripts/`, `tests/` | Build and release scripts, and host-side tests |
| `docs/` | Past and current release notes, plus the upstream README |
| `SUPPORT-MATRIX.md` | Every device and build with an included kernel profile |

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
[Beta 9 notes](docs/releases/RELEASE_NOTES_BETA_9.md#credits) credit the authors
of individual tweaks and tools; past credits are in the
[Beta 8](docs/releases/RELEASE_NOTES_BETA_8.md#credits),
[Beta 7](docs/releases/RELEASE_NOTES_BETA_7.md#credits),
[Beta 6](docs/releases/RELEASE_NOTES_BETA_6.md#credits),
[Beta 5](docs/releases/RELEASE_NOTES_BETA_5.md#credits) and
[Beta 4](docs/releases/RELEASE_NOTES_BETA_4.md#credits) notes.

## License

Penumbra is licensed under [AGPL-3.0](LICENSE). The parts derived from Terminus
are under [GPL-3.0](Cyanide/terminus/LICENSE-Terminus-GPL-3.0.txt), as described
in the [Terminus notice](Cyanide/terminus/NOTICE-Terminus.txt). Other
third-party components keep their own licenses.
