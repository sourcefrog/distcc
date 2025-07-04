# Test configuration for distcc

if not get_option('tests').enabled()
  subdir_done()
endif

# Python test files
test_files = [
  'comfychair.py',
  'testdistcc.py',
  'onetest.py',
]

# Install test files if Python is available
if python_prog.found()
  test_install_dir = get_option('libdir') / 'distcc' / 'test'

  foreach file : test_files
    if fs.exists(file)
      install_data(file, install_dir: test_install_dir)
    endif
  endforeach
endif

# Define test suite
if python_prog.found()
  # Main test suite
  test('distcc-testsuite',
    python_prog,
    args: [
      files('testdistcc.py'),
    ],
    env: {
      'DISTCC_TEST_SRCDIR': meson.current_source_dir(),
      'DISTCC_TEST_BUILDDIR': meson.current_build_dir(),
      'PATH': meson.current_build_dir() / '..' + ':' + run_command('sh', '-c', 'echo $PATH', check: false).stdout().strip(),
    },
    timeout: 300,
    suite: 'main',
  )

  # Individual test runner
  test('distcc-onetest',
    python_prog,
    args: [
      files('onetest.py'),
      'NoDetachDaemon_Case',
    ],
    env: {
      'DISTCC_TEST_SRCDIR': meson.current_source_dir(),
      'DISTCC_TEST_BUILDDIR': meson.current_build_dir(),
      'PATH': meson.current_build_dir() / '..' + ':' + run_command('sh', '-c', 'echo $PATH', check: false).stdout().strip(),
    },
    timeout: 60,
    suite: 'individual',
  )
endif
