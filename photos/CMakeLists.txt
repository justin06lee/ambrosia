cmake_minimum_required(VERSION 3.25)
project(ambrosia-photos VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

# (Multimedia: films are played in the window, qml/Viewer.qml.)
find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Multimedia Pdf)
find_package(KF6WindowSystem REQUIRED)
find_package(PkgConfig REQUIRED)
# What a camera wrote in a JPEG: when it was taken, with what (LGPL).
pkg_check_modules(EXIF REQUIRED IMPORTED_TARGET libexif)
include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-photos
    src/main.cpp
    src/shadow.cpp src/shadow.h
    src/shot.cpp src/shot.h
    src/thumbs.cpp src/thumbs.h
    src/video.cpp src/video.h
)
target_compile_definitions(ambrosia-photos PRIVATE PHOTOS_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows and their Settings window with
# its controls, from one source (../kit); what the Settings set.
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/undo.mjs PROPERTIES QT_RESOURCE_ALIAS qml/undo.mjs)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-photos
    URI Photos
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
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        ../kit/undo.mjs
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Main.qml
        qml/PhotosWindow.qml
        qml/Shortcuts.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Toolbar.qml
        qml/Sidebar.qml
        qml/PhotoGrid.qml
        qml/DuplicatesView.qml
        qml/Cards.qml
        qml/Viewer.qml
        qml/ViewerFilmstrip.qml
        qml/PipWindow.qml
        qml/EditPanel.qml
        qml/Slideshow.qml
        qml/Carried.qml
        qml/InfoWindow.qml
        qml/AdjustDateTimeSheet.qml
        qml/ExportSheet.qml
        qml/SmartAlbumSheet.qml
        qml/LibraryChooserSheet.qml
        qml/DuplicatePhotoSheet.qml
        qml/ExportSlideshowSheet.qml
        qml/ExportResultsSheet.qml
        qml/UnreadableFilesSheet.qml
        qml/PrintCaptionOptionsSheet.qml
        qml/LibraryRepairSheet.qml
        qml/LibraryUpgradeSheet.qml
        qml/ActionProgressSheet.qml
        qml/LibraryUpgradeProgressView.qml
        qml/StoryExportOptionsSheet.qml
        qml/KeywordsManagerSheet.qml
        qml/SlideshowTransitionPane.qml
        qml/SlideshowDurationPane.qml
        qml/CollectionPickerSheet.qml
        qml/MusicPickerPane.qml
        qml/WhatsNewSheet.qml
        qml/PhotoPickerBar.qml
        qml/SlideshowMusicSettingsPane.qml
        qml/SlideshowAuthorSidebar.qml
        qml/MetadataCaptionEditor.qml
        qml/MetadataKeywordEditor.qml
        qml/ICloudSetupPane.qml
        qml/InfoExifSummaryCard.qml
        qml/MetadataTitleEditor.qml
        qml/MetadataDateRow.qml
        qml/ExportFailureSheet.qml
        qml/BurstSelectionToolbar.qml
        qml/SmartAlbumConditionRow.qml
        qml/BurstInfoSummaryCard.qml
        qml/GeneralPrefsPane.qml
        qml/ICloudPrefsPane.qml
        qml/SharedLibraryPrefsPane.qml
        qml/SmartAlbumDateCondition.qml
        qml/ResourceProgressSheet.qml
        qml/SmartAlbumTextCondition.qml
        qml/SmartAlbumPopupCondition.qml
        qml/SmartAlbumRangeCondition.qml
        qml/DeviceBrowserAccessoryPane.qml
        qml/MediaExportProgressWindow.qml
        qml/OpenMediaLocationSheet.qml
        qml/ImageSequenceOptionsPane.qml
        qml/GoToTimecodeSheet.qml
        qml/FinishingRecordingSheet.qml
        qml/LoadingClipsSheet.qml
        qml/PhotoBoothMigrationSheet.qml
        qml/PhotoBoothProfileSheet.qml
        qml/PhotoBoothLibraryChooserSheet.qml
        qml/QuickTimeAboutSheet.qml
        qml/QuickTimeJobsWindow.qml
        qml/QuickTimeJobProgressRow.qml
        qml/Alert.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/glyphs.js
        qml/photos.mjs
        qml/QuickTimePublishHeaderBar.qml
        qml/CameraImportTableHeader.qml
        qml/ProjectExtensionTypeRow.qml
        qml/ProjectExtensionChooserSheet.qml
        qml/CameraImportWindowPane.qml
        qml/DeviceBrowserSidebarRow.qml
)

target_include_directories(ambrosia-photos PRIVATE src ../kit)

target_link_libraries(ambrosia-photos PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Multimedia Qt6::Pdf KF6::WindowSystem PkgConfig::EXIF PkgConfig::CUPS
)
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-photos PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-photos RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.photos.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
