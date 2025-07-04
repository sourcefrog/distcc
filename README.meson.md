# distcc Meson Build System

This document describes the migration from autotools to Meson build system for distcc.

## Quick Start

### Prerequisites

Install the required dependencies:

**Ubuntu/Debian:**
```bash
sudo apt install meson ninja-build libpopt-dev python3 python3-dev
```

**Fedora/CentOS:**
```bash
sudo dnf install meson ninja-build popt-devel python3 python3-devel
```

**macOS:**
```bash
brew install meson ninja popt python3
```

### Basic Build

```bash
# Configure
meson setup build

# Build
ninja -C build

# Test (optional)
meson test -C build

# Install
ninja -C build install
```

### Migration Helper Script

For easy migration from autotools, use the provided script:

```bash
./migrate_to_meson.sh
```

## Configuration Options

Meson provides flexible configuration options. You can set them during initial setup or reconfigure later:

### Core Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `pump_mode` | feature | auto | Enable pump mode (include server support) |
| `rfc2553` | boolean | false | Use RFC2553 functions (getaddrinfo, getnameinfo) |
| `avahi` | feature | auto | Enable Avahi/Zeroconf support |
| `profile` | boolean | false | Enable profiling support (gprof) |
| `werror` | boolean | true | Treat warnings as errors |
| `tests` | feature | auto | Build test programs |

### GUI Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `gnome` | boolean | false | Build GNOME-based monitor |
| `gtk` | boolean | false | Build GTK+-based monitor |

### Standard Meson Options

| Option | Default | Description |
|--------|---------|-------------|
| `prefix` | /usr/local | Installation prefix |
| `bindir` | bin | Binary directory |
| `sbindir` | sbin | System binary directory |
| `libdir` | lib | Library directory |
| `datadir` | share | Data directory |
| `mandir` | share/man | Manual page directory |
| `buildtype` | debug | Build type (debug, release, plain) |

## Usage Examples

### Basic Configuration

```bash
# Default configuration
meson setup build

# Release build with custom prefix
meson setup build --prefix=/opt/distcc --buildtype=release

# Enable all features
meson setup build -Dpump_mode=enabled -Dgtk=true -Davahi=enabled
```

### Reconfiguration

```bash
# Reconfigure existing build
meson configure build -Dpump_mode=enabled -Dgtk=true

# View current configuration
meson configure build

# View all available options
meson configure build --help
```

### Building and Testing

```bash
# Build everything
ninja -C build

# Build specific target
ninja -C build distcc

# Run tests
meson test -C build

# Run specific test
meson test -C build distcc-testsuite

# Verbose test output
meson test -C build --verbose
```

### Installation

```bash
# Install to configured prefix
ninja -C build install

# Install to custom DESTDIR (for packaging)
DESTDIR=/tmp/distcc-package ninja -C build install
```

## Build Targets

### Main Executables

- `distcc` - Main client program
- `distccd` - Daemon program
- `distccmon-text` - Text-based monitoring
- `lsdistcc` - List available servers

### Optional Executables

- `distccmon-gnome` - GNOME/GTK+ monitor (if enabled)
- `pump` - Pump mode wrapper script (if Python available)

### Test Programs

- `h_*` - Various test programs (if tests enabled)

## Dependencies

### Required

- **popt** (>= 1.7) - Command line option parsing
- **C compiler** - GCC or Clang
- **Standard C library**

### Optional

- **Python** (>= 3.1) - For pump mode and include server
- **Avahi** (>= 0.6) - For service discovery
- **GTK+** (>= 3.0) - For GUI monitor
- **GNOME libraries** - For GNOME integration

## Migration from Autotools

### Configuration Mapping

| Autotools | Meson | Notes |
|-----------|-------|-------|
| `--enable-pump-mode` | `-Dpump_mode=enabled` | Auto-detected by default |
| `--disable-pump-mode` | `-Dpump_mode=disabled` | Force disable |
| `--enable-rfc2553` | `-Drfc2553=true` | Enable RFC2553 functions |
| `--with-gnome` | `-Dgnome=true` | Build GNOME monitor |
| `--with-gtk` | `-Dgtk=true` | Build GTK+ monitor |
| `--enable-profile` | `-Dprofile=true` | Enable profiling |
| `--disable-Werror` | `-Dwerror=false` | Disable -Werror |
| `--prefix=/path` | `--prefix=/path` | Installation prefix |

### Build Command Mapping

| Autotools | Meson |
|-----------|-------|
| `./configure` | `meson setup build` |
| `make` | `ninja -C build` |
| `make check` | `meson test -C build` |
| `make install` | `ninja -C build install` |
| `make clean` | `ninja -C build -t clean` |
| `make distclean` | `rm -rf build` |

### Environment Variables

| Autotools | Meson | Notes |
|-----------|-------|-------|
| `CC=gcc` | `CC=gcc meson setup build` | Set before configure |
| `CFLAGS="-O2"` | `CFLAGS="-O2" meson setup build` | Set before configure |
| `PYTHON=/usr/bin/python3` | Auto-detected | Uses `python3` from PATH |

## Troubleshooting

### Common Issues

1. **Missing dependencies**
   ```bash
   # Check what's missing
   meson setup build
   # Install missing packages and reconfigure
   ```

2. **Python not found**
   ```bash
   # Ensure python3 is in PATH
   which python3
   # Or specify explicitly
   PYTHON=/usr/bin/python3 meson setup build
   ```

3. **pkg-config issues**
   ```bash
   # Check if pkg-config can find dependencies
   pkg-config --exists popt
   pkg-config --exists gtk+-3.0
   ```

4. **Permission errors during install**
   ```bash
   # Use sudo for system-wide installation
   sudo ninja -C build install
   # Or install to user directory
   meson setup build --prefix=$HOME/.local
   ```

### Debugging

```bash
# Verbose build output
ninja -C build -v

# Meson introspection
meson introspect build --targets
meson introspect build --dependencies

# Test debugging
meson test -C build --verbose --no-rebuild
```

## Performance Comparison

The Meson build system typically provides:

- **Faster configuration** - No shell script parsing
- **Faster builds** - Better dependency tracking
- **Better IDE integration** - Native IDE project files
- **Easier cross-compilation** - Built-in cross-compilation support
- **Modern syntax** - Python-like readable build files

## Contributing

When contributing to the project:

1. Test both build systems during the transition period
2. Update both `configure.ac` and `meson.build` for new features
3. Ensure all configuration options are available in both systems
4. Test on multiple platforms (Linux, macOS, *BSD)

## Future

The autotools build system will be maintained in parallel during the transition period. Once the Meson build system is stable and widely tested, the autotools system may be deprecated in a future release.

For questions or issues with the Meson build system, please report them to the distcc project issue tracker.