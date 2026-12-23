# libattachdmg, the attach/detach library (always built).

# ---------------------------------------------------------------------------
# Required public frameworks. find_library locates these in the SDK.
# ---------------------------------------------------------------------------
find_library(CORE_FOUNDATION_FRAMEWORK CoreFoundation REQUIRED)
find_library(DISK_ARBITRATION_FRAMEWORK DiskArbitration REQUIRED)
find_library(IOKIT_FRAMEWORK IOKit REQUIRED)

# ---------------------------------------------------------------------------
# Private DiskImages.framework.
#
# Do not link against it. On current macOS the framework is in the dyld shared
# cache without a public .tbd stub, and a link-time -framework would fail. The
# library loads it at runtime via CFBundle (see diskimages_private.c). The
# probe only prints a status message.
# ---------------------------------------------------------------------------
find_library(DISKIMAGES_FRAMEWORK DiskImages
    PATHS /System/Library/PrivateFrameworks
    NO_DEFAULT_PATH)
if(NOT DISKIMAGES_FRAMEWORK)
    message(STATUS "DiskImages.framework not found on disk (expected on modern macOS; it is in the dyld shared cache and is loaded via CFBundle at runtime).")
else()
    message(STATUS "Found DiskImages.framework: ${DISKIMAGES_FRAMEWORK}")
endif()

add_library(attachdmg STATIC
    attach_dmg.c
    detach_dmg.c
    diskimages_private.c)

# Public headers are in ../include.
target_include_directories(attachdmg PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/../include)

target_link_libraries(attachdmg PUBLIC
    ${CORE_FOUNDATION_FRAMEWORK}
    ${DISK_ARBITRATION_FRAMEWORK}
    ${IOKIT_FRAMEWORK})

# Install the static library, its public header (from ../include), and the section 3 manpage.
install(TARGETS attachdmg ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR})
install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/../include/libattachdmg.h
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/../man/libattachdmg.h.3
    DESTINATION ${CMAKE_INSTALL_MANDIR}/man3)
