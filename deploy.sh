#!/usr/bin/env bash
set -e

PICO_MOUNT="/media/$USER/CIRCUITPY"
if [ ! -d "$PICO_MOUNT" ]; then
    PICO_MOUNT="/run/media/$USER/CIRCUITPY"
fi

if [ ! -d "$PICO_MOUNT" ]; then
    echo "[ERROR] CIRCUITPY drive not found! Please plug in your Raspberry Pi Pico."
    exit 1
fi

echo "[INFO] Deploying boot.py, code.py, config.json, and lib/ to $PICO_MOUNT..."
cp -v boot.py code.py config.json "$PICO_MOUNT/"
mkdir -p "$PICO_MOUNT/lib"
cp -rv lib/* "$PICO_MOUNT/lib/" 2>/dev/null || true
sync
echo "[SUCCESS] PicoOps deployed! Unplug and replug Pico once so boot.py enables usb_cdc.data."
