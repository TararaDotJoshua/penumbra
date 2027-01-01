# Penumbra 2.0.13

Penumbra 2.0.13 moves the bundled Cyanide tweak layer from Beta 9 to Beta 11
(2.0.13), and its Terminus integration with it. Cyanide's Beta 10 is included.
There is no Penumbra 2.0.12: the version number follows Cyanide's.

**IPA is unsigned (arm64e).** Sign it with your own certificate or sideload it
with AltStore or Sideloadly. Bundle ID: `com.sociart.penumbra`. Penumbra does
not bypass SPTM/PPL, run unsigned code or install a bootstrap.

> ⚠️ **Still an early beta.** On iOS 27, a tweak run can crash or restart your
> device. Some tools change system files or settings, such as Block Updates,
> Supervision and MobileGestalt, that stay changed until you undo them. Back up
> anything important first.

**Before you update:** turn off live tweaks, close Penumbra, restart your
device, then install 2.0.13 over your current version. Install it normally, not
in LiveContainer. If you skip the restart, respring once after the update,
otherwise Double-Tap to Lock can't be changed or removed.

**Don't update to iOS 27.3 or newer.** Apple fixed the bug there. Penumbra only
runs on iOS 27.0 to 27.2.1.

**How this was tested:** the build and the host-side tests pass, but this
Penumbra build has not been run on a device yet. "Confirmed" below means
confirmed by Cyanide-terminus testers.

## Removed

- **Six live tweaks:** StatBar, NSBar, NiceBar Lite, Axon Lite, Gravity Lite and
  Dynamic Stage Lite. They only worked while the app stayed open in the
  background, used more battery, and could freeze or restart the device. If one
  of them was on, 2.0.13 turns it off. Cyanide-terminus recommends the separate
  app [jinsb](https://github.com/34306/jinsb) by 34306 for this kind of tweak.
  **Tools → Live Tweaks (jinsb)** links to it and explains how to use both: close
  jinsb and respring before you run Penumbra, then start jinsb again. jinsb is not
  included in Penumbra.
- **Arrange Pages** in SBCustomizer. Icon Layout Backup replaces it.

## New capabilities

- **Icon Layout Backup:** saves where your icons are, including pages, folders,
  widgets and the Dock. If they moved after a respring or restart, run Penumbra
  before you apply anything else, and it asks whether to restore the saved
  layout. This also works from Apply Tweaks on Penumbra's own screens. Restoring
  is confirmed on the iPhone 17 Pro Max with 27.0.1.
- **Circle Icons:** makes app and folder icons round, from slightly rounder than
  usual to a full circle. Nothing keeps running, and a respring undoes it. Full
  circles are confirmed on the iPhone 17 Pro Max with 27.0.1.
- **Disable Today View:** removes the widgets page to the left of the first Home
  Screen page. Your widgets are kept. Confirmed on the iPhone 17 Pro Max with
  27.0.1.
- **Hotspot TTL / Hop Limit** (experimental, in Settings): sets the default IPv4
  TTL and IPv6 hop limit of the iPhone's own traffic to 63, or back to 64. It
  doesn't change traffic from devices that use your hotspot, and it doesn't lift
  any limits of your plan. A restart brings the usual values back. Not confirmed
  on a device yet.
- **More than one run per launch:** Penumbra can connect to the Home Screen again
  without being closed first. Confirmed on the iPhone 17 Pro Max with 27.0.1 and
  27.2.
- **iPad Dock** (on iPhones) can show 1 to 8 recent apps, or hide them or the App
  Library button. Not confirmed on a device yet.
- **Hide Page Dots** can keep the empty slider on screen.
- **App Decrypt** has a search field, and **Packages** lists your installed
  tweaks at the top.

## More devices

- **Experimental mode** covers over 270 more pairs of device and build, including
  almost every iPad with iOS 27 and the 27.2 RC (`24B115`) on iPhones. Hardly any
  of them have been run on a device; a run may fail or restart it.
- **iPad Pro 13-inch, M5 (`iPad17,3`) on 27.0 beta 4** (`24A5390f`) is supported.
- **iPhone 18 Pro models** with the factory builds `24A427` or `24A8428` are
  treated like 27.0.1. Not confirmed on a device yet.

The model and the exact build must both match. The
[support matrix](https://github.com/TararaDotJoshua/penumbra/blob/main/SUPPORT-MATRIX.md)
lists every pair.

## Terminus

- **iOS 27.0 betas:** the kernel layout lookup handles builds where a run stopped
  before getting kernel access, such as `24A5370h` and `24A5380h`. Not confirmed
  on a device yet.
- **iPhone 11 models, iPhone SE (2nd generation) and iPad 9 on 27.0 and 27.0.1:**
  a new way to get kernel access where runs stopped before. Not confirmed on a
  device yet.
- **M1 iPads and iPads with a lot of memory:** two problems that could stop a run
  or restart the iPad should be fixed.
- **Unsupported pairs:** if there is no confirmed way in for your model and build,
  the app says so instead of telling you to try again.
- The kernel read/write core is still based on upstream Terminus `ab98ffe` with
  Cyanide's changes, the same base as Cyanide-terminus Beta 11.

## Changed

- **SnowBoard Lite** is no longer a live tweak. It sets the icons once, on all
  Home Screen pages, in the Dock, in folders and in the App Library. To theme apps
  you install later, apply your tweaks again. It is available on the iPhone 11
  models, iPhone SE (2nd generation) and iPad 9 again.
- **Leaving the app while it disconnects:** it now waits until iOS has finished
  moving it to the background, which should prevent some restarts.

## Fixed

- **Check for Updates** looked at Cyanide's releases, so it offered Cyanide
  instead of Penumbra. It now checks Penumbra's. **On 2.0.11 and earlier, ignore
  that prompt** and update from Penumbra's releases or AltStore source.
- **Kill All Apps** skips Penumbra itself, and the **Location Services** control
  in Control Center refreshes when the app changes the setting.
- **Cylinder** also animates icons you moved to another page, and works on both
  screens of the iPhone Duo.
- **SBCustomizer** no longer makes the Dock icons tiny on iPads, and sets the grid
  on both screens of the iPhone Duo.
- **Powercuff** can be applied while Home Screen tweaks are turned on.
- **FastLockX Lite** no longer closes Notification Center on an unlocked device.
- **Hide Dock Background** works on both screens of the iPhone Duo.
- **Font Overwrite** keeps the colors of color fonts.
- **The bar with your pending changes** no longer goes missing in portrait with
  some signing tools.

## Known problems

- **iPhone 13 on 27.2.1:** a second run without closing the app can hang.
- **iPad Pro 11-inch, M2, Wi-Fi (`iPad14,3`) on 27.0:** a run can restart the
  iPad. Please don't run it there for now.
- **iPhone 14 Pro and 14 Pro Max:** a run can stop with "guard exception fields
  were not monotonic" in the log. Restart the iPhone and try again.
- **iPhone 14 on 27.2.1:** App Switcher Grid leaves the App Switcher empty.
- **Tendies Wallpapers** may not show up after you apply them.
- **QuickLoader and repo scripts with timers** need Penumbra open in the
  background. Turn them off before you close it.
- **Don't close or leave Penumbra during a run, a respring or while a tool is
  working.**
- **Not available on iOS 27 yet:** SpringBoard Tools, Location Simulator and
  Force Quit.

## Credits

This release is the work of the
[Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus) contributors. The
[Beta 11](https://github.com/TararaDotJoshua/penumbra/blob/main/docs/releases/RELEASE_NOTES_BETA_11.md#credits)
and
[Beta 10](https://github.com/TararaDotJoshua/penumbra/blob/main/docs/releases/RELEASE_NOTES_BETA_10.md#credits)
notes credit the authors of each change. Kernel access comes from
[Terminus](https://github.com/Revealer-team/Terminus) by the Revealer team.
