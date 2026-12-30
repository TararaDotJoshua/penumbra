# umbra-probing

Research branch of [Penumbra](https://github.com/TararaDotJoshua/penumbra) for **on-device SPTM probing** on iPhone 16 (`iPhone17,3` / T8140 / A18) running iOS 27.0.1 (`24A446`).

> **No SPTM bypass is achieved on this branch.** It is a probing/research build, not a release.

## Why this branch exists

Penumbra `main` (2.0.3 / 2.0.9) removed our SPTM probe and proof code (`6eb0d82`) and replaced the validated `iphone17,3-24a446` profile with an unvalidated candidate / dynamic layout resolver. This branch is cut from `bbd5601` — the last pre-sync snapshot that still contains the probe code, the validated profile, and the Home v3 research console.

Branch base: `bbd5601` (pre-2.0.9 tree, old Terminus backend). The general project README lives on `main`.

## What is in this branch

- `Cyanide/kexploit/terminus_bridge.{h,m}` — Terminus KRW bridge plus SPTM probe/proof code:
  - `terminus_run_sptm_probe()` — read-only Tier-2 probe (`tms_tier2_run`, `tms_alias_probe_run`)
  - `terminus_run_sptm_proof()` — PAPT/PTE SPTM-bypass proof (not auto-run)
- `Cyanide/terminus/device_profiles/iphone17,3-24a446.json` — runtime-validated profile (`scratch_base 0xfffffff00b958c00`, four ANE carriers)
- Home v3 console commits (`90af4e9`, `9209a1e`, `bbd5601`) and `kutils.m` self-`proc` lookup via `allproc`
- Everything else as of the pre-2.0.9 tree (this branch does **not** include main's dynamic Terminus core or 2.0.9 features)

## Activation and probe flow

`terminus_bridge_run()` → `krw_init()` → `terminus_run_sptm_probe()`.

The bridge deliberately skips the full `KRW_API` probe so the ANE read budget goes to the SPTM probe; the proof is present but not called automatically. Intended for iOS 27.0–27.2.1 with the exact `iphone17,3-24a446` profile; unknown device/build pairs fail closed.

## Known state

- Terminus kernel R/W on this phone/build is **validated** (`KRW_API PROBE PASS`, 2026-12-28; unaligned cross-qword writes and exact restore).
- A direct write to a user PTE through the PAPT alias **panics** (`ESR 0x9600004f`, L3 permission fault) — page-table aliases are read-only via SPRR class 1. Do not repeat casually.
- RETYPE prefill/round-trip routes are dead: SPTM zeroes pages retyped into table types (`0x270e0a08` → `bzero`).
- `IOSurface_map()` is **untested** on this phone.
- The probes are read-only unless modified. Keep each launch small (~12–15 reads) because ANE resources are limited; a SPTM violation panics and cleanly reboots the phone.
- Data-only effects (sandbox patch, SpringBoard tweak via RemoteCall) work without an SPTM bypass; they are independent of this probe work.

## Build

```sh
SDK=iphoneos ARCHS=arm64e ./build.sh
```

Output: `build/Penumbra-<version>.ipa` (arm64e, unsigned — sign with your own team). Bundle: `com.sociart.penumbra`.

## Next probing targets

- Runtime XNU IOUAT mode (`0xfffffff00b837768 + slide`; expect 1, 2 = disabled)
- Runtime frame-type `desc+0x34` via kernel-mapped `frame_type_params` (DART gate)
- Full PAPT alias leaf PTE of a live L3 type-20 table + a type-11 contrast page (SPRR class check)
- `pmap` field sanity reads (`+0x6c/+0x74/+0x90/+0x94/+0x9c`)
- Live DeviceTree/IORegistry check (`verify-gmmu-tlbis-at-sync` absent, `issue-gmmu-tlbis-at-retype=1`, `gpu-iouat`/`gpu` boot-arg)
- Static TTBAT-skip verification in our SPTM; `IOSurface_map` on a normal page first

**Do not** dereference SPTM's own static VAs (`0xfffffff02709xxxx`) via KRW — they are EL2-only and read garbage there. Use the kernel-mapped pointers (`libsptm_frame_type_params`, `libsptm_frame_table`, `libsptm_papt_ranges`).

## Cautions

- Stay on iOS 27.0–27.2.1; iOS 27.3 fixes Terminus (ANE parser bug). Back up the phone before probe sessions.
- Free personal-team provisioning expires; re-sign as needed.
- Do not commit or publish raw device logs, UDIDs, account details, or the raw `umbra-evidence-raw/` directory.
