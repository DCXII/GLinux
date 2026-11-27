# GLinux Game Installer

This repository provides scripts to install Windows games packaged as ZIP archives on Linux using Wine. It includes:

- **`game-set.sh`** – extracts the ZIP, finds the Windows executable, creates a launcher script in your home directory, and copies that launcher into the `GLinux` project for version control. It also ensures the `unzip` utility is installed for your distribution.
- **`install.sh`** – a wrapper that detects your Linux distribution and runs the appropriate installer script.
- **Distribution‑specific installer scripts** (`install-debian.sh`, `install-fedora.sh`, `install-arch.sh`, `install-opensuse.sh`, `install-alpine.sh`) that install `unzip` via the native package manager.

## Getting Started

1. **Make the scripts executable** (only needed once):
   ```bash
   chmod +x install-*.sh install.sh game-set.sh
   ```

2. **Run the installer (optional)**
   The installer will be automatically invoked by `game-set.sh` if `unzip` is missing, but you can run it manually:
   ```bash
   ./install.sh
   ```
   This will detect your distro and install `unzip` using the appropriate package manager.

3. **Install a game**
   ```bash
   ./game-set.sh /path/to/game.zip "Game Name"
   ```
   - If you omit the arguments, the script will prompt you for the ZIP file path and the desired game name.
   - The script extracts the archive into `~/Games/<Game Name>` and creates a launcher script at `$HOME/<Game Name>.sh`.
   - The launcher is also copied to `$HOME/OB/GLinux/<Game Name>.sh` for version control.

4. **Launch the game**
   ```bash
   $HOME/<Game Name>.sh
   ```
   or
   ```
   ~/<Game Name>.sh
   ```
   The launcher sets up a Wine prefix, enables DXVK HUD, and runs the selected executable with `prime-run` (for Nvidia Optimus setups) or directly with `wine`.

## How the `unzip` Installation Works

If `unzip` is missing, the script sources `/etc/os-release` to determine the distribution ID (`$ID`) and calls the matching installer script:
```bash
if ! command -v unzip > /dev/null 2>&1; then
    echo "unzip not found, installing..."
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        case "$ID" in
            ubuntu|debian)   ./install-debian.sh   ;;
            fedora|rhel|centos) ./install-fedora.sh ;;
            arch|manjaro)   ./install-arch.sh    ;;
            suse|opensuse)  ./install-opensuse.sh;;
            alpine)         ./install-alpine.sh   ;;
            *) echo "Unsupported distro: $ID"; exit 1;;
        esac
    else
        echo "Cannot determine OS"; exit 1
    fi
fi
```

## Adding Support for New Distributions

To add a new distro:
1. Create a new installer script (e.g., `install-xyz.sh`) that installs `unzip` with the appropriate package manager.
2. Add a case entry for the distro ID in the block above, pointing to the new script.

## Troubleshooting
- **Unsupported distro:** The script will exit with a message. Add a new installer script as described above.
- **Missing `/etc/os-release`:** Ensure your system provides this file (most modern Linux distributions do).
- **Permission errors:** Run the installer with a user that has `sudo` privileges, or adjust the script to use `pkexec` or another privilege escalation method.

## License
This collection of scripts is released under the MIT License. Feel free to modify and redistribute.
