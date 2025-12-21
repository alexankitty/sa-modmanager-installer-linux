#!/bin/bash
# Smoke test for Sonic Adventure Mod Manager Installer scripts
# This test validates that scripts can be parsed and have basic functionality

set -e

echo "Running smoke tests for Sonic Adventure Mod Manager Installer..."

# Test 1: Check if all scripts are syntactically correct
echo "Test 1: Checking script syntax..."
for script in *.sh; do
    if [ -f "$script" ] && [ "$script" != "test_smoke.sh" ]; then
        echo "  Checking $script..."
        bash -n "$script" || { echo "Syntax error in $script"; exit 1; }
    fi
done
echo "✓ All scripts have valid syntax"

# Test 2: Check if all scripts have proper shebang
echo "Test 2: Checking script headers..."
for script in *.sh; do
    if [ -f "$script" ] && [ "$script" != "test_smoke.sh" ]; then
        echo "  Checking header of $script..."
        first_line=$(head -n 1 "$script")
        if [[ ! "$first_line" =~ ^#! ]]; then
            echo "Missing shebang in $script"
            exit 1
        fi
    fi
done
echo "✓ All scripts have proper shebang"

# Test 3: Check if essential variables are defined in the main scripts
echo "Test 3: Checking essential variables..."
for script in SAModManagerSetup.sh SAModManagerSetupImmutable.sh; do
    if [ -f "$script" ]; then
        echo "  Checking variables in $script..."
        if ! grep -q "WINEPREFIX" "$script"; then
            echo "Missing WINEPREFIX in $script"
            exit 1
        fi
        if ! grep -q "WINEDLLOVERRIDES" "$script"; then
            echo "Missing WINEDLLOVERRIDES in $script"
            exit 1
        fi
    fi
done
echo "✓ Essential variables found in main scripts"

# Test 4: Check if download URLs are present and valid format
echo "Test 4: Checking download URLs..."
for script in SAModManagerSetup.sh SAModManagerSetupImmutable.sh; do
    if [ -f "$script" ]; then
        echo "  Checking URLs in $script..."
        if ! grep -q "https://.*\.exe\|https://.*\.zip" "$script"; then
            echo "No download URLs found in $script"
            exit 1
        fi
    fi
done
echo "✓ Download URLs found in main scripts"

# Test 5: Check for error handling
echo "Test 5: Checking error handling..."
for script in *.sh; do
    if [ -f "$script" ] && [ "$script" != "test_smoke.sh" ]; then
        echo "  Checking error handling in $script..."
        if ! grep -q "set -e\|exit\|if !\|trap" "$script"; then
            echo "Missing error handling in $script"
            exit 1
        fi
    fi
done
echo "✓ Error handling found in all scripts"

# Test 6: Check if README has essential sections
echo "Test 6: Checking README structure..."
if [ -f "README.MD" ]; then
    essential_sections=("Dependencies" "Installation" "Uninstalling")
    for section in "${essential_sections[@]}"; do
        if ! grep -q "^## $section\|^### $section" README.MD; then
            echo "Missing section: $section in README.MD"
            exit 1
        fi
    done
    echo "✓ README.MD has essential sections"
else
    echo "README.MD not found"
    exit 1
fi

echo ""
echo "✓ All smoke tests passed!"
echo "Sonic Adventure Mod Manager Installer is ready for use."