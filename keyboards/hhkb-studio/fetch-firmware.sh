#!/usr/bin/env bash
# Download the pinned HHKB Studio trial firmware set into ./firmware and
# verify SHA-256. Binaries are gitignored: this repo is public, the PFU
# container is proprietary, and board backups are device-specific.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p firmware backups
cd firmware

DMK_TAG="2026.12.30"
curl -fL --retry 3 -o PD-ID100_B009_US.bin \
  https://origin.pfultd.com/downloads/hhkbstudio/fw/PD-ID100_B009_US.bin
for asset in \
  dmk-hhkb-studio-ansi.main.bin \
  hhkb-studio-via.json \
  dia.html \
  hhkb-studio-flasher-desktop-macos-latest.tar.gz
do
  curl -fL --retry 3 -o "$asset" \
    "https://github.com/aroum/dmk/releases/download/${DMK_TAG}/${asset}"
done

shasum -a 256 -c ../SHA256SUMS
echo "OK: stock B0.09 container + DMK ${DMK_TAG} ANSI (regular build) in $(pwd)"
