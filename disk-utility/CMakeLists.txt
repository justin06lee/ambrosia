cmake_minimum_required(VERSION 3.25)
project(ambrosia-disk-utility VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

# AMBROSIA_MAC_DEPS: Linux keeps all KF6/CUPS/Pdf deps strictly REQUIRED; macOS uses SDK libcups and optional Qt6Pdf/KF6.
if(APPLE)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus)
    find_package(Qt6 QUIET COMPONENTS Pdf)
    find_package(KF6WindowSystem QUIET)
    find_library(CUPS_LIBRARY cups REQUIRED)
    add_library(PkgConfig::CUPS INTERFACE IMPORTED)
    set_target_properties(PkgConfig::CUPS PROPERTIES INTERFACE_LINK_LIBRARIES "${CUPS_LIBRARY}")
else()
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Pdf)
    find_package(KF6WindowSystem REQUIRED)
    find_package(PkgConfig REQUIRED)
    include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
endif()
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-disk-utility
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-disk-utility PRIVATE DISKUTILITY_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows and the pop-up button of their
# Settings windows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-disk-utility
    URI DiskUtility
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/disks.h src/disks.cpp
        src/eraseplan.h
        src/imageresize.h
        src/restoreplan.h
        ../kit/printing.h ../kit/printing.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PrefPopup.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        qml/Main.qml
        qml/DiskUtilityWindow.qml
        qml/InfoWindow.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Toolbar.qml
        qml/Sidebar.qml
        qml/DiskPage.qml
        qml/DiskIcon.qml
        qml/Sheets.qml
        qml/PartitionSheet.qml
        qml/ChangePasswordSheet.qml
        qml/PasswordEntrySheet.qml
        qml/ResizeImageSheet.qml
        qml/AddApfsVolumeSheet.qml
        qml/ApfsSizeOptionsSheet.qml
        qml/ConvertToApfsSheet.qml
        qml/EraseSheet.qml
        qml/EraseSecurityOptionsSheet.qml
        qml/RaidAssistantSheet.qml
        qml/RaidDeleteSheet.qml
        qml/RestoreSheet.qml
        qml/CreateImageSheet.qml
        qml/ImageFromFolderSheet.qml
        qml/RaidInfoPane.qml
        qml/ApfsSnapshotsPane.qml
        qml/FirstAidSheet.qml
        qml/RaidPropertiesPane.qml
        qml/ChooseRaidTypePane.qml
        qml/CreateRaidProgressPane.qml
        qml/FinishedRaidPane.qml
        qml/BaseProgressSheet.qml
        qml/RaidAddMembersSheet.qml
        qml/SelectDisksPane.qml
        qml/RaidDiskTable.qml
        qml/RaidDisksEmptyView.qml
        qml/DiscBurnSetupSheet.qml
        qml/DiscEraseSetupSheet.qml
        qml/DiscBurnProgressSheet.qml
        qml/DiscEraseProgressSheet.qml
        qml/DiscBurnQueueWindow.qml
        qml/ImageFormatAccessoryPane.qml
        qml/EmptyWorkspacePane.qml
        qml/DeviceWorkspacePane.qml
        qml/RaidWorkspacePane.qml
        qml/VolumeWorkspacePane.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/OpticalDiscEraseView.qml
        qml/EncryptedDiskImageMountSheet.qml
        qml/EncryptedDiskUnlockSheet.qml
        qml/glyphs.js
        qml/disks.mjs
)

target_include_directories(ambrosia-disk-utility PRIVATE src ../kit)

target_link_libraries(ambrosia-disk-utility PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-disk-utility PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-disk-utility PRIVATE KF6::WindowSystem)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-disk-utility PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-disk-utility RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.diskutility.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
