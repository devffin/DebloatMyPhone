# DebloatMyPhone

DebloatMyPhone is a Windows batch script for removing selected pre-installed Android apps through Android Debug Bridge (ADB). It does not require root access.

> **Current version: w0014**

## Features

- Debloat curated optional apps from Google, Xiaomi, Samsung, and selected third-party apps.
- Remove all curated apps, choose a manufacturer category, or review installed apps one by one.
- Select a connected Android device or use the first authorized device.
- Restore a package for Android user 0 when it is still available in the device's system image.
- Install F-Droid, Open Camera, or individually selected FOSS alternatives from the official F-Droid repository.
- Download and set up Google's Android Platform Tools when ADB is not found.

## Requirements

- Windows with Command Prompt, PowerShell, and `curl`.
- An Android device with **USB debugging** enabled.
- A USB connection and authorization of this computer on the device.
- Internet access to download ADB when needed or install FOSS apps.

## Getting started

1. Download or clone this project.
2. Connect your phone and enable USB debugging in Developer options.
3. Run `main.bat`.
4. If prompted, allow USB debugging on your phone.
5. Choose an option from the menu and confirm before proceeding.

If ADB is not installed, the script downloads Google's official Platform Tools and copies them to `C:\ADB`. Creating that folder may require elevated permissions. ADB is added to the script's PATH for the current run; add `C:\ADB` to your Windows PATH manually if you want to use it from other terminals.

## Menu

| Option | Action |
| --- | --- |
| 1 | Remove all apps in the curated Google, Xiaomi, Samsung, and third-party lists |
| 2-5 | Remove apps from one category |
| 6 | Review each installed curated app and choose **Y** to remove or **N** to keep it |
| 7 | Install F-Droid, Open Camera, or choose more FOSS alternatives |
| 8 | Restore an app by entering its exact package name |
| 9 | List connected devices |
| 10 | Exit |

For options that remove apps, the script asks for confirmation and lets you select the target device. Leaving the device ID blank selects the first authorized device.

The FOSS installer retrieves the latest listed version from F-Droid's official package API and downloads the APK from `https://f-droid.org/repo/` over HTTPS. The extended alternatives menu asks separately whether to install each app. Installing an alternative does **not** automatically remove its proprietary counterpart. Android may reject an installation if the device is incompatible or has a conflicting version signed by another key.

### FOSS alternatives

The extended menu includes these optional apps:

| App | Alternative for | Notes |
| --- | --- | --- |
| Fennec F-Droid | Chrome or Samsung Internet | Open-source web browser |
| Organic Maps | Google Maps | Offline maps and navigation |
| Fossify Gallery | Google Photos or Samsung Gallery | Local gallery; does not provide Google Photos cloud backup |
| K-9 Mail | Gmail | Email client; configure your mail account |
| Fossify Notes | Google Keep or Samsung Notes | Notes app |
| Fossify Calendar | Google Calendar or Samsung Calendar | Calendar app |
| NewPipe | YouTube | Alternative front-end for online video |
| Jitsi Meet | Google Meet | Video meetings require a compatible service |
| Fossify File Manager | Google Files or Samsung My Files | Manage local files |
| Fossify Music Player | YouTube Music or Samsung Music | Plays local music files |
| Nextcloud | Google Drive | File sync requires a Nextcloud server/account |
| AntennaPod | Podcast apps | Podcast player |

These are independent apps, not exact replacements for every proprietary feature or cloud service. Review the description and install only the apps you want.

## Curated app categories

Package availability differs between manufacturers, models, and regions. The lists include optional apps such as:

- **Google:** Google app, Chrome, Drive, Photos, Maps, Gmail, YouTube, Google TV, Keep, Meet, and Google One.
- **Xiaomi:** MIUI Analytics, MSA, GetApps, Mi Browser, Mi Music, Mi Video, Notes, Weather, and other vendor apps.
- **Samsung:** Bixby, Samsung Free, Samsung Members, Samsung Kids, AR Zone, Game Launcher, Samsung Internet, and other vendor apps.
- **Third-party:** Facebook components, Netflix, Microsoft 365, and LinkedIn.

Some listed apps provide features you may use, including vendor app stores, browsers, games, or account services. Review the list and prefer individual selection if you are unsure.

**Google Play Services, Google Play Store, Messages, and Phone are not in the curated removal lists.**

## How removal and restoration work

The script uses `pm uninstall --user 0`, which removes the selected app for Android's primary user rather than deleting its APK from the system partition. This is generally reversible when the package remains in the system image.

Use menu option **8** and enter the exact package name to try restoring an app. This method cannot restore every app: user-installed or otherwise absent packages may need to be reinstalled from their original source or an app store.

## Safety notes

- Back up important data before making changes.
- Review every category before using the remove-all option.
- Removing vendor apps can affect device features, updates, or other apps.
- Keep the phone connected and authorized while the script runs.
- Package names and behavior are not identical across all Android devices.

DebloatMyPhone is provided as-is. Use it at your own discretion.
