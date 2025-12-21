# ShellCheck configuration for Sonic Adventure Mod Manager Installer
# This file configures ShellCheck to use consistent validation rules

# Enable all warnings
shellcheck -f gcc -S style *.sh

# Specific ShellCheck directives for our scripts:
# - SC1091: Don't require sourced files to exist (for dynamic sourcing)
# - SC2148: Require script to have a shebang
# - SC2154: Variables that are referenced but not assigned (often from environment)
# - SC2155: Declare and assign variables separately (style preference)

# Recommended ShellCheck command for local testing:
# shellcheck -e SC1091,SC2154,SC2155 *.sh

# For CI validation, we use the GitHub Actions workflow which includes ShellCheck