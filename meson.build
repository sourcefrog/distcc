project('distcc', 'c',
  version: '3.4',
  license: 'GPL-2.0-or-later',
  default_options: [
    'warning_level=3',
    'c_std=gnu99',
  ],
  meson_version: '>=0.56.0'
)

cc = meson.get_compiler('c')
fs = import('fs')
host_system = host_machine.system()

# Project info
package_name = meson.project_name()
package_version = meson.project_version()
package_tarname = package_name

# Install directories
bindir = get_option('bindir')
sbindir = get_option('sbindir')
libdir = get_option('libdir')
sysconfdir = get_option('sysconfdir')
datarootdir = get_option('datadir')
mandir = get_option('mandir')
icondir = datarootdir / 'pixmaps'
desktopdir = datarootdir / 'applications'

# Configuration
conf_data = configuration_data()
conf_data.set('PACKAGE_NAME', package_name)
conf_data.set('PACKAGE_VERSION', package_version)
conf_data.set('PACKAGE_TARNAME', package_tarname)
conf_data.set('LIBDIR', get_option('prefix') / libdir)
conf_data.set('SYSCONFDIR', get_option('prefix') / sysconfdir)
conf_data.set('ICONDIR', get_option('prefix') / icondir)
conf_data.set('prefix', get_option('prefix'))

# Additional required configuration variables
conf_data.set('PACKAGE_BUGREPORT', 'https://github.com/distcc/distcc')
conf_data.set('GNU_HOST', host_machine.system() + '-' + host_machine.cpu_family())
conf_data.set('NATIVE_COMPILER_TRIPLE', host_machine.system() + '-' + host_machine.cpu_family())
conf_data.set('DISTCC_DEFAULT_PORT', 3632)

# System checks
if host_system == 'linux'
  conf_data.set('HAVE_LINUX', 1)
endif

# Check for socklen_t
socklen_t_check = '''
#include <sys/types.h>
#include <sys/socket.h>
int main() {
  socklen_t len;
  return 0;
}
'''

if cc.compiles(socklen_t_check, name: 'socklen_t')
  conf_data.set('HAVE_SOCKLEN_T', 1)
else
  # Find socklen_t equivalent
  socklen_equiv = ''
  foreach t : ['int', 'size_t', 'unsigned long', 'unsigned int']
    test_code = '''
#include <sys/types.h>
#include <sys/socket.h>
int getpeername(int, struct sockaddr *, @0@ *);
int main() {
  @0@ len;
  getpeername(0, 0, &len);
  return 0;
}
'''.format(t)

    if cc.compiles(test_code, name: 'socklen_t equivalent ' + t)
      socklen_equiv = t
      break
    endif
  endforeach

  if socklen_equiv != ''
    conf_data.set('socklen_t', socklen_equiv)
  else
    error('Cannot find a type to use in place of socklen_t')
  endif
endif

# Check for Android
android_check = '''
#ifdef __BIONIC__
int ok;
#else
#error "Not Android"
#endif
'''

if cc.compiles(android_check, name: 'Android check')
  add_project_link_arguments(['-llog', '-pie'], language: 'c')
endif

# Header checks
headers = [
  'unistd.h',
  'sys/types.h',
  'sys/sendfile.h',
  'ctype.h',
  'sys/resource.h',
  'sys/socket.h',
  'sys/select.h',
  'netinet/in.h',
  'arpa/nameser.h',
  'resolv.h',
  'float.h',
  'mcheck.h',
  'alloca.h',
  'sys/mman.h',
  'sys/loadavg.h',
  'elf.h',
  'fnmatch.h',
]

foreach h : headers
  if cc.has_header(h)
    conf_data.set('HAVE_' + h.underscorify().to_upper(), 1)
  endif
endforeach

# Function checks
functions = [
  'sendfile',
  'getaddrinfo',
  'getnameinfo',
  'inet_aton',
  'strlcpy',
  'strlcat',
  'setenv',
  'unsetenv',
  'getloadavg',
  'snprintf',
  'vsnprintf',
  'vasprintf',
  'strsep',
  'mmap',
  'munmap',
  'getpagesize',
  'sysconf',
  'uname',
  'gethostname',
  'getdomainname',
  'wait4',
  'waitpid',
  'getcwd',
  'strerror',
  'strsignal',
  'flock',
  'lockf',
  'hstrerror',
  'inet_ntop',
  'inet_pton',
  'gai_strerror',
  'getrlimit',
  'setrlimit',
  'getrusage',
  'times',
  'setgroups',
  'initgroups',
  'getgroups',
  'setuid',
  'seteuid',
  'setreuid',
  'setresuid',
  'getuid',
  'geteuid',
  'getresuid',
  'setgid',
  'setegid',
  'setregid',
  'setresgid',
  'getgid',
  'getegid',
  'getresgid',
]

foreach f : functions
  if cc.has_function(f)
    conf_data.set('HAVE_' + f.to_upper(), 1)
  endif
endforeach

# Check for asprintf function specifically
if cc.has_function('asprintf', prefix: '#define _GNU_SOURCE\n#include <stdio.h>')
  conf_data.set('HAVE_ASPRINTF', 1)
endif

# Check for type availability
if cc.has_type('in_port_t', prefix: '#include <netinet/in.h>')
  conf_data.set('HAVE_IN_PORT_T', 1)
endif

if cc.has_type('in_addr_t', prefix: '#include <netinet/in.h>')
  conf_data.set('HAVE_IN_ADDR_T', 1)
endif

# Library dependencies
resolv_dep = cc.find_library('resolv', required: false)
if resolv_dep.found()
  conf_data.set('HAVE_LIBRESOLV', 1)
else
  # Create empty dependency for compatibility
  resolv_dep = declare_dependency()
endif

# Required: popt
popt_dep = dependency('popt', version: '>=1.7', required: false)
if not popt_dep.found()
  # Try to find popt in system paths
  popt_lib = cc.find_library('popt', required: false)
  popt_header = cc.has_header('popt.h')

  if popt_lib.found() and popt_header
    popt_dep = declare_dependency(
      dependencies: popt_lib,
      compile_args: []
    )
  else
    error('popt library not found. Please install libpopt-dev (Debian/Ubuntu) or popt-devel (RedHat/Fedora)')
  endif
endif

# Optional: Python for pump mode and tests
python_prog = find_program('python3', required: get_option('pump_mode'))
python_dep = dependency('python3', required: false)
if python_prog.found()
  python_version = run_command(python_prog, '-c', 'import sys; print(".".join(map(str, sys.version_info[:2])))', check: true).stdout().strip()
  if python_version.version_compare('>=3.1')
    conf_data.set('HAVE_PYTHON', 1)
    conf_data.set('PYTHON', python_prog.full_path())
  else
    if get_option('pump_mode').enabled()
      error('Python >= 3.1 required for pump mode')
    endif
    conf_data.set('PYTHON', '/usr/bin/python3')
  endif
else
  conf_data.set('PYTHON', '/usr/bin/python3')
endif

# Optional: Avahi
avahi_dep = dependency('avahi-client', version: '>=0.6', required: get_option('avahi'))
if avahi_dep.found()
  conf_data.set('HAVE_AVAHI', 1)
else
  # Create empty dependency for compatibility
  avahi_dep = declare_dependency()
endif

# Optional: GTK/GNOME
gtk_deps = []
gnome_build = false
if get_option('gnome') or get_option('gtk')
  if get_option('gnome')
    gtk_deps = [
      dependency('gtk+-3.0', required: false),
      dependency('libgnome-3.0', required: false),
      dependency('libgnomeui-3.0', required: false),
      dependency('pango', required: false),
    ]
    # Check if all GNOME dependencies are found
    all_found = true
    foreach dep : gtk_deps
      if not dep.found()
        all_found = false
        break
      endif
    endforeach
    if all_found
      conf_data.set('WITH_GNOME', 1)
      gnome_build = true
    else
      warning('GNOME dependencies not found, disabling GNOME support')
      gtk_deps = []
    endif
  else
    gtk_dep = dependency('gtk+-3.0', required: false)
    if gtk_dep.found()
      gtk_deps = [gtk_dep]
      conf_data.set('WITH_GTK', 1)
      gnome_build = true
    else
      warning('GTK+ not found, disabling GTK support')
      gtk_deps = []
    endif
  endif
endif

# Optional features
if get_option('rfc2553')
  conf_data.set('ENABLE_RFC2553', 1)
endif

if get_option('profile')
  add_project_arguments(['-pg', '-g'], language: 'c')
  add_project_link_arguments(['-pg'], language: 'c')
endif

# Add GNU extensions for asprintf and other functions
add_project_arguments(['-D_GNU_SOURCE'], language: 'c')

# Compiler flags (use built-in warning level instead of manual flags)
if get_option('treat_warnings_as_errors')
  add_project_arguments('-Werror', language: 'c')
endif

# Additional warning flags not covered by warning_level
additional_warning_flags = [
  '-Wshadow',
  '-Wpointer-arith',
  '-Wcast-align',
  '-Wwrite-strings',
  '-Waggregate-return',
  '-Wstrict-prototypes',
  '-Wmissing-prototypes',
  '-Wnested-externs',
  '-Wmissing-declarations',
  '-Wuninitialized',
  '-Wno-tautological-compare',
]

foreach flag : additional_warning_flags
  if cc.has_argument(flag)
    add_project_arguments(flag, language: 'c')
  endif
endforeach

# Include directories
inc_dirs = include_directories('src', 'lzo', '.')

# Generate config.h
configure_file(
  input: 'src/config.h.in',
  output: 'config.h',
  configuration: conf_data,
  install: false,
)

# Common source files
common_sources = files(
  'src/arg.c',
  'src/argutil.c',
  'src/cleanup.c',
  'src/compress.c',
  'src/trace.c',
  'src/util.c',
  'src/io.c',
  'src/exec.c',
  'src/stats.c',
  'src/snprintf.c',
  'src/timeval.c',
  'src/tempfile.c',
  'src/hosts.c',
  'src/filename.c',
  'src/lock.c',
  'src/emaillog.c',
  'src/loadfile.c',
  'src/pump.c',
  'src/timefile.c',
  'src/where.c',
  'src/stringmap.c',
  'src/state.c',
  'src/safeguard.c',
  'src/implicit.c',
  'src/netutil.c',
  'src/sendfile.c',
  'src/setuid.c',
  'src/zeroconf.c',
  'src/auth_common.c',
)

# LZO source
lzo_sources = files(
  'lzo/minilzo.c',
)

# Authentication sources
auth_distcc_sources = files(
  'src/auth_distcc.c',
)

auth_distccd_sources = files(
  'src/auth_distccd.c',
)

# distcc executable
distcc_sources = files(
  'src/distcc.c',
  'src/backoff.c',
  'src/climasq.c',
  'src/clinet.c',
  'src/clirpc.c',
  'src/compile.c',
  'src/cpp.c',
  'src/dotd.c',
  'src/help.c',
  'src/implicit.c',
  'src/include_server_if.c',
  'src/remote.c',
  'src/ssh.c',
  'src/strip.c',
)

distcc = executable('distcc',
  sources: [distcc_sources, common_sources, lzo_sources, auth_distcc_sources],
  dependencies: [popt_dep, resolv_dep, avahi_dep],
  include_directories: inc_dirs,
  install: true,
  install_dir: bindir,
)

# distccd executable
distccd_sources = files(
  'src/access.c',
  'src/daemon.c',
  'src/dopt.c',
  'src/dparent.c',
  'src/dsignal.c',
  'src/ncpus.c',
  'src/prefork.c',
  'src/serve.c',
  'src/srvnet.c',
  'src/srvrpc.c',
  'src/rslave.c',
  'src/traceenv.c',
  'src/fix_debug_info.c',
  'src/bulk.c',
  'src/zeroconf-reg.c',
)

distccd = executable('distccd',
  sources: [distccd_sources, common_sources, lzo_sources, auth_distccd_sources],
  dependencies: [popt_dep, resolv_dep, avahi_dep],
  include_directories: inc_dirs,
  install: true,
  install_dir: sbindir,
)

# distccmon-text executable
distccmon_text_sources = files(
  'src/mon-text.c',
  'src/mon.c',
  'src/clinet.c',
  'src/netutil.c',
  'src/rslave.c',
)

distccmon_text = executable('distccmon-text',
  sources: [distccmon_text_sources, common_sources],
  dependencies: [popt_dep, resolv_dep],
  include_directories: inc_dirs,
  install: true,
  install_dir: bindir,
)

# lsdistcc executable
lsdistcc_sources = files(
  'src/lsdistcc.c',
  'src/clinet.c',
  'src/netutil.c',
  'src/rslave.c',
)

lsdistcc = executable('lsdistcc',
  sources: [lsdistcc_sources, common_sources],
  dependencies: [popt_dep, resolv_dep],
  include_directories: inc_dirs,
  install: true,
  install_dir: bindir,
)

# Optional: distccmon-gnome executable
if gnome_build
  distccmon_gnome_sources = files(
    'src/mon-gnome.c',
    'src/mon.c',
    'src/history.c',
    'src/renderer.c',
    'src/clinet.c',
    'src/netutil.c',
    'src/rslave.c',
  )

  distccmon_gnome = executable('distccmon-gnome',
    sources: [distccmon_gnome_sources, common_sources],
    dependencies: [popt_dep, resolv_dep] + gtk_deps,
    include_directories: inc_dirs,
    install: true,
    install_dir: bindir,
  )
endif

# Test executables
test_programs = [
  ['h_argvtostr', files('src/h_argvtostr.c')],
  ['h_compile', files('src/h_compile.c', 'src/compile.c', 'src/backoff.c', 'src/remote.c', 'src/clinet.c', 'src/clirpc.c', 'src/include_server_if.c', 'src/state.c', 'src/where.c', 'src/ssh.c', 'src/strip.c', 'src/cpp.c')],
  ['h_dotd', files('src/h_dotd.c')],
  ['h_exten', files('src/h_exten.c')],
  ['h_getline', files('src/h_getline.c')],
  ['h_hosts', files('src/h_hosts.c')],
  ['h_issource', files('src/h_issource.c')],
  ['h_parsemask', files('src/h_parsemask.c', 'src/access.c')],
  ['h_sa2str', files('src/h_sa2str.c', 'src/srvnet.c', 'src/access.c')],
  ['h_scanargs', files('src/h_scanargs.c')],
  ['h_strip', files('src/h_strip.c', 'src/strip.c')],
]

foreach prog_info : test_programs
  executable(prog_info[0],
    sources: [prog_info[1], common_sources, lzo_sources, auth_distcc_sources],
    dependencies: [popt_dep, resolv_dep, avahi_dep],
    include_directories: inc_dirs,
    install: false,
    build_by_default: get_option('tests').enabled(),
  )
endforeach

# Python pump script
if python_prog.found()
  pump_config = configuration_data()
  pump_config.set('PYTHON', python_prog.full_path())
  pump_config.set('exec_prefix', get_option('prefix'))
  pump_config.set('srcdir', meson.current_source_dir())
  pump_config.set('sysconfdir', get_option('prefix') / get_option('sysconfdir'))

  pump_script = configure_file(
    input: 'pump.in',
    output: 'pump',
    configuration: pump_config,
    install: true,
    install_dir: bindir,
    install_mode: 'rwxr-xr-x',
  )
endif

# update-distcc-symlinks script
update_script = configure_file(
  input: 'update-distcc-symlinks.py',
  output: 'update-distcc-symlinks',
  configuration: conf_data,
  install: true,
  install_dir: bindir,
  install_mode: 'rwxr-xr-x',
)

# Man pages
man_pages = [
  'man/distcc.1',
  'man/distccd.1',
  'man/distccmon-text.1',
  'man/lsdistcc.1',
  'man/pump.1',
  'man/include_server.1',
]

foreach man : man_pages
  if fs.exists(man)
    install_man(man)
  endif
endforeach

# Documentation
doc_files = [
  'README.md',
  'AUTHORS',
  'COPYING',
  'NEWS',
  'TODO',
  'README.pump',
  'README.packaging',
]

foreach doc : doc_files
  if fs.exists(doc)
    install_data(doc, install_dir: datarootdir / 'doc' / package_name)
  endif
endforeach

# GNOME/GTK desktop integration
if gnome_build and fs.exists('gnome/distccmon-gnome.desktop')
  install_data('gnome/distccmon-gnome.desktop', install_dir: desktopdir)
endif

if gnome_build and fs.exists('gnome/distccmon-gnome.png')
  install_data('gnome/distccmon-gnome.png', install_dir: icondir)
endif

# Include server (Python)
if python_prog.found() and get_option('pump_mode').allowed()
  subdir('include_server')
endif

# Tests
if get_option('tests').enabled()
  subdir('test')
endif

# Summary
summary({
  'Python': python_prog.found(),
  'Pump mode': get_option('pump_mode').allowed() and python_prog.found(),
  'Avahi': avahi_dep.found(),
  'GTK/GNOME': gnome_build,
  'RFC2553': get_option('rfc2553'),
  'Profile': get_option('profile'),
  'Werror': get_option('treat_warnings_as_errors'),
  'Tests': get_option('tests'),
}, section: 'Configuration')
