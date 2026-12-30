# Penumbra 2.0.9

**Full release notes.** The short list shown in the app's What's New screen is
in `RELEASE_NOTES_2.0.9.md`.

Penumbra 2.0.9 moves the bundled Cyanide tweak layer from Beta 4 to Beta 7
(2.0.9) and brings in the rebuilt Terminus core. Everything that worked on the
iPhone 16 (`iPhone17,3`) with iOS 27.0.1 (`24A446`) in 2.0.3 uses the same
setup here.

**IPA is unsigned (arm64e).** Sign it with your own certificate or sideload it
with AltStore or Sideloadly. Bundle ID: `com.sociart.penumbra`. Penumbra does
not bypass SPTM/PPL, run unsigned code or install a bootstrap.

> ⚠️ **Still an early beta.** On iOS 27, a tweak run can crash or restart your
> device. Some tools change system files or settings, such as Block Updates,
> Supervision and MobileGestalt, that stay changed until you undo them. Back up
> anything important first.

**Before you update:** close Penumbra, restart your device, then install 2.0.9
over 2.0.3. Install it normally, not in LiveContainer.

**Don't update to iOS 27.3.** Apple closed the Apple Neural Engine hole there.
Penumbra only runs on iOS 27.0 to 27.2.1 and now refuses to start on any other
version. On iOS 17, 18 or 26 it shows a screen pointing you to Cyanide 1.x.

## New capabilities

- **Live tweaks:** StatBar, NSBar, NiceBar Lite, Axon Lite, Gravity Lite,
  Themer, SnowBoard Lite, LiveWP, Stage Strip, QuickLoader and repo tweaks can
  be turned on again on iOS 27. Penumbra has to stay open in the background for
  them, so it turns Keep Alive back on. **Turn live tweaks off before you close
  Penumbra**, otherwise the Home Screen can freeze until iOS restarts it. Start
  with a single one: so far only Gravity Lite has been confirmed, in a short
  test on the iPhone 17 Pro Max with 27.0.1.
- **App Decrypt:** makes a decrypted copy (IPA) of an App Store app you have
  installed. It may open the app in the background to do this, so stay in
  Penumbra until it finishes. A sheet shows each step, the progress and the
  result. App extensions and Watch apps are left out of the IPA. Confirmed with
  small apps on the iPhone 11 Pro with 27.2.1 and the iPhone 17 Pro Max with
  27.0.1.
- **CarPlay without Siri:** use CarPlay while Siri is turned off. Apply it once
  per connection, while the car is connected.
- **Powercuff:** slows down the CPU and GPU to keep the device cooler. Apply it
  on its own, not together with other tweaks. It lasts until you restart.
- **Carrier Alias:** a new tweak that shows your own names for your carriers on
  one or two lines. The first run finds your carriers; then set the names and
  run it again.
- **Hide Dock Background and Hide Page Dots:** remove the glass behind the Dock
  icons or the dots on the Home Screen. Hide Dock Background also works with
  five Dock icons.
- **Parallax and AirDrop for Everyone:** stop the wallpaper and icons moving
  when you tilt the iPhone, or remove AirDrop's 10-minute limit.
- **Remove Update Notice:** clears the update badge and message already shown in
  Settings while Block Updates is on.
- **Tweak queue:** tap a queued tweak to change its settings, apply a single
  tweak without clearing the rest of the queue, and Cancel no longer looks
  disabled. Applying one tweak no longer hides the icon labels as well.
- **Experimental mode:** if your device has a compatible kernel profile that
  hasn't been confirmed yet, the option is now right on the screen that used to
  say Not Supported. A run may fail or restart the phone; the app shows which
  devices can try it.
