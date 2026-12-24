<!-- markdownlint-configure-file {"MD024": { "siblings_only": true } } -->

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.1/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [unreleased]

## [0.1.0] - 2026-12-24

### Added

- Manual pages for the library and both tools (`libattachdmg.h`, `attach-dmg`, and `detach-dmg`),
  installed under standard `man1` and `man3` directories.
- CMake package configuration installed to `share/libattachdmg`. `find_package(libattachdmg CONFIG)`
  provides the `libattachdmg::attachdmg` target, which links the required macOS frameworks.

### Changed

- The vcpkg manifest lists `cmocka` only in a `tests` feature. Building the library requires no
  dependencies.
- The vcpkg manifest documentation URL is now <https://tatsh.github.io/libattachdmg/>.

- Renamed the project from `libtether` to `libattachdmg`. The library is now `libattachdmg.a`, and
  the header is now `libattachdmg.h`.
- Renamed the C API. Compatibility aliases are not provided.
  - `teth_attach()` is now `attach_dmg()`.
  - `teth_detach()` is now `detach_dmg()`.
  - `teth_print_attach_results()` is now `dmg_print_attach_results()`.
  - `teth_attach_options` is now `dmg_attach_options`.
  - `LIBTETHER_VERSION` is now `LIBATTACHDMG_VERSION`.

## [0.0.1] - 2026-06-03

### Added

- `libtether`, a C library that attaches and detaches macOS disk images, replicating
  `hdiutil attach` and `hdiutil detach` via the private DiskImages framework and DiskArbitration.
- `attach-dmg` and `detach-dmg` command-line tools, built with `-DBUILD_TOOLS=ON`.

[unreleased]: https://github.com/Tatsh/libattachdmg/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Tatsh/libattachdmg/compare/v0.0.1...v0.1.0
[0.0.1]: https://github.com/Tatsh/libattachdmg/releases/tag/v0.0.1
