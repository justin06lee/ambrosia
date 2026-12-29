cmake_minimum_required(VERSION 3.25)
project(ambrosia-music VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Multimedia Pdf)
find_package(Qt6 QUIET COMPONENTS WebEngineQuick)
find_package(KF6WindowSystem REQUIRED)
find_package(PkgConfig REQUIRED)
pkg_check_modules(TAGLIB REQUIRED IMPORTED_TARGET taglib)
include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-music
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-music PRIVATE MUSIC_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/undo.mjs PROPERTIES QT_RESOURCE_ALIAS qml/undo.mjs)

qt_add_qml_module(ambrosia-music
    URI Music
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/library.h src/library.cpp
        ../kit/printing.h ../kit/printing.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PreferencesWindow.qml
        ../kit/Preferences.qml
        ../kit/PrefCheck.qml
        ../kit/PrefPopup.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        ../kit/undo.mjs
        qml/Main.qml
        qml/MusicWindow.qml
        qml/Look.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/TrafficLights.qml
        qml/Sidebar.qml
        qml/PlayerBar.qml
        qml/MenuBar.qml
        qml/Glyph.qml
        qml/AppleMusicView.qml
        qml/EQPresetsSheet.qml
        qml/SmartPlaylistSheet.qml
        qml/OrganizeLibrarySheet.qml
        qml/ImportSettingsSheet.qml
        qml/PlaylistDescriptionSheet.qml
        qml/ConvertID3Sheet.qml
        qml/BurnSettingsSheet.qml
        qml/HomeSharingSheet.qml
        qml/StoreAuthSheet.qml
        qml/PrintSheet.qml
        qml/ErrorReportSheet.qml
        qml/AacEncoderSheet.qml
        qml/Mp3EncoderSheet.qml
        qml/PcmEncoderSheet.qml
        qml/ProgressSheet.qml
        qml/PromptShortStringSheet.qml
        qml/SelectStringSheet.qml
        qml/PromptLongStringSheet.qml
        qml/SelectStringWideSheet.qml
        qml/LicenseReportSheet.qml
        qml/PasswordPromptSheet.qml
        qml/ChangePasswordSheet.qml
        qml/AskUserSheet.qml
        qml/UserNamePromptSheet.qml
        qml/SetPasswordSheet.qml
        qml/CredentialsPromptSheet.qml
        qml/CollaborationSheet.qml
        qml/FormatPopupAccessory.qml
        qml/WelcomeSheet.qml
        qml/AdvancedPrefsPane.qml
        qml/GeneralPrefsPane.qml
        qml/PlaybackPrefsPane.qml
        qml/CollaboratorListSheet.qml
        qml/MusicAboutSheet.qml
)

target_include_directories(ambrosia-music PRIVATE src ../kit)
target_link_libraries(ambrosia-music PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Multimedia Qt6::Pdf KF6::WindowSystem PkgConfig::TAGLIB PkgConfig::CUPS
)
if(TARGET Qt6::WebEngineQuick)
    target_compile_definitions(ambrosia-music PRIVATE AMBROSIA_HAS_WEBENGINE=1)
    target_link_libraries(ambrosia-music PRIVATE Qt6::WebEngineQuick)
endif()
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-music PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-music RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.music.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
