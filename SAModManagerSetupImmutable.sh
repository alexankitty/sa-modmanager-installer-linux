#!/bin/sh
# Sonic Adventure Mod Manager Immutable Installation Script
# This script installs SAMM using Wine AppImage for read-only file systems
# Designed for Steam Deck and other immutable Linux distributions

set -e  # Exit immediately if a command exits with a non-zero status

# Environment configuration for Wine
WINEDLLOVERRIDES="mscoree=d;mshtml=d"
export WINEPREFIX=$HOME/.local/share/samodmanager  # Fixed: Changed from 'aemulus' to 'samodmanager' to match what's actually installed
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Ensure required directories exist before attempting operations
mkdir -p "$HOME/.local/share/"
mkdir -p "$WINEPREFIX"
mkdir -p "$HOME/.local/share/icons/hicolor/256x256/apps/"
mkdir -p "$HOME/.local/share/applications"

ICON_PATH="$HOME/.local/share/icons/hicolor/256x256/apps/"
EXEC_LINE="Exec=env WINEPREFIX=$WINEPREFIX "
EXEC_LINE+="DOTNET_ROOT= $HOME/.local/share/wine.AppImage wine "
EXEC_LINE+='C:\\\\\\\\SAModManager\\\\\\\\SAModManager.exe %u'  # Fixed: Changed from AemulusPackageManager to SAModManager
PATH_LINE="Path=${WINEPREFIX}/drive_c/SAModManager"
DESKTOP_PATH="$HOME/.local/share/applications"

# Setup aliases to use Wine AppImage instead of system Wine
alias wine='$HOME/.local/share/wine.AppImage wine'
alias winetricks='$HOME/.local/share/wine.AppImage winetricks'
alias wineboot='$HOME/.local/share/wine.AppImage wineboot'

# Download URLs for required components
# Updated to latest .NET 8 runtime version
samm="https://github.com/X-Hax/SA-Mod-Manager/releases/latest/download/release_x64.zip"
dotnet8="https://download.visualstudio.microsoft.com/download/pr/74855405-c0e2-4b9d-92b6-309328a4a6c9/f16be9ac5b4be27daa88c8e3c6e8e4cc/windowsdesktop-runtime-8.0.12-win-x64.exe"

# Verify jq is installed for parsing GitHub API responses
if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required to parse GitHub API responses. Please install jq."
    exit 1
fi

# Download latest Wine AppImage from GitHub releases
echo "Finding latest Wine AppImage..."
wineimage=$(curl -sL https://api.github.com/repos/mmtrt/WINE_AppImage/releases/tags/continuous-staging | jq -r ".assets[].browser_download_url" | grep AppImage | head -1)

if [ -z "$wineimage" ]; then
    echo "Error: Failed to find Wine AppImage download URL"
    exit 1
fi

echo "Downloading Wine AppImage..."
curl -o $HOME/.local/share/wine.AppImage -L "$wineimage"
chmod +x $HOME/.local/share/wine.AppImage

# Check Wine version compatibility
wine_ver=$(wine --version)
wine_ver=${wine_ver#*-}

# Initialize Wine prefix environment
echo "Setting up WINE prefix..."
wineboot

cd $SCRIPT_DIR

# Create secure temporary directory for downloads and cleanup on exit
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

# Download .NET Desktop Runtime
echo "Downloading .NET Desktop Runtime..."
if ! curl -o "$TEMP_DIR/windowsdesktop-runtime-8.0.12-win-x64.exe" "$dotnet8"; then
    echo "Error: Failed to download .NET Desktop Runtime"
    exit 1
fi

# Install required .NET Framework versions for Wine compatibility
if [[ $wine_ver < 9.0 ]]
then
    echo "Installing .NET Framework versions..."
    winetricks -q dotnet48 || echo "Warning: Failed to install .NET Framework 4.8"
    winetricks -q dotnet35 || echo "Warning: Failed to install .NET Framework 3.5"
    winetricks -q win10 || echo "Warning: Failed to set Windows version to 10"
fi

# Install .NET Desktop Runtime in Wine environment
echo "Installing .NET Desktop Runtime..."
wine "$TEMP_DIR/windowsdesktop-runtime-8.0.12-win-x64.exe" /passive /norestart

# Download and extract Sonic Adventure Mod Manager
echo "Downloading Sonic Adventure Mod Manager..."
if ! curl -Lso "$TEMP_DIR/samm.zip" "$samm"; then
    echo "Error: Failed to download Sonic Adventure Mod Manager"
    exit 1
fi

echo "Extracting Sonic Adventure Mod Manager..."
unzip "$TEMP_DIR/samm.zip" -d "${WINEPREFIX}/drive_c/SAModManager"

# Set Windows version to 11 for optimal compatibility
winetricks -q win11 || echo "Warning: Failed to set Windows version to 11"

# Install desktop integration
echo "Setting up desktop integration..."
cp "$SCRIPT_DIR/SAModManager.png" "$ICON_PATH/SAModManager.png"

# Create a temporary copy of the desktop file to modify safely
cp "$SCRIPT_DIR/SAModManager.desktop" "$TEMP_DIR/SAModManager.desktop"
sed -i "s|^Exec=.*|$EXEC_LINE|" "$TEMP_DIR/SAModManager.desktop"
sed -i "s|^Path=.*|$PATH_LINE|" "$TEMP_DIR/SAModManager.desktop"

# Install desktop file to user applications directory
desktop-file-install --dir="$DESKTOP_PATH" "$TEMP_DIR/SAModManager.desktop" || echo "Warning: Failed to install desktop file"

# Update desktop database to make the application visible
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_PATH" || echo "Warning: Failed to update desktop database"
fi

echo "Installation completed successfully!"