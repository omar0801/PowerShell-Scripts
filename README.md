# PowerShell Scripts

A menu-driven PowerShell toolkit for setting up and maintaining a Windows PC: installing apps, setting up WSL, and running common troubleshooting tasks.

## How to run

1. Open PowerShell **as Administrator** (right-click PowerShell → *Run as administrator*). The script checks for this and stops if it isn't elevated.
2. Paste this command and press Enter:

```ps1
irm https://raw.githubusercontent.com/omar0801/PowerShell-Scripts/refs/heads/main/main.ps1 | iex
```

## What's in the menu

| Menu | Options |
| --- | --- |
| **[1] Package Management** | Installs apps with [Chocolatey](https://chocolatey.org/) (installed automatically if missing):<br>• **Development Tools**: Python, Git, VSCode, Make, Tree<br>• **System Monitoring**: NZXT CAM, HWiNFO, CPU-Z, GPU-Z, Core Temp, CrystalDiskInfo<br>• **Benchmarking**: Cinebench, OCCT, Heaven Benchmark, CrystalDiskMark<br>• **Communication and Gaming**: Discord, Steam, Valorant, League of Legends |
| **[2] WSL** | Enable WSL (restarts the PC), post-restart setup (updates WSL, sets WSL 2 as default, installs Ubuntu), and full uninstall |
| **[3] Windows Configurations** | Runs the script from `get.activated.win` |
| **[4] Troubleshooting** | Reset network configuration, check disk health (`chkdsk`), repair system files (`sfc /scannow`), clean temp files, uninstall Chocolatey, and the USB Latency Analyzer |

Options that are hard to undo (network reset, disk check, Chocolatey uninstall, WSL uninstall) ask you to confirm first.

## Before you run it

This toolkit downloads scripts from the internet and runs them straight away with `irm | iex`. Most come from this repository, but two come from third-party sites:

- **[3] Windows Configurations** runs a script from `get.activated.win`.
- **[4] Troubleshooting → [6] USB Latency Analyzer** runs a script from `tools.mariusheier.com`.

Those scripts aren't maintained here and can change at any time. Only run them if you trust their sources.

## Repository layout

```
main.ps1                       The menu (entry point); includes the Chocolatey install helper
src/installs/                  Python and Git installers (downloaded from python.org / GitHub)
src/wsl/                       WSL enable, post-restart setup, and uninstall scripts
src/microsoft/Windows.ps1      Windows Configurations option
src/troubleshooting/           Chocolatey uninstall script
```

## Adding a new Chocolatey app

Find the package name on [community.chocolatey.org](https://community.chocolatey.org/packages), then add a menu entry in `main.ps1` that calls:

```ps1
Install-ChocoPackage -Package "package-name" -DisplayName "Friendly Name"
```
