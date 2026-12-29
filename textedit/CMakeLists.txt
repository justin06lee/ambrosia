cmake_minimum_required(VERSION 3.25)
project(ambrosia-textedit VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

# Pdf: the Print panel's pages (on Arch it comes with qt6-webengine).
# AMBROSIA_MAC_DEPS: Linux keeps all KF6/CUPS/Pdf deps strictly REQUIRED; macOS uses SDK libcups and optional Qt6Pdf/KF6.
if(APPLE)
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus)
    find_package(Qt6 QUIET COMPONENTS Pdf)
    find_package(KF6WindowSystem QUIET)
    find_package(KF6Sonnet QUIET)
    find_package(KF6Archive QUIET)
    find_library(CUPS_LIBRARY cups REQUIRED)
    add_library(PkgConfig::CUPS INTERFACE IMPORTED)
    set_target_properties(PkgConfig::CUPS PROPERTIES INTERFACE_LINK_LIBRARIES "${CUPS_LIBRARY}")
else()
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Pdf)
    find_package(KF6WindowSystem REQUIRED)
    find_package(KF6Sonnet REQUIRED)
    # A Word document is a zip (src/docx.cpp).
    find_package(KF6Archive REQUIRED)
    find_package(PkgConfig REQUIRED)
    include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
endif()
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-textedit
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-textedit PRIVATE TEXTEDIT_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
if(Qt6_VERSION VERSION_GREATER_EQUAL 6.12)
    # Qt 6.12 qmlcachegen crashes with SIGSEGV during AOT compilation of EditorWindow.qml (--only-bytecode succeeds).
    set_source_files_properties(qml/EditorWindow.qml PROPERTIES QT_QML_SKIP_CACHEGEN TRUE)
