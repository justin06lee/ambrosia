cmake_minimum_required(VERSION 3.25)
project(ambrosia-files VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Concurrent Svg Multimedia)
find_package(KF6KIO REQUIRED)
find_package(KF6Service REQUIRED)
find_package(KF6Solid REQUIRED)
find_package(KF6WindowSystem REQUIRED)
find_package(KF6Archive REQUIRED)
find_package(KF6Purpose REQUIRED)
find_package(taglib 2 REQUIRED CONFIG)
find_package(Freetype REQUIRED)
find_package(LibArchive REQUIRED)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-files
    src/main.cpp
)
target_compile_definitions(ambrosia-files PRIVATE FILES_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Finder.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/AlertWindow.qml PROPERTIES QT_RESOURCE_ALIAS AlertWindow.qml)
# The Settings window's frame and controls, likewise.
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-files
    URI Files
    VERSION 1.0
    SOURCES
        ../kit/alert.h
        src/app.h src/app.cpp
        src/fileops.h src/fileops.cpp
        src/expand.h src/expand.cpp
        src/contents.h src/contents.cpp
        src/foldermodel.h src/foldermodel.cpp
        src/index.h src/index.cpp
        src/searchbench.cpp
        src/iteminfo.h src/iteminfo.cpp
        src/metadata.h src/metadata.cpp
        src/format.h src/format.cpp
        src/places.h src/places.cpp
        src/folderview.h
        src/prefs.h src/prefs.cpp
        src/portal.h src/portal.cpp
        src/sortkey.h src/sortkey.cpp
        src/tags.h src/tags.cpp
        src/thumbnailer.h src/thumbnailer.cpp
        src/previews.h src/previews.cpp
        src/flow.h src/flow.cpp
        src/thumbbench.cpp
    QML_FILES
        ../kit/AlertWindow.qml
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PreferencesWindow.qml
        ../kit/PrefCheck.qml
        ../kit/PrefPopup.qml
        ../kit/Preferences.qml
        qml/SettingsWindow.qml
        qml/ArchiveSettingsWindow.qml
        qml/FinderWindow.qml
        qml/Appearance.qml
        qml/QuickLook.qml
        qml/InfoWindow.qml
        qml/InfoSection.qml
        qml/ProgressView.qml
        qml/ProgressWindow.qml
        qml/MenuBar.qml
        qml/Finder.qml
        qml/Sidebar.qml
        qml/Backing.qml
        qml/SidebarFlush.qml
        qml/SidebarList.qml
        qml/RenameField.qml
        qml/Toolbar.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Label.qml
        qml/TrafficLights.qml
        qml/ListPane.qml
        qml/IconPane.qml
        qml/ColumnPane.qml
        qml/GalleryPane.qml
        qml/PreviewPane.qml
        qml/PreviewDetails.qml
        qml/QuickActions.qml
        qml/TagField.qml
        qml/Thumbnail.qml
        qml/PathBar.qml
        qml/StatusBar.qml
        qml/PanelBar.qml
        qml/PanelName.qml
        qml/PanelAlert.qml
        qml/ConvertCard.qml
        qml/TabOverview.qml
        qml/GoToCard.qml
        qml/ConnectToCard.qml
        qml/BulkRenameCard.qml
        qml/ViewOptionsCard.qml
        qml/CompressOptionsSheet.qml
        qml/CompressPasswordSheet.qml
        qml/EncryptDiskSheet.qml
        qml/DecryptDiskSheet.qml
        qml/BurnDiscSheet.qml
        qml/ApplyPrivilegesSheet.qml
        qml/UserGroupSheet.qml
        qml/AirDropNotAvailableView.qml
        qml/AirDropDiscoverablePopover.qml
        qml/ICloudNoDocumentsView.qml
        qml/ICloudUpgradeView.qml
        qml/NewFolderSheet.qml
        qml/InsertBlankDiscSheet.qml
        qml/SearchCriteriaSheet.qml
        qml/ProgressErrorView.qml
        qml/IconGroupHeader.qml
        qml/SearchScopeSlice.qml
        qml/TaggingPopoverView.qml
        qml/SearchForSlice.qml
        qml/PreviewOptionsRow.qml
        qml/AirDropLegacyPopover.qml
        qml/ClipboardWindow.qml
        qml/ClipboardWindowPane.qml
        qml/ChooseAppAccessory.qml
        qml/SaveSearchAccessory.qml
        qml/LoadingIndicatorView.qml
        qml/ProgressStatusRow.qml
        qml/ArchiveSettingsPane.qml
        qml/ArchiveProgressRow.qml
        qml/ArchivePasswordSheet.qml
        qml/ArchiveEncryptSheet.qml
        qml/AirDropProgressRow.qml
        qml/ChooseAppAccessoryPane.qml
        qml/AirDropInfoFooterPane.qml
        qml/FinderBannerBar.qml
        qml/BluetoothObjectPushSheet.qml
        qml/PushButton.qml
        qml/FileIcon.qml
        qml/TagDots.qml
        qml/SearchField.qml
        qml/ScopeBar.qml
        qml/TabBar.qml
        qml/PopupMenu.qml
        qml/PopupButton.qml
        qml/ContextMenu.qml
        qml/TagEditor.qml
        qml/Glyph.qml
        qml/glyphs.js
        qml/NetworkVolumePasswordSheet.qml
        qml/AppInstallProgressBar.qml
        qml/InfoWindowBurningSection.qml
        qml/FinderSharedBannerBar.qml
        qml/InfoWindowGeneralSection.qml
        qml/InfoWindowMoreInfoSection.qml
        qml/InfoWindowSimpleHeader.qml
        qml/AirDropDeviceTile.qml
        qml/FinderSidebarPrefRow.qml
        qml/SharedServerBannerBar.qml
        qml/SharedServerDetailPane.qml
        qml/InfoWindowCommentsSection.qml
        qml/InfoWindowNameSection.qml
        qml/InfoWindowOpenWithSection.qml
        qml/InfoWindowPermissionsSection.qml
        qml/InfoWindowTaggingHeader.qml
        qml/InfoWindowApplyPrivilegesSheet.qml
        qml/InfoWindowPreviewSection.qml
        qml/EncryptDiskPasswordSheet.qml
        qml/DecryptDiskPasswordSheet.qml
        qml/ChooseAppHandlerAccessoryBar.qml
        qml/UnmountDiskAlertSheet.qml
        qml/EjectFailedSheet.qml
        qml/DiscInsertActionSheet.qml
        qml/CloudRetrieveProgressSheet.qml
        qml/SavePanelBrowserToolbar.qml
        qml/SpotlightPreviewCardPane.qml
        qml/OpenSaveBrowserToolbar.qml
    RESOURCES
        art/folder.svg
        art/folder-empty.svg
        art/document.svg
        art/document-small.svg
        art/image-doc.svg
        art/audio.svg
)

