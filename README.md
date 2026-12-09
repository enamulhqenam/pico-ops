# PicoOps — Pocket Multi-OS Admin Tool & RTC Clock

**PicoOps** is a portable, battery-powered Raspberry Pi Pico administrative diagnostic and automation tool built on **CircuitPython**. It functions as an always-on digital clock with real-time LiPo battery monitoring on the home screen, and unlocks a touch-controlled cross-platform admin menu for **Linux, Windows, and macOS**.

## Project Structure
- `code.py` — Main CircuitPython firmware (Hardware RTC, Battery ADC, OLED UI, HID Engine)
- `config.json` — Dynamic pinout, battery calibration, timeouts, and OS payloads
- `lib/` — Backup of required CircuitPython libraries for `/CIRCUITPY/lib`
- `setup.sh` — Automated Git initialization and GitHub repository publisher
- `deploy.sh` — One-click deployment script to copy firmware, config, and libraries to `CIRCUITPY`

## Hardware Pinout & Wiring

| Component | Pin / Terminal | Raspberry Pi Pico Pin | Notes |
| :--- | :--- | :--- | :--- |
| **SSD1306 OLED** | `VCC / GND` | `3V3 / GND` | 3.3V Power |
| **SSD1306 OLED** | `SCL / SDA` | `GP1 / GP0` | I2C0 Bus |
| **Touch Sensor (TTP223)** | `I/O (SIG)` | `GP15` | Active High Input |
| **Battery Monitor** | `R1 + R2 Midpoint` | `GP26 (A0)` | Voltage Divider (2x Equal Resistors: 47kΩ or 100kΩ) |
| **TP4056 + LiPo** | `OUT+ / OUT-` | `VSYS / GND` | Connect R1 top to `OUT+` (after power switch) |
