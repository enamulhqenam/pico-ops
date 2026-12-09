#!/usr/bin/env bash
set -e

PROJECT_DIR="$HOME/pico-ops"
mkdir -p "$PROJECT_DIR/scripts"
cd "$PROJECT_DIR"

echo "=================================================="
echo "  Updating PicoOps with Remote GitHub Installers  "
echo "=================================================="

# ১. Windows রিমোট ইনস্টলার স্ক্রিপ্ট (scripts/win_setup.ps1)
cat << 'EOF' > scripts/win_setup.ps1
Clear-Host
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "      PicoOps - Windows Remote Installer     " -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "1. Install XAMPP (Apache + MySQL + PHP 8.2)" -ForegroundColor Yellow
Write-Host "2. Install Git & GitHub CLI" -ForegroundColor Yellow
Write-Host "3. Install VS Code" -ForegroundColor Yellow
Write-Host "4. Clone PicoOps Repo to Desktop" -ForegroundColor Yellow
Write-Host "5. Full Dev Setup (XAMPP + Git + VS Code + Repo)" -ForegroundColor Green
Write-Host "0. Exit" -ForegroundColor Gray
Write-Host ""

$choice = Read-Host "Select options (e.g., 1 or 1,2 or 5)"

function Install-Pkg($id,$name) {
    Write-Host "[*] Installing $name..." -ForegroundColor Cyan
    winget install -e --id $id --accept-package-agreements --accept-source-agreements
}

if ($choice -match "5") {
    Install-Pkg "ApacheFriends.Xampp.8.2" "XAMPP 8.2"
    Install-Pkg "Git.Git" "Git"
    Install-Pkg "GitHub.cli" "GitHub CLI"
    Install-Pkg "Microsoft.VisualStudioCode" "VS Code"
    git clone https://github.com/enamulhqenam/pico-ops.git "$HOME\Desktop\pico-ops" 2>$null
} else {
    if ($choice -match "1") { Install-Pkg "ApacheFriends.Xampp.8.2" "XAMPP 8.2" }
    if ($choice -match "2") { Install-Pkg "Git.Git" "Git"; Install-Pkg "GitHub.cli" "GitHub CLI" }
    if ($choice -match "3") { Install-Pkg "Microsoft.VisualStudioCode" "VS Code" }
    if ($choice -match "4") {
        Write-Host "[*] Cloning PicoOps repository..." -ForegroundColor Cyan
        git clone https://github.com/enamulhqenam/pico-ops.git "$HOME\Desktop\pico-ops"
    }
}

Write-Host ""
Write-Host "[DONE] Selected tasks completed!" -ForegroundColor Green
EOF

# ২. Linux রিমোট ইনস্টলার স্ক্রিপ্ট (scripts/linux_setup.sh)
cat << 'EOF' > scripts/linux_setup.sh
#!/usr/bin/env bash
set -e

clear
echo "============================================="
echo "       PicoOps - Linux Remote Installer      "
echo "============================================="
echo "1. Install Native LAMP Stack (Apache + MariaDB + PHP)"
echo "2. Download & Install XAMPP for Linux (Official)"
echo "3. Install Dev & Admin Tools (git, gh, curl, htop, net-tools)"
echo "4. Clone PicoOps Workspace to ~/pico-ops"
echo "5. Full Dev Setup (Option 1 + 3 + 4)"
echo "0. Exit"
echo ""
read -p "Select options (e.g., 1 or 2,3 or 5): " CHOICE

install_tools() {
    echo "[*] Installing Admin & Dev Tools..."
    if command -v apt &> /dev/null; then
        sudo apt update && sudo apt install -y git gh curl wget htop net-tools
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y git gh curl wget htop net-tools
    fi
}

install_lamp() {
    echo "[*] Installing LAMP Stack..."
    if command -v apt &> /dev/null; then
        sudo apt update && sudo apt install -y apache2 mariadb-server php libapache2-mod-php php-mysql
        sudo systemctl enable --now apache2 mariadb
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y httpd mariadb-server php php-mysqlnd
        sudo systemctl enable --now httpd mariadb
    fi
}

