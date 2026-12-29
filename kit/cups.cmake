# Locate libcups across Arch Linux (libcups ships cups.h + libcups.so without
# cups.pc), distros providing cups.pc via pkg-config, and macOS (SDK libcups).
if(NOT TARGET PkgConfig::CUPS)
    find_package(PkgConfig QUIET)
    if(PkgConfig_FOUND)
        pkg_check_modules(CUPS QUIET IMPORTED_TARGET cups)
    endif()
    if(NOT TARGET PkgConfig::CUPS)
        find_path(CUPS_INCLUDE_DIR cups/cups.h REQUIRED)
        find_library(CUPS_LIBRARY cups REQUIRED)
        add_library(PkgConfig::CUPS INTERFACE IMPORTED)
        set_target_properties(PkgConfig::CUPS PROPERTIES
            INTERFACE_INCLUDE_DIRECTORIES "${CUPS_INCLUDE_DIR}"
            INTERFACE_LINK_LIBRARIES "${CUPS_LIBRARY}"
        )
    endif()
endif()
