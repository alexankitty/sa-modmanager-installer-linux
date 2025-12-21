#!/bin/bash
# Test Suite for Sonic Adventure Mod Manager Installer Scripts
# This script validates the functionality and structure of the installation scripts

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting Sonic Adventure Mod Manager Installer Test Suite${NC}"

# Function to print test results
print_result() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $1${NC}"
    else
        echo -e "${RED}✗ $1${NC}"
        exit 1
    fi
}

# Function to print test status
print_status() {
    echo -e "${YELLOW}→ $1${NC}"
}

# Test 1: Check if all required files exist
print_status "Checking for required files..."
required_files=(
    "SAModManagerSetup.sh"
    "SAModManagerSetupImmutable.sh" 
    "SADXConvert.sh"
    "SADXConvertImmutable.sh"
    "README.MD"
    "SAModManager.desktop"
    "SAModManager.png"
)

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo -e "${RED}✗ Required file $file is missing${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Found required file: $file${NC}"
    fi
done

# Test 2: Check if all scripts are executable
print_status "Checking file permissions..."
for script in *.sh; do
    if [ ! -x "$script" ]; then
        echo -e "${RED}✗ Script $script is not executable${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Script $script is executable${NC}"
    fi
done

# Test 3: Validate script syntax
print_status "Validating script syntax..."
for script in *.sh; do
    if ! bash -n "$script"; then
        echo -e "${RED}✗ Syntax error in $script${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Syntax is valid for $script${NC}"
    fi
done

# Test 4: Check for essential headers in scripts
print_status "Checking script headers..."
for script in *.sh; do
    if ! head -n 1 "$script" | grep -q '#!/bin/sh'; then
        echo -e "${RED}✗ Missing or incorrect shebang in $script${NC}"
        exit 1
    fi
    
    if ! head -n 10 "$script" | grep -q "set -e"; then
        echo -e "${RED}✗ Missing set -e in $script${NC}"
        exit 1
    fi
    
    if ! head -n 20 "$script" | grep -q "Sonic Adventure\|Mod Manager\|This script"; then
        echo -e "${RED}✗ Missing documentation header in $script${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✓ Headers are valid for $script${NC}"
done

# Test 5: Validate README structure
print_status "Validating README structure..."
if [ ! -f "README.MD" ]; then
    echo -e "${RED}✗ README.MD file not found${NC}"
    exit 1
fi

required_sections=("Dependencies" "Installation" "Uninstalling")
for section in "${required_sections[@]}"; do
    if ! grep -q "^## $section\|^### $section" README.MD; then
        echo -e "${RED}✗ Missing section: $section in README.MD${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Found section: $section in README.MD${NC}"
    fi
done

# Test 6: Check for Wine-related configurations
print_status "Checking Wine configuration patterns..."
for script in *.sh; do
    if ! grep -q "WINEPREFIX\|WINEDLLOVERRIDES" "$script"; then
        echo -e "${RED}✗ Missing Wine configuration in $script${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Wine configuration found in $script${NC}"
    fi
done

# Test 7: Validate error handling patterns
print_status "Checking error handling patterns..."
for script in *.sh; do
    if ! grep -q "exit 1\|exit" "$script"; then
        echo -e "${RED}✗ No explicit exit found in $script${NC}"
        exit 1
    fi
    
    if ! grep -q "mkdir -p\|if !\|trap" "$script"; then
        echo -e "${RED}✗ Missing error handling patterns in $script${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✓ Error handling patterns found in $script${NC}"
done

# Test 8: Check for temporary directory usage
print_status "Checking for secure temporary directory usage..."
for script in *.sh; do
    if ! grep -q "mktemp -d\|TEMP_DIR\|trap.*rm" "$script"; then
        echo -e "${RED}✗ Missing secure temporary directory usage in $script${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Secure temporary directory usage found in $script${NC}"
    fi
done

# Test 9: Check for download URLs and validation
print_status "Checking download URL patterns..."
for script in *.sh; do
    if grep -q "curl\|wget" "$script"; then
        if ! grep -q "if !.*curl\|if.*fail" "$script"; then
            echo -e "${RED}✗ Missing download validation in $script${NC}"
            exit 1
        else
            echo -e "${GREEN}✓ Download validation found in $script${NC}"
        fi
    fi
done

# Test 10: Validate desktop file integration
print_status "Checking desktop file integration..."
if [ -f "SAModManager.desktop" ]; then
    if ! grep -q "Sonic Adventure Mod Manager\|Exec=\|Icon=" SAModManager.desktop; then
        echo -e "${RED}✗ Invalid desktop file format${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Desktop file format is valid${NC}"
    fi
else
    echo -e "${RED}✗ SAModManager.desktop file not found${NC}"
    exit 1
fi

# Test 11: Check for dependency validation
print_status "Checking dependency validation..."
for script in *.sh; do
    if grep -q "jq" "$script"; then
        if ! grep -q "command -v jq\|jq.*>/dev/null" "$script"; then
            echo -e "${RED}✗ Missing jq dependency check in $script${NC}"
            exit 1
        else
            echo -e "${GREEN}✓ Dependency validation found in $script${NC}"
        fi
    fi
done

# Test 12: Validate immutable script specific features
print_status "Checking immutable script specific features..."
if [ -f "SAModManagerSetupImmutable.sh" ]; then
    if ! grep -q "wine.AppImage\|alias wine" SAModManagerSetupImmutable.sh; then
        echo -e "${RED}✗ Missing Wine AppImage configuration in immutable script${NC}"
        exit 1
    else
        echo -e "${GREEN}✓ Wine AppImage configuration found in immutable script${NC}"
    fi
else
    echo -e "${RED}✗ SAModManagerSetupImmutable.sh not found${NC}"
    exit 1
fi

echo -e "${GREEN}All tests passed! The Sonic Adventure Mod Manager installer is ready for use.${NC}"
echo -e "${GREEN}Test suite completed successfully.${NC}"