target_include_directories(ambrosia-files PRIVATE src)

target_link_libraries(ambrosia-files PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Concurrent Qt6::Svg Qt6::Multimedia
    KF6::KIOGui KF6::KIOWidgets KF6::Service KF6::Solid KF6::WindowSystem KF6::Archive KF6::Purpose KF6::PurposeWidgets TagLib::tag Freetype::Freetype LibArchive::LibArchive
)
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers Files builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-files PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-files RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.files.desktop org.ambrosia.archive.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
# Files runs from login, as Finder does: a user unit for the Ambrosia session,
# wanted by Plasma's workspace target (installed enabled, like the shell's).
install(FILES ambrosia-files.service DESTINATION lib/systemd/user)
# Every app's Open and Save (src/portal.h): Files is a backend of the desktop
# portal, named here and started for it if it isn't running.
install(FILES ambrosia.portal DESTINATION ${CMAKE_INSTALL_DATADIR}/xdg-desktop-portal/portals)
install(FILES org.freedesktop.impl.portal.desktop.ambrosia.service DESTINATION ${CMAKE_INSTALL_DATADIR}/dbus-1/services)
install(CODE "
    set(wants \"\$ENV{DESTDIR}\${CMAKE_INSTALL_PREFIX}/lib/systemd/user/plasma-workspace.target.wants\")
    file(MAKE_DIRECTORY \"\${wants}\")
    file(CREATE_LINK ../ambrosia-files.service \"\${wants}/ambrosia-files.service\" SYMBOLIC)
")