install_xampp() {
    echo "[*] Downloading XAMPP for Linux..."
    XAMPP_URL="https://sourceforge.net/projects/xampp/files/XAMPP%20Linux/8.2.12/xampp-linux-x64-8.2.12-0-installer.run/download"
    wget -O /tmp/xampp-installer.run "$XAMPP_URL"
    chmod +x /tmp/xampp-installer.run
    sudo /tmp/xampp-installer.run
    rm -f /tmp/xampp-installer.run
}

clone_repo() {
    echo "[*] Cloning PicoOps to ~/pico-ops..."
    git clone https://github.com/enamulhqenam/pico-ops.git "$HOME/pico-ops" 2>/dev/null \vert{}\vert{} (cd "$HOME/pico-ops" && git pull)
}

if [[ "$CHOICE" == *"5"* ]]; then
    install_tools
    install_lamp
    clone_repo
else
    [[ "$CHOICE" == *"1"* ]] && install_lamp
    [[ "$CHOICE" == *"2"* ]] && install_xampp
    [[ "$CHOICE" == *"3"* ]] && install_tools
    [[ "$CHOICE" == *"4"* ]] && clone_repo
fi

echo ""
echo "[DONE] Linux remote setup finished!"
EOF
chmod +x scripts/linux_setup.sh

# ৩. আপডেটেড config.json (রিমোট ইনস্টলার মেনুসহ)
cat << 'EOF' > config.json
{
  "pins": {
    "scl": "GP1",
    "sda": "GP0",
    "touch": "GP15",
    "bat_adc": "GP26"
  },
  "battery": {
    "min_v": 3.30,
    "max_v": 4.20,
    "divider_ratio": 2.0
  },
  "timeouts": {
    "menu_return_sec": 15.0,
    "screen_sleep_sec": 40.0,
    "long_press_sec": 1.2
  },
  "auto_sync_linux_once": true,
  "payloads": [
    {
      "name": "1. Smart Linux Check",
      "os": "linux",
      "cmd": ". /etc/os-release && echo \"OS: $PRETTY_NAME ($VERSION_ID)\" && case \"$ID\" in pop|ubuntu|debian) echo '[Debian/Pop Mode]' && hostname -I && free -h && apt list --upgradable 2>/dev/null | head -n 5 ;; fedora) echo '[Fedora Mode]' && hostname -I && free -h && dnf check-update -q | head -n 5 ;; kali) echo '[Kali Mode]' && ip -br a && free -h ;; *) echo '[Generic Linux]' && uname -a && free -h ;; esac"
    },
    {
      "name": "2. Win: Net & Ping Fix",
      "os": "win",
      "cmd": "powershell -NoExit -Command \"Write-Host '=== IP & GATEWAY ===' -ForegroundColor Cyan; Get-NetIPConfiguration | Select-Object InterfaceAlias,IPv4Address,IPv4DefaultGateway,DNSServer; Write-Host '=== PING TEST ===' -ForegroundColor Yellow; Test-Connection 8.8.8.8 -Count 2 -Quiet | ForEach-Object { Write-Host 'Internet (8.8.8.8):' $_ }; Resolve-DnsName google.com -ErrorAction SilentlyContinue | Select-Object -First 1 Name,IPAddress\""
    },
    {
      "name": "3. Win: Sys & WiFi",
      "os": "win",
      "cmd": "powershell -NoExit -Command \"Write-Host '=== SYSTEM & RAM ===' -ForegroundColor Cyan; Get-CimInstance Win32_OperatingSystem | Select-Object CSName,Caption,@{N='FreeRAM(GB)';E={[math]::Round($_.FreePhysicalMemory/1MB,2)}},LastBootUpTime; Write-Host '=== SAVED WIFI ===' -ForegroundColor Green; (netsh wlan show profiles) -match 'All User Profile' \vert{} ForEach-Object {$n=($_ -split ':')[1].Trim();$p=((netsh wlan show profile name=\\\"$n\\\" key=clear) -match 'Key Content') -replace '.*:\\s*',''; [PSCustomObject]@{WiFi=$n;Password=$p} } | Format-Table -AutoSize\""
    },
    {
      "name": "4. Win: GitHub Setup",
      "os": "win",
      "cmd": "powershell -NoExit -Command \"irm https://raw.githubusercontent.com/enamulhqenam/pico-ops/main/scripts/win_setup.ps1 | iex\""
    },
    {
      "name": "5. Linux: GitHub Setup",
      "os": "linux",
      "cmd": "bash -c \"$(curl -fsSL https://raw.githubusercontent.com/enamulhqenam/pico-ops/main/scripts/linux_setup.sh)\""
    },
    {
      "name": "6. Linux: Top/Disk",
      "os": "linux",
      "cmd": "df -h / && systemctl --failed"
    },
    {
      "name": "7. Mouse Jiggler",
      "os": "jiggler",
      "cmd": ""
    },
    {
      "name": "8. Sync Time: Linux",
      "os": "sync_linux",
      "cmd": ""
    },
    {
      "name": "9. Sync Time: Win",
      "os": "sync_win",
      "cmd": ""
    },
    {
      "name": "10. Sync Time: Mac",
      "os": "sync_mac",
      "cmd": ""
    }
  ]
}
EOF

