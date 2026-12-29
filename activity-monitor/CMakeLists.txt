cmake_minimum_required(VERSION 3.25)
project(ambrosia-activity-monitor VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Pdf)
find_package(KF6WindowSystem REQUIRED)
# The launcher's apps: a process running an app's file takes its name and icon.
find_package(KF6Service REQUIRED)
find_package(PkgConfig REQUIRED)
include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-activity-monitor
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-activity-monitor PRIVATE MONITOR_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-activity-monitor
    URI ActivityMonitor
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/sampler.h src/sampler.cpp
        ../kit/printing.h ../kit/printing.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        qml/Main.qml
        qml/MonitorWindow.qml
        qml/InspectorWindow.qml
        qml/ProcessInspectorPane.qml
        qml/SampleContent.qml
        qml/SampleWaitSheet.qml
        qml/SampleWindow.qml
        qml/CpuCoreMeter.qml
        qml/CpuHistoryTile.qml
        qml/CpuUsageWindow.qml
        qml/CpuHistoryWindow.qml
        qml/GpuHistoryWindow.qml
        qml/ProcessingUnitHistoryPane.qml
        qml/ConsoleFiltersBar.qml
        qml/ConsoleSaveSearchSheet.qml
        qml/ConsoleEmptyStreamPane.qml
        qml/ConsoleArchiveShieldSheet.qml
        qml/ConsoleReportErrorPane.qml
        qml/ConsoleMessageHeaderBar.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Tabs.qml
        qml/SearchField.qml
        qml/PopupMenu.qml
        qml/Toolbar.qml
        qml/Table.qml
        qml/Panel.qml
        qml/StatRows.qml
        qml/Graph.qml
        qml/Alert.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/TerminalRunCommandSheet.qml
        qml/TerminalInsertBookmarkSheet.qml
        qml/TerminalWorkspaceSavePane.qml
        qml/TerminalProfileSavePane.qml
        qml/TerminalPickerSheet.qml
        qml/TerminalRemoteServiceSheet.qml
        qml/TerminalRemoteConnectionWindow.qml
        qml/TerminalFindPanel.qml
        qml/TerminalSaveGroupSheet.qml
        qml/TerminalKeyMappingSheet.qml
        qml/TerminalOpacityBlurPopover.qml
        qml/TerminalSpacingPopover.qml
        qml/TerminalRestoreColorBar.qml
        qml/TerminalTitleHelpPopover.qml
        qml/TerminalGeneralPrefsPane.qml
        qml/TerminalWindowGroupsPrefsPane.qml
        qml/TerminalEncodingsPrefsPane.qml
        qml/TerminalWorkingDirHelpPopover.qml
        qml/TerminalDocDirHelpPopover.qml
        qml/TerminalProfileTabPrefsPane.qml
        qml/TerminalProfileShellPrefsPane.qml
        qml/TerminalProfileKeyboardPrefsPane.qml
        qml/TerminalProfileAdvancedPrefsPane.qml
        qml/TerminalProfileWindowPrefsPane.qml
        qml/TerminalProfileTextPrefsPane.qml
        qml/TerminalInspectorInfoPane.qml
        qml/TerminalInspectorProfilePane.qml
        qml/TerminalInspectorEmptyPane.qml
        qml/TerminalRestoreProfileColorBar.qml
        qml/CpuUsageDockMeter.qml
        qml/CpuUsageMeterBar.qml
        qml/glyphs.js
        qml/monitor.mjs
)

target_include_directories(ambrosia-activity-monitor PRIVATE src ../kit)

target_link_libraries(ambrosia-activity-monitor PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Pdf KF6::WindowSystem KF6::Service PkgConfig::CUPS
)
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-activity-monitor PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-activity-monitor RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.activitymonitor.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
