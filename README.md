# umbra-probing

Minimal research app for **on-device SPTM probing** on iPhone 16 (`iPhone17,3` / T8140 / A18) running iOS 27.0.1 (`24A446`).

> **No SPTM bypass is achieved here.** The probe is read-only; do not expect root, tweaks, or persistence from this app.

## What this branch is

This branch is deliberately trimmed to only what the SPTM probe needs: the Terminus ANE kernel R/W primitive, the runtime-validated `iphone17,3-24a446` profile, and the PAPT/PTE probe and proof code from the pre-sync tree (`bbd5601`). All Penumbra/Cyanide UI, tweaks, installer, assets, release notes, tests and CI were removed. The old tree remains in git history.

## Layout

```
build.sh                              build script (no Xcode project needed)
Cyanide/
  main.m, AppDelegate.*, SceneDelegate.*
  ProbeViewController.*               @{Run SPTM probe} button + log view
  probe_log.*                         log capture to screen and Documents/probe.log
  Info.plist
  kexploit/terminus_bridge.{h,m}      Terminus bridge + SPTM probe/proof code
  terminus/sources/...                Terminus ANE KRW + KASLR/kernelcache sources
  terminus/third_party/...            libgrabkernel2 + partial (vendored)
  terminus/resources/                 the four ANE carriers for iphone17,3-24a446
  terminus/device_profiles/iphone17,3-24a446.json
  terminus/LICENSE.txt
```

## Build

Needs Xcode with an iOS SDK, `bash`, and `zip`.

```sh
./build.sh
```

Produces `build/UmbraProbing.ipa` — unsigned, arm64e, bundle `com.sociart.umbra.probing`. Sign it with your own team/tool before installing.

## Run

Open **Umbra Probing**, tap **Run SPTM probe**. The app calls `terminus_bridge_run()` on a background thread: `krw_init()` → `terminus_run_sptm_probe()` (read-only Tier-2 probe). Output is shown on screen and appended to `Documents/probe.log` (visible in the Files app).

- Intended only for iOS 27.0–27.2.1 with the exact `iphone17,3-24a446` profile; other device/build pairs fail closed.
- The full `KRW_API` probe is skipped in this flow so the ANE read budget goes to the SPTM probe.
- `terminus_run_sptm_proof()` (the PAPT-alias write proof) remains in `terminus_bridge.m` but is not called by the app.

## Known state

- Terminus kernel R/W on this phone/build is **validated** (`KRW_API PROBE PASS`, 2026-12-28; unaligned cross-qword writes and exact restore).
- A direct write to a user PTE through the PAPT alias **panics** (`ESR 0x9600004f`, L3 permission fault): page-table aliases are read-only via SPRR class 1.
- RETYPE prefill/round-trip routes are dead: SPTM zeroes pages retyped into table types (`0x270e0a08` → `bzero`).
- `IOSurface_map()` is **untested** on this phone.
- No SPTM bypass has been achieved.

## Next probing targets

- Runtime XNU IOUAT mode (`0xfffffff00b837768 + slide`; expect 1, 2 = disabled)
- Runtime frame-type `desc+0x34` via kernel-mapped `frame_type_params` (DART gate)
- Full PAPT alias leaf PTE of a live L3 type-20 table + a type-11 contrast page
- `pmap` field reads (`+0x6c/+0x74/+0x90/+0x94/+0x9c`)
- Live DeviceTree/IORegistry check (`verify-gmmu-tlbis-at-sync` absent, `issue-gmmu-tlbis-at-retype=1`, `gpu-iouat`/`gpu` boot-arg)
- Static TTBAT-skip verification in our SPTM; `IOSurface_map` on a normal page first

**Do not** dereference SPTM's own static VAs (`0xfffffff02709xxxx`) via KRW — they are EL2-only and read garbage there. Use kernel-mapped pointers (`libsptm_frame_type_params`, `libsptm_frame_table`, `libsptm_papt_ranges`).

## Cautions

- Stay on iOS 27.0–27.2.1; iOS 27.3 fixes Terminus. Back up the phone before probe sessions.
- Probes are read-only; a SPTM violation panics and cleanly reboots the phone. Keep launches small (~12–15 reads) because ANE resources are limited.
- Never commit or publish raw device logs, UDIDs, or account details.
- Licences: Penumbra root `LICENSE`; Terminus `Cyanide/terminus/LICENSE.txt` (GPL-3.0 with Dopamine exception); third-party sources retain their own terms.
