# Main GUI Menu Script

# ==========================================================
# SECTION: Shared Helpers
# ==========================================================
# Returns $true if this PowerShell session is running as Administrator
function Test-IsAdmin {
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Asks a yes/no question; returns $true only for "yes" or "y"
function Confirm-Action {
    param ([string]$Message)
    $response = Read-Host "$Message (yes/no)"
    return $response -in @("yes", "y")
}

# Returns $true if the choco command is available in this session
function Test-Chocolatey {
    return [bool](Get-Command choco -ErrorAction SilentlyContinue)
}

function Install-Chocolatey {
    Write-Host "Chocolatey is not installed. Installing Chocolatey..." -ForegroundColor Cyan
    Set-ExecutionPolicy Bypass -Scope Process -Force
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
    Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

    # Make choco usable in this session without reopening PowerShell
    $chocoBin = Join-Path $env:ProgramData "chocolatey\bin"
    if ((Test-Path $chocoBin) -and (($env:Path -split ';') -notcontains $chocoBin)) {
        $env:Path += ";$chocoBin"
    }
}

# Installs a Chocolatey package, installing Chocolatey first if needed
function Install-ChocoPackage {
    param (
        [Parameter(Mandatory)][string]$Package,
        [string]$DisplayName = $Package
    )

    Write-Host "Installing $DisplayName..." -ForegroundColor Cyan
    if (-not (Test-Chocolatey)) {
        Install-Chocolatey
        if (-not (Test-Chocolatey)) {
            Write-Host "Chocolatey could not be installed, so $DisplayName was not installed." -ForegroundColor Red
            return
        }
    }

    choco install $Package -y
    # 0 = success; 1641 and 3010 = success, but a restart is needed
    if ($LASTEXITCODE -in @(0, 1641, 3010)) {
        Write-Host "$DisplayName installation complete." -ForegroundColor Green
        if ($LASTEXITCODE -ne 0) {
            Write-Host "A restart is needed to finish installing $DisplayName." -ForegroundColor Yellow
        }
    } else {
        Write-Host "Failed to install $DisplayName (choco exit code $LASTEXITCODE)." -ForegroundColor Red
    }
}

# ==========================================================
# SECTION: Main Menu
# ==========================================================
function Show-Menu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "          System Configuration Menu:          " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Package Management" -ForegroundColor Blue
    Write-Host "[2] WSL (Enable/Configure/Uninstall)" -ForegroundColor Yellow
    Write-Host "[3] Windows Configurations" -ForegroundColor Cyan
    Write-Host "[4] Troubleshooting" -ForegroundColor Magenta
    Write-Host "[0] Exit" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}

# ==========================================================
# SECTION: WSL Menu
# ==========================================================
# Function to Display the WSL Menu
function Show-WSLMenu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "               WSL Configuration Menu:        " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Enable WSL"
    Write-Host "[2] Post-Restart Configuration"
    Write-Host "[3] Uninstall WSL"
    Write-Host "[0] Back to Main Menu" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}

# Functions for WSL Options
function Enable-WSL {
    Write-Host "Running Enable WSL Script directly from GitHub..." -ForegroundColor Cyan
    irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/wsl/EnableWSL.ps1" | iex
}

function Post-RestartWSL {
    Write-Host "Running Post-Restart Configuration Script directly from GitHub..." -ForegroundColor Cyan
    irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/wsl/PostRestartWSL.ps1" | iex
}

function Uninstall-WSL {
    Write-Host "Running Uninstall WSL Script directly from GitHub..." -ForegroundColor Cyan
    irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/wsl/UninstallWSL.ps1" | iex
}

