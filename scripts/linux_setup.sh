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
    echo "[*] Syncing PicoOps Workspace in ~/pico-ops..."
    if [ -d "$HOME/pico-ops/.git" ]; then
        git -C "$HOME/pico-ops" pull
    else
        git clone https://github.com/enamulhqenam/pico-ops.git "$HOME/pico-ops"
    fi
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