endif()
# The module is TextEditor: TextEdit is Qt Quick's own type.
# The About panel every app of ours shows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
# The Settings window's opener and controls, likewise; what it sets.
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
# The Colors and Fonts panels (../kit; screencolor.h is the eyedropper).
set_source_files_properties(../kit/ColorPanel.qml PROPERTIES QT_RESOURCE_ALIAS ColorPanel.qml)
set_source_files_properties(../kit/Colors.qml PROPERTIES QT_RESOURCE_ALIAS Colors.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/FontPanel.qml PROPERTIES QT_RESOURCE_ALIAS FontPanel.qml)
set_source_files_properties(../kit/Fonts.qml PROPERTIES QT_RESOURCE_ALIAS Fonts.qml QT_QML_SINGLETON_TYPE TRUE)
# The Print panel (../kit; printing.h is what it asks of CUPS).
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/PageSetupPanel.qml PROPERTIES QT_RESOURCE_ALIAS PageSetupPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/SavePanel.qml PROPERTIES QT_RESOURCE_ALIAS SavePanel.qml)
set_source_files_properties(../kit/Saving.qml PROPERTIES QT_RESOURCE_ALIAS Saving.qml QT_QML_SINGLETON_TYPE TRUE)
# Shared AppKit utility panels (../kit).
set_source_files_properties(../kit/SpellingPanel.qml PROPERTIES QT_RESOURCE_ALIAS SpellingPanel.qml)
set_source_files_properties(../kit/SpellingWindow.qml PROPERTIES QT_RESOURCE_ALIAS SpellingWindow.qml)
set_source_files_properties(../kit/SubstitutionsPanel.qml PROPERTIES QT_RESOURCE_ALIAS SubstitutionsPanel.qml)
set_source_files_properties(../kit/SubstitutionsWindow.qml PROPERTIES QT_RESOURCE_ALIAS SubstitutionsWindow.qml)
set_source_files_properties(../kit/DocumentTitlebarPopover.qml PROPERTIES QT_RESOURCE_ALIAS TitlebarRenamePopover.qml QT_QML_SOURCE_TYPENAME TitlebarRenamePopover)
set_source_files_properties(../kit/CustomizeToolbarSheet.qml PROPERTIES QT_RESOURCE_ALIAS CustomizeToolbarSheet.qml)
set_source_files_properties(../kit/DocumentConflictSheet.qml PROPERTIES QT_RESOURCE_ALIAS DocumentConflictSheet.qml)
set_source_files_properties(../kit/FindReplacePanel.qml PROPERTIES QT_RESOURCE_ALIAS FindReplacePanel.qml)
set_source_files_properties(../kit/MoveDocumentSheet.qml PROPERTIES QT_RESOURCE_ALIAS MoveDocumentSheet.qml)
set_source_files_properties(../kit/ProgressPanel.qml PROPERTIES QT_RESOURCE_ALIAS ProgressPanel.qml)
set_source_files_properties(../kit/SpellingLanguagesSheet.qml PROPERTIES QT_RESOURCE_ALIAS SpellingLanguagesSheet.qml)
set_source_files_properties(../kit/PdfExportAccessory.qml PROPERTIES QT_RESOURCE_ALIAS PdfExportAccessory.qml)
set_source_files_properties(../kit/SharedServerBanner.qml PROPERTIES QT_RESOURCE_ALIAS SharedServerBanner.qml)
set_source_files_properties(../kit/SharedServerView.qml PROPERTIES QT_RESOURCE_ALIAS SharedServerView.qml)
set_source_files_properties(../kit/ColorListRenameSheet.qml PROPERTIES QT_RESOURCE_ALIAS ColorListRenameSheet.qml)
set_source_files_properties(../kit/ExceptionAlertSheet.qml PROPERTIES QT_RESOURCE_ALIAS ExceptionAlertSheet.qml)
set_source_files_properties(../kit/PasswordAssistantPane.qml PROPERTIES QT_RESOURCE_ALIAS PasswordAssistantPane.qml)
set_source_files_properties(../kit/CertDisplaySheet.qml PROPERTIES QT_RESOURCE_ALIAS CertDisplaySheet.qml)
set_source_files_properties(../kit/CertGroupSheet.qml PROPERTIES QT_RESOURCE_ALIAS CertGroupSheet.qml)
set_source_files_properties(../kit/CertTrustSheet.qml PROPERTIES QT_RESOURCE_ALIAS CertTrustSheet.qml)
set_source_files_properties(../kit/ChooseIdentitySheet.qml PROPERTIES QT_RESOURCE_ALIAS ChooseIdentitySheet.qml)
set_source_files_properties(../calculator/qml/mathnotes.mjs PROPERTIES QT_RESOURCE_ALIAS qml/mathnotes.mjs)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-textedit
    URI TextEditor
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/editor.h src/editor.cpp
        src/attachments.h src/attachments.cpp
        src/tables.h src/tables.cpp
        src/docx.h src/docx.cpp
        ../kit/screencolor.h
        ../kit/printing.h ../kit/printing.cpp
        ../kit/spelling.h ../kit/spelling.cpp
        ../kit/typing.h
        ../kit/selection.h
        ../kit/saving.h ../kit/saving.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PrefCheck.qml
        ../kit/PrefPopup.qml
        ../kit/Preferences.qml
        ../kit/ColorPanel.qml
        ../kit/Colors.qml
        ../kit/FontPanel.qml
        ../kit/Fonts.qml
        ../kit/PrefRadio.qml
        ../kit/PrintPanel.qml
        ../calculator/qml/mathnotes.mjs
        ../kit/PageSetupPanel.qml
        ../kit/Printing.qml
        ../kit/SavePanel.qml
        ../kit/Saving.qml
        ../kit/SpellingPanel.qml
        ../kit/SpellingWindow.qml
        ../kit/SubstitutionsPanel.qml
        ../kit/SubstitutionsWindow.qml
        ../kit/DocumentTitlebarPopover.qml
        ../kit/CustomizeToolbarSheet.qml
        ../kit/DocumentConflictSheet.qml
        ../kit/FindReplacePanel.qml
        ../kit/MoveDocumentSheet.qml
        ../kit/ProgressPanel.qml
        ../kit/SpellingLanguagesSheet.qml
        ../kit/PdfExportAccessory.qml
        ../kit/SharedServerBanner.qml
        ../kit/SharedServerView.qml
        ../kit/ColorListRenameSheet.qml
        ../kit/ExceptionAlertSheet.qml
        ../kit/PasswordAssistantPane.qml
        ../kit/CertDisplaySheet.qml
        ../kit/CertGroupSheet.qml
        ../kit/CertTrustSheet.qml
        ../kit/ChooseIdentitySheet.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Main.qml
        qml/EditorWindow.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/FormatBar.qml
        qml/Ruler.qml
        qml/FindBar.qml
        qml/Alert.qml
        qml/LinkSheet.qml
        qml/Sheet.qml
        qml/SheetField.qml
        qml/SheetStepper.qml
        qml/SpacingSheet.qml
        qml/ListSheet.qml
        qml/StylesSheet.qml
        qml/AddStyleSheet.qml
        qml/TablePanel.qml
        qml/PropertiesPanel.qml
        qml/SelectLinePanel.qml
        qml/EncodingsPanel.qml
        qml/EncodingsView.qml
        qml/EncodingAccessory.qml
        qml/PrintPanelAccessory.qml
        qml/ScriptGeneralPrefsPane.qml
        qml/ScriptEditingPrefsPane.qml
        qml/ScriptFormattingPrefsPane.qml
        qml/ScriptHistoryPrefsPane.qml
        qml/PanelBar.qml
        qml/Segments.qml
        qml/PopUp.qml
        qml/SizeField.qml
        qml/ColorWell.qml
        qml/ColorPopup.qml
        qml/PopupMenu.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/glyphs.js
        qml/rtf.mjs
        qml/docx.mjs
        qml/odt.mjs
        qml/html.mjs
        qml/xml.mjs
        qml/ScriptSaveAccessoryPane.qml
        qml/DocumentTitlebarPopover.qml
        qml/DocumentMoveSheet.qml
        qml/AppKitFindReplacePanel.qml
        qml/SpellingLanguagesSheet.qml
        qml/DocumentConflictSheet.qml
        qml/SpellingGrammarPanel.qml
        qml/TableOptionsPanel.qml
        qml/FontSizeEditorSheet.qml
        qml/RulerMarkerInputSheet.qml
        qml/DocumentStylesSheet.qml
        qml/SelectByStyleSheet.qml
        qml/ListOptionsSheet.qml
        qml/LinkDestinationSheet.qml
        qml/TextStrokeColorsSheet.qml
        qml/TypographyStylesInspector.qml
        qml/SaveRulerNameSheet.qml
        qml/ParagraphSpacingSheet.qml
        qml/DocumentStorageAlertPopover.qml
)

target_include_directories(ambrosia-textedit PRIVATE src ../kit)

target_link_libraries(ambrosia-textedit PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-textedit PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-textedit PRIVATE KF6::WindowSystem)
endif()
if(TARGET KF6::SonnetCore)
    target_link_libraries(ambrosia-textedit PRIVATE KF6::SonnetCore)
endif()
if(TARGET KF6::Archive)
    target_link_libraries(ambrosia-textedit PRIVATE KF6::Archive)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-textedit PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-textedit RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.textedit.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
