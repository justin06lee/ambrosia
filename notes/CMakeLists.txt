cmake_minimum_required(VERSION 3.25)
project(ambrosia-notes VERSION 0.1.0 LANGUAGES CXX)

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
    find_library(CUPS_LIBRARY cups REQUIRED)
    add_library(PkgConfig::CUPS INTERFACE IMPORTED)
    set_target_properties(PkgConfig::CUPS PROPERTIES INTERFACE_LINK_LIBRARIES "${CUPS_LIBRARY}")
else()
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus Pdf)
    find_package(KF6WindowSystem REQUIRED)
    find_package(KF6Sonnet REQUIRED)
    find_package(PkgConfig REQUIRED)
    include("${CMAKE_CURRENT_SOURCE_DIR}/../kit/cups.cmake")
endif()
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-notes
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-notes PRIVATE NOTES_VERSION="${PROJECT_VERSION}")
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
# The Print panel (../kit; printing.h is what it asks of CUPS).
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/undo.mjs PROPERTIES QT_RESOURCE_ALIAS qml/undo.mjs)
set_source_files_properties(../kit/SavePanel.qml PROPERTIES QT_RESOURCE_ALIAS SavePanel.qml)
set_source_files_properties(../kit/Saving.qml PROPERTIES QT_RESOURCE_ALIAS Saving.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/SpellingPanel.qml PROPERTIES QT_RESOURCE_ALIAS SpellingPanel.qml)
set_source_files_properties(../kit/SpellingWindow.qml PROPERTIES QT_RESOURCE_ALIAS SpellingWindow.qml)
set_source_files_properties(../kit/SubstitutionsPanel.qml PROPERTIES QT_RESOURCE_ALIAS SubstitutionsPanel.qml)
set_source_files_properties(../kit/SubstitutionsWindow.qml PROPERTIES QT_RESOURCE_ALIAS SubstitutionsWindow.qml)
set_source_files_properties(../calculator/qml/mathnotes.mjs PROPERTIES QT_RESOURCE_ALIAS qml/mathnotes.mjs)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-notes
    URI Notes
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/store.h src/store.cpp
        src/crypto.h
        src/editor.h src/editor.cpp
        ../kit/printing.h ../kit/printing.cpp
        ../kit/spelling.h ../kit/spelling.cpp
        ../kit/typing.h
        ../kit/selection.h
        ../kit/saving.h ../kit/saving.cpp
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
        ../kit/undo.mjs
        ../kit/SavePanel.qml
        ../kit/Saving.qml
        ../kit/SpellingPanel.qml
        ../kit/SpellingWindow.qml
        ../kit/SubstitutionsPanel.qml
        ../kit/SubstitutionsWindow.qml
        ../calculator/qml/mathnotes.mjs
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Main.qml
        qml/NotesWindow.qml
        qml/NoteWindow.qml
        qml/Editing.qml
        qml/Shortcuts.qml
        qml/Look.qml
        qml/Appearance.qml
        qml/MenuBar.qml
        qml/TrafficLights.qml
        qml/Capsule.qml
        qml/ToolButton.qml
        qml/Toolbar.qml
        qml/Sidebar.qml
        qml/NoteList.qml
        qml/NoteGallery.qml
        qml/AttachmentsBrowser.qml
        qml/NotePane.qml
        qml/FormatMenu.qml
        qml/FindBar.qml
        qml/LinkCard.qml
        qml/LockSheet.qml
        qml/LockedNoteView.qml
        qml/FolderSheet.qml
        qml/RenameSheet.qml
        qml/AttachmentRenameSheet.qml
        qml/ImportErrorSheet.qml
        qml/LearnMoreSmartFoldersSheet.qml
        qml/LearnMoreTagsSheet.qml
        qml/SharedNotesNotifySheet.qml
        qml/CompatibilityBanner.qml
        qml/NotesUpgradeDeviceListSheet.qml
        qml/InvitationView.qml
        qml/ImportNotesAccessory.qml
        qml/NewFolderNameSheet.qml
        qml/SmartFolderComposerSheet.qml
        qml/WhatsNewSheet.qml
        qml/WelcomeToNotesSheet.qml
        qml/PrintAccessoryView.qml
        qml/SmartFolderFilterRow.qml
        qml/SmartFolderTagFilterRow.qml
        qml/PinnedSectionHeader.qml
        qml/RecentlyDeletedHeader.qml
        qml/SmartFolderDateFilterRow.qml
        qml/SmartFolderChecklistsFilterRow.qml
        qml/SmartFolderAttachmentsFilterRow.qml
        qml/SmartFolderInclusionFilterRow.qml
        qml/SmartFolderFoldersFilterRow.qml
        qml/SmartFolderParticipantsFilterRow.qml
        qml/NoteGridSectionHeader.qml
        qml/NoteEditorDateHeader.qml
        qml/NotesGeneralSettingsPane.qml
        qml/AccountHeaderRow.qml
        qml/GridTagsDateHeader.qml
        qml/AutoCompleteSuggestionRow.qml
        qml/NoteListCell.qml
        qml/NoteListCellWithFolder.qml
        qml/NoteListHeaderCell.qml
        qml/ArchiveNotesPreviewPane.qml
        qml/NoteListCellWithImage.qml
        qml/NoteListCellWithImageAndFolder.qml
        qml/NoteListCellWithParticipants.qml
        qml/GridTrashFolderHeader.qml
        qml/Alert.qml
        qml/PushButton.qml
        qml/ScrollThumb.qml
        qml/Glyph.qml
        qml/Label.qml
        qml/StickiesMigrationSheet.qml
        qml/DictionaryScopeBar.qml
        qml/glyphs.js
        qml/notes.mjs
        qml/FolderListCellRow.qml
        qml/NoteListParticipantCell.qml
        qml/AttachmentContentInspectorPane.qml
        qml/ShareNoteTitleRow.qml
        qml/ShareNoteSearchHeaderRow.qml
        qml/CreateBoardNameSheet.qml
        qml/NotesAllowNotificationsBanner.qml
        qml/NoteListSharedImageFolderRow.qml
        qml/NoteListSharedFolderRow.qml
        qml/NotePasswordChangeSheet.qml
        qml/NotePasswordEntrySheet.qml
        qml/NoteProgressSheet.qml
        qml/NoteObjectSelectionSheet.qml
)

target_include_directories(ambrosia-notes PRIVATE src ../kit)

target_link_libraries(ambrosia-notes PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-notes PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-notes PRIVATE KF6::WindowSystem)
endif()
if(TARGET KF6::SonnetCore)
    target_link_libraries(ambrosia-notes PRIVATE KF6::SonnetCore)
endif()
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-notes PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-notes RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.notes.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
