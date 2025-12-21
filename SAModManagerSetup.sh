#!/bin/sh
set -e  # Exit on any error

# Environment
WINEDLLOVERRIDES="mscoree=d;mshtml=d"
export WINEPREFIX=$HOME/.local/share/samodmanager
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

# Create directories if they don't exist
mkdir -p "$WINEPREFIX"
mkdir -p "$HOME/.local/share/icons/hicolor/256x256/apps/"
mkdir -p "$HOME/.local/share/applications"

ICON_PATH="$HOME/.local/share/icons/hicolor/256x256/apps/"
EXEC_LINE="Exec=env WINEPREFIX=$WINEPREFIX "
EXEC_LINE+='DOTNET_ROOT="" wine '
EXEC_LINE+='C:\\\\\\\\SAModManager\\\\\\\\SAModManager.exe %u'
PATH_LINE="Path=${WINEPREFIX}/drive_c/SAModManager"
DESKTOP_PATH="$HOME/.local/share/applications"

wine_ver=$(wine --version)
wine_ver=${wine_ver#*-}

# Download Paths - Updated to latest .NET 8 version
samm="https://github.com/X-Hax/SA-Mod-Manager/releases/latest/download/release_x64.zip"
dotnet8="https://download.visualstudio.microsoft.com/download/pr/74855405-c0e2-4b9d-92b6-309328a4a6c9/f16be9ac5b4be27daa88c8e3c6e8e4cc/windowsdesktop-runtime-8.0.12-win-x64.exe"

if [[ $wine_ver < 8.20 ]]
then
    echo "Wine version is unsupported, please upgrade to wine version 8.26 or later. You may need to install wine-staging package."
    exit 1
fi

# Setup Prefix
echo "Setting up WINE prefix..."
wineboot -u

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
