cmake_minimum_required(VERSION 3.25)
project(ambrosia-messages VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

# AMBROSIA_MAC_DEPS: Linux keeps all KF6/CUPS/Pdf deps strictly REQUIRED; macOS uses SDK libcups and optional Qt6Pdf/KF6.
if(APPLE)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Network)
    find_package(Qt6 QUIET COMPONENTS Pdf)
    find_package(KF6WindowSystem QUIET)
    find_library(CUPS_LIBRARY cups REQUIRED)
    add_library(PkgConfig::CUPS INTERFACE IMPORTED)
    set_target_properties(PkgConfig::CUPS PROPERTIES INTERFACE_LINK_LIBRARIES "${CUPS_LIBRARY}")
else()
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Network Pdf)
    find_package(KF6WindowSystem REQUIRED)
    find_package(PkgConfig REQUIRED)
    include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
endif()
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-messages
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-messages PRIVATE MESSAGES_VERSION="${PROJECT_VERSION}")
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
set_source_files_properties(../calculator/qml/mathnotes.mjs PROPERTIES QT_RESOURCE_ALIAS qml/mathnotes.mjs)

qt_add_qml_module(ambrosia-messages
    URI Messages
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/client.h src/client.cpp
        ../kit/printing.h ../kit/printing.cpp
        ../kit/typing.h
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
        ../calculator/qml/mathnotes.mjs
        qml/Main.qml
        qml/MessagesWindow.qml
        qml/Look.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/TrafficLights.qml
        qml/Glyph.qml
        qml/MenuBar.qml
        qml/ConnectSheet.qml
        qml/NewChatSheet.qml
        qml/MessagesSharedWithYouPrefsPane.qml
        qml/MessagesBlockedListPane.qml
        qml/MessagesAccountsFooterPane.qml
        qml/NewFaceTimePickerPane.qml
        qml/QuickMessageComposeSheet.qml
        qml/MessageForwardingPromptSheet.qml
        qml/MessagesIMessageSettingsPane.qml
)

target_include_directories(ambrosia-messages PRIVATE src ../kit)
target_link_libraries(ambrosia-messages PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Network PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-messages PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-messages PRIVATE KF6::WindowSystem)
endif()
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-messages PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-messages RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.messages.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
