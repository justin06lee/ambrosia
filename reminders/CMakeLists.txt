cmake_minimum_required(VERSION 3.25)
project(ambrosia-reminders VERSION 0.1.0 LANGUAGES CXX)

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

qt_add_executable(ambrosia-reminders
    src/main.cpp
    src/shadow.cpp src/shadow.h
    src/watch.cpp src/watch.h
)
target_compile_definitions(ambrosia-reminders PRIVATE REMINDERS_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows and their Settings window with
# its controls, from one source (../kit); what the Settings set.
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-reminders
    URI Reminders
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/store.h src/store.cpp
        ../kit/printing.h ../kit/printing.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PreferencesWindow.qml
        ../kit/PrefCheck.qml
        ../kit/PrefPopup.qml
        ../kit/Preferences.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Main.qml
        qml/RemindersWindow.qml
        qml/Shortcuts.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Toolbar.qml
        qml/Sidebar.qml
        qml/ListPane.qml
        qml/ColumnsPane.qml
        qml/InfoCard.qml
        qml/ListSheet.qml
        qml/TimeZonePickerSheet.qml
        qml/LearnMoreSmartListsSheet.qml
        qml/LearnMoreTagsSheet.qml
        qml/ShareParticipantRow.qml
        qml/ListSharingSheet.qml
        qml/SmartListFilterPane.qml
        qml/WhatsNewSheet.qml
        qml/DateGroupHeaderRow.qml
        qml/ListDetailSheet.qml
        qml/SpinnerActivitySheet.qml
        qml/ShareAddParticipantRow.qml
        qml/RepeatWeekdaysPickerBar.qml
        qml/QuickBarSuggestionRow.qml
        qml/ReminderListSelectionRow.qml
        qml/StepField.qml
        qml/Alert.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/glyphs.js
        qml/reminders.mjs
        qml/watch.mjs
        qml/ReminderListRowCell.qml
        qml/ReminderQuickBarSuggestionRow.qml
        qml/ReminderShareExtensionSheet.qml
        qml/RemindersAccountsSidebarPane.qml
        qml/TemplatesSheet.qml
)

# What an iCalendar file says and how days are counted are the kit's,
# shared with Calendar: reminders.mjs imports them by "../../kit/", which
# is this place in the resources.
qt_add_resources(ambrosia-reminders "kit-modules"
    PREFIX "/qt/qml/kit"
    BASE ../kit
    FILES ../kit/ical.mjs ../kit/days.mjs
)

target_include_directories(ambrosia-reminders PRIVATE src ../kit)

target_link_libraries(ambrosia-reminders PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-reminders PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-reminders PRIVATE KF6::WindowSystem)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-reminders PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-reminders RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.reminders.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
# The watch runs from login (Reminders with --watch: a banner when a
# reminder falls due): a user unit for the Ambrosia session, wanted by
# Plasma's workspace target (installed enabled, like Files').
install(FILES ambrosia-reminders-watch.service DESTINATION lib/systemd/user)
install(CODE "
    set(wants \"\$ENV{DESTDIR}\${CMAKE_INSTALL_PREFIX}/lib/systemd/user/plasma-workspace.target.wants\")
    file(MAKE_DIRECTORY \"\${wants}\")
    file(CREATE_LINK ../ambrosia-reminders-watch.service \"\${wants}/ambrosia-reminders-watch.service\" SYMBOLIC)
")
