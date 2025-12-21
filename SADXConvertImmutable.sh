#!/bin/sh
# Sonic Adventure DX Conversion Script for Immutable Systems
# This script downloads and launches the SADX conversion utility using Wine AppImage

set -e  # Exit immediately if a command exits with a non-zero status

export WINEPREFIX=$HOME/.local/share/samodmanager
alias wine='$HOME/.local/share/wine.AppImage wine'
alias winetricks='$HOME/.local/share/wine.AppImage winetricks'
alias wineboot='$HOME/.local/share/wine.AppImage wineboot'

# Ensure the target directory exists
mkdir -p "${WINEPREFIX}/drive_c/SAModManager"

# Download URL for SADX conversion utility
sdaxmi="https://dcmods.unreliable.network/owncloud/data/PiKeyAr/files/Setup/sadx_setup.exe"

# Create secure temporary directory for downloads and cleanup on exit
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

# Download SADX setup file
echo "Downloading SADX setup file..."
if ! curl -Lso "$TEMP_DIR/sadx_setup.exe" "$sdaxmi"; then
    echo "Error: Failed to download SADX setup file"
    exit 1
fi

cp "$TEMP_DIR/sadx_setup.exe" "${WINEPREFIX}/drive_c/SAModManager"

# Launch SADX setup in Wine AppImage environment
echo "Launching SADX setup..."
wine "${WINEPREFIX}/drive_c/SAModManager/sadx_setup.exe"