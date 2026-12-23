{
  uses_user_defaults: true,
  project_type: 'c',
  project_name: 'libattachdmg',
  version: '0.0.1',
  security_policy_supported_versions: { '0.0.x': ':white_check_mark:' },
  description: 'Programmatically attach a DMG without a hdiutil subprocess.',
  keywords: ['dmg', 'disk image', 'diskarbitration', 'diskimages', 'hdiutil', 'macos'],
  want_main: false,
  // The tests are C/cmocka, not the Python suite wiswa would scaffold; tests.yml is maintained by
  // hand in this project.
  want_tests: false,
  // No WinGet publishing; this is a macOS-only project.
  want_winget: false,
  clang_format_args: 'include/*.h src/*.c tools/*.c tests/*.c tests/*.h',
  // Keep LIBATTACHDMG_VERSION in the public header in sync on release bumps.
  cz+: {
    commitizen+: {
      version_files+: ['include/libattachdmg.h'],
    },
  },
  vcpkg+: {
    dependencies+: ['cmocka'],
  },
  vscode+: {
    c_cpp+: {
      configurations: [
        {
          cStandard: 'gnu17',
          compilerPath: '/usr/bin/clang',
          cppStandard: 'gnu++17',
          includePath: [
            '${workspaceFolder}/include/**',
            '${workspaceFolder}/src/**',
            '${workspaceFolder}/tools/**',
          ],
          name: 'Mac',
        },
      ],
    },
  },
}
+ { static_analysis_paths: ['src', 'tests'] }
