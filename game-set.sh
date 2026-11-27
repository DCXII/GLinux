#!/usr/bin/env bash
set -e

GAMES_DIR="$HOME/Games"

echo "=================================="
echo "       GAME ZIP INSTALLER"
echo "=================================="

ZIP_FILE="${1:-}"
GAME_NAME="${2:-}"

if [[ -z "$ZIP_FILE" ]]; then
    read -rp "ZIP file path: " ZIP_FILE
fi

if [[ -z "$GAME_NAME" ]]; then
    read -rp "Game name: " GAME_NAME
fi

# Expand tilde to home directory and strip surrounding quotes if present
ZIP_FILE="${ZIP_FILE/#\~/$HOME}"
ZIP_FILE="${ZIP_FILE%\"}"
ZIP_FILE="${ZIP_FILE#\"}"
ZIP_FILE="${ZIP_FILE%'}"
ZIP_FILE="${ZIP_FILE#'}"

if [[ ! -f "$ZIP_FILE" ]]; then
    echo "Error: ZIP file not found."
    exit 1
fi

if ! command -v unzip > /dev/null 2>&1; then
    echo "unzip not found, installing..."
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        case "$ID" in
            ubuntu|debian)
                "$(dirname "$0")/install-debian.sh"
                ;;
            fedora|rhel|centos)
                "$(dirname "$0")/install-fedor a.sh"
                ;;
            arch|manjaro)
                "$(dirname "$0")/install-arch.sh"
                ;;
            suse|opensuse)
                "$(dirname "$0")/install-opensuse.sh"
                ;;
            alpine)
                "$(dirname "$0")/install-alpine.sh"
                ;;
            *)
                echo "Unsupported distro: $ID. Please install unzip manually."
                exit 1
                ;;
        esac
    else
        echo "Cannot determine OS. Please install unzip manually."
        exit 1
    fi
fi

GAME_NAME=$(echo "$GAME_NAME" | tr -cd '[:alnum:] _-')
GAME_DIR="$GAMES_DIR/$GAME_NAME"

mkdir -p "$GAMES_DIR"

if [[ -d "$GAME_DIR" ]] && [[ -n "$(ls -A "$GAME_DIR")" ]]; then
    echo "Error: Game directory already exists: $GAME_DIR"
    exit 1
fi

mkdir -p "$GAME_DIR"

echo
echo "Extracting game..."
python - "$ZIP_FILE" "$GAME_DIR" <<'PY'
import sys, zipfile, pathlib
archive = pathlib.Path(sys.argv[1])
destination = pathlib.Path(sys.argv[2]).resolve()
with zipfile.ZipFile(archive) as z:
    for item in z.infolist():
        target = (destination / item.filename).resolve()
        if not target.is_relative_to(destination):
            raise SystemExit(f"Unsafe ZIP path blocked: {item.filename}")
    z.extractall(destination)
print("Extraction complete.")
PY

echo
echo "Searching for Windows executables..."

mapfile -t EXES < <(
    find "$GAME_DIR" -type f -iname "*.exe" \
    ! -iname "unins*.exe" \
    ! -iname "setup.exe" \
    ! -iname "install.exe" \
    ! -iname "redist*.exe" \
    ! -iname "vc_redist*.exe" \
    ! -iname "dxsetup.exe" \
    ! -iname "crashreporter.exe" \
    ! -iname "launcher_installer.exe" \
    | sort
)

if [[ ${#EXES[@]} -eq 0 ]]; then
    echo "No game executable found."
    exit 1
fi

echo
echo "Available executables:"
for i in "${!EXES[@]}"; do
    echo "[$((i+1))] ${EXES[$i]#"$GAME_DIR"/}"
done

echo
read -rp "Select executable number: " CHOICE

if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] || (( CHOICE < 1 || CHOICE > ${#EXES[@]} )); then
    echo "Invalid selection."
    exit 1
fi

GAME_EXE="${EXES[$((CHOICE-1))]#"$GAME_DIR"/}"

LAUNCHER="$HOME/$GAME_NAME.sh"

cat > "$LAUNCHER" <<EOF
GAME_DIR="\$HOME/Games/$GAME_NAME"
GAME_EXE="$GAME_EXE"
export WINEPREFIX="\$HOME/.wine"
export DXVK_HUD=1
cd "\$GAME_DIR" || exit 1
prime-run wine "\$GAME_EXE"
EOF

chmod +x "$LAUNCHER"

# Also copy the launcher into the GLinux project for version control
cp "$LAUNCHER" "$HOME/OB/GLinux/${GAME_NAME}.sh"

echo
echo "=================================="
echo "GAME INSTALLED"
echo "=================================="
echo "Game:        $GAME_NAME"
echo "Directory:   $GAME_DIR"
echo "Executable:  $GAME_EXE"
echo "Launcher:    $LAUNCHER"

echo
echo "To launch the game:"
echo "\"$LAUNCHER\""
echo "=================================="