- **More devices:** the iPhone 11 family is back on iOS 27 in a preliminary
  state; the iPad Air 5 (M1) is supported on iPadOS 27.0 and 27.0.1; the iPhone
  16 family works on iOS 27.2 and 27.2.1; the iPhone 15 Pro Max works on 27.2
  and 27.2.1; the iPhone 16 Pro Max on 27.2 beta 2 supports tweaks; and other
  iOS 27.0 to 27.2 betas get kernel access and file tools. iPad Dock works on
  iOS 27 and SBCustomizer has its own landscape grid on iPad. The iPhone 12
  mini and 12 Pro Max can be tried in Experimental mode.
- **Czech (Čeština)** is available as a language.

## Faster and more reliable runs

- **Rebuilt Terminus core:** Penumbra now derives most kernel details at runtime
  from your device's exact kernelcache and hardware instead of relying only on
  built-in tables. On an iPhone 17 Pro Max with 27.0.1, a run with 3,355 calls
  took 23 seconds; tester runs on an iPhone Air went from about ten minutes to
  about ten seconds.
- **Cleaner end of a run:** Penumbra removes its handler from the Home Screen
  process and checks that it's gone. It gives up kernel access about 10 seconds
  after you leave the app, and before a respring; tools that need it then ask
  for a new run.
- **Kernelcache downloads:** retries up to three times, prefers Apple's full
  restore images, and handles servers that serve ranges without advertising
  them.
- **Clearer messages:** Penumbra tells you when closing and reopening the app
  is enough and when your device really needs a restart, and offers a Close…
  button after a second run in the same launch.

## Fixed since 2.0.3

- **iPhone 15 Pro and 15 Pro Max on 27.0.1:** a wrong value could restart the
  iPhone, usually on the second run after a restart.
- **Double-Tap to Lock** could stop working on the Home Screen after you
  installed apps, and on iPad it now covers the whole Lock Screen.
- **Supervision and MobileGestalt** couldn't write their files.
- **3-App Limit** now asks for access to each app before it removes a mark.
- **Passcode Style** tries a second way when it can't change its files, and
  locked files are unlocked for the change and locked again.
- **FastLockX Lite** should now apply on iOS 27.2.1, and FastLockX Lite and JIT
  Enabler can be used on iOS 27 again.
- **File Browser** starts at the top folder (`/`) and asks for kernel access
  when it needs it; root reading uses Terminus root tokens again.
- **File tools on iOS 27.2 betas** should no longer stop with "Could not walk
  Cyanide's sandbox label".
- **File Browser and Plist Editor:** file, folder and app names are no longer
  translated, copy and move stop if a file was replaced, subfolder search says
  when it is incomplete, and Plist Editor no longer changes numbers that are
  too large for it.
- **System Cleanup** selects crash logs for you, and **System Info** shows
  whether your device is supported and adds a Terminus section with the
  Experimental mode switch.
- **Watch Pairing** no longer needs a run; if Tendies, Passcode Style or Wallet
  Card Art can't open their files, they offer a run.
- **iPhone Duo:** a five-icon Dock and the queue bar are laid out correctly.
- **Runs that stopped with "PACIA produced no signature in this process"** now
  continue. This also happens in LiveContainer.
- **Call Recording Sound** could fail because the original sound files were
  locked.
- **Sources** shows a refresh on its tab and marks sources that failed in the
  list; **Language** shows the system language and has a Revert button.
- **What's New** lists the beta versions again, and Share Log works for tools
  used without a tweak run.

## Which devices this covers

Both the model and the exact iOS build must match. The same Terminus profile
list as Cyanide-terminus Beta 7 is included.

