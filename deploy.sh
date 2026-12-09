#!/usr/bin/env bash
set -e
PICO_MOUNT="/media/$USER/CIRCUITPY"
[ ! -d "$PICO_MOUNT" ] && PICO_MOUNT="/run/media/$USER/CIRCUITPY"
if [ ! -d "$PICO_MOUNT" ]; then
    echo "[ERROR] CIRCUITPY drive not found!"
    exit 1
fi
cp -v code.py config.json "$PICO_MOUNT/"
mkdir -p "$PICO_MOUNT/lib"
cp -rv lib/* "$PICO_MOUNT/lib/" 2>/dev/null || true
sync
echo "[SUCCESS] PicoOps deployed!"
