# HHKB Studio: DMK trial plan

Goal: test whether DMK fixes the B0.09 Bluetooth drop/reconnect failures
(roughly weekly, worse after taking the Mac away from the desk and
returning; toggling macOS Bluetooth or power-cycling the keyboard was
often required) without risking the daily-driver board.

DMK replaces only the STM32 `MAIN` firmware. The Nordic nRF52 keeps its
stock Bluetooth radio firmware, so this tests the STM32-side output,
sleep, wake, and reconnect logic, not the radio stack. DMK Studio
support is early development (first released 2026-12-12) and, as of
2026-12-31, there is almost no independent long-term evidence on macOS
Bluetooth reconnects, sleep/wake, battery, or pointing-stick behavior.

## Pinned firmware set

Run `./fetch-firmware.sh` in this folder. It downloads into
`firmware/` (gitignored; this repo is public) and verifies `SHA256SUMS`:

- `PD-ID100_B009_US.bin`: official PFU B0.09 US container, 270,752
  bytes, from `origin.pfultd.com`. The DMK desktop flasher detects the
  six-section container and extracts the 92,750-byte standalone stock
  `MAIN` image; only `MAIN` is flashed.
- `dmk-hhkb-studio-ansi.main.bin`: DMK 2026.12.30 regular ANSI build,
  55,806 bytes. Not the 80 MHz language-model build; keep the trial to
  one variable.
- `hhkb-studio-flasher-desktop-macos-latest.tar.gz`: DMK desktop
  flasher for macOS (contains `HHKB Studio Flasher.app` and the backup
  prober).
- `hhkb-studio-via.json` and `dia.html`: configurator definition and
  offline DIA, for keymap/Bluetooth/power settings over USB.

Both `MAIN` images were validated locally (Studio suffix, CRC, and
vector table) with DMK's own `firmup.py` checks on 2026-12-31.

## Which board

Use the spare/replacement board, not the daily driver. Label it before
starting (tape on the underside: board color, date, "DMK trial") and
record in `TEST-LOG.md`: model (`PD-ID100B` charcoal / `PD-ID100Y`
white), hardware revision if known, current DIP positions (photo),
battery state (fresh batteries for the trial), and the stock keymap
export from the PFU Keymap Tool, saved under `backups/<board>-<date>/`.

## Phase 1: backup and stock round-trip (do not skip)

The backup temporarily flashes a prober image in place of the firmware,
dumps flash, then re-flashes the firmware selected in the Backup tab.
That is the only software hard-brick recovery path, and it is lost
after a bad flash, so it happens first, on USB, with the Mac awake and
plugged in. Do not touch keys or unplug during any transfer.

1. Extract the flasher app from the tarball and open it. Connect the
   trial board by USB.
2. Backup tab: select `firmware/PD-ID100_B009_US.bin` as the firmware
   to restore after the backup. The app should report the official
   container and the extracted `MAIN` size.
3. Run the backup and save into `backups/<board>-<date>/`. Expect three
   files: `pfu-bootloader.bin`, `pfu-full-flash-with-prober.bin`, and
   `stock-B0.09-<timestamp>.main.bin`.
4. Record SHA-256 hashes of all three in `TEST-LOG.md`. Keep a second
   copy outside this repo (backups are gitignored on purpose).
5. Round-trip check: the board should reboot into stock B0.09. Verify
   typing over USB, then Bluetooth pairing and typing, pointing stick
   and buttons, and gesture pads. If anything is off, stop here; the
   trial does not proceed on a board that cannot cleanly return to
   stock.

## Phase 2: flash DMK

1. Set DIP 1 Down/OFF (Up/ON enables DMK Paranoid Mode, which hides
   the VIA/raw-HID/boot interfaces) and DIP 6 Down/OFF (DIP 6 Up/ON at
   startup enters the PFU bootloader; DIP 5+6 Up erases DMK settings
   and enters the bootloader). DIP 5 alone has no documented DMK
   effect, so it can stay Up for the stock macOS Delete/Backspace
   preference; set that behavior in the DMK keymap instead, since
   stock DIP meanings do not carry over and normal DIP behavior is
   still pending in DMK. Reboot/replug after changing DIPs; they are
   sampled at cold boot.
