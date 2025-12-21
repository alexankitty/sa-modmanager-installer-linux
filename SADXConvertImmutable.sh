#!/bin/sh
set -e  # Exit on any error

export WINEPREFIX=$HOME/.local/share/samodmanager
alias wine='$HOME/.local/share/wine.AppImage wine'
alias winetricks='$HOME/.local/share/wine.AppImage winetricks'
alias wineboot='$HOME/.local/share/wine.AppImage wineboot'

# Ensure the target directory exists
mkdir -p "${WINEPREFIX}/drive_c/SAModManager"

# Download Path
sdaxmi="https://dcmods.unreliable.network/owncloud/data/PiKeyAr/files/Setup/sadx_setup.exe"

# Create temporary directory for downloads
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

echo "Downloading SADX setup file..."
if ! curl -Lso "$TEMP_DIR/sadx_setup.exe" "$sdaxmi"; then
    echo "Failed to download SADX setup file"
    exit 1
fi

cp "$TEMP_DIR/sadx_setup.exe" "${WINEPREFIX}/drive_c/SAModManager"

# Launch
echo "Launching SADX setup..."
wine "${WINEPREFIX}/drive_c/SAModManager/sadx_setup.exe"