# inkpalm5-english

**Switch the Moaan InkPalm 5 (EPD105) e-reader to an English interface. No root needed.**

On stock firmware, the home screen (launcher) and the Moaan File Manager remain partly or fully in Chinese even when the system language is English (much of their text is hard-coded). The firmware also ships Chinese apps you cannot uninstall normally. This tool translates both apps to English, removes the Chinese apps, and replaces the useless cloud-based reading card with local reading statistics. All you need is a computer and USB debugging.

## Screenshots

| | Stock firmware | With inkpalm5-english |
|---|---|---|
| **Home screen** | ![Stock home screen: Chinese apps and a 0% card that needs a Moaan account](docs/screenshots/home-before.png) | ![Home screen in English with local reading time](docs/screenshots/home-after.png) |
| **File Manager** | ![Stock Moaan File Manager in Chinese](docs/screenshots/filemanager-before.png) | ![Moaan File Manager in English](docs/screenshots/filemanager-after.png) |

Tapping the reading card opens your local statistics and lets you set the daily goal:

![Reading statistics dialog: last 7 days, daily goal, days the goal was reached this year](docs/screenshots/reading-stats.png)

## What it does

- **Stock launcher in English**: home screen, settings, gestures and the other launcher screens.
- **Local reading statistics** on the home-screen card. The stock card relied on a Moaan account and server, and showed 0% without one. Now:
  - **Reading time today**: time spent in reading apps (KOReader, Moon+ Reader, ReadEra, Librera, FBReader, Kindle, Google Play Books…), measured on the device from Android's app usage history. It shows minutes, or hours with 2 decimals from one hour on (`45 min`, `1.5 h`, `1.25 h`).
  - The ring fills up as you approach your daily goal.
  - **Goal reached: N days**: the number of days this year on which you reached the goal.
  - Tapping the card shows the last 7 days and lets you change the daily goal (10–120 min).
  - The card refreshes every time the home screen is shown.