# ৪. আপডেটেড code.py (বুট লোগো + ডায়নামিক মেনু নাম্বারিংসহ)
cat << 'EOF' > code.py
import time
import sys
import json
import rtc
import supervisor
import board
import busio
import digitalio
import analogio
import displayio
import i2cdisplaybus
import terminalio
import usb_hid
from adafruit_display_text import label
import adafruit_displayio_ssd1306
from adafruit_hid.keyboard import Keyboard
from adafruit_hid.keycode import Keycode
from adafruit_hid.keyboard_layout_us import KeyboardLayoutUS
from adafruit_hid.mouse import Mouse

DEFAULT_CONFIG = {
    "pins": {"scl": "GP1", "sda": "GP0", "touch": "GP15", "bat_adc": "GP26"},
    "battery": {"min_v": 3.30, "max_v": 4.20, "divider_ratio": 2.0},
    "timeouts": {"menu_return_sec": 15.0, "screen_sleep_sec": 40.0, "long_press_sec": 1.2},
    "auto_sync_linux_once": True,
    "payloads": []
}

try:
    with open("/config.json", "r") as f:
        cfg = json.load(f)
except Exception:
    cfg = DEFAULT_CONFIG

displayio.release_displays()
i2c = busio.I2C(getattr(board, cfg["pins"]["scl"]), getattr(board, cfg["pins"]["sda"]))
DisplayBusClass = getattr(i2cdisplaybus, "I2CDisplayBus", None) or getattr(i2cdisplaybus, "I2CDisplay")
display_bus = DisplayBusClass(i2c, device_address=0x3C)
display = adafruit_displayio_ssd1306.SSD1306(display_bus, width=128, height=64)

# ২ সেকেন্ডের PicoOps বুট স্প্ল্যাশ স্ক্রিন
splash_group = displayio.Group()
top_bar = label.Label(terminalio.FONT, text="=====================", color=0xFFFFFF, scale=1, x=1, y=6)
logo_lbl = label.Label(terminalio.FONT, text="PicoOps", color=0xFFFFFF, scale=2, x=22, y=28)
sub_lbl = label.Label(terminalio.FONT, text="Pocket Admin Tool", color=0xFFFFFF, scale=1, x=13, y=47)
bot_bar = label.Label(terminalio.FONT, text="=====================", color=0xFFFFFF, scale=1, x=1, y=58)

splash_group.append(top_bar)
splash_group.append(logo_lbl)
splash_group.append(sub_lbl)
splash_group.append(bot_bar)

display.root_group = splash_group
time.sleep(2.0)