2. Flash tab: select `firmware/dmk-hhkb-studio-ansi.main.bin` and
   flash. From stock, the app enters the bootloader automatically.
3. First boot checks over USB: typing, Fn layer, pointing stick and
   three buttons (center button tap is middle click; hold plus stick
   scrolls), gesture pads (side strips vertical scroll, front strips
   horizontal), and DIA/VIA detection in Chrome or Edge (import
   `hhkb-studio-via.json` if VIA does not detect the layout).
4. In DIA, set Power saving and Wake on key press on, sleep timeout
   30 minutes to match the stock deep-sleep behavior being tested.
   Note the Bluetooth keycodes are remappable (`0x7E02` to `0x7E10`);
   the stock Fn+Q / Fn+Control+number shortcuts are not installed.
5. Pair to one Mac first, in a fresh profile slot. Remove or forget
   the old stock pairing for this board on that Mac first so a stale
   bond cannot confuse the result.

## Phase 3: reconnect test (the actual question)

Log every event in `TEST-LOG.md` for about two weeks. No macOS
Bluetooth toggling and no keyboard power-cycling as a crutch; if either
is needed, that is a recorded failure, then recover however needed.

- Daily leave-and-return cycles: take the Mac out of range, return,
  wake, and type. Note time to first successful keystroke.
- Overnight sleep, and longer than 30 minutes idle on battery (weak
  sleep): first key may only wake the board; note whether the second
  keystroke lands and how long reconnection takes.
- Mac sleep/wake at the desk, lid close/open, dock/undock.
- Pointing stick and gesture pads after sleep, not just typing.
- Battery level trend over the trial.

Success: two weeks with no drop requiring intervention, across repeated
leave-and-return and overnight cycles. Failure the same way as B0.09
points below DMK, at the stock radio firmware or macOS, and the board
goes back to stock.

## Recovery

- Soft brick or unwanted DMK: hold physical Esc while reconnecting USB,
  or boot with DIP 6 ON, to enter the PFU bootloader, then flash
  `firmware/PD-ID100_B009_US.bin` (or the backed-up
  `stock-B0.09-<timestamp>.main.bin`) with the desktop flasher.
  Re-check stock keymap and Bluetooth after restoring; DMK settings
  live in internal flash and should not disturb the stock EEPROM
  keymap, but verify rather than assume.
- Hard brick (application never starts, bootloader unreachable): the
  documented path is ROM DFU via the service button under the space
  bar, RDP regression, then restoring the full-flash snapshot. RDP
  regression mass-erases flash including the PFU bootloader. Do not
  attempt this casually and never without the Phase 1 backup verified.

## References

- DMK Studio docs: https://github.com/aroum/dmk/tree/main/keyboards/hhkb_studio
- DMK releases: https://github.com/aroum/dmk/releases
- Larandar reverse engineering: https://github.com/Larandar/hhkb-studio-re
- PFU downloads: https://happyhackingkb.com/download/

## Upstream watch

`.github/workflows/hhkb-studio-dmk-watch.yml` checks `aroum/dmk` every
Monday for a release newer than the pinned 2026.12.30 and opens one
dotfiles issue per new release. It never updates firmware or hashes by
itself; adopting a release is a deliberate step (read notes, update the
fetch script and `SHA256SUMS`, back up again, then flash), and changing
firmware mid-trial gets noted in `TEST-LOG.md`.

## Bluetooth log monitoring

`monitor-bluetooth.sh` streams macOS Bluetooth log events (and snapshots
sleep/wake history on exit) to `~/Library/Logs/hhkb-studio-dmk.log`.
Run it in a terminal during leave-and-return or wake tests, or pass a
duration in seconds. Correlate its timestamps with `TEST-LOG.md` events;
a clean DMK reconnect should show a connect without repeated retries or
disconnect/reconnect churn.