| Device | iOS | What to expect |
| --- | --- | --- |
| iPhone 16 (`iPhone17,3`) | 27.0.1 (`24A446`) | Tested with Penumbra 2.0.3; profile unchanged |
| iPhone 11 Pro | 27.2.1 (`24B156`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 12, 12 Pro | 27.0.1 (`24A446`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 13 | 27.0 (`24A435`, `24A437`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 14 | 27.0.1 (`24A446`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 15 Pro Max | 27.0.1, 27.2, 27.2.1 | Tweaks confirmed with Beta 5 or 6 |
| iPhone 16, 16 Pro, 16 Pro Max | 27.2.1 (`24B156`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 17 | 27.0 (`24A437`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 17 Pro | 27.0, 27.2.1 | Tweaks confirmed with Beta 5 or 6 |
| iPhone 17 Pro Max | 27.0, 27.0.1 | Tweaks confirmed with Beta 5 or 6 |
| iPhone Air | 27.0.1 (`24A446`) | Tweaks confirmed with Beta 5 or 6 |
| iPhone 18 Pro | 27.0.1, 27.2.1 | Tweaks confirmed with Beta 5 or 6 |
| iPhone 18 Pro Max | 27.2, 27.2.1 | Tweaks confirmed with Beta 5 or 6 |
| iPad Air 5 (`iPad13,17`) | 27.0, 27.0.1 | Tweaks confirmed with Beta 5 or 6 |
| Other listed iPhone 13 to 18 models and iPhone Duo | 27.0 to 27.2.1 | Enabled; see the [support matrix](SUPPORT-MATRIX.md) |
| iPhone 12 mini, 12 Pro Max and other unconfirmed pairs | as listed in the support matrix | Experimental mode only |

**Not supported:** all other iPads, the iPhone 11 models on `24A435`, iOS 27.3
or later (including its betas), and any iOS 27 device or build not listed in
the [support matrix](SUPPORT-MATRIX.md).

## Known problems

- **One run per launch:** to apply more tweaks, close Penumbra and open it
  again. Tools that connect to the Home Screen count as a run too.
- **Don't close Penumbra during a run or respring, or while a live tweak is
  on.** In LiveContainer, closing it can restart your iPhone even after a run.
- **Live tweaks use more battery**, because Penumbra keeps running in the
  background.
- **Powercuff:** an earlier version hung on an iPhone 16 Pro. If that happens,
  restart the iPhone.
- **CarPlay without Siri:** the iOS 27 fix was tested by its contributor on an
  iPhone 16 Pro Max with 27.0.1, but not in many cars yet.
- **FastLockX Lite:** on an iPhone 18 Pro Max with 27.0.1, Beta 6 applied it
  without an error, but the iPhone didn't unlock by itself.
- **App Switcher Grid** leaves the App Switcher empty on some iPhone 14
  devices with 27.2.1.
- **iPhone 16 Pro Max on 27.2.1:** one iPhone had a respring after a successful
  run. Passcode Style doesn't work on the iPhone 16.
- **iPhone 11 on 27.0.1:** runs stop before getting kernel access.
- **iOS 27.0 betas:** some builds stop before getting kernel access.
- **Drag Coefficient:** after you change the value, deactivate and activate the
  tweak, then run it again.
- **Zero Backlight Fade** only speeds up the animation when you lock the
  device, so the effect is easy to miss.
- **Icons can move after a restart** if you use a larger Home Screen grid or
  Dock.

## Credits

Penumbra 2.0.9 bundles Cyanide-terminus Beta 7 (2.0.9) and the Terminus core it
ships. Thank you to the Cyanide-terminus contributors who made this release:
LoveRecompWithAI (CarPlay without Siri and Powercuff on iOS 27), vishalvinjapuri
(Carrier Alias), dylldev (3-App Limit), SamZong233 (Sources and System Cleanup),
RahilBhavan (language list), danperks (Dock and queue bar on iPhone Duo),
Chromitsune (iPhone 17 values and the LiveContainer fix) and Zichao-xu (iPhone
Air values), plus everyone who tested Beta 6 and sent logs.

The kernel access comes from [Terminus](https://github.com/Revealer-team/Terminus)
by the Revealer team. The [Beta 7 notes](docs/releases/RELEASE_NOTES_BETA_7.md),
[Beta 6 notes](docs/releases/RELEASE_NOTES_BETA_6.md),
[Beta 5 notes](docs/releases/RELEASE_NOTES_BETA_5.md) and
[Beta 4 notes](docs/releases/RELEASE_NOTES_BETA_4.md) credit the authors of
individual tweaks and tools.