touch = digitalio.DigitalInOut(getattr(board, cfg["pins"]["touch"]))
touch.direction = digitalio.Direction.INPUT
bat_adc = analogio.AnalogIn(getattr(board, cfg["pins"]["bat_adc"]))

def get_battery_percent():
    raw_v = (bat_adc.value * 3.3) / 65535
    bat_v = raw_v * cfg["battery"]["divider_ratio"]
    if bat_v < 2.5:
        return None
    min_v = cfg["battery"]["min_v"]
    max_v = cfg["battery"]["max_v"]
    pct = int(((bat_v - min_v) / (max_v - min_v)) * 100)
    return max(0, min(100, pct))

system_rtc = rtc.RTC()
time_synced = system_rtc.datetime.tm_year >= 2025

kbd = None
layout = None
mouse = None
hid_err = ""
try:
    kbd = Keyboard(usb_hid.devices)
    layout = KeyboardLayoutUS(kbd)
    mouse = Mouse(usb_hid.devices)
except Exception as e:
    hid_err = str(e)[:18]

clock_group = displayio.Group()
date_lbl = label.Label(terminalio.FONT, text="--/--/--", color=0xFFFFFF, scale=1, x=2, y=6)
bat_lbl = label.Label(terminalio.FONT, text="BAT:--%", color=0xFFFFFF, scale=1, x=76, y=6)
big_time_lbl = label.Label(terminalio.FONT, text="--:--:--", color=0xFFFFFF, scale=2, x=16, y=31)
hint_lbl = label.Label(terminalio.FONT, text="PicoOps | Touch Menu", color=0xFFFFFF, scale=1, x=4, y=56)

clock_group.append(date_lbl)
clock_group.append(bat_lbl)
clock_group.append(big_time_lbl)
clock_group.append(hint_lbl)

payload_list = cfg.get("payloads", [])
exit_num = len(payload_list) + 1
menu_items = [p["name"] for p in payload_list] + [f"{exit_num}. Back to Home"]
current_idx = 0
jiggler_active = False
in_menu_mode = False

menu_group = displayio.Group()
mini_clock_lbl = label.Label(terminalio.FONT, text="--:--:--", color=0xFFFFFF, x=2, y=6)
menu_bat_lbl = label.Label(terminalio.FONT, text="BAT:--%", color=0xFFFFFF, x=76, y=6)
divider_lbl = label.Label(terminalio.FONT, text="---------------------", color=0xFFFFFF, x=0, y=17)
menu_lbl = label.Label(terminalio.FONT, text=menu_items[0], color=0xFFFFFF, x=6, y=34)
status_lbl = label.Label(terminalio.FONT, text="Tap:Next | Hold:Run", color=0xFFFFFF, x=4, y=54)

menu_group.append(mini_clock_lbl)
menu_group.append(menu_bat_lbl)
menu_group.append(divider_lbl)
menu_group.append(menu_lbl)
menu_group.append(status_lbl)

display.root_group = clock_group

def press_combo(*keys):
    kbd.press(*keys)
    time.sleep(0.15)
    kbd.release_all()
    time.sleep(0.2)

def open_linux_terminal():
    press_combo(Keycode.GUI, Keycode.T)
    time.sleep(0.4)
    press_combo(Keycode.CONTROL, Keycode.ALT, Keycode.T)
    time.sleep(1.2)

