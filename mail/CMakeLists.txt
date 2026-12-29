cmake_minimum_required(VERSION 3.25)
project(ambrosia-mail VERSION 0.1.0 LANGUAGES CXX)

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

qt_add_executable(ambrosia-mail
    src/main.cpp
    src/shadow.cpp src/shadow.h
)
target_compile_definitions(ambrosia-mail PRIVATE MAIL_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/Prefs.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PreferencesWindow.qml PROPERTIES QT_RESOURCE_ALIAS PreferencesWindow.qml)
set_source_files_properties(../kit/Preferences.qml PROPERTIES QT_RESOURCE_ALIAS Preferences.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/PrefCheck.qml PROPERTIES QT_RESOURCE_ALIAS PrefCheck.qml)
set_source_files_properties(../kit/PrefRadio.qml PROPERTIES QT_RESOURCE_ALIAS PrefRadio.qml)
set_source_files_properties(../kit/PrefPopup.qml PROPERTIES QT_RESOURCE_ALIAS PrefPopup.qml)
set_source_files_properties(../kit/PrintPanel.qml PROPERTIES QT_RESOURCE_ALIAS PrintPanel.qml)
set_source_files_properties(../kit/Printing.qml PROPERTIES QT_RESOURCE_ALIAS Printing.qml QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(../kit/undo.mjs PROPERTIES QT_RESOURCE_ALIAS qml/undo.mjs)
set_source_files_properties(../calculator/qml/mathnotes.mjs PROPERTIES QT_RESOURCE_ALIAS qml/mathnotes.mjs)

qt_add_qml_module(ambrosia-mail
    URI Mail
    VERSION 1.0
    SOURCES
        src/app.h src/app.cpp
        src/imap_client.h src/imap_client.cpp
        src/store.h src/store.cpp
        ../kit/printing.h ../kit/printing.cpp
        ../kit/typing.h
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/PreferencesWindow.qml
        ../kit/Preferences.qml
        ../kit/PrefCheck.qml
        ../kit/PrefRadio.qml
        ../kit/PrefPopup.qml
        ../kit/PrintPanel.qml
        ../kit/Printing.qml
        ../kit/undo.mjs
        ../calculator/qml/mathnotes.mjs
        qml/Main.qml
        qml/MailWindow.qml
        qml/scheduled.mjs
        qml/Look.qml
        qml/Prefs.qml
        qml/SettingsWindow.qml
        qml/Capsule.qml
        qml/TrafficLights.qml
        qml/Sidebar.qml
        qml/Glyph.qml
        qml/MenuBar.qml
        qml/ComposeSheet.qml
        qml/AccountSheet.qml
        qml/NewMailboxSheet.qml
        qml/SmartMailboxSheet.qml
        qml/ConnectionDoctorSheet.qml
        qml/PreviousRecipientsSheet.qml
        qml/NewFavoriteSheet.qml
        qml/DeliveryFallbackSheet.qml
        qml/OutOfOfficeSheet.qml
        qml/ImapQuotaSheet.qml
        qml/DynamicErrorSheet.qml
        qml/TrackingProtectionSheet.qml
        qml/AccountSummaryPane.qml
        qml/ExportAccessoryView.qml
        qml/PrintingProgressSheet.qml
        qml/MessageSaverAccessory.qml
        qml/PopQuotaSheet.qml
        qml/EwsQuotaSheet.qml
        qml/LoadingOverlay.qml
        qml/RuleEditorSheet.qml
        qml/RuleReplyMessageSheet.qml
        qml/MessageHeadersSheet.qml
        qml/ExtensionsPrefsPane.qml
        qml/RemindMeSheet.qml
        qml/PrivacyProtectionOnboardingSheet.qml
        qml/AssistantWindowSheet.qml
        qml/BlockedPrefsPane.qml
        qml/EditEmailAliasesSheet.qml
        qml/AdvancedServerSettingsSheet.qml
        qml/ImapAdvancedSettingsSheet.qml
        qml/ImapAccountInfoPane.qml
        qml/ImapMailboxBehaviorsPane.qml
        qml/PopAccountInfoPane.qml
        qml/PopMailboxBehaviorsPane.qml
        qml/EwsMailboxBehaviorsPane.qml
        qml/ServerSettingsPane.qml
        qml/LibraryImportPane.qml
        qml/LibraryUpgradePane.qml
        qml/JunkMailPrefsPane.qml
        qml/ChildAccountInfoPane.qml
        qml/ParentAccountServerPane.qml
        qml/ImportAssistantPane.qml
        qml/ComposingPrefsPane.qml
        qml/FontsAndColorsPrefsPane.qml
        qml/ExtensionConfirmationSheet.qml
        qml/UnsubscribeSuggestionPopover.qml
        qml/ViewingPrefsPane.qml
        qml/RulesPrefsPane.qml
        qml/RuleHeaderListSheet.qml
        qml/FocusFilterBar.qml
        qml/SmtpServerListSheet.qml
        qml/OpenMailboxQuicklyBar.qml
        qml/DraftDiagnosticSheet.qml
        qml/EwsServerSettingsPane.qml
        qml/VerifyingServerSheet.qml
        qml/SearchingOverlayPane.qml
        qml/RuleCriterionBar.qml
        qml/LinkSheet.qml
        qml/ContactAccountCredentialsSheet.qml
        qml/ContactCustomLabelSheet.qml
        qml/ContactSmartGroupIntervalRow.qml
        qml/ContactKeychainPasswordSheet.qml
        qml/ContactsVCardPrefsPane.qml
        qml/ContactsGeneralPrefsPane.qml
        qml/ContactsLayoutNameSheet.qml
        qml/ContactsDuplicateProgressSheet.qml
        qml/ContactsDuplicateReviewSheet.qml
        qml/ContactsImportProgressSheet.qml
        qml/ContactsImportConfirmSheet.qml
        qml/ContactsEncodingAccessoryPane.qml
        qml/ContactsSelectEncodingsSheet.qml
        qml/ContactsImportReviewSheet.qml
        qml/ContactsTextImportSheet.qml
        qml/ContactsListPrintPane.qml
        qml/ContactsCardMergeBanner.qml
        qml/ContactsCleanHeaderRow.qml
        qml/ContactsLabelPrintPane.qml
        qml/AccountInfoSheet.qml
        qml/RuleActionRow.qml
        qml/ContactsSmartGroupSheet.qml
        qml/ContactsSiriSuggestionPopover.qml
        qml/ContactAttributeTextRow.qml
        qml/ContactsGroupEntryRow.qml
        qml/ContactsGroupListRow.qml
        qml/ContactsPersonListHeaderRow.qml
        qml/ContactsPickerGroupHeaderRow.qml
        qml/RichMessageRow.qml
        qml/RichMessageChildRow.qml
        qml/MailFavoritesScopeBar.qml
        qml/MailColumnHeaderBar.qml
        qml/MailComposeHeaderFieldsPane.qml
)

target_include_directories(ambrosia-mail PRIVATE src ../kit)
target_link_libraries(ambrosia-mail PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus Qt6::Network PkgConfig::CUPS
)
if(TARGET Qt6::Pdf)
    target_link_libraries(ambrosia-mail PRIVATE Qt6::Pdf)
endif()
if(TARGET KF6::WindowSystem)
    target_link_libraries(ambrosia-mail PRIVATE KF6::WindowSystem)
endif()
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-mail PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-mail RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.mail.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
