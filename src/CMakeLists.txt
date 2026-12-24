# libattachdmg, the attach/detach library (always built).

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

target_include_directories(attachdmg PUBLIC
    $<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)

# Link frameworks by name. An absolute SDK path from find_library in the exported target breaks
# consumers whose Xcode or SDK is installed elsewhere.
target_link_libraries(attachdmg PUBLIC
    "-framework CoreFoundation"
    "-framework DiskArbitration"
    "-framework IOKit")

install(TARGETS attachdmg EXPORT libattachdmg-targets ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR})
install(FILES ${PROJECT_SOURCE_DIR}/include/libattachdmg.h
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(FILES ${PROJECT_SOURCE_DIR}/man/libattachdmg.h.3
    DESTINATION ${CMAKE_INSTALL_MANDIR}/man3)

# find_package(libattachdmg CONFIG) provides the libattachdmg::attachdmg target.
include(CMakePackageConfigHelpers)
set(config_install_dir ${CMAKE_INSTALL_DATADIR}/libattachdmg)
install(EXPORT libattachdmg-targets
    NAMESPACE libattachdmg::
    DESTINATION ${config_install_dir})
configure_package_config_file(${PROJECT_SOURCE_DIR}/cmake/libattachdmg-config.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/libattachdmg-config.cmake
    INSTALL_DESTINATION ${config_install_dir})
write_basic_package_version_file(${CMAKE_CURRENT_BINARY_DIR}/libattachdmg-config-version.cmake
    COMPATIBILITY SameMinorVersion)
install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/libattachdmg-config.cmake
    ${CMAKE_CURRENT_BINARY_DIR}/libattachdmg-config-version.cmake
    DESTINATION ${config_install_dir})