def sync_time_for_os(target_os):
    if kbd is None or layout is None:
        status_lbl.text = "Err: Connect USB!"
        return

    if target_os == "sync_linux":
        hint_lbl.text = "Syncing Linux..."
        status_lbl.text = "Syncing Linux..."
        open_linux_terminal()
        cmd = 'for p in /dev/ttyACM*; do [ -c "$p" ] && stty -F "$p" 115200 raw -echo 2>/dev/null && printf "DT:$(date \'+\%Y-\%m-\%d \%H:\%M:\%S\')\\n" > "$p"; done; exit'
        layout.write(cmd + "\n")

    elif target_os == "sync_win":
        hint_lbl.text = "Syncing Windows..."
        status_lbl.text = "Syncing Win..."
        press_combo(Keycode.WINDOWS, Keycode.R)
        time.sleep(0.8)
        cmd = 'powershell -NoP -W Hidden -C "$d=\'DT:\'+(Get-Date -Format \'yyyy-MM-dd HH:mm:ss\'); [System.IO.Ports.SerialPort]::GetPortNames() \vert{} \% { try {$p=New-Object System.IO.Ports.SerialPort $_,115200; $p.ReadTimeout=200; $p.WriteTimeout=200; $p.Open();$p.WriteLine($d);$p.Close() } catch {} }"'
        layout.write(cmd + "\n")

    elif target_os == "sync_mac":
        hint_lbl.text = "Syncing macOS..."
        status_lbl.text = "Syncing Mac..."
        press_combo(Keycode.GUI, Keycode.SPACE)
        time.sleep(0.7)
        layout.write("Terminal\n")
        time.sleep(1.3)
        cmd = 'for p in /dev/cu.usbmodem*; do [ -e "$p" ] && stty -f "$p" 115200 raw -echo 2>/dev/null && printf "DT:$(date \'+\%Y-\%m-\%d \%H:\%M:\%S\')\\n" > "$p"; done; exit'
        layout.write(cmd + "\n")

    hint_lbl.text = "PicoOps | Touch Menu"
    status_lbl.text = "Tap:Next | Hold:Run"

def run_payload(idx):
    global jiggler_active, in_menu_mode, current_idx

    if idx >= len(payload_list):
        in_menu_mode = False
        current_idx = 0
        menu_lbl.text = menu_items[0]
        display.root_group = clock_group
        return

    item = payload_list[idx]
    target_os = item.get("os", "")

    if target_os in ("sync_linux", "sync_win", "sync_mac"):
        sync_time_for_os(target_os)
        return

    if target_os == "jiggler":
        jiggler_active = not jiggler_active
        status_lbl.text = "Jiggler: ON" if jiggler_active else "Jiggler: OFF"
        return

    if kbd is None or layout is None:
        status_lbl.text = f"HID Err:{hid_err}" if hid_err else "Err: No USB HID!"
        return

    if target_os == "linux":
        status_lbl.text = "Opening Term..."
        open_linux_terminal()
        status_lbl.text = "Running Linux..."
        layout.write(item.get("cmd", "") + "\n")
        status_lbl.text = "Done!"

    elif target_os == "win":
        status_lbl.text = "Running Win..."
        press_combo(Keycode.WINDOWS, Keycode.R)
        time.sleep(0.9)
        layout.write(item.get("cmd", "") + "\n")
        status_lbl.text = "Done!"

serial_buf = ""
def check_serial_time():
    global time_synced, serial_buf
    while supervisor.runtime.serial_bytes_available:
        ch = sys.stdin.read(1)
        if ch in ("\n", "\r"):
            line = serial_buf.strip()
            serial_buf = ""
            try:
                now_tm = system_rtc.datetime
                if line.startswith("DT:"):
                    d_part, t_part = line[3:].split(" ")
                    y, m, d = map(int, d_part.split("-"))
                    hh, mm, ss = map(int, t_part.split(":"))
                    system_rtc.datetime = time.struct_time((y, m, d, hh, mm, ss, 0, -1, -1))
                    time_synced = True
                    hint_lbl.text = "Time Synced!"
                    status_lbl.text = "Time Synced!"
                elif line.startswith("T:"):
                    hh, mm, ss = map(int, line[2:].split(":"))
                    system_rtc.datetime = time.struct_time((now_tm.tm_year, now_tm.tm_mon, now_tm.tm_mday, hh, mm, ss, 0, -1, -1))
                    time_synced = True
                    hint_lbl.text = "Time Synced!"
                    status_lbl.text = "Time Synced!"
            except Exception:
                pass
        else:
            serial_buf += ch
            if len(serial_buf) > 40:
                serial_buf = ""

