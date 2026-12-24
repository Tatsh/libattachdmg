{
  uses_user_defaults: true,
  project_type: 'c',
  project_name: 'libattachdmg',
  version: '0.0.1',
  security_policy_supported_versions: { '0.1.x': ':white_check_mark:' },
  description: 'Programmatically attach a DMG without a hdiutil subprocess.',
  // The Doxygen documentation is published to GitHub Pages, not Read the Docs.
  documentation_uri: 'https://tatsh.github.io/libattachdmg/',
  keywords: ['dmg', 'disk image', 'diskarbitration', 'diskimages', 'hdiutil', 'macos'],
  want_main: false,
  // The tests are C/cmocka, not the Python suite Wiswa would scaffold. tests.yml is
  // hand-maintained.
  want_tests: false,
  // WinGet publishing does not apply to a macOS-only project.
  want_winget: false,
  clang_format_args: 'include/*.h src/*.c tools/*.c tests/*.c tests/*.h',
  // Update LIBATTACHDMG_VERSION in the public header on release bumps.
  cz+: {
    commitizen+: {
      version_files+: ['include/libattachdmg.h'],
    },
  },
  // Only the tests use cmocka.
  vcpkg+: {
    // The field is hidden because std.manifestJsonEx writes an empty array across two lines.
    dependencies:: [],
    features: {
      tests: {
        dependencies: ['cmocka'],
        description: 'Build the mocked unit tests',
      },
    },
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
