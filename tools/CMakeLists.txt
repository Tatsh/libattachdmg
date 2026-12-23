# Command-line tools (built only when BUILD_TOOLS=ON; included from the root).
#
# libattachdmg transitively provides its public include directory and framework
# dependencies.

add_executable(attach-dmg attach_dmg.c)
target_link_libraries(attach-dmg PRIVATE attachdmg)

add_executable(detach-dmg detach_dmg.c)
target_link_libraries(detach-dmg PRIVATE attachdmg)

install(TARGETS attach-dmg detach-dmg
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES
    ${CMAKE_CURRENT_SOURCE_DIR}/../man/attach-dmg.1
    ${CMAKE_CURRENT_SOURCE_DIR}/../man/detach-dmg.1
    DESTINATION ${CMAKE_INSTALL_MANDIR}/man1)