boot_time = time.monotonic()
boot_sync_attempted = False

touch_start = 0
long_press_triggered = False
last_activity = time.monotonic()
last_clock_update = 0
last_jiggle = 0
screen_asleep = False

menu_timeout = cfg["timeouts"]["menu_return_sec"]
sleep_timeout = cfg["timeouts"]["screen_sleep_sec"]
hold_threshold = cfg["timeouts"]["long_press_sec"]

while True:
    now = time.monotonic()
    check_serial_time()

    if (
        not time_synced
        and not boot_sync_attempted
        and cfg.get("auto_sync_linux_once", True)
        and kbd is not None
        and supervisor.runtime.usb_connected
        and (now - boot_time) >= 4.0
    ):
        boot_sync_attempted = True
        sync_time_for_os("sync_linux")
        last_activity = time.monotonic()

    if now - last_clock_update >= 1.0:
        last_clock_update = now
        t = system_rtc.datetime
        time_str = f"{t.tm_hour:02d}:{t.tm_min:02d}:{t.tm_sec:02d}"
        big_time_lbl.text = time_str
        mini_clock_lbl.text = time_str

        if time_synced or t.tm_year >= 2025:
            date_lbl.text = f"{t.tm_mday:02d}/{t.tm_mon:02d}/{t.tm_year % 100:02d}"
        else:
            date_lbl.text = "--/--/--"

        pct = get_battery_percent()
        bat_text = f"BAT:{pct}%" if pct is not None else "BAT:--%"
        bat_lbl.text = bat_text
        menu_bat_lbl.text = bat_text

    if jiggler_active and mouse is not None and (now - last_jiggle) >= 5.0:
        last_jiggle = now
        mouse.move(x=2)
        time.sleep(0.05)
        mouse.move(x=-2)

    if touch.value:
        last_activity = now
        if screen_asleep:
            display.wake()
            screen_asleep = False
            time.sleep(0.25)
            continue

        if touch_start == 0:
            touch_start = now
            long_press_triggered = False
        elif not long_press_triggered and (now - touch_start) >= hold_threshold:
            long_press_triggered = True
            if not in_menu_mode:
                in_menu_mode = True
                display.root_group = menu_group
                status_lbl.text = "Tap:Next | Hold:Run"
            else:
                run_payload(current_idx)
    else:
        if touch_start != 0:
            duration = now - touch_start
            if not long_press_triggered and duration >= 0.05:
                if not in_menu_mode:
                    in_menu_mode = True
                    display.root_group = menu_group
                    if not jiggler_active:
                        status_lbl.text = "Tap:Next | Hold:Run"
                else:
                    current_idx = (current_idx + 1) % len(menu_items)
                    menu_lbl.text = menu_items[current_idx]
                    if not jiggler_active:
                        status_lbl.text = "Tap:Next | Hold:Run"
            touch_start = 0

    if in_menu_mode and not jiggler_active and (now - last_activity) >= menu_timeout:
        in_menu_mode = False
        current_idx = 0
        menu_lbl.text = menu_items[0]
        display.root_group = clock_group

    if not screen_asleep and not jiggler_active and (now - last_activity) >= sleep_timeout:
        display.sleep()
        screen_asleep = True

    time.sleep(0.02)
EOF

# ৫. GitHub-এ কমিট ও পুশ করা
git add .
git commit -m "Add remote GitHub setup installers for Windows (XAMPP/Dev) & Linux + boot logo"
git push origin main

# ৬. পিকো কানেক্ট থাকলে অটো-ডিপ্লয় করা
if [ -f "./deploy.sh" ] && { [ -d "/media/$USER/CIRCUITPY" ] \vert{}\vert{} [ -d "/run/media/$USER/CIRCUITPY" ]; }; then
    ./deploy.sh
fi

echo ""
echo "=================================================="
echo "  SUCCESS! GitHub & PicoOps Updated Successfully  "
echo "=================================================="