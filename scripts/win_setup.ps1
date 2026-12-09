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
