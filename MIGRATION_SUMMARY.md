# distcc Meson Build System Migration Summary

## Overview

This document summarizes the migration of the distcc project from autotools (autoconf + make) to Meson + ninja build system. The migration provides modern build tooling with faster configuration and compilation, better cross-compilation support, and improved IDE integration.

## Current Status: WORK IN PROGRESS

The migration has made significant progress but is not yet complete. The configuration phase works correctly, but there are several compilation issues that need to be resolved.

### What's Working ✅

1. **Meson Configuration**: Basic project setup and configuration detection
2. **Dependency Detection**: popt, Python 3, Avahi, resolv library detection
3. **Feature Detection**: Header files, functions, and system capabilities
4. **Configuration Generation**: config.h generation with proper variable substitution
5. **Build Target Definition**: All main executables and libraries defined
6. **Option System**: Command-line configuration options working
7. **Cross-platform Support**: Linux, socklen_t detection, Android support detection

### What Needs Work ❌

1. **Include Path Issues**: config.h not being found by source files
2. **Compiler Warnings**: Several -Werror failures that need fixes
3. **Type Conflicts**: Conflicting type definitions (in_port_t, in_addr_t)
4. **Function Declaration Issues**: Missing includes, conflicting declarations
5. **Legacy Code Issues**: va_copy macro problems, fallthrough warnings

## Files Created/Modified

### New Files
- `meson.build` - Main project build file
- `meson_options.txt` - Configuration options
- `include_server/meson.build` - Python include server build
- `test/meson.build` - Test configuration
- `migrate_to_meson.sh` - Migration helper script
- `configure.meson` - Autotools compatibility wrapper
- `README.meson.md` - Migration documentation

### Modified Files
- `src/config.h.in` - Updated to use Meson's @variable@ syntax

## Configuration Options Mapping

| Autotools Option | Meson Option | Description |
|------------------|--------------|-------------|
| `--enable-pump-mode` | `-Dpump_mode=enabled` | Enable pump mode |
| `--disable-pump-mode` | `-Dpump_mode=disabled` | Disable pump mode |
| `--enable-rfc2553` | `-Drfc2553=true` | Enable RFC2553 functions |
| `--with-gnome` | `-Dgnome=true` | Build GNOME monitor |
| `--with-gtk` | `-Dgtk=true` | Build GTK+ monitor |
| `--enable-profile` | `-Dprofile=true` | Enable profiling |
| `--disable-Werror` | `-Dtreat_warnings_as_errors=false` | Disable -Werror |

## Build Commands Comparison

| Autotools | Meson |
|-----------|-------|
| `./configure` | `meson setup build` |
| `make` | `ninja -C build` |
| `make check` | `meson test -C build` |
| `make install` | `ninja -C build install` |
| `make clean` | `ninja -C build -t clean` |
| `make distclean` | `rm -rf build` |

## Dependencies

### Required
- **Meson** >= 0.56.0 (but uses some 0.58+ features)
- **Ninja** build tool
- **popt** >= 1.7 (command line parsing)
- **C compiler** (GCC/Clang)

### Optional
- **Python** >= 3.1 (for pump mode and tests)
- **Avahi** >= 0.6 (for Zeroconf support)
- **GTK+** 3.0 (for GUI monitor)
- **GNOME** libraries (for GNOME integration)

## Major Changes from Autotools

1. **Build Files**: Replaced configure.ac/Makefile.in with meson.build files
2. **Configuration**: Uses Meson's configuration_data() instead of AC_DEFINE
3. **Dependency Detection**: Uses Meson's dependency() and find_library()
4. **Feature Detection**: Uses cc.has_function(), cc.has_header(), etc.
5. **Installation**: Uses install_dir parameters instead of make install rules

## Known Issues to Fix

### 1. Include Path Problems
- config.h generated in build directory but not found by source files
- Need to ensure build directory is in include path

### 2. Compiler Warning Fixes Needed
- `src/snprintf.c`: va_copy macro issues, implicit fallthrough warnings
- `src/trace.c`: va_copy macro issues
- `src/tempfile.c`: mkdtemp redefinition, prefix macro conflict
- `src/util.c`: empty initializer braces warning

### 3. Type Definition Conflicts
- in_port_t and in_addr_t type conflicts between system headers and types.h
- Need conditional typedef based on HAVE_IN_PORT_T and HAVE_IN_ADDR_T

### 4. Missing Variable Definitions
- PACKAGE_VERSION, NATIVE_COMPILER_TRIPLE not being found by some source files
- Need to verify config.h inclusion

## Testing Strategy

1. **Basic Build Test**: `meson setup build && ninja -C build`
2. **Configuration Test**: Test various option combinations
3. **Functionality Test**: Verify built binaries work correctly
4. **Cross-platform Test**: Test on different Linux distributions
5. **Compatibility Test**: Compare output with autotools build

## Next Steps

1. **Fix Include Paths**: Ensure config.h is found by all source files
2. **Resolve Compiler Warnings**: Fix all -Werror failures
3. **Type Conflict Resolution**: Fix conflicting type definitions
4. **Test Integration**: Ensure test suite works with Meson
5. **Documentation Update**: Update main README with Meson instructions
6. **CI Integration**: Update build systems to use Meson

## Benefits After Migration

- **Faster Builds**: Ninja's parallel execution and dependency tracking
- **Better IDE Support**: Native IDE project file generation
- **Easier Cross-compilation**: Built-in cross-compilation support
- **Modern Syntax**: Python-like readable build files
- **Better Error Messages**: Clearer configuration and build errors
- **Incremental Builds**: More efficient rebuilding

## Backward Compatibility

During the transition period:
- Autotools build system remains functional
- `configure.meson` script provides autotools-like interface
- Migration script (`migrate_to_meson.sh`) helps with transition
- Both build systems will be maintained until Meson is stable

## Usage Examples

```bash
# Basic setup
meson setup build

# With options
meson setup build -Dpump_mode=enabled -Dgtk=true -Dprefix=/usr

# Build
ninja -C build

# Test
meson test -C build

# Install
ninja -C build install

# Reconfigure
meson configure build -Drfc2553=true
```

## Migration Timeline

- **Phase 1**: Basic Meson setup (COMPLETED)
- **Phase 2**: Fix compilation issues (IN PROGRESS)
- **Phase 3**: Test suite integration
- **Phase 4**: Documentation and packaging updates
- **Phase 5**: CI/CD integration
- **Phase 6**: Deprecate autotools (future)

## Getting Help

For issues with the Meson build system:
1. Check this migration summary
2. Read `README.meson.md` for detailed instructions
3. Use the migration helper script: `./migrate_to_meson.sh`
4. Report issues to the distcc project tracker

---

*This migration is part of modernizing the distcc build infrastructure. The goal is to provide a faster, more maintainable build system while preserving all existing functionality.*