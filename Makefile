# Makefile for Sonic Adventure Mod Manager Installer
# Provides convenient commands for testing and development

.PHONY: test shellcheck validate syntax permissions clean

# Default target
help:
	@echo "Sonic Adventure Mod Manager Installer - Development Commands"
	@echo ""
	@echo "Available commands:"
	@echo "  make test       - Run the full test suite"
	@echo "  make shellcheck - Run ShellCheck on all scripts"
	@echo "  make validate   - Validate script structure and content"
	@echo "  make syntax     - Check syntax of all scripts"
	@echo "  make permissions - Check executable permissions"
	@echo "  make clean      - Clean temporary files"
	@echo ""

# Run the full test suite
test:
	@echo "Running full test suite..."
	@./test_suite.sh

# Run ShellCheck on all scripts
shellcheck:
	@echo "Running ShellCheck..."
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck -f gcc *.sh; \
	else \
		echo "shellcheck not found. Please install it first." >&2; \
		exit 1; \
	fi

# Validate script structure and content
validate: syntax permissions
	@echo "Validating script structure..."
	@for script in *.sh; do \
		echo "Validating $$script..."; \
		if ! head -n 1 "$$script" | grep -q '#!/bin/sh'; then \
			echo "Missing shebang in $$script"; \
			exit 1; \
		fi; \
		if ! head -n 10 "$$script" | grep -q "set -e"; then \
			echo "Missing set -e in $$script"; \
			exit 1; \
		fi; \
	done
	@echo "All scripts validated successfully!"

# Check syntax of all scripts
syntax:
	@echo "Checking syntax of all scripts..."
	@for script in *.sh; do \
		echo "Checking syntax of $$script..."; \
		bash -n "$$script" || exit 1; \
	done
	@echo "All scripts have valid syntax!"

# Check executable permissions
permissions:
	@echo "Checking executable permissions..."
	@for script in SAModManagerSetup.sh SAModManagerSetupImmutable.sh SADXConvert.sh SADXConvertImmutable.sh; do \
		if [ ! -x "$$script" ]; then \
			echo "$$script is not executable!"; \
			exit 1; \
		else \
			echo "$$script is executable"; \
		fi; \
	done
	@echo "All scripts have proper permissions!"

# Clean temporary files
clean:
	@echo "Cleaning temporary files..."
	@rm -f test-*.tmp
	@echo "Clean complete!"