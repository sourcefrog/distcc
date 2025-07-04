# Include server Python module

if not python_prog.found()
  subdir_done()
endif

# Python include server files
include_server_files = [
  'basics.py',
  'cache_basics.py',
  'compiler_defaults.py',
  'compress_files.py',
  'include_analyzer.py',
  'include_analyzer_memoizing_node.py',
  'include_server.py',
  'macro_eval.py',
  'mirror_path.py',
  'parse_command.py',
  'parse_file.py',
  'run.py',
  'statistics.py',
]

# Install Python files
python_install_dir = get_option('libdir') / 'python' / 'include_server'

foreach file : include_server_files
  if fs.exists(file)
    install_data(file, install_dir: python_install_dir)
  endif
endforeach

# C extension module for include server
c_extension_sources = files(
  'c_extensions/distcc_pump_c_extensions_module.c',
)

if fs.exists('c_extensions/distcc_pump_c_extensions_module.c')
  python_dep = dependency('python3-dev', required: false)
  if not python_dep.found()
    python_dep = dependency('python3-embed', required: false)
  endif

  if python_dep.found()
    python_ext = shared_library('distcc_pump_c_extensions',
      sources: c_extension_sources,
      dependencies: python_dep,
      include_directories: include_directories('..'),
      name_prefix: '',
      install: true,
      install_dir: python_install_dir,
    )
  endif
endif

# Test files
test_files = [
  'basics_test.py',
  'c_extensions_test.py',
  'include_analyzer_memoizing_node_test.py',
  'include_analyzer_test.py',
  'include_server_test.py',
  'macro_eval_test.py',
  'mirror_path_test.py',
  'parse_command_test.py',
  'parse_file_test.py',
]

if get_option('tests').enabled()
  foreach file : test_files
    if fs.exists(file)
      install_data(file, install_dir: python_install_dir)
    endif
  endforeach

  # Install test data directory
  if fs.exists('test_data')
    install_subdir('test_data', install_dir: python_install_dir)
  endif
endif
