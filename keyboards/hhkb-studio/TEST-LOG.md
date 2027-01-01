# HHKB Studio DMK trial log

## Board

- Board (color / spare or daily): white, secondary board
- Model / revision:
- Stock firmware before trial: B0.09
- DIP positions before trial: DIP 1 Down, DIP 5 Up (macOS Delete/Backspace preference), DIP 6 Down
- Batteries (fresh? date):
- Stock keymap export saved to:
- Mac and macOS version: macOS 27.4 arm64 (per flasher log)
- Bluetooth profile slot used: Profile 1

## Backup (Phase 1)

- Date: 2026-12-31 16:21 PST
- `pfu-bootloader.bin` SHA-256: 37de3e1b5f23e831c79e8dd854fe14d420c77ffd7c3d074861e9cd808d017196
- `pfu-full-flash-with-prober.bin` SHA-256: 3a4d5de7f96008cf8343cf42b27fe012d1bec11ef6a80d2331cf5a152a7b08e5
- `stock-b0.09-20261231-162143.main.bin` SHA-256: 259682109c74082330d957ffc28f2d5f213a824bd83a23a0a1554cd32e5c7fea
- Second copy location:
- Stock round-trip verified: flasher restored B0.09 and detected stock firmware after backup

## Flash (Phase 2)

- Date: 2026-12-31 16:24 PST
- DMK version and image: 2026.12.30 regular ANSI, dmk-hhkb-studio-ansi.main.bin, 55806 bytes, CRC 0xd1b0b937, flash complete
- DIP before first DMK boot: DIP 1 Down, DIP 5 Up, DIP 6 Down
- USB checks: typing, stick, buttons, and gesture-pad scrolling all work (2026-12-31); gesture-pad direction keys as remappable synthetic keys not yet verified; macOS Keyboard Setup Assistant identified DMK device as ANSI
- Power saving, wake on key press, sleep timeout: defaults verified in DIA, power saving on, wake on key press on, sleep 30 min
- Paired to Mac: paired 2026-12-31, typing, stick, buttons, and pads work over Bluetooth; Delete key did not delete on 2026-12-31 evening (DMK default forward Delete, DIP 5 ignored); Jonathan remapped it to Backspace in DIA and confirmed working 2027-01-01; initial DIA pairing attempt flashed red but did not appear in macOS or iPhone lists, then pairing succeeded after retry/power-cycle sequence (Profile 1; exact step that made it appear to confirm)

## Pending setup

- Assign Bluetooth keycodes (BLE Pair, BT/USB) and other Fn-layer customizations in DIA; Jonathan wants to do Fn key work later (2026-12-31). He previously had custom mouse-button mappings for volume and track changes and wants those restored; His stock setup: pointing stick/mouse and gesture pads disabled, buttons remapped; base layer volume up/down with mute on the middle button, Fn layer media previous/play-pause/next (left-to-right assignment to confirm at remap time).
- Keymap exported to keymap-white-2027-01-01.json and committed with DMK firmware and board backup (98a8031); PFU container remains gitignored.
- Backup committed to the trial branch (98a8031), which serves as the second copy.

## Reconnect events

Record failures honestly. Needing a macOS Bluetooth toggle or a
keyboard power-cycle counts as a failure; note it, then recover.

| Date/time | Scenario | Result | Time to first keystroke | Intervention needed |
| --- | --- | --- | --- | --- |
| 2027-01-01 afternoon | reconnect/sync | brief red flash, then instantly connected and working | instant | none |
| 2027-01-01 | stepped up to login (Mac wake/return) | instantly awake, connection feels way faster than stock; no blue reconnect flashing as on stock, Jonathan feels DMK may bypass the whole failed-connection path; Jonathan concerned it may not be sleeping properly | instant | none |
| | overnight sleep | | | |
| | idle over 30 min on battery | | | |
| | Mac sleep/wake at desk | | | |
| | stick/pads after sleep | | | |

## Battery

| Date | Indicated level | Notes |
| --- | --- | --- |
| 2027-01-01 | 100% | baseline, day 1 of DMK trial, macOS Bluetooth settings |

## Verdict

- Two weeks without intervention?
- Restore to stock, keep DMK on spare, or promote to daily board:
