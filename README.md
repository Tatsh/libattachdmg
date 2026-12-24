# libattachdmg, native equivalents of `hdiutil attach` and `hdiutil detach`

<!-- WISWA-GENERATED-README:START -->

[![C](https://img.shields.io/badge/C-00599C?logo=c)](<https://en.wikipedia.org/wiki/C_(programming_language)>)
[![GitHub tag (with filter)](https://img.shields.io/github/v/tag/Tatsh/libattachdmg)](https://github.com/Tatsh/libattachdmg/tags)
[![License](https://img.shields.io/github/license/Tatsh/libattachdmg)](https://github.com/Tatsh/libattachdmg/blob/master/LICENSE.txt)
[![GitHub commits since latest release (by SemVer including pre-releases)](https://img.shields.io/github/commits-since/Tatsh/libattachdmg/v0.1.0/master)](https://github.com/Tatsh/libattachdmg/compare/v0.1.0...master)
[![CodeQL](https://github.com/Tatsh/libattachdmg/actions/workflows/codeql.yml/badge.svg)](https://github.com/Tatsh/libattachdmg/actions/workflows/codeql.yml)
[![Dependabot](https://img.shields.io/badge/Dependabot-enabled-blue?logo=dependabot)](https://github.com/dependabot)
[![GitHub Pages](https://github.com/Tatsh/libattachdmg/actions/workflows/pages.yml/badge.svg)](https://tatsh.github.io/libattachdmg/)
[![Stargazers](https://img.shields.io/github/stars/Tatsh/libattachdmg?logo=github&style=flat)](https://github.com/Tatsh/libattachdmg/stargazers)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/Tatsh/libattachdmg/master.svg)](https://results.pre-commit.ci/latest/github/Tatsh/libattachdmg/master)
[![CMake](https://img.shields.io/badge/CMake-6E6E6E?logo=cmake)](https://cmake.org/)
[![Prettier](https://img.shields.io/badge/Prettier-black?logo=prettier)](https://prettier.io/)

[![@Tatsh](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fpublic.api.bsky.app%2Fxrpc%2Fapp.bsky.actor.getProfile%2F%3Factor=did%3Aplc%3Auq42idtvuccnmtl57nsucz72&query=%24.followersCount&label=Follow+%40Tatsh&logo=bluesky&style=social)](https://bsky.app/profile/Tatsh.bsky.social)
[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Tatsh-black?logo=buymeacoffee)](https://buymeacoffee.com/Tatsh)
[![Libera.Chat](https://img.shields.io/badge/Libera.Chat-Tatsh-black?logo=liberadotchat)](irc://irc.libera.chat/Tatsh)
[![Mastodon Follow](https://img.shields.io/mastodon/follow/109370961877277568?domain=hostux.social&style=social)](https://hostux.social/@Tatsh)
[![Patreon](https://img.shields.io/badge/Patreon-Tatsh2-F96854?logo=patreon)](https://www.patreon.com/Tatsh2)

<!-- WISWA-GENERATED-README:STOP -->

`libattachdmg` is a small C library with two CLIs, `attach-dmg` and `detach-dmg`. They mount and
unmount disk images the same way `hdiutil` does, by calling the same macOS APIs.

> Attach mounts the image as a `/dev/diskN` device. Detach unmounts and releases the device. The
> library does not create images or manipulate formats.
>
> **macOS only.** The library depends on `DiskArbitration.framework`, `CoreFoundation`, `IOKit`, and
> the private `DiskImages.framework`. The CMake build hard-fails on non-Apple platforms.

## How it works (and why)

Attaching a `.dmg` is not a DiskArbitration operation. DiskArbitration only mounts, unmounts, and
ejects devices that already exist. The private `DiskImages.framework` creates the `/dev/diskN`
backing device from an image file.

| Operation                          | Framework                            | Key call                                |
| ---------------------------------- | ------------------------------------ | --------------------------------------- |
| **attach** (create device + mount) | `DiskImages.framework` (private)     | `DIHLDiskImageAttach`                   |
| **detach** (unmount + tear down)   | `DiskArbitration.framework` (public) | `DADiskUnmount` (whole) + `DADiskEject` |

`hdiutil` has the same split. Its detach path is `unmount_and_eject`.

### Reverse-engineered attach API

Three independent sources agree on the signature:

1. The `hdiutil` binary, decompiled with Ghidra. The call site is
   `DIHLDiskImageAttach(optionsDict, progressCb, 0, &outDict)` and returns `int` (0 = ok).
2. An in-the-wild caller. The call is
   `_dihlDiskImageAttach((CFDictionaryRef)dict, nil, nil, (CFDictionaryRef*)&results)`. The callback
   and context may be `nil`, and the out-parameter is a `CFDictionaryRef`.
3. Apple's open-source Darwin `libsecurity_filevault` (`FVDIHLInterface.h`). It provides the
   authoritative typedefs.

   ```c
   typedef OSStatus _dihlDiskImageAttachProc(CFDictionaryRef inOptions,
                                             void *inStatusProc,
                                             void *inContext,
                                             CFDictionaryRef *outResults);
   typedef int  _dihlDIInitializeProc();
   typedef void _dihlDIDeinitializeProc();
   ```

   `inStatusProc` is plain `void *` in Apple's header, `DIInitialize` returns `int`, and
   `DIDeinitialize` returns `void`.

This project declares the functions in [`src/diskimages_private.h`](src/diskimages_private.h) and
resolves them at runtime via `CFBundle`.

#### Options dictionary (keys verified verbatim in `hdiutil`'s strings)

| Key                                                       | Type        | Notes                                                    |
| --------------------------------------------------------- | ----------- | -------------------------------------------------------- |
| `main-url`                                                | `CFURLRef`  | the image to attach (required)                           |
| `shadow-url`                                              | `CFURLRef`  | optional shadow file (read-write overlay)                |
| `read-only`                                               | `CFBoolean` | force read-only                                          |
| `agent`                                                   | `CFString`  | set to `framework` (the value hdiutil uses on this path) |
| `verbose` / `quiet`                                       | `CFBoolean` | diagnostics level                                        |
| `skip-verify`, `skip-verify-locked`, `skip-verify-remote` | `CFBoolean` | skip checksum verification                               |

#### Result dictionary (`*outResults`)

The result is a `CFDictionaryRef`. Its `system-entities` key is a `CFArray` with one dictionary for
each attached node. These are the dictionary keys:

| Entity key     | Example        |
| -------------- | -------------- |
| `dev-entry`    | `/dev/disk4s1` |
| `mount-point`  | `/Volumes/Foo` |
| `content-hint` | `Apple_HFS`    |

### Why `CFBundle` instead of linking `-framework DiskImages`

On current macOS, private frameworks are in the dyld shared cache and do not have an on-disk `.tbd`
stub. Link-time `-framework DiskImages` typically fails. This project resolves the needed symbols
(`DIInitialize`, `DIDeinitialize`, and `DIHLDiskImageAttach`) at runtime with `CFBundle`, exactly as
Apple's `libsecurity_filevault` (`FVDIHLInterface.cpp`) does:

```c
CFURLRef url = CFURLCreateWithFileSystemPath(NULL,
    CFSTR("/System/Library/PrivateFrameworks/DiskImages.framework"),
    kCFURLPOSIXPathStyle, false);
CFBundleRef bundle = CFBundleCreate(NULL, url);
fp = (_dihlDiskImageAttachProc *)
     CFBundleGetFunctionPointerForName(bundle, CFSTR("DIHLDiskImageAttach"));
```

This project first tries
`CFBundleGetBundleWithIdentifier(CFSTR("com.apple.DiskImagesFramework"))` (the bundle identifier is
present in the strings of `hdiutil`). Loading via `CFBundle` does not need private headers or SDK
stubs. `hdiutil` hard-links DiskImages, and its import table lists the `_DIHL*` symbols directly.
This project cannot hard-link without a stub.

## Supported image formats

`attach-dmg` passes the image to `DIHLDiskImageAttach` as `main-url`, and the framework detects the
format. These are the formats DiskImages recognises:

- UDIF (`.dmg`)
- sparse images (`.sparseimage`)
- sparse bundles (`.sparsebundle`, a directory)
- ISO and CD masters (`.iso`, `.cdr`)
- NDIF
- encrypted images

## Build

```sh
cmake -S . -B build
cmake --build build
```

The default build produces only the library, `build/src/libattachdmg.a`. The `attach-dmg` and
`detach-dmg` CLIs are optional. Enable them with `-DBUILD_TOOLS=ON`:

```sh
cmake -S . -B build -DBUILD_TOOLS=ON
cmake --build build
```

With `BUILD_TOOLS` on, the build also produces `build/tools/attach-dmg` and
`build/tools/detach-dmg`.

## Usage

```sh
# Attach (mount). Prints one line per attached entity (dev-entry, hint, mount-point).
./build/tools/attach-dmg /path/to/Image.dmg
./build/tools/attach-dmg -readwrite /path/to/Image.sparseimage
./build/tools/attach-dmg -noverify -quiet /path/to/Image.dmg

# Detach (unmount + eject the whole disk). Accepts a BSD name, /dev path, or mount point.
./build/tools/detach-dmg disk4
./build/tools/detach-dmg /dev/disk4s1
./build/tools/detach-dmg /Volumes/Foo
./build/tools/detach-dmg -force -timeout 60 disk4
```

## Layout

```text
libattachdmg/
├── CMakeLists.txt              # project, options, add_subdirectory(src/tools/tests)
├── include/
│   └── libattachdmg.h          # public library API
├── man/
│   ├── attach-dmg.1            # attach-dmg CLI man page
│   ├── detach-dmg.1            # detach-dmg CLI man page
│   └── libattachdmg.h.3        # library API man page
├── src/
│   ├── CMakeLists.txt          # builds libattachdmg (always on macOS)
│   ├── attach_dmg.c            # attach via DIHLDiskImageAttach
│   ├── detach_dmg.c            # detach via DiskArbitration unmount+eject
│   ├── diskimages_private.c    # CFBundle loader for DiskImages.framework
│   └── diskimages_private.h    # reverse-engineered private DiskImages decls
├── tests/                      # mocked unit tests (BUILD_TESTS=ON)
└── tools/
    ├── CMakeLists.txt          # builds attach-dmg/detach-dmg (BUILD_TOOLS=ON)
    ├── attach_dmg.c            # attach-dmg CLI
    └── detach_dmg.c            # detach-dmg CLI
```

## Caveats / residual risk

- Some images may require entitlements or admin rights to attach. Run with appropriate privileges if
  attach returns a permission error.
- The status callback (`inStatusProc`) is plain `void *` in Apple's header. This project always
  passes `NULL`, as filevault does. `hdiutil` passes a real callback. If a future OS requires a
  non-NULL callback, its prototype would need to be recovered.
