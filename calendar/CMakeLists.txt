cmake_minimum_required(VERSION 3.25)
project(ambrosia-calendar VERSION 0.1.0 LANGUAGES CXX)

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

qt_add_executable(ambrosia-calendar
    src/main.cpp
    src/shadow.cpp src/shadow.h
    src/watch.cpp src/watch.h
)
target_compile_definitions(ambrosia-calendar PRIVATE CALENDAR_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows and their Settings window with
# its controls, from one source (../kit); what the Settings set.
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/HelpMark.qml PROPERTIES QT_RESOURCE_ALIAS HelpMark.qml)
set_source_files_properties(../kit/PrefHelpButton.qml PROPERTIES QT_RESOURCE_ALIAS PrefHelpButton.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-calendar
    URI Calendar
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
        ../kit/HelpMark.qml
        ../kit/PrefHelpButton.qml
        ../kit/Preferences.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Main.qml
        qml/CalendarWindow.qml
        qml/Shortcuts.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Toolbar.qml
        qml/Sidebar.qml
        qml/MiniMonth.qml
        qml/MonthView.qml
        qml/WeekView.qml
        qml/YearView.qml
        qml/DayCard.qml
        qml/Tick.qml
        qml/EventCard.qml
        qml/QuickEventPopover.qml
        qml/CalendarSheet.qml
        qml/SubscribeSheet.qml
        qml/AuthSheet.qml
        qml/TimeZoneSheet.qml
        qml/BirthdaySheet.qml
        qml/PublishSheet.qml
        qml/PasswordSheet.qml
        qml/SubscriptionInfoSheet.qml
        qml/CalendarPublishedSheet.qml
        qml/AddHolidaySheet.qml
        qml/ResendInvitationsSheet.qml
        qml/GroupInfoSheet.qml
        qml/OperationProgressSheet.qml
        qml/BackupRestoreSheet.qml
        qml/DefaultAppSheet.qml
        qml/ImportProgressSheet.qml
        qml/InspectorTimeZoneSheet.qml
        qml/LocalCalendarInfoSheet.qml
        qml/RemindersCalendarInfoSheet.qml
        qml/CalDAVCalendarInfoSheet.qml
        qml/SharedCalendarInfoSheet.qml
        qml/ExchangeCalendarInfoSheet.qml
        qml/PublishedCalendarInfoSheet.qml
        qml/SuggestedEventCalendarInfoSheet.qml
        qml/GoToDateSheet.qml
        qml/CalDAVPublishedCalendarInfoSheet.qml
        qml/ExchangeMailboxErrorSheet.qml
        qml/SwipingPrefsSheet.qml
        qml/RecurrenceInspectorSheet.qml
        qml/AlertsPrefsPane.qml
        qml/GeneralPrefsPane.qml
        qml/AdvancedPrefsPane.qml
        qml/PrintPreviewSheet.qml
        qml/ManageAccountAccessSheet.qml
        qml/AvailabilitySheet.qml
        qml/AlertInstanceRow.qml
        qml/CustomAlertSheet.qml
        qml/AddEventsSheet.qml
        qml/StepField.qml
        qml/Alert.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/glyphs.js
        qml/calendar.mjs
        qml/watch.mjs
)

# What an iCalendar file says and how days are counted are the kit's,
# shared with Reminders: calendar.mjs imports them by "../../kit/", which
# is this place in the resources.
qt_add_resources(ambrosia-calendar "kit-modules"
    PREFIX "/qt/qml/kit"
    BASE ../kit
    FILES ../kit/ical.mjs ../kit/days.mjs
)
# Reminders' model, for the reminders that show among the events:
# calendar.mjs imports it by "../../reminders/qml/", which is this place.
qt_add_resources(ambrosia-calendar "reminders-model"
    PREFIX "/qt/qml/reminders/qml"
    BASE ../reminders/qml
    FILES ../reminders/qml/reminders.mjs
)

target_include_directories(ambrosia-calendar PRIVATE src ../kit)

target_link_libraries(ambrosia-calendar PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-calendar PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-calendar PRIVATE KF6::WindowSystem)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-calendar PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-calendar RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.calendar.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
# The watch runs from login (Calendar with --watch: a banner when an
# event's alert comes due): a user unit for the Ambrosia session, wanted
# by Plasma's workspace target (installed enabled, like Reminders').
install(FILES ambrosia-calendar-watch.service DESTINATION lib/systemd/user)
install(CODE "
    set(wants \"\$ENV{DESTDIR}\${CMAKE_INSTALL_PREFIX}/lib/systemd/user/plasma-workspace.target.wants\")
    file(MAKE_DIRECTORY \"\${wants}\")
    file(CREATE_LINK ../ambrosia-calendar-watch.service \"\${wants}/ambrosia-calendar-watch.service\" SYMBOLIC)
")
