# Sonic Adventure Mod Manager Script Installer for Linux

This repository provides automated installation scripts for the Sonic Adventure Mod Manager on Linux systems. The scripts are designed to simplify the setup process and enable one-click mod installations.

## Prerequisites

Before running the installation scripts, ensure the following dependencies are installed on your system:

### Steam Deck and Immutable Distributions
Use the immutable script for systems with read-only file systems.
Ensure AppImageLauncher is not installed to prevent conflicts.

### Arch-based Distributions
```
curl
wine
winetricks
p7zip
unzip
desktop-file-utils
lib32-gnutls
lib32-gst-plugins-base
jq  # Required for immutable script
```

Install dependencies with:
```
sudo pacman -S curl wine winetricks p7zip unzip desktop-file-utils lib32-gnutls lib32-gst-plugins-base jq
```

If wine is not available in the repositories, edit `/etc/pacman.conf` and uncomment the two multilib lines (not multilib-testing) near the end of the file.

### Debian-based Distributions
```
curl
wine
winetricks
p7zip
unzip
desktop-file-utils
gnutls
jq  # Required for immutable script
```

Install dependencies with:
```
sudo apt install curl wine winetricks p7zip unzip desktop-file-utils gnutls jq
```

### Fedora-based Distributions
```
curl
wine
winetricks
p7zip
unzip
desktop-file-utils
gnutls
gnutls.i686
jq  # Required for immutable script
```

Install dependencies with:
```
sudo dnf install curl wine winetricks p7zip unzip desktop-file-utils gnutls gnutls.i686 jq
```

## Installation Methods

### Immutable Installation (Recommended for Steam Deck)
For systems with read-only file systems such as Steam Deck, use the immutable installation script:

1. Clone or download this repository
2. Execute the immutable setup script:
   ```bash
   ./SAModManagerSetupImmutable.sh
   ```
3. After completion, locate and launch Sonic Adventure Mod Manager from your desktop environment's application launcher

### Standard Installation
For standard Linux distributions with writable file systems:

1. Ensure git is installed
2. Clone the repository:
   ```bash
   git clone https://github.com/alexankitty/sa-modmanager-installer-linux
   cd sa-modmanager-installer-linux
   chmod +x ./*.sh
   ./SAModManagerSetup.sh
   ```

If prompted to install wine mono during setup, either option (install or cancel) is acceptable as the script will manage this component appropriately.

## Game-Specific Configuration

### Sonic Adventure DX Setup
For Sonic Adventure DX users, run the conversion script after installation to prepare the game for modding:

```bash
./SADXConvert.sh
```

Follow the on-screen instructions to convert your game to the 2004 version format.

## Troubleshooting

If issues arise during installation or operation:
1. Verify all required dependencies are installed
2. Check the script output for specific error messages
3. Submit an issue to the repository with detailed error information and system specifications

## Maintenance

### Updating
If download URLs in the scripts become outdated, update the download path variables in the script files under the `# Download Paths` section.

### Uninstalling
To completely remove the mod manager:
```bash
rm -rf ~/.local/share/samodmanager
```

## System Compatibility

### Steam Deck Support
The installation scripts include specific improvements for Steam Deck compatibility:
- Enhanced error handling for read-only file systems
- Robust directory creation with proper permission checks
- Improved temporary file management using secure temporary directories
- Optimized compatibility with immutable Linux distributions

### Wine Version Requirements
- Minimum supported Wine version: 8.20
- For optimal performance, Wine version 8.26 or later is recommended
- Wine staging package may be required for full functionality

## Development and Testing

### Running Local Tests
The project includes a comprehensive test suite for development and validation:

```bash
# Run the full test suite
./test_suite.sh

# Or use make commands
make test          # Run full test suite
make shellcheck    # Run ShellCheck validation
make validate      # Validate script structure
make syntax        # Check script syntax
```

### CI/CD Pipeline
The project includes GitHub Actions workflows for automated testing:
- ShellCheck validation for code quality
- Syntax validation for all shell scripts
- Structure validation for required components
- Security checks for potential vulnerabilities
- File permission verification

### Local Development Setup
1. Ensure you have the required development tools:
   - `shellcheck` for shell script validation
   - `make` for running test commands
   - `bash` for running test scripts

2. Run `make` to see available commands for development and testing.