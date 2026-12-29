cmake_minimum_required(VERSION 3.25)
project(ambrosia-preview VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

# Qt's own PDF library (PDFium inside; on Arch it comes with qt6-webengine),
# through its C++ classes only: the QtQuick.Pdf QML module leans on Qt Quick's
# private classes and breaks when its build and Qt's differ.
find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Pdf)
find_package(KF6WindowSystem REQUIRED)
find_package(PkgConfig REQUIRED)
include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
# What a camera wrote in a JPEG, for the inspector's More Info (LGPL).
pkg_check_modules(EXIF IMPORTED_TARGET libexif)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-preview
    src/main.cpp
    src/shadow.cpp src/shadow.h
    src/pages.cpp src/pages.h
    src/edits.cpp src/edits.h
    src/info.cpp src/info.h
)
target_compile_definitions(ambrosia-preview PRIVATE PREVIEW_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
# The Settings window, its opener and controls, likewise; what it sets.
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
# The Colors panel (../kit; screencolor.h is the eyedropper).
set_source_files_properties(../kit/ColorPanel.qml PROPERTIES QT_RESOURCE_ALIAS ColorPanel.qml)
set_source_files_properties(../kit/Colors.qml PROPERTIES QT_RESOURCE_ALIAS Colors.qml QT_QML_SINGLETON_TYPE TRUE)
# The Print panel (../kit; printing.h is what it asks of CUPS).
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/SavePanel.qml PROPERTIES QT_RESOURCE_ALIAS SavePanel.qml)
set_source_files_properties(../kit/AlertWindow.qml PROPERTIES QT_RESOURCE_ALIAS AlertWindow.qml)
set_source_files_properties(../kit/Saving.qml PROPERTIES QT_RESOURCE_ALIAS Saving.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/DocumentTitlebarPopover.qml PROPERTIES QT_RESOURCE_ALIAS TitlebarRenamePopover.qml QT_QML_SOURCE_TYPENAME TitlebarRenamePopover)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-preview
    URI Preview
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/document.h src/document.cpp
        ../kit/screencolor.h
        ../kit/printing.h ../kit/printing.cpp
        ../kit/saving.h ../kit/saving.cpp
        ../kit/alert.h
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PreferencesWindow.qml
        ../kit/Preferences.qml
        ../kit/PrefCheck.qml
        ../kit/PrefRadio.qml
        ../kit/ColorPanel.qml
        ../kit/Colors.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        ../kit/SavePanel.qml
        ../kit/AlertWindow.qml
        ../kit/Saving.qml
        ../kit/PrefPopup.qml
        ../kit/DocumentTitlebarPopover.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Main.qml
        qml/PreviewWindow.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/SearchField.qml
        qml/PopupMenu.qml
        qml/Toolbar.qml
        qml/Sidebar.qml
        qml/ContactSheetView.qml
        qml/PdfView.qml
        qml/ImageView.qml
        qml/SizeCard.qml
        qml/DocumentSizingSheet.qml
        qml/PdfGoToPageSheet.qml
        qml/HydraExporterOptionsBar.qml
        qml/InspectorImageMetadataPane.qml
        qml/AdjustColorCard.qml
        qml/adjust.mjs
        qml/AdjustColorPane.qml
        qml/ToneMappingPane.qml
        qml/ImageCorrectionPane.qml
        qml/ColorPrintOptionsPane.qml
        qml/QuartzImageCompressionPane.qml
        qml/QuartzImageSamplingPane.qml
        qml/QuartzPdfX3OptionsPane.qml
        qml/QuartzPdfPoliciesPane.qml
        qml/QuartzFilterDomainsPane.qml
        qml/ImageAdjustSlidersPane.qml
        qml/ImageEffectsGridPane.qml
        qml/ScanResultsWindow.qml
        qml/QuartzImageConvolutionPane.qml
        qml/FilterBrowserPane.qml
        qml/PdfEncryptionEditorPane.qml
        qml/PdfEncryptionViewerPane.qml
        qml/PdfLockedOverlayPane.qml
        qml/ColorSyncPrintAccessoryPane.qml
        qml/ProfileCard.qml
        qml/GoCard.qml
        qml/ScaleSheet.qml
        qml/PrintPasswordWarningSheet.qml
        qml/MarkupBar.qml
        qml/MarkupLayer.qml
        qml/InspectorWindow.qml
        qml/Alert.qml
        qml/MultiErrorSheet.qml
        qml/SidebarAnnotationsSheet.qml
        qml/FormFillingBanner.qml
        qml/ActivityMonitorSheet.qml
        qml/SearchBanner.qml
        qml/SearchPanelSheet.qml
        qml/VersionCoachingBanner.qml
        qml/PrintAccessoryPane.qml
        qml/InspectorImageInfoPane.qml
        qml/FreeformExportProgressSheet.qml
        qml/FreeformInsertProgressSheet.qml
        qml/InspectorPdfInfoPane.qml
        qml/Inspector3DFileInfoPane.qml
        qml/InspectorQuickLookInfoPane.qml
        qml/BookmarkAnnotationRow.qml
        qml/PostScriptLoadingView.qml
        qml/InspectorPdfMetricsPane.qml
        qml/InspectorAnnotationsPane.qml
        qml/InspectorAnnotationsNotePane.qml
        qml/InspectorKeywordsPane.qml
        qml/InspectorNoDocumentPane.qml
        qml/PdfExportPermissionsBar.qml
        qml/GeneralPrefsPane.qml
        qml/ImagesPrefsPane.qml
        qml/PdfPrefsPane.qml
        qml/RenderingPrefsPane.qml
        qml/SearchResultRow.qml
        qml/SearchResultsGroupHeader.qml
        qml/SectionHeaderBar.qml
        qml/PushButton.qml
        qml/PageImage.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/glyphs.js
        qml/view.mjs
        qml/markup.mjs
        qml/FreeformCollectionAlertSheet.qml
        qml/FreeformPathHudBar.qml
        qml/AssignColorProfileSheet.qml
        qml/MultiErrorAlertRow.qml
        qml/PdfExportPaperAccessory.qml
        qml/PdfPasswordAlertSheet.qml
        qml/ImageExportOptionsPane.qml
        qml/MarkupTextAttributesPopover.qml
        qml/AdjustColorPanel.qml
        qml/OriginalVersionBanner.qml
)

target_include_directories(ambrosia-preview PRIVATE src ../kit)

target_link_libraries(ambrosia-preview PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Pdf KF6::WindowSystem PkgConfig::CUPS
)
if(TARGET PkgConfig::EXIF)
    target_link_libraries(ambrosia-preview PRIVATE PkgConfig::EXIF)
    target_compile_definitions(ambrosia-preview PRIVATE PREVIEW_EXIF)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-preview PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-preview RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.preview.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
