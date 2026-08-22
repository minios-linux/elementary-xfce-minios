# Makefile for elementary-xfce-minios build
# This is a port of build.sh to Makefile format

SHELL := /bin/bash
.ONESHELL:

# Variables
SCRIPT_DIR := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))
BUILD_DIR := $(SCRIPT_DIR)/build
ELEMENTARY_XFCE := $(BUILD_DIR)/elementary-xfce
MINIOS_ICONS := $(SCRIPT_DIR)/minios-icons
UPSTREAM_VERSION := 0.22
UPSTREAM_ARCHIVE := $(BUILD_DIR)/elementary-xfce_$(UPSTREAM_VERSION).orig.tar.gz
UPSTREAM_ARCHIVE_URL := https://github.com/shimmerproject/elementary-xfce/archive/refs/tags/v$(UPSTREAM_VERSION).tar.gz

# Default target
all: build

# Check dependencies
check-deps:
	@command -v curl >/dev/null || { echo "curl could not be found"; exit 1; }
	@command -v dpkg-parsechangelog >/dev/null || { echo "dpkg-dev could not be found"; exit 1; }
	@command -v dpkg-buildpackage >/dev/null || { echo "dpkg-dev could not be found"; exit 1; }
	@dpkg-checkbuilddeps

# Download and extract the upstream release archive unchanged.
extract-upstream: check-deps
	@mkdir -p $(BUILD_DIR)
	cd $(BUILD_DIR)
	rm -rf $(ELEMENTARY_XFCE)
	rm -f $(UPSTREAM_ARCHIVE)
	curl --fail --location --output $(UPSTREAM_ARCHIVE) $(UPSTREAM_ARCHIVE_URL)
	upstream_dir=$$(tar -tzf $(UPSTREAM_ARCHIVE) | cut -d/ -f1 | sort -u)
	[ $$(printf '%s\n' "$$upstream_dir" | wc -l) -eq 1 ]
	tar -xzf $(UPSTREAM_ARCHIVE)
	mv "$$upstream_dir" $(ELEMENTARY_XFCE)

# Copy debian directory
copy-debian: extract-upstream
	cp -R $(SCRIPT_DIR)/debian $(ELEMENTARY_XFCE)/
	cp -R $(MINIOS_ICONS) $(ELEMENTARY_XFCE)/debian/minios-icons

# Build package
build-package: copy-debian
	cd $(ELEMENTARY_XFCE)
	dpkg-checkbuilddeps
	dpkg-buildpackage -uc -us

# Main build target
build: build-package
	@echo "Build completed! Packages are available in $(BUILD_DIR)/"
	@ls -la $(BUILD_DIR)/*.deb $(BUILD_DIR)/*.tar.gz $(BUILD_DIR)/*.dsc 2>/dev/null || true

# Clean target
clean:
	@if [ -d $(BUILD_DIR) ]; then \
		rm -rf $(BUILD_DIR); \
	fi
	@echo "Build directory cleaned"

# Clean only temporary files, keep packages
clean-temp:
	@if [ -d $(ELEMENTARY_XFCE) ]; then \
		rm -rf $(ELEMENTARY_XFCE); \
	fi
	@rm -f $(BUILD_DIR)/elementary-xfce_*.debian.tar.xz
	@rm -f $(BUILD_DIR)/elementary-xfce_*.buildinfo
	@rm -f $(BUILD_DIR)/elementary-xfce_*.changes
	@echo "Temporary files cleaned, packages preserved"

# Help target
help:
	@echo "Available targets:"
	@echo "  all          - Build the package (default)"
	@echo "  build        - Build the package"
	@echo "  clean        - Clean all build artifacts including packages"
	@echo "  clean-temp   - Clean only temporary files, keep packages"
	@echo "  check-deps   - Check build dependencies"
	@echo "  extract-upstream - Download and extract the upstream release archive"
	@echo "  help         - Show this help message"

.PHONY: all build clean clean-temp check-deps extract-upstream copy-debian build-package help
