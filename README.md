# USB-Phrases Portable 0.8.1

Unofficial portable adaptation of [Platendoos](https://github.com/idiidk/platendoos) by idiidk (Vincent), pinned to upstream v0.8.1. Personal, non-commercial project. Only USB Phrases and USB Played are enabled.

## Purpose

Carry USB Phrases and USB Played on the same DJ USB drive as your music, including exFAT drives. This is a lightweight launcher for an existing rekordbox installation, not a full portable copy of rekordbox. It does not aim to provide other Platendoos mods or a separate rekordbox library.

## Downloads

Download the tested Windows ZIP or macOS DMG from the [release page](https://github.com/psybill/usbphrases-portable/releases/tag/portable-0.8.1). SHA256SUMS.txt contains package checksums. The refreshed binaries were built from commit [`1eb809d`](https://github.com/psybill/usbphrases-portable/tree/1eb809d420bed69976fdc58e4878d2ce3141852e); the automatically generated source archive for the older release tag does not include that refresh.

## Usage

Close rekordbox before launching. A compatible rekordbox installation is required.

- Windows x64: extract the ZIP to a writable folder on your USB drive or PC. Keep USB-Phrases.exe, rbmods.dll, rbmods/ and config.txt together. Run USB-Phrases.exe.
- macOS: mount the DMG and copy USB-Phrases.app and config.txt together to a writable folder on your USB drive or Mac. Do not run from the mounted DMG. If the launcher reports App Translocation, move the app to another folder in Finder and back, keeping config.txt beside it. The app is universal; Intel hardware has not been tested.

In Performance mode, browse the exported USB device directly. No collection import is required. The original rekordbox installation is not patched on disk.

## Configuration

Edit config.txt before launch:

```ini
usbphrases=1
usbplayed=1
usbplayed_keep=0
```

1 enables a feature; 0 disables it. Restart to apply changes. Played coloring and the played-time threshold use rekordbox preferences. With keep=1, played history is restored from usbplayed.txt beside the launcher and saved there on normal exit. With keep=0, history is session-only; an existing external history file is preserved but ignored. Disabling usbplayed also preserves the external file.

Close rekordbox normally and allow cleanup to finish before removing the USB drive. Windows uses a temporary session directory; macOS uses a temporary patched app copy and isolated mod data. Crash recovery and forced termination have not been validated. Normal rekordbox settings and history are not isolated by this launcher. macOS patched copy does not support Widevine-dependent streaming.


## macOS: recovery after an unexpected shutdown

If rekordbox freezes, crashes or is force-quit, the launcher may report **Existing portable data must be backed up before launch**. This is a safeguard: a previous session may have left temporary mod files. Automatic crash recovery is not available in this release.

1. Quit both rekordbox and USB-Phrases completely. Use Activity Monitor to check that neither is still running. Restart the Mac first if unsure.
2. Open Terminal and paste the following block. It moves only the three USB-Phrases-specific temporary paths into a new backup folder on your Desktop, with separate names to avoid collisions. It does not touch the rekordbox collection or any files on your DJ USB drive.

```bash
(
  set -e
  backup=$(/usr/bin/mktemp -d "$HOME/Desktop/USB-Phrases-Recovery.XXXXXXXX")
  for item in \
    "$HOME/Library/Application Support/usbphrases-lite" \
    "$HOME/Library/Logs/usbphrases-lite.log" \
    "$HOME/Library/Caches/usbphrases-lite"
  do
    if [ -e "$item" ]; then
      case "$item" in
        */Application\ Support/*) dest="application-support" ;;
        */Logs/*) dest="session.log" ;;
        */Caches/*) dest="cache" ;;
      esac
      /bin/mv "$item" "$backup/$dest"
    fi
  done
  printf 'Backup completed: %s\n' "$backup"
)
```

3. When you see `Backup completed`, relaunch USB-Phrases from your USB drive. If an error appears or rekordbox hangs again, stop and check the unmodified rekordbox installation before further troubleshooting.

Keep the recovery folder until you are satisfied that everything works. Any played-history changes not saved before the crash may be in the backed-up `application-support/usbplayed.txt`; do not overwrite existing history blindly. Windows crash recovery has not been validated.

## Manual validation (December 2026)

| rekordbox | Windows x64 | macOS Apple Silicon |
| --- | --- | --- |
| 7.2.19 | Tested | Not tested |
| 7.2.20 | Not tested | Tested |
| 7.3.0 | Tested | Tested |

Real USB playback, phrases, played coloring, independent switches, session-only history, persistent history and normal-exit cleanup were validated across the two platforms. Not every test was repeated on every version. Intel Macs, abnormal termination and manual reset were not validated in this portable project.

## Launcher refresh — 15 December 2026

The refreshed packages were manually validated on both Windows and macOS from a DJ USB drive: launcher startup, custom launcher icon and USB phrase display. On macOS, startup succeeded directly after security approval; the running rekordbox copy intentionally retains the inverted Platendoos icon. These checks do not extend the compatibility matrix above to untested versions.

## Maintenance

The main branch contains the native Mac launcher, portable policy scripts and Windows adaptation. GitHub Actions build against upstream v0.8.1. Windows tables and signatures are taken from the matching upstream Windows release and checked before packaging. Do not reuse tables from unrelated releases. Maintenance is compatibility-driven: updates are planned only when a new rekordbox version breaks compatibility or a relevant bug or fix warrants an update. There is no commitment to follow every Platendoos release or to a fixed release schedule. New rekordbox versions are not automatically supported.

## Attribution and licensing

Based on Platendoos by idiidk and its contributors. Retain the upstream [LICENSE](mac-native/payload/LICENSE) and [NOTICE.md](mac-native/payload/NOTICE.md) supplied with the packages. Upstream v0.8.1 is licensed under CC BY-NC-SA 4.0; separately licensed components retain their own terms. This is not an official AlphaTheta or Platendoos release.
