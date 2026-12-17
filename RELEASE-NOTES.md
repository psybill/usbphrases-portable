# USB-Phrases Portable 0.8.1

A lightweight, unofficial portable adaptation of [Platendoos v0.8.1](https://github.com/idiidk/platendoos) by idiidk (Vincent) and contributors.

Designed for DJs who browse exported USB drives directly in rekordbox Performance mode, without importing tracks into the collection. Carry the launcher alongside your music and use the existing rekordbox installation without permanently patching its application files. This is not a full portable rekordbox installation.

## Features
- USB Phrases and USB Played only, independently configurable.
- Native Windows x64 and universal macOS launchers.
- External config.txt and optional played history beside the launcher.
- Session-only played history by default.
- Temporary mod data cleaned up on normal exit.
- Supports writable exFAT DJ USB drives.

## Downloads
- Windows: USB-Phrases-Windows.zip
- macOS: USB-Phrases-macOS.dmg
- SHA256SUMS.txt: package checksums.

## Compatibility
| rekordbox | Windows x64 | macOS Apple Silicon |
| --- | --- | --- |
| 7.2.19 | Tested | Not tested |
| 7.2.20 | Not tested | Tested |
| 7.3.0 | Tested | Tested |

Real USB testing was performed across both platforms; not every scenario was repeated on every version. Intel Macs, forced termination and manual played-color reset have not been validated. A compatible local rekordbox installation is required. Normal rekordbox settings and history are not isolated; Widevine-dependent streaming is unavailable in the patched Mac copy.

## Getting started
Close rekordbox. Extract the Windows ZIP or mount the Mac DMG and copy the app and config.txt together into a writable folder. Keep all package files together. Do not launch from the mounted DMG. See README.md for configuration and macOS App Translocation guidance.

## Launcher refresh — 15 December 2026

The refreshed packages were manually validated on both Windows and macOS from a DJ USB drive: launcher startup, custom launcher icon and USB phrase display. On macOS, startup succeeded directly after security approval; the running rekordbox copy intentionally retains the inverted Platendoos icon. These checks do not extend the compatibility matrix below or above to untested versions.

## Maintenance
Updates will be considered when a new rekordbox version breaks compatibility or a relevant bug or fix warrants an update. This project will not track every Platendoos release. No fixed update schedule or guarantee of future compatibility.

## Credits and license
Based on Platendoos v0.8.1 by idiidk and contributors. Non-commercial, unofficial adaptation under the upstream CC BY-NC-SA 4.0 terms; separately licensed components retain their own licenses. Retain LICENSE and NOTICE.md. Not affiliated with AlphaTheta.
