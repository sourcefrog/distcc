#!/bin/bash

# Migration script from autotools to Meson for distcc
# This script helps transition from the autotools build system to Meson

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "=== distcc: Migrating from autotools to Meson ==="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_step() {
    echo -e "${GREEN}[STEP]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Meson is available
if ! command -v meson &> /dev/null; then
    print_error "Meson is not installed. Please install it first:"
    echo "  Ubuntu/Debian: sudo apt install meson"
    echo "  Fedora/CentOS: sudo dnf install meson"
    echo "  macOS: brew install meson"
    exit 1
fi

# Check if ninja is available
if ! command -v ninja &> /dev/null; then
    print_error "Ninja is not installed. Please install it first:"
    echo "  Ubuntu/Debian: sudo apt install ninja-build"
    echo "  Fedora/CentOS: sudo dnf install ninja-build"
    echo "  macOS: brew install ninja"
    exit 1
fi

print_step "Checking dependencies..."

# Check for required dependencies
missing_deps=()

# Check for popt
if ! pkg-config --exists popt; then
    missing_deps+=("libpopt-dev")
fi

# Check for Python 3
if ! command -v python3 &> /dev/null; then
    missing_deps+=("python3")
fi

if [[ ${#missing_deps[@]} -gt 0 ]]; then
    print_warning "Missing dependencies: ${missing_deps[*]}"
    echo "Please install them:"
    echo "  Ubuntu/Debian: sudo apt install ${missing_deps[*]}"
    echo "  Fedora/CentOS: sudo dnf install ${missing_deps[*]// /}"
    echo ""
    echo "Continuing anyway..."
fi

# Clean up old build artifacts
print_step "Cleaning up old autotools build artifacts..."
make distclean 2>/dev/null || true
rm -rf autom4te.cache config.log config.status
find . -name "*.o" -delete 2>/dev/null || true
find . -name "*.d" -delete 2>/dev/null || true

# Create build directory
BUILD_DIR="build"
print_step "Creating build directory: $BUILD_DIR"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Configure with Meson
print_step "Configuring with Meson..."
meson_args=(
    "$BUILD_DIR"
    "--prefix=/usr/local"
    "--buildtype=release"
)

# Add common options
echo "Available configuration options:"
echo "  -Dpump_mode=enabled|disabled|auto  - Enable pump mode (default: auto)"
echo "  -Drfc2553=true|false               - Enable RFC2553 functions (default: false)"
echo "  -Dgnome=true|false                 - Build GNOME monitor (default: false)"
echo "  -Dgtk=true|false                   - Build GTK monitor (default: false)"
echo "  -Davahi=enabled|disabled|auto      - Enable Avahi support (default: auto)"
echo "  -Dprofile=true|false               - Enable profiling (default: false)"
echo "  -Dwerror=true|false                - Treat warnings as errors (default: true)"
echo "  -Dtests=enabled|disabled|auto      - Build tests (default: auto)"
echo ""

# Check for optional dependencies and suggest options
if pkg-config --exists gtk+-3.0; then
    print_step "GTK+3 found, you can enable GTK monitor with: -Dgtk=true"
fi

if pkg-config --exists avahi-client; then
    print_step "Avahi found, it will be enabled automatically"
fi

if command -v python3 &> /dev/null; then
    python_version=$(python3 -c "import sys; print('.'.join(map(str, sys.version_info[:2])))")
    if python3 -c "import sys; sys.exit(0 if sys.version_info >= (3, 1) else 1)" 2>/dev/null; then
        print_step "Python $python_version found, pump mode will be enabled"
    else
        print_warning "Python $python_version found, but pump mode requires Python >= 3.1"
    fi
fi

echo ""
echo "Running: meson ${meson_args[*]}"
meson "${meson_args[@]}"

print_step "Building with Ninja..."
ninja -C "$BUILD_DIR"

print_step "Running basic tests..."
if meson test -C "$BUILD_DIR" --no-rebuild --quiet; then
    print_step "Tests passed!"
else
    print_warning "Some tests failed, but build completed successfully"
fi

print_step "Migration completed successfully!"
echo ""
echo "=== Build System Comparison ==="
echo ""
echo "Old autotools workflow:"
echo "  ./configure [options]"
echo "  make"
echo "  make check"
echo "  make install"
echo ""
echo "New Meson workflow:"
echo "  meson setup build [options]"
echo "  ninja -C build"
echo "  meson test -C build"
echo "  ninja -C build install"
echo ""
echo "=== Next Steps ==="
echo "1. Test the build: ninja -C $BUILD_DIR"
echo "2. Run tests: meson test -C $BUILD_DIR"
echo "3. Install: ninja -C $BUILD_DIR install"
echo "4. Reconfigure: meson configure $BUILD_DIR [options]"
echo ""
echo "=== Configuration Options ==="
echo "To reconfigure with different options:"
echo "  meson configure $BUILD_DIR -Dpump_mode=enabled -Dgtk=true"
echo ""
echo "To see all available options:"
echo "  meson configure $BUILD_DIR"
echo ""
print_step "Build directory: $BUILD_DIR"
print_step "Executables built:"
find "$BUILD_DIR" -name "distcc*" -type f -executable | sort