# WSL Menu Logic
function Run-WSLConfiguration {
    do {
        Show-WSLMenu
        $wslSelection = Read-Host "Please select an option"
        
        switch ($wslSelection) {
            1 {
                Enable-WSL
                Pause
            }
            2 {
                Post-RestartWSL
                Pause
            }
            3 {
                Uninstall-WSL
                Pause
            }
            0 {
                Write-Host "Returning to Main Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($wslSelection -ne 0)
}

# ==========================================================
# SECTION: Package Management Menu
# ==========================================================
# Function to Display the Package Management Menu
function Show-PackageMenu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "              Package Management:              " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Development Tools" -ForegroundColor Blue
    Write-Host "[2] System Monitoring Tools" -ForegroundColor Yellow
    Write-Host "[3] Benchmarking" -ForegroundColor Cyan
    Write-Host "[4] Communication and Gaming" -ForegroundColor Magenta
    Write-Host "[0] Go Back" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}

# ==========================================================
# SECTION: Package Management Logic
# ==========================================================
function Run-PackageManagement {
    do {
        Show-PackageMenu
        $packageSelection = Read-Host "Please select an option"
        switch ($packageSelection) {
            1 {
                Run-DevelopmentTools
            }
            2 {
                Run-SystemMonitoring
            }
            3 {
                Run-Benchmarking
            }
            4 {
                Run-CommunicationGaming
            }
            0 {
                Write-Host "Returning to Main Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($packageSelection -ne 0)
}

# ==========================================================
# SECTION: Development Tools Menu
# ==========================================================
# Function to Display Development Tools Menu
function Show-DevelopmentToolsMenu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "              Development Tools:               " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Python"
    Write-Host "[2] Git"
    Write-Host "[3] VSCode"
    Write-Host "[4] Make"
    Write-Host "[5] Tree"
    Write-Host "[0] Go Back" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}

# Logic for Development Tools Menu
function Run-DevelopmentTools {
    do {
        Show-DevelopmentToolsMenu
        $selection = Read-Host "Please select an option"
        switch ($selection) {
            1 {
                Write-Host "Installing Python..."
                irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/installs/python.ps1" | iex
                Pause
            }
            2 {
                Write-Host "Installing Git..."
                irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/installs/git.ps1" | iex
                Pause
            }
            3 {
                Install-ChocoPackage -Package "vscode.install" -DisplayName "VSCode"
                Pause
            }
            4 {
                Install-ChocoPackage -Package "make" -DisplayName "Make"
                Pause
            }
            5 {
                Install-ChocoPackage -Package "tree" -DisplayName "Tree"
                Pause
            }
            0 {
                Write-Host "Returning to Package Management Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($selection -ne 0)
}

# ==========================================================
# SECTION: System Monitoring Tools Menu
# ==========================================================
# Function to Display System Monitoring Tools Menu
function Show-SystemMonitoringMenu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "         System Monitoring Tools:              " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] NZXT CAM" -ForegroundColor Magenta
    Write-Host "[2] HWiNFO"
    Write-Host "[3] CPU-Z"
    Write-Host "[4] GPU-Z"
    Write-Host "[5] Core Temp"
    Write-Host "[6] CrystalDiskInfo"
    Write-Host "[0] Go Back" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}

# Logic for System Monitoring Tools Menu
function Run-SystemMonitoring {
    do {
        Show-SystemMonitoringMenu
        $selection = Read-Host "Please select an option"
        switch ($selection) {
            1 {
                Install-ChocoPackage -Package "nzxt" -DisplayName "NZXT CAM"
                Pause
            }
            2 {
                Install-ChocoPackage -Package "hwinfo.install" -DisplayName "HWiNFO"
                Pause
            }
            3 {
                Install-ChocoPackage -Package "cpu-z.install" -DisplayName "CPU-Z"
                Pause
            }
            4 {
                Install-ChocoPackage -Package "gpu-z" -DisplayName "GPU-Z"
                Pause
            }
            5 {
                Install-ChocoPackage -Package "coretemp" -DisplayName "Core Temp"
                Pause
            }
            6 {
                Install-ChocoPackage -Package "crystaldiskinfo" -DisplayName "CrystalDiskInfo"
                Pause
            }
            0 {
                Write-Host "Returning to Package Management Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($selection -ne 0)
}

# ==========================================================
# SECTION: Communication and Gaming Menu
# ==========================================================
# Function to Display Communication and Gaming Menu
function Show-CommunicationGamingMenu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "        Communication and Gaming:              " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Discord"
    Write-Host "[2] Steam"
    Write-Host "[3] Valorant"
    Write-Host "[4] League of Legends"
    Write-Host "[0] Go Back" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}

# Logic for Communication and Gaming Menu
function Run-CommunicationGaming {
    do {
        Show-CommunicationGamingMenu
        $selection = Read-Host "Please select an option"
        switch ($selection) {
            1 {
                Install-ChocoPackage -Package "discord.install" -DisplayName "Discord"
                Pause
            }
            2 {
                Install-ChocoPackage -Package "steam" -DisplayName "Steam"
                Pause
            }
            3 {
                Install-ChocoPackage -Package "valorant" -DisplayName "Valorant"
                Pause
            }
            4 {
                Install-ChocoPackage -Package "leagueoflegends" -DisplayName "League of Legends"
                Pause
            }
            0 {
                Write-Host "Returning to Package Management Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($selection -ne 0)
}
# ==========================================================
# SECTION: Benchmarking Menu
# ==========================================================
# Function to Display Benchmarking Menu
function Show-Benchmarking {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "                Benchmarking:                 " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Cinebench"
    Write-Host "[2] Occt"
    Write-Host "[3] Heaven Benchmark"
    Write-Host "[4] CrystalDiskMark"
    Write-Host "[0] Go Back" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}


# Logic for Communication and Gaming Menu
function Run-Benchmarking {
    do {
        Show-Benchmarking
        $selection = Read-Host "Please select an option"
        switch ($selection) {
            1 {
                Install-ChocoPackage -Package "cinebench" -DisplayName "Cinebench"
                Pause
            }
            2 {
                Install-ChocoPackage -Package "occt" -DisplayName "OCCT"
                Pause
            }
            3 {
                Install-ChocoPackage -Package "heaven-benchmark" -DisplayName "Heaven Benchmark"
                Pause
            }
            4 {
                Install-ChocoPackage -Package "crystaldiskmark" -DisplayName "CrystalDiskMark"
                Pause
            }
            0 {
                Write-Host "Returning to Package Management Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($selection -ne 0)
}


# ==========================================================
# SECTION: Troubleshooting Menu
# ==========================================================
function Show-TroubleshootingMenu {
    cls
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "              Troubleshooting Menu:            " -ForegroundColor Cyan
    Write-Host "==============================================" -ForegroundColor Green
    Write-Host "[1] Reset Network Configuration" -ForegroundColor Blue
    Write-Host "[2] Check Disk Health" -ForegroundColor Yellow
    Write-Host "[3] Repair System Files (SFC Scan)" -ForegroundColor Cyan
    Write-Host "[4] Clean Temporary Files" -ForegroundColor Magenta
    Write-Host "[5] Uninstall Chocolatey (" -ForegroundColor Green -NoNewline
    Write-Host "Warning: Removes all Chocolatey-installed apps" -ForegroundColor Red -NoNewline
    Write-Host ")" -ForegroundColor Green
    Write-Host "[6] CPU Direct (USB Latency Analyzer)" -ForegroundColor Blue
    Write-Host "[0] Go Back" -ForegroundColor Red
    Write-Host "==============================================" -ForegroundColor Green
}


# Functions for Troubleshooting Options
function Reset-Network {
    Write-Host "WARNING: This resets Winsock and all TCP/IP settings." -ForegroundColor Red
    Write-Host "Static IPs, custom DNS servers and other network settings will be lost, and a restart is needed." -ForegroundColor Yellow
    if (Confirm-Action "Are you sure you want to reset the network configuration?") {
        Write-Host "Resetting Network Configuration..." -ForegroundColor Cyan
        netsh winsock reset
        netsh int ip reset
        Write-Host "Network Configuration Reset Complete. Please restart your system to apply it." -ForegroundColor Green
    } else {
        Write-Host "Operation canceled." -ForegroundColor Yellow
    }
    Pause
}

function Check-DiskHealth {
    Write-Host "WARNING: This runs 'chkdsk C: /f /r'." -ForegroundColor Red
    Write-Host "Because C: is in use, the scan is scheduled for the next restart and can take several hours," -ForegroundColor Yellow
    Write-Host "during which the PC can't be used. Answer Y when chkdsk asks to schedule the scan." -ForegroundColor Yellow
    if (Confirm-Action "Do you want to schedule a full disk check?") {
        Write-Host "Running Disk Health Check..." -ForegroundColor Cyan
        chkdsk C: /f /r
        Write-Host "If you answered Y, the disk check will run the next time you restart." -ForegroundColor Green
    } else {
        Write-Host "Operation canceled." -ForegroundColor Yellow
    }
    Pause
}

function Repair-SystemFiles {
    Write-Host "Starting System File Checker (SFC) Scan..." -ForegroundColor Cyan
    sfc /scannow
    Write-Host "System File Checker Scan Complete." -ForegroundColor Green
    Pause
}

function Clean-TempFiles {
    Write-Host "Cleaning Temporary Files..." -ForegroundColor Cyan
    # Your user's temp folder and the Windows temp folder.
    # Files that are in use are skipped (ErrorAction SilentlyContinue).
    $tempFolders = @($env:TEMP, (Join-Path $env:SystemRoot "Temp"))
    foreach ($folder in $tempFolders) {
        if (Test-Path $folder) {
            Write-Host "Cleaning $folder..."
            Remove-Item -Path (Join-Path $folder "*") -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    Write-Host "Temporary Files Cleaned Successfully (files in use were skipped)." -ForegroundColor Green
    Pause
}

function Uninstall-Chocolatey {
    Write-Host "WARNING: This will uninstall Chocolatey and all apps installed through it." -ForegroundColor Red
    if (Confirm-Action "Are you sure you want to proceed?") {
        Write-Host "Uninstalling Chocolatey..." -ForegroundColor Cyan
        irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/troubleshooting/UninstallChoco.ps1" | iex
        Write-Host "Chocolatey has been uninstalled." -ForegroundColor Green
    } else {
        Write-Host "Operation canceled." -ForegroundColor Yellow
    }
    Pause
}

function Analyze-USBLatency {
    $url = "https://tools.mariusheier.com/cpudirect.ps1"
    Write-Host "CPU Direct (USB Latency Analyzer) is a third-party script, not part of this repository." -ForegroundColor Yellow
    Write-Host "It will be downloaded from $url and run as Administrator." -ForegroundColor Yellow
    if (-not (Confirm-Action "Do you want to download and run CPU Direct?")) {
        Write-Host "Operation canceled." -ForegroundColor Yellow
        Pause
        return
    }

    Write-Host "Downloading CPU Direct..." -ForegroundColor Cyan
    try {
        $script = Invoke-RestMethod -Uri $url -UseBasicParsing -ErrorAction Stop
    } catch {
        Write-Host "Could not download CPU Direct: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Check your internet connection, or try again later in case the site is down." -ForegroundColor Yellow
        Pause
        return
    }
    if ([string]::IsNullOrWhiteSpace($script)) {
        Write-Host "CPU Direct download was empty, so nothing was run." -ForegroundColor Red
        Pause
        return
    }

    Write-Host "Running CPU Direct..." -ForegroundColor Cyan
    try {
        Invoke-Expression $script
    } catch {
        Write-Host "CPU Direct stopped with an error: $($_.Exception.Message)" -ForegroundColor Red
    }
    Pause
}
# Troubleshooting Menu Logic
function Run-Troubleshooting {
    do {
        Show-TroubleshootingMenu
        $troubleSelection = Read-Host "Please select an option"
        switch ($troubleSelection) {
            1 {
                Reset-Network
            }
            2 {
                Check-DiskHealth
            }
            3 {
                Repair-SystemFiles
            }
            4 {
                Clean-TempFiles
            }
            5 {
                Uninstall-Chocolatey
            }
            6 {
                Analyze-USBLatency
            }
            0 {
                Write-Host "Returning to Main Menu..." -ForegroundColor Yellow
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($troubleSelection -ne 0)
}


# ==========================================================
# SECTION: Windows Configurations
# ==========================================================
function Run-WindowsConfigurations {
    Write-Host "Running Windows Configurations..." -ForegroundColor Cyan
    irm "https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/src/microsoft/Windows.ps1" | iex
}

# ==========================================================
# SECTION: Main Menu Logic
# ==========================================================
function Start-MainMenu {
    do {
        Show-Menu
        $selection = Read-Host "Please select an option"
        switch ($selection) {
            1 {
                Run-PackageManagement
            }
            2 {
                Run-WSLConfiguration
            }
            3 {
                Run-WindowsConfigurations
            }
            4 {
                Run-Troubleshooting
            }
            0 {
                Write-Host "Exiting... Goodbye!" -ForegroundColor Red
                break
            }
            default {
                Write-Host "Invalid selection, please try again." -ForegroundColor Red
                Pause
            }
        }
    } while ($selection -ne 0)
}

# Most options need admin rights, so stop early with a clear message if they're missing.
# (#Requires -RunAsAdministrator doesn't work when the script is run with irm | iex.)
if (Test-IsAdmin) {
    Start-MainMenu
} else {
    Write-Host "This script must be run as Administrator." -ForegroundColor Red
    Write-Host "Right-click PowerShell, choose 'Run as administrator', then run the command again." -ForegroundColor Yellow
}
