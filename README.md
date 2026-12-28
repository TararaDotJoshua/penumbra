# Penumbra

English | [简体中文](README.zh-CN.md)

Penumbra is a semi-jailbreak for iOS 27. It pairs the Terminus kernel
read/write primitive with the Cyanide tweak layer: built-in SpringBoard
tweaks, file and system tools, and a log, in a small native UI.

It does **not** bypass SPTM/PPL, run unsigned code, install a bootstrap or
write to the system volume. Kernel access lives in memory for the current
boot; a respring or restart ends the session and you activate again.

## Status

Based on [Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus)
Beta 4 (2.0.3). Working on iPhone 16 (`iPhone17,3`), iOS 27.0.1 (`24A446`):

- Terminus ANE kernel read/write
- One-shot SpringBoard RemoteCall tweaks (for example App Switcher Grid)
- Process Viewer, System Info, File Browser and the other tools enabled on
  iOS 27

Still disabled on iOS 27 (the app shows them with the reason):

- Live tweaks: StatBar, NSBar, NiceBar Lite, Axon Lite, Gravity Lite, Themer,
  SnowBoard Lite, LiveWP, Dynamic Stage Lite, FastLockX Lite, QuickLoader,
  RepoTweaks
- Features needing launchd or another process (Force Quit, Location
  Simulator, JIT, App Decrypt, and similar)
- iPad Dock and SpringBoard Tools

Other device/build pairs follow the Terminus profiles shipped in
`Cyanide/terminus/sources/krw/` and `Cyanide/terminus/device_profiles/`.

## Build

Requires Xcode with the iOS 27 SDK.

Unsigned IPA (arm64e):

```sh
./build.sh
# build/Penumbra-2.0.3.ipa
```

Or build from Xcode: scheme **Cyanide**, bundle identifier
`com.sociart.penumbra`. Sign with your own certificate or sideload the
unsigned IPA with AltStore/Sideloadly.

## Layout

- `Cyanide/` — app, UI (`Cyanide/Penumbra/`), tweaks and tools
- `Cyanide/terminus/` — embedded Terminus kernel read/write
- `Cyanide/kexploit/` — exploit glue and the Terminus backend

## Credits

- [Terminus](https://github.com/Revealer-team/Terminus) — kernel read/write
- [Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus) — tweak
  layer and iOS 27 support

Cyanide's Terminus code is GPL-3.0 and the rest is AGPL-3.0; Penumbra keeps
the same licences.
