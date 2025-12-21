#!/bin/sh
set -e  # Exit on any error

# Environment
WINEDLLOVERRIDES="mscoree=d;mshtml=d"
export WINEPREFIX=$HOME/.local/share/samodmanager  # Fixed: Changed from 'aemulus' to 'samodmanager' to match what's actually installed
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Create directories if they don't exist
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

# Setup aliases for AppImage
alias wine='$HOME/.local/share/wine.AppImage wine'
alias winetricks='$HOME/.local/share/wine.AppImage winetricks'
alias wineboot='$HOME/.local/share/wine.AppImage wineboot'

# Download Paths - Updated to latest .NET 8 version
samm="https://github.com/X-Hax/SA-Mod-Manager/releases/latest/download/release_x64.zip"
dotnet8="https://download.visualstudio.microsoft.com/download/pr/74855405-c0e2-4b9d-92b6-309328a4a6c9/f16be9ac5b4be27daa88c8e3c6e8e4cc/windowsdesktop-runtime-8.0.12-win-x64.exe"

# Check if jq is installed for parsing GitHub API
if ! command -v jq >/dev/null 2>&1; then
    echo "jq is required to parse GitHub API responses. Please install jq."
    exit 1
fi

# Download latest Wine AppImage
echo "Finding latest Wine AppImage..."
wineimage=$(curl -sL https://api.github.com/repos/mmtrt/WINE_AppImage/releases/tags/continuous-staging | jq -r ".assets[].browser_download_url" | grep AppImage | head -1)

if [ -z "$wineimage" ]; then
    echo "Failed to find Wine AppImage download URL"
    exit 1
fi

echo "Downloading Wine AppImage..."
curl -o $HOME/.local/share/wine.AppImage -L "$wineimage"
chmod +x $HOME/.local/share/wine.AppImage

# Get wine version
wine_ver=$(wine --version)
wine_ver=${wine_ver#*-}

# Setup Prefix
echo "Setting up WINE prefix..."
wineboot

cd $SCRIPT_DIR

# Create temporary directory for downloads
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

echo "Downloading .NET Desktop Runtime..."
if ! curl -o "$TEMP_DIR/windowsdesktop-runtime-8.0.12-win-x64.exe" "$dotnet8"; then
    echo "Failed to download .NET Desktop Runtime"
    exit 1
fi

if [[ $wine_ver < 9.0 ]]
then
    echo "Installing .NET Framework versions..."
    winetricks -q dotnet48 || echo "Warning: Failed to install .NET Framework 4.8"
    winetricks -q dotnet35 || echo "Warning: Failed to install .NET Framework 3.5"
    winetricks -q win10 || echo "Warning: Failed to set Windows version to 10"
fi

echo "Installing .NET Desktop Runtime..."
wine "$TEMP_DIR/windowsdesktop-runtime-8.0.12-win-x64.exe" /passive /norestart

echo "Downloading Sonic Adventure Mod Manager..."
if ! curl -Lso "$TEMP_DIR/samm.zip" "$samm"; then
    echo "Failed to download Sonic Adventure Mod Manager"
    exit 1
fi

echo "Extracting Sonic Adventure Mod Manager..."
unzip "$TEMP_DIR/samm.zip" -d "${WINEPREFIX}/drive_c/SAModManager"

winetricks -q win11 || echo "Warning: Failed to set Windows version to 11"

# Setup desktop icon
echo "Setting up desktop icon..."
cp "$SCRIPT_DIR/SAModManager.png" "$ICON_PATH/SAModManager.png"

# Create a temporary copy of the desktop file to modify
cp "$SCRIPT_DIR/SAModManager.desktop" "$TEMP_DIR/SAModManager.desktop"
sed -i "s|^Exec=.*|$EXEC_LINE|" "$TEMP_DIR/SAModManager.desktop"
sed -i "s|^Path=.*|$PATH_LINE|" "$TEMP_DIR/SAModManager.desktop"

# Install desktop file
desktop-file-install --dir="$DESKTOP_PATH" "$TEMP_DIR/SAModManager.desktop" || echo "Warning: Failed to install desktop file"

# Update desktop database
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_PATH" || echo "Warning: Failed to update desktop database"
fi

echo "Installation completed successfully!"