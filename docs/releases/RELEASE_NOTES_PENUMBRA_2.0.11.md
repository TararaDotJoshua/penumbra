# Penumbra 2.0.11

Penumbra 2.0.11 moves the bundled Cyanide tweak layer from Beta 7 to Beta 9
(2.0.11), and its Terminus integration with it. Cyanide's Beta 8 is included.
There is no Penumbra 2.0.10: the version number follows Cyanide's.

**IPA is unsigned (arm64e).** Sign it with your own certificate or sideload it
with AltStore or Sideloadly. Bundle ID: `com.sociart.penumbra`. Penumbra does
not bypass SPTM/PPL, run unsigned code or install a bootstrap.

> ⚠️ **Still an early beta.** On iOS 27, a tweak run can crash or restart your
> device. Some tools change system files or settings, such as Block Updates,
> Supervision and MobileGestalt, that stay changed until you undo them. Back up
> anything important first.

**Using live tweaks on 2.0.9? Please update.** 2.0.9 can heat up or restart
your device while a live tweak runs in the background.

**Before you update:** turn off live tweaks, close Penumbra, restart your
device, then install 2.0.11 over your current version. Install it normally, not
in LiveContainer.

**Don't update to iOS 27.3 or newer.** Apple fixed the bug there. Penumbra only
runs on iOS 27.0 to 27.2.1.

**How this was tested:** the build and the host-side tests pass, but this
Penumbra build has not been run on a device yet. "Confirmed" below means
confirmed by Cyanide-terminus testers.

## New capabilities

- **Cylinder:** 3D effects while you swipe between Home Screen pages: the 62
  original effects and nine more, with search, live previews and combinations.
  It keeps working after you close Penumbra, until the next respring. Confirmed
  on the iPhone 17 Pro Max and 18 Pro Max with 27.0.1.
- **Hide Home Bar** works on iOS 27. It hides the bar in apps and on the Lock
  Screen at once, and lasts until the next respring. Hiding is confirmed on the
  iPhone 11 Pro with 27.2.1 and the iPhone 17 Pro Max with 27.0.1. The Restore
  button isn't confirmed yet; a respring brings the bar back.
- **Font Overwrite** is available on iOS 27. It replaces the system font, its
  italic or monospaced version, or the Lock Screen clock. Respring to see the
  new font; a restart always brings Apple's font back. Replacing the main font
  is confirmed on the iPhone 17 Pro Max with 27.0.1.
- **Home Screen margins** can go below 0, so icons can sit closer to the edges.
  Not confirmed on a device yet.
- **Gravity Lite:** drag icons with your finger (experimental). It also updates
  less often, so it should need less power.
- **LiveWP** runs inside the Home Screen process, so the video should keep
  playing after you close Penumbra. Not confirmed on a device yet.
- **Powercuff and CarPlay without Siri** can be used on the iPhone 11 models and
  iPhone SE (2nd generation). Apply each on its own. Powercuff is confirmed on
  the iPhone 11 Pro with 27.2.1.
- **Simplified Chinese:** the Cyanide screens are now fully translated.

## More devices

- **iPhone 12 mini and 12 Pro Max** on 27.0.1 no longer need Experimental mode.
- **All iPhone 12 models on 27.0** (`24A435`, `24A437`): tweaks should work. Not
  confirmed on a device yet.
- **iPhone 11 (`iPhone12,1`) on 27.0 RC** (`24A435`). Not confirmed on a device
  yet.
- **Experimental mode** covers many more iPads, from the iPad 9 and iPad mini 6
  to the M5 iPad Pro, plus iPhone 15 Pro Max and 16 Pro Max on 27.2 RC
  (`24B115`) and iPhone Duo on 27.2 (`24B91020`). Almost none of these have been
  run on a device; a run may fail or restart it.

The model and the exact build must both match. The
[support matrix](https://github.com/TararaDotJoshua/penumbra/blob/main/SUPPORT-MATRIX.md)
lists every pair.

## Terminus

- The included Terminus integration adds the kernel manifest rows and RemoteCall
  values for the devices above.
- On devices without all the values tweaks need, a run stops before it changes
  anything, instead of falling back to an older method made for iOS 26.
- `24A435` is no longer listed for the iPhone 18 Pro models. Apple never
  released that build for them.
- The kernel read/write core is still based on upstream Terminus `ab98ffe` with
  Cyanide's changes, the same base as Cyanide-terminus Beta 9. Upstream has since
  rewritten its core around a fixed offset table that covers fewer devices, so
  that rewrite is not included.

## Fixed since 2.0.9

- **Restarts and heat with live tweaks:** the app used a full CPU core while it
  waited in the background. It now sleeps between steps. Two people who reported
  the problem confirmed the fix.
- **Live tweaks that stopped after 45 seconds:** a short delay on the Home
  Screen no longer ends the connection.
- **SnowBoard Lite** checks only the page you see and the Dock, so it should no
  longer slow down or freeze the Home Screen. Themed Clock and Calendar icons
  sit in the right place.
- **FastLockX Lite** should unlock by itself after Face ID on iOS 27.
- **Passcode Style** writes its pictures in a way iOS 27 allows.
- **Carrier Alias** also renames carriers whose name ends with a line break.
- **Powercuff** is remembered after you close Penumbra.
- **QuickLoader and repo tweaks:** scripts that run once no longer keep the app
  busy, and scripts can no longer blank the home bar's image file.
- **Call Recording Sound** makes silent files that match your device's own
  sounds and checks them after writing.

## Changed

- **Packages, Sources & Settings:** the queue opens as a sheet and the run
  continues in it. The Log keeps its place, uses colors and has a share button.
  Titles and error messages look the same on every screen, and an iPhone in
  landscape shows the tabs at the side.
- **Lock Screen Duration** is now called **Lock Screen Timeout**. Your saved
  value stays.
- **iPhone 11 models, iPhone SE (2nd generation) and iPad 9:** live tweaks,
  QuickLoader, repo tweaks and the Sources tab are no longer shown.

## Known problems

- **One run per launch:** to apply more tweaks, close Penumbra and open it
  again. Tools that connect to the Home Screen count as a run too.
- **Live tweaks need Penumbra open in the background**, except LiveWP. Start with
  one, and turn them off before you close Penumbra, otherwise the Home Screen can
  freeze until iOS restarts it. Several at once can still restart the device.
- **Don't close or leave Penumbra during a run, a respring or while a tool is
  working.**
- **iPhone 14 Pro and 14 Pro Max:** a run can stop when it connects to the Home
  Screen, with "guard exception fields were not monotonic" in the log.
- **iPhone 11 on 27.0.1** and some **iOS 27.0 betas** stop before getting kernel
  access.
- **iPhone 14 on 27.2.1:** App Switcher Grid leaves the App Switcher empty.
- **Font Overwrite:** if the Home Screen keeps crashing with a new font,
  force-restart the device. That brings Apple's font back.
- **Powercuff:** apply it on its own. An earlier version hung on an iPhone 16
  Pro. If that happens, restart the iPhone.
- **Not available on iOS 27 yet:** SpringBoard Tools, Location Simulator and
  Force Quit.

## Credits

This release is the work of the
[Cyanide-terminus](https://github.com/kolbicz/Cyanide-terminus) contributors. The
[Beta 9](https://github.com/TararaDotJoshua/penumbra/blob/main/docs/releases/RELEASE_NOTES_BETA_9.md#credits)
and
[Beta 8](https://github.com/TararaDotJoshua/penumbra/blob/main/docs/releases/RELEASE_NOTES_BETA_8.md#credits)
notes credit the authors of each change. Kernel access comes from
[Terminus](https://github.com/Revealer-team/Terminus) by the Revealer team.