- **Moaan File Manager in English**, including messages built into its code. The firmware ships it disabled; this enables it.
- **Removes the Chinese apps**: Duokan, iReader, Moaan Market and WPS Office.
- **Replaces the Sogou keyboard** with [Simple Keyboard](https://f-droid.org/packages/rkr.simplekeyboard.inputmethod/) (open source, from F-Droid).
- Optionally **makes the stock launcher the default home screen**.

Everything can be undone with `revert`.

## Requirements

- InkPalm 5 (model `EPD105`). Tested on firmware `MAS_EPD105_L8AM105_V11_240307` (Android 8.1).
- USB debugging enabled: *Settings → About → tap "Build number" 7 times*, then *Developer options → USB debugging*.
- A computer with **Python 3.8+**. Windows is tested. Linux and macOS should work but are untested.
- An internet connection on the first run, to download the tools (about 120 MB, into `tools/`).

## Usage

**Windows:** connect the device and double-click `install.bat`. Tap *Allow* on the device if asked. The device reboots at the end.

**Any OS:**

```sh
python3 inkpalm5.py install               # patch + install everything
python3 inkpalm5.py install --set-home    # ...and make the stock launcher the default home screen
python3 inkpalm5.py install --keep-apps   # do not remove the Chinese apps
python3 inkpalm5.py install --keep-keyboard  # do not install Simple Keyboard / remove Sogou
python3 inkpalm5.py build                 # only build the patched APKs into out/
python3 inkpalm5.py revert                # undo everything (or double-click revert.bat)
```

Add `--no-reboot` to `install` or `revert` if you prefer to reboot yourself. A reboot is required either way: the launcher runs as the system user, so Android does not restart it after an update. Wait about 15 seconds before rebooting: Android saves removed or restored apps with a delay, and a reboot from ADB does not wait for that.

## How it works

The InkPalm 5 firmware is signed with the **public AOSP test key**. An app patched and re-signed with that key is accepted by Android as an *update* of the built-in system app. It installs into `/data` like any update, so the system partition is never modified.

1. The stock `MasLauncher` and `MoanFileManager` are pulled from **your** device, together with the framework they were compiled against.
2. Their code exists only in compiled (odex) form, so it is rebuilt with [baksmali](https://github.com/JesusFreke/smali).
3. Chinese strings are replaced in the code and resources. The translations are in `patches/*.json`.
4. The reading statistics code (`patches/readstats`, Java source in `patches/readstats-src`) is added to the launcher. The launcher's HOME priority is raised from −1 to 0; otherwise any other installed launcher always wins.
5. The APKs are re-signed with the AOSP test key and installed with `adb install -r`.
6. Unwanted apps are removed for the user with `pm uninstall --user 0`. The original files stay on the system partition, and `revert` brings them back.
7. The tool waits until Android has saved these changes, then reboots the device.

The tool checks every patch against what it replaces. If your firmware differs, it stops with an error instead of installing a broken app. The tool refuses to run if the stock apps are not signed with the AOSP test key.

No files from Moaan are included in this repository. The tools are downloaded from their official sources:

| Tool | Source |
|---|---|
| Java runtime | Eclipse Temurin |
| apksigner | Android build-tools |
| adb | Android platform-tools |
| smali / baksmali | official downloads |
| AOSP test key | android.googlesource.com |
| Simple Keyboard | F-Droid |

## Notes

- **Do not combine** this with a Magisk module that patches the same apps. The tool detects that case and stops.
- **Firmware updates:**
  - If an update ships newer versions of these apps, Android drops the patched ones automatically. Run `install` again.
  - If something misbehaves after an update, run `revert`.
- Removed apps lose their data. `revert` reinstalls them, but the data cannot be restored.
- **Network access:** with network access, the stock launcher still contacts Moaan's server, as it does on stock firmware: device activation, and the reading-app list. Reading time is only uploaded if you log in to a Moaan account.
- **Default home screen:** `--set-home` selects the stock launcher. You can switch back any time in Android's settings, or with `adb shell cmd package set-home-activity <package>/<activity>`.

## Tested

`MAS_EPD105_L8AM105_V11_240307`: `install --set-home`, then `revert`. Both were run from a clean checkout and checked on the device after the reboot: patched launcher and File Manager, the removed apps staying removed, the home screen and keyboard settings, and everything restored by `revert`. Reports for other firmware versions are welcome.

## Risks and recovery

Read this before running the tool. Things that can go wrong:

| Problem | Likelihood | What to do |
|---|---|---|
| The tool stops with an error (different firmware, unexpected app code, signature mismatch) | Possible on firmware other than the tested one | Patching happens before anything is installed, so an error at that stage leaves the device unchanged. If it fails later, while installing, run `revert`. Open an issue with the output. |
| The patched launcher or File Manager crashes, or shows wrong / missing text | Low on the tested firmware, higher on others | Run `revert`. If the launcher crashes, the device still works with any other home app, and ADB stays usable. |
| No usable home screen (the patched launcher was set as default and crashes) | Unlikely | Run `revert` over USB. As a last resort, a factory reset (see below) also restores it. |
| The keyboard is missing | Unlikely | Run `revert`; it reinstalls Sogou and makes it the default keyboard again. |
| A firmware update conflicts with the patched apps | Possible | Run `revert`, update, then run `install` again if the update still has the same apps. |
| Data of the removed Chinese apps (Duokan / iReader books, settings, accounts) is lost | **Certain** | Back up what you need from those apps *before* running `install`. |
| The device does not boot (brick) | Very unlikely (see below) | Factory reset from recovery. |

**Why bricking is very unlikely:** the tool never writes to the system, boot or recovery partitions, and it does not need root or an unlocked bootloader. The patched apps are installed as ordinary app updates in user data, and removed apps are only hidden for the user. Android's own recovery mechanisms therefore still apply:
- `revert` brings back the stock apps.
- A **factory reset** erases user data, and with it every change made by this tool. The device then returns to its original firmware state.

A factory reset is done from the stock launcher's *Settings → Factory Reset*, or from recovery mode. **It deletes all your data**, so keep it as a last resort and back up your books first.

Before you start:
- Charge the device above 50%.
- Back up your books and documents, for example the `Books` and `Download` folders on internal storage.
- Do not disconnect the cable while the tool is running.

## Disclaimer

This is an unofficial, community project. It is not affiliated with, endorsed by or supported by Moaan or any of the app vendors involved.

THIS SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND (see [LICENSE](LICENSE)). **You use it entirely at your own risk.** The authors and contributors are not responsible for any damage to your device, including but not limited to a bricked or unbootable device, lost data, lost warranty, malfunctioning apps or any other direct or indirect damage resulting from its use or misuse. Modifying the software of your device may void its warranty. By running this tool you accept these terms. If you do not accept them, do not use it.

## License

The code in this repository is MIT-licensed (see [LICENSE](LICENSE)). The translations in `patches/` map strings of the stock apps to English. They are provided only to patch apps the user already owns.
