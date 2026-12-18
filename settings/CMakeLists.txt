cmake_minimum_required(VERSION 3.25)
project(ambrosia-settings VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE RelWithDebInfo)
endif()

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Qml Quick QuickControls2 DBus)
find_package(KF6WindowSystem REQUIRED)
find_package(KF6Config REQUIRED)
find_package(KF6Service REQUIRED)
find_package(KF6PulseAudioQt REQUIRED)
find_package(KF6NetworkManagerQt REQUIRED)
find_package(KF6BluezQt REQUIRED)
find_package(KF6Screen REQUIRED)
find_package(PkgConfig REQUIRED)
pkg_check_modules(PULSE REQUIRED IMPORTED_TARGET libpulse)
pkg_check_modules(CUPS REQUIRED IMPORTED_TARGET cups)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(ambrosia-settings
    src/main.cpp
)
target_compile_definitions(ambrosia-settings PRIVATE SETTINGS_VERSION="${PROJECT_VERSION}")
set_source_files_properties(qml/Look.qml qml/Panes.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# The About panel every app of ours shows, from one source (../kit).
set_source_files_properties(../kit/AboutWindow.qml PROPERTIES QT_RESOURCE_ALIAS AboutWindow.qml)
set_source_files_properties(../kit/About.qml PROPERTIES QT_RESOURCE_ALIAS About.qml QT_QML_SINGLETON_TYPE TRUE)
# The Colors panel (../kit; screencolor.h is the eyedropper).
set_source_files_properties(../kit/ColorPanel.qml PROPERTIES QT_RESOURCE_ALIAS ColorPanel.qml)
set_source_files_properties(../kit/Colors.qml PROPERTIES QT_RESOURCE_ALIAS Colors.qml QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(ambrosia-settings
    URI Settings
    VERSION 1.0
    SOURCES
        ../kit/screencolor.h
        src/app.h src/app.cpp
        src/about.h src/about.cpp
        src/sound.h src/sound.cpp
        src/wifi.h src/wifi.cpp
        src/bluetooth.h src/bluetooth.cpp
        src/nightshift.h src/nightshift.cpp
        src/preferences.h src/preferences.cpp
        src/windowing.h src/windowing.cpp
        src/dryrun.h
        src/updates.h src/updates.cpp
        src/storage.h src/storage.cpp
        src/datetime.h src/datetime.cpp
        src/region.h src/region.cpp
        src/loginitems.h src/loginitems.cpp
        src/sharing.h src/sharing.cpp
        src/network.h src/network.cpp
        src/connectiondetails.h src/connectiondetails.cpp
        src/displays.h src/displays.cpp
        src/power.h src/power.cpp
        src/accounts.h src/accounts.cpp
        src/appleaccount.h src/appleaccount.cpp
        src/privacy.h src/privacy.cpp
        src/keyboard.h src/keyboard.cpp
        src/mouse.h src/mouse.cpp
        src/trackpad.h src/trackpad.cpp
        src/kwininput.h src/kwininput.cpp
        src/printers.h src/printers.cpp
        src/access.h src/access.cpp
    QML_FILES
        ../kit/AboutWindow.qml
        ../kit/About.qml
        ../kit/ColorPanel.qml
        ../kit/Colors.qml
        qml/SettingsWindow.qml
        qml/MenuBar.qml
        qml/Appearance.qml
        qml/Look.qml
        qml/Panes.qml
        qml/Label.qml
        qml/Glyph.qml
        qml/glyphs.js
        qml/PaneIcon.qml
        qml/TrafficLights.qml
        qml/Sidebar.qml
        qml/Backing.qml
        qml/SearchField.qml
        qml/Toolbar.qml
        qml/Capsule.qml
        qml/Page.qml
        qml/HeaderBox.qml
        qml/SectionHeading.qml
        qml/Box.qml
        qml/FormRow.qml
        qml/NavRow.qml
        qml/Switch.qml
        qml/PopUpButton.qml
        qml/PopupMenu.qml
        qml/Slider.qml
        qml/Segmented.qml
        qml/PushButton.qml
        qml/HelpButton.qml
        qml/NameField.qml
        qml/GeneralPage.qml
        qml/AppleAccountPage.qml
        qml/AboutPage.qml
        qml/ControlsPage.qml
        qml/SoundPage.qml
        qml/CheckBox.qml
        qml/DeviceTable.qml
        qml/LevelMeter.qml
        qml/Spinner.qml
        qml/NetworkSignal.qml
        qml/NetworkRow.qml
        qml/WiFiPage.qml
        qml/BluetoothPage.qml
        qml/DeviceRow.qml
        qml/NetworkPage.qml
        qml/ServiceRow.qml
        qml/DisplaysPage.qml
        qml/ScaleTile.qml
        qml/Sheet.qml
        qml/AppearancePage.qml
        qml/AppearanceTile.qml
        qml/WallpaperPage.qml
        qml/WallpaperTile.qml
        qml/WallpaperPicture.qml
        qml/DockPage.qml
        qml/HotCornersSheet.qml
        qml/MenuBarPage.qml
        qml/ClockOptionsSheet.qml
        qml/NotificationsPage.qml
        qml/FocusPage.qml
        qml/SoftwareUpdatePage.qml
        qml/StoragePage.qml
        qml/DateTimePage.qml
        qml/LanguagePage.qml
        qml/LoginItemsPage.qml
        qml/SharingPage.qml
        qml/ChooserSheet.qml
        qml/PickList.qml
        qml/RadioRow.qml
        qml/DetailsSheet.qml
        qml/DisplaysAdvancedSheet.qml
        qml/NightShiftSheet.qml
        qml/MoreButton.qml
        qml/ServicePage.qml
        qml/StatusLine.qml
        qml/VpnPage.qml
        qml/EditList.qml
        qml/WiFiOtherSheet.qml
        qml/WiFiPrivateSheet.qml
        qml/WiFiAdvancedSheet.qml
        qml/InfoButton.qml
        qml/BatteryPage.qml
        qml/BatteryChart.qml
        qml/LockScreenPage.qml
        qml/PasswordPage.qml
        qml/UserPicture.qml
        qml/UsersPage.qml
        qml/PrivacyPage.qml
        qml/PrivacyAppsPage.qml
        qml/KeyboardPage.qml
        qml/MousePage.qml
        qml/TrackpadPage.qml
        qml/PrintersPage.qml
        qml/AccessibilityPage.qml
        qml/AccessibilityOptionsPage.qml
        qml/SpotlightPage.qml
        qml/SpotlightFilesSheet.qml
        qml/NewKeychainItemSheet.qml
        qml/KeychainAccessControlPane.qml
        qml/KeychainSearchListSheet.qml
        qml/AddCertificateSheet.qml
        qml/PasswordPreviewPane.qml
        qml/BluetoothTransferSheet.qml
        qml/BluetoothFileBrowserPane.qml
        qml/BluetoothErrorSheet.qml
        qml/AudioDevicePane.qml
        qml/AudioInterDevicePane.qml
        qml/BluetoothPasskeyEntrySheet.qml
        qml/BluetoothPasskeyConfirmSheet.qml
        qml/BluetoothPairPasskeyPromptSheet.qml
        qml/BluetoothPairDeviceSheet.qml
        qml/BluetoothDeviceSelectorSheet.qml
        qml/BluetoothServiceBrowserSheet.qml
        qml/BluetoothPasskeyTypeSheet.qml
        qml/BluetoothReceiveSheet.qml
        qml/PrinterSupplyLevelRow.qml
        qml/ColorProfileFirstAidPane.qml
        qml/ColorProfileHeaderPane.qml
        qml/ColorSyncDevicesPane.qml
        qml/ColorSyncProfilesPane.qml
        qml/ColorSyncCalculatorPane.qml
        qml/SystemProfileProgressSheet.qml
        qml/SystemProfilePrivacySheet.qml
        qml/KerberosChangePasswordSheet.qml
        qml/KerberosAddIdentitySheet.qml
        qml/KerberosPasswordPromptSheet.qml
        qml/KerberosDiagnosticsSheet.qml
        qml/DirectoryAuthSheet.qml
        qml/DirectoryAddNodesSheet.qml
        qml/DirectoryBsdNisSheet.qml
        qml/DirectoryLoadingSheet.qml
        qml/DirectoryRootPasswordSheet.qml
        qml/DirectoryServicesPane.qml
        qml/VoiceOverSoundPane.qml
        qml/VoiceOverAudioConfirmSheet.qml
        qml/VoiceOverNavigationPane.qml
        qml/VoiceOverTrackpadCommandsSheet.qml
        qml/VoiceOverGeneralPane.qml
        qml/VoiceOverExternalDriveSheet.qml
        qml/VoiceOverPunctuationSheet.qml
        qml/VoiceOverBrailleTableSheet.qml
        qml/VoiceOverRecognitionPane.qml
        qml/IdentityPickerSheet.qml
        qml/IdentityCreatePasswordSheet.qml
        qml/IdentityCreateAccountSheet.qml
        qml/NetworkAudioBrowserWindow.qml
        qml/PasswordAssistantPane.qml
        qml/CertificateTrustSheet.qml
        qml/ChooseIdentitySheet.qml
        qml/CertificateDisplaySheet.qml
        qml/CertificateGroupDisplaySheet.qml
        qml/WorkflowLoadingErrorsSheet.qml
        qml/WorkflowInstallerSheet.qml
        qml/WorkflowShowWhenRunBar.qml
        qml/WorkflowSmartGroupSheet.qml
        qml/WorkflowActionPromptSheet.qml
        qml/WorkflowDictationHeaderBar.qml
        qml/WorkflowLogPane.qml
        qml/WorkflowVariablesPane.qml
        qml/ScreenSaverSourcePane.qml
        qml/ScreenSaverMediaBrowserSheet.qml
        qml/BluetoothCustomPasskeySheet.qml
        qml/BluetoothSelectDeviceSheet.qml
        qml/BluetoothPasskeyDigitsView.qml
        qml/AudioMultiOutputPane.qml
        qml/AudioAggregateDevicePane.qml
        qml/CoreAudioVersionWindow.qml
        qml/InterDeviceAudioPane.qml
        qml/MidiEditConnectionsSheet.qml
        qml/MigrationLogoutPane.qml
        qml/WifiDiagnosticsLogsWindow.qml
        qml/WifiDiagnosticsReportPane.qml
        qml/WifiDiagnosticsNotConnectedPane.qml
        qml/WifiDiagnosticsScanWindow.qml
        qml/WifiDiagnosticsStatusPane.qml
        qml/CertificatePrefEditorWindow.qml
        qml/CertificateSubjectInfoPane.qml
        qml/CertificateP12PassphraseSheet.qml
        qml/KeychainPasswordPreviewBar.qml
        qml/KeychainNotePreviewBar.qml
        qml/InstallerWizardWindow.qml
        qml/InstallerPackageSelectionPane.qml
        qml/InstallerProgressPane.qml
        qml/InstallerDocumentFooterBar.qml
        qml/InstallerCustomizeFooterBar.qml
        qml/DirectoryNisConfigSheet.qml
        qml/ActiveDirectoryBindSheet.qml
        qml/LdapAdminAuthSheet.qml
        qml/ActiveDirectoryUnbindSheet.qml
        qml/LdapSearchBaseSheet.qml
        qml/LdapSearchBaseSuffixSheet.qml
        qml/ColorProfileDeviceTagPane.qml
        qml/VoiceOverQuickNavAssignSheet.qml
        qml/VoiceOverLanguageChooserSheet.qml
        qml/VoiceOverShortcutCaptureSheet.qml
        qml/VoiceOverExportBar.qml
        qml/AutomatorDictationHeaderBar.qml
        qml/AutomatorActionOptionsBar.qml
        qml/ScreenSharingBlockPrefsPane.qml
        qml/ScreenSharingDisplayPrefsPane.qml
        qml/AirPortPrefsPane.qml
        qml/AirPortRestartSheet.qml
        qml/AirPortRestoreDefaultsSheet.qml
        qml/FeedbackPrefsPane.qml
        qml/FeedbackNoSelectionPane.qml
        qml/AccessorySetupCodeSheet.qml
        qml/NetworkPasswordsSheet.qml
        qml/NewCertificatePrefSheet.qml
        qml/WifiDiagnosticsWorkingPane.qml
        qml/WifiDiagnosticsOffPane.qml
        qml/WifiDiagnosticsAssistantWindow.qml
        qml/WifiDiagnosticsDetailSheet.qml
        qml/AddPrinterDefaultPane.qml
        qml/AddPrinterIpPane.qml
        qml/AddPrinterDriverPickerSheet.qml
        qml/AddPrinterOptionsSheet.qml
        qml/NetAuthChangePasswordSheet.qml
        qml/ConnectFileServerSheet.qml
        qml/SetupConnectionModePane.qml
        qml/ProblemReportActionBar.qml
        qml/ProblemReportDetailsPane.qml
        qml/RemoteDesktopMessageSheet.qml
        qml/RemoteDesktopSendMessageSheet.qml
        qml/RemoteDesktopChatSheet.qml
        qml/FileVaultManagementSheet.qml
        qml/DictationAddLanguagesSheet.qml
        qml/CertificateKeychainPane.qml
        qml/CertificateIssuerPane.qml
        qml/CertificateDefaultCaPane.qml
        qml/CertificatePassphraseSheet.qml
        qml/DirectoryAddDomainsSheet.qml
        qml/CertificateOptionsPane.qml
        qml/RestartRecoverySheet.qml
        qml/CommandLineToolsLicenseSheet.qml
        qml/ScreenSharingConnectSheet.qml
        qml/DeviceManagementSignInPane.qml
        qml/EraseAssistantPasswordField.qml
        qml/SafariBookmarkTitleSheet.qml
        qml/SafariNewBookmarkSheet.qml
        qml/SafariBookmarkFolderSheet.qml
        qml/SafariUserAgentSheet.qml
        qml/SafariPrintOptionsPane.qml
        qml/SafariSearchPrefsPane.qml
        qml/SafariQuickWebsitesSheet.qml
        qml/SafariDownloadsPopover.qml
        qml/SafariReadingListEmptyPane.qml
        qml/SafariFavoritesEmptyPane.qml
        qml/PrintColorSyncBrowserSheet.qml
        qml/PrintCustomPaperSizesSheet.qml
        qml/PrintFaxModemPane.qml
        qml/PrinterModulesInfoSheet.qml
        qml/PrintFaxMessagePane.qml
        qml/PrintSavePdfAccessoryPane.qml
        qml/PrintPdfSecuritySheet.qml
        qml/PrintShowPresetsSheet.qml
        qml/PrintWorkflowsSheet.qml
        qml/PrintPageRangePane.qml
        qml/PrintSelectPresetsSheet.qml
        qml/PrintWatermarkPane.qml
        qml/VoiceSettingsSheet.qml
        qml/ZoomWindowOptionsSheet.qml
        qml/SpeechLanguageSelectSheet.qml
        qml/SpeechVoiceSelectSheet.qml
        qml/VoiceControlCommandsSheet.qml
        qml/VoiceOverAddPronunciationSheet.qml
        qml/MarkupSignatureDescriptionSheet.qml
        qml/ChinesePinyinPrefsPane.qml
        qml/TraditionalPinyinPrefsPane.qml
        qml/WubiInputPrefsPane.qml
        qml/AppleIdNoCodeSheet.qml
        qml/AppleIdForgotPasswordSheet.qml
        qml/VoiceOverCapsLockConfirmSheet.qml
        qml/ZhuyinInputPrefsPane.qml
        qml/CangjieInputPrefsPane.qml
        qml/SuchengInputPrefsPane.qml
        qml/AppleIdKeepUsingSheet.qml
        qml/VoiceOverAirPlayConfirmSheet.qml
        qml/ScreenSharingLockMessageSheet.qml
        qml/TouchAlternativesPrefsPane.qml
        qml/TouchControlTapConfigPane.qml
        qml/TouchControlSliderConfigPane.qml
        qml/WirelessDiagnosticsProgressPane.qml
        qml/ColorSyncDescTagPane.qml
        qml/ColorSyncMlucTagPane.qml
        qml/ColorSyncCicpTagPane.qml
        qml/TouchControlSwipeConfigPane.qml
        qml/WirelessDiagnosticsDropPane.qml
        qml/GrapherCurveDisplayPane.qml
        qml/GrapherSurfaceDisplayPane.qml
        qml/GrapherExpressionTablePane.qml
        qml/GrapherIntersectionDisplayPane.qml
        qml/WirelessDiagnosticsMonitorPane.qml
        qml/GrapherGradientDisplayPane.qml
        qml/ChessGameInfoSheet.qml
        qml/DictionaryLabelSheet.qml
        qml/ScreenSharingAccessibilitySheet.qml
        qml/GrapherFrameLimitsPane.qml
        qml/GrapherNumberFormatPane.qml
        qml/ArchiveUtilitySettingsPane.qml
        qml/ScriptEditorGeneralPane.qml
        qml/ScriptEditorEditingPane.qml
        qml/ArchivePasswordSheet.qml
        qml/ColorSyncNumbersTagPane.qml
        qml/QuartzFilterMonoSamplingPane.qml
        qml/ICloudAddFamilyOptionsPane.qml
        qml/PreviewKeywordsInspectorPane.qml
        qml/PreviewFileInfoInspectorPane.qml
        qml/PreviewSwipeCachePane.qml
        qml/PreviewTextureExportPane.qml
        qml/ICloudAddFamilyPromptPane.qml
        qml/TerminalKeyActionSheet.qml
        qml/StickiesExportFormatPane.qml
        qml/AutomatorCodeSignPane.qml
        qml/AutomatorOpenTypePane.qml
        qml/QuickTimeJobProgressSheet.qml
        qml/QuickTimeLoadingClipsSheet.qml
        qml/QuickTimePreparingVideoPane.qml
        qml/ImageBrowserMonitorPane.qml
        qml/QuartzMathInspectorPane.qml
        qml/QuartzRandomInspectorPane.qml
        qml/QuartzGradientInspectorPane.qml
        qml/QuartzSmoothInspectorPane.qml
        qml/QuartzSpriteInspectorPane.qml
        qml/QuartzImageDownloaderPane.qml
        qml/QuartzNetworkBroadcasterPane.qml
        qml/QuartzBonjourServicePane.qml
        qml/QuartzNoiseInspectorPane.qml
        qml/QuartzAudioInputPane.qml
        qml/QuartzMidiClockPane.qml
        qml/QuartzMidiNotesPane.qml
        qml/QuartzMidiControlsPane.qml
        qml/QuartzOpenAlLoopPane.qml
        qml/QuartzScreenInfoPane.qml
        qml/QuartzMidiControllersPane.qml
        qml/QuartzQuickTimePlayerPane.qml
        qml/QuartzSplitterPane.qml
        qml/QuartzNumberFormatterPane.qml
        qml/QuartzBillboardPane.qml
        qml/QuartzDemultiplexerPane.qml
        qml/QuartzFlameImagePane.qml
        qml/QuartzImageAccumulatorPane.qml
        qml/QuartzClearPane.qml
        qml/QuartzLightingPane.qml
        qml/QuartzImageLoaderPane.qml
        qml/QuartzMousePane.qml
        qml/QuartzMeshCreatorPane.qml
        qml/QuartzImageFilterPane.qml
        qml/QuartzKeyboardPane.qml
        qml/QuartzMultiplexerPane.qml
        qml/QuartzNetworkReceiverPane.qml
        qml/QuartzNetworkSynchronizerPane.qml
        qml/QuartzAppleRemotePane.qml
        qml/QuartzOscBroadcasterPane.qml
        qml/QuartzOscReceiverPane.qml
        qml/QuartzOpenGlInfoPane.qml
        qml/QuartzPhysicsPane.qml
        qml/QuartzDirectoryScannerPane.qml
        qml/QuartzTextImagePane.qml
        qml/QuartzRenderInImagePane.qml
        qml/QuartzStringFormatPane.qml
        qml/QuartzQuadricPane.qml
        qml/QuartzQueuePane.qml
        qml/QuartzTrackBallPane.qml
        qml/QuartzMeshRendererPane.qml
        qml/QuartzMeshVerticesPane.qml
        qml/QuartzOpenClConverterPane.qml
        qml/QuartzXmlDownloaderPane.qml
        qml/ICloudDriveSyncPane.qml
        qml/PppoeConnectionPane.qml
        qml/WifiClientInfoPopover.qml
        qml/WebSaveFormatAccessoryPane.qml
        qml/QuartzFilterListPane.qml
        qml/ColorSyncPrintMatchingPane.qml
        qml/SpeechLanguageChooserSheet.qml
        qml/ShortcutCaptureSheet.qml
        qml/ConsoleSaveSearchBar.qml
        qml/WebPrintOptionsAccessoryPane.qml
        qml/MidiNetworkSetupPane.qml
        qml/ColorSyncProfileTagsPane.qml
        qml/ColorSyncChromaticMatrixPane.qml
        qml/ConsoleStartStreamingPane.qml
        qml/AutomatorActionOptionsPane.qml
        qml/ImageFilterBrowserPane.qml
        qml/ColorSyncGammaTablePane.qml
        qml/DiskImageFormatOptionsPane.qml
        qml/ExtensionWebsitesAccessoryPane.qml
        qml/ImageCaptureInfoPane.qml
        qml/FontStyleColorsSheet.qml
        qml/FontStyleSelectSheet.qml
        qml/FontStyleReplaceSheet.qml
        qml/GameControllerGesturesPane.qml
        qml/ScreenSharingTransfersPane.qml
        qml/ColorPickerGrayscaleSlidersPane.qml
        qml/ColorPickerHsbSlidersPane.qml
        qml/ColorPickerCmykSlidersPane.qml
        qml/ColorPickerSlidersHeaderPane.qml
        qml/ColorSyncGammaCurvePane.qml
        qml/ColorPickerRgbSlidersPane.qml
        qml/ContactsSendUpdatesSheet.qml
        qml/ContactsPrintStylePane.qml
        qml/MarkupSignaturesPopover.qml
        qml/FeedbackFollowupBar.qml
        qml/EraseAdminAuthPane.qml
        qml/EraseTimeMachineBackupSheet.qml
        qml/IncompatibleSoftwarePane.qml
        qml/SetupAppearancePickerPane.qml
        qml/RecoveryContactsPromptPane.qml
        qml/PrintColorMatchingPane.qml
        qml/FamilyInviteMethodSheet.qml
        qml/PrinterSupplyLevelsPane.qml
        qml/WalletNotificationsSheet.qml
        qml/VoiceOverTrainingShell.qml
        qml/ScriptEventLogPane.qml
        qml/ShareAccountEmptySheet.qml
        qml/AirPortBaseSummaryPane.qml
        qml/AirPortInternetAlertPopover.qml
        qml/QuartzImageDimensionsPane.qml
        qml/QuartzPhysicsInputsPane.qml
        qml/QuartzSphereSubdivisionsPane.qml
        qml/QuartzMultitouchOptionsPane.qml
        qml/QuartzJavaScriptEditorPane.qml
        qml/CsvPasswordImportAccessoryPane.qml
        qml/QuartzPublishedPortsPane.qml
        qml/QuartzDepthBufferPane.qml
        qml/QuartzInputTypePane.qml
        qml/ImageCropZoomPopover.qml
        qml/SafariStartImportCard.qml
        qml/KeychainConfirmAccessSheet.qml
        qml/SecurityPassphrasePromptSheet.qml
        qml/SaveToBooksSheet.qml
        qml/GrapherColorListPane.qml
        qml/RecoveryKeyEntryPane.qml
        qml/PhotosUrlEntrySheet.qml
        qml/NotesShareExtensionSheet.qml
        qml/NotesUpgradeAccountSheet.qml
        qml/FeedbackAddInfoFooter.qml
        qml/QuartzTimelineEditorPane.qml
        qml/DeviceAutofillSettingsSheet.qml
        qml/DeviceBackupChangePasswordSheet.qml
        qml/DeviceAccessibilityOptionsSheet.qml
        qml/DeviceBackupUnlockSheet.qml
        qml/DeviceAdvancedSyncPane.qml
        qml/FileVaultRecoveryKeyView.qml
        qml/LocationServicesInfoSheet.qml
        qml/KerberosPasswordPolicyPopover.qml
        qml/AccountProviderPickerSheet.qml
        qml/ProfileEnrollmentSheet.qml
        qml/DirectoryEditorPane.qml
        qml/AppletProgressSheet.qml
        qml/DirectoryServicePickerSheet.qml
        qml/AccountRemovalProgressSheet.qml
        qml/ImageDescriptionEditorSheet.qml
        qml/OpenDirectoryAddServerSheet.qml
        qml/PdfExportProgressSheet.qml
        qml/ThemeChangeProgressSheet.qml
        qml/ICloudPrivacyInfoSheet.qml
        qml/MarkupCreateSignaturePopover.qml
        qml/VoiceOverElementLabelSheet.qml
        qml/JoystickKeyMappingSheet.qml
        qml/TouchAlternativesIntroSheet.qml
        qml/SafariDefaultBrowserCard.qml
        qml/AccountPasswordPromptSheet.qml
        qml/DateTimeManualPrefsPane.qml
        qml/InspectorSearchSheet.qml
        qml/ColorSyncUtilityEmptyPane.qml
        qml/SyncResetConfirmSheet.qml
        qml/GameCenterCustomInviteSheet.qml
        qml/KoreanInputPrefsPane.qml
        qml/PinyinInputPrefsPane.qml
        qml/CharacterViewerCategoriesSheet.qml
        qml/AvbVirtualEntityConfigSheet.qml
        qml/AvbChangeRequestUnsatisfiableSheet.qml
        qml/AvbMaxTransitSettingsPane.qml
        qml/AvbChangeRequestSimpleSheet.qml
        qml/AvbChangeRequestAssistantSheet.qml
        qml/ICloudSignOutPasswordSheet.qml
        qml/FeedbackSignedOutPane.qml
        qml/BluetoothPasscodeOptionsSheet.qml
        qml/AvbPtpInstanceSettingsSheet.qml
        qml/SystemUpdateProgressPane.qml
        qml/FindMySignOutPasswordSheet.qml
        qml/StartupDiskUserPickerSheet.qml
        qml/NetworkEditLocationsSheet.qml
        qml/VocabularyEditorSheet.qml
        qml/VocabularyListSheet.qml
        qml/AssistiveControlTypingPane.qml
        qml/SpokenContentPrefsPane.qml
        qml/AlternatePointerSwitchesPane.qml
        qml/SwitchReassignBar.qml
        qml/ICloudDocumentSpaceAlertView.qml
        qml/GraphEditorEmptyInspectorPane.qml
        qml/QuartzExpressionEditorPane.qml
        qml/MediaSharingPlaylistsSheet.qml
        qml/ChineseInputCodeLookupSheet.qml
        qml/ThermalWarningPane.qml
        qml/WirelessDiagnosticsSummarySheet.qml
        qml/DisplayCalibratorNamePane.qml
        qml/AudioUnitNetReceivePane.qml
        qml/AudioUnitGraphicEqPane.qml
        qml/CharacterInputCodesCard.qml
        qml/CalendarItemBrowserSheet.qml
        qml/FeedbackDaemonUtilitySheet.qml
        qml/NetworkNewConfigSheet.qml
        qml/NetworkAggregateCreateSheet.qml
        qml/RemoteManagementSettingsSheet.qml
        qml/ContentCachingPrefsPane.qml
        qml/FullKeyboardAccessPane.qml
        qml/FileSharingStopTimerSheet.qml
        qml/FileSharingSmbOptionsSheet.qml
        qml/FileSharingFolderOptionsSheet.qml
        qml/ContentCachingDnsSheet.qml
        qml/VoiceControlCommandEditorPane.qml
        qml/WifiAdvancedOptionsPane.qml
        qml/FileVaultRecoveryKeySheet.qml
        qml/FileVaultUnlockUsersPane.qml
        qml/NetworkBridgeCreateSheet.qml
        qml/NetworkVirtualInterfacesSheet.qml
        qml/FileVaultUsersContinueSheet.qml
        qml/SpeechPhraseListSheet.qml
        qml/TrackpadScrollOptionsSheet.qml
        qml/SwitchControlTimingSheet.qml
        qml/SwitchControlTypeSheet.qml
        qml/FileSharingFolderUnavailableView.qml
        qml/FileVaultManagedRecoveryKeyView.qml
        qml/BluetoothSharingDisabledSheet.qml
        qml/BluetoothHardwareOffSheet.qml
        qml/ICloudWaitForApprovalPane.qml
        qml/KeychainNewCertPrefSheet.qml
        qml/KeychainNewPasswordItemSheet.qml
        qml/KeychainAddCertificateSheet.qml
        qml/MidiNewConfigSheet.qml
        qml/MidiEditConfigsSheet.qml
        qml/BrailleAssignCommandsSheet.qml
        qml/VoiceOverReorderItemsSheet.qml
        qml/DiskUtilityLoadingDisksPane.qml
        qml/ICloudKeychainPasswordOptionPane.qml
        qml/BluetoothNoHardwareSheet.qml
        qml/AirPodsPressHoldPane.qml
        qml/AirPodsListeningModePane.qml
        qml/DeviceManagementAboutPane.qml
        qml/MarkupSignatureSourcePane.qml
        qml/GrapherConditionsSheet.qml
        qml/GenmojiSuggestionsOnboardingCard.qml
        qml/BluetoothDevicePairingSheet.qml
        qml/ICloudAccountGeneralPane.qml
        qml/NoConnectedDevicesPane.qml
        qml/DirectoryNewAttributeSheet.qml
        qml/ContactNameEditorPane.qml
        qml/AutomatorResultsView.qml
        qml/MarkupCameraSignaturePane.qml
        qml/AppleIdCompactSignInPane.qml
        qml/MessagesAppleIdSignInPane.qml
        qml/AddPreferredLanguageSheet.qml
        qml/AddInputSourceSheet.qml
        qml/InternetAccountExtensionSignInPane.qml
        qml/TextRulerAddStyleSheet.qml
        qml/TextLinkDestinationSheet.qml
        qml/TextListFormatSheet.qml
        qml/TextRulerReplaceAlertSheet.qml
        qml/FlightStatusCard.qml
        qml/CompactFlightStatusCard.qml
        qml/ICloudDriveStorageFullBanner.qml
        qml/AccessibilityVoiceSettingsSheet.qml
        qml/TranslationLanguagesSheet.qml
        qml/ResetAccountPasswordSheet.qml
        qml/TimeMachineSelectBackupDiskSheet.qml
        qml/SavedCreditCardsSheet.qml
        qml/SpotlightUnitConversionCard.qml
        qml/CreditCardEditorPane.qml
        qml/MigrationTransferSelectionSheet.qml
        qml/ScreenSharingDeclinedSheet.qml
        qml/TrackpadGestureOptionRow.qml
        qml/SafariAutoFillSettingsPane.qml
        qml/SafariSecuritySettingsPane.qml
        qml/SafariWebsiteDataSheet.qml
        qml/SafariSavedAutoFillDataSheet.qml
        qml/SafariCloudTabsPopover.qml
        qml/PreviewAdjustSizeSheet.qml
        qml/PhotosLibraryScanningView.qml
        qml/FreeformPrintAccessoryPane.qml
        qml/BackToMyMacSignInSheet.qml
        qml/PhotosParallaxSettingsSheet.qml
        qml/SafariTabsSettingsPane.qml
        qml/SafariProfileExtensionsPane.qml
        qml/SafariFeatureFlagsPane.qml
        qml/CaptiveNetworkPortalView.qml
        qml/SetupPreferredLanguagesPane.qml
        qml/ICloudKeychainOptInPane.qml
        qml/MigrationConnectionDetailsSheet.qml
        qml/AudioEntitySearchSheet.qml
        qml/LowBatteryOverlayView.qml
        qml/AirDropHeaderView.qml
        qml/FeedbackAssignTeammateSheet.qml
        qml/FeedbackTopicPickerPane.qml
        qml/FeedbackLicenseAgreementSheet.qml
        qml/AccessibilityShortcutPickerSheet.qml
        qml/WirelessDiagnosticsRunPane.qml
        qml/HelloScreenSaverOptionsSheet.qml
        qml/SafariEmptyFavoritesBanner.qml
        qml/WebAppPrivacySettingsPane.qml
        qml/WidgetSearchPane.qml
        qml/SceneKitRenderPassBar.qml
        qml/PrinterSharingSettingsPane.qml
        qml/DefaultBrowserImportSheet.qml
        qml/HeadPointerOptionsSheet.qml
        qml/InterpolationCurveInspectorPane.qml
        qml/ParticleSystemInspectorPane.qml
        qml/ImageKernelEditorPane.qml
        qml/PatchRendererInspectorPane.qml
        qml/CertificatePrefPreviewPane.qml
        qml/AudioMatrixLegendCard.qml
        qml/AccountPasswordFormPane.qml
        qml/MailItemPickerSheet.qml
        qml/MissingBurnDeviceSheet.qml
        qml/DirectoryServersListPane.qml
        qml/DirectoryUnbindAuthSheet.qml
        qml/NetworkInterfaceSummarySection.qml
        qml/EvaluateCertificatesPane.qml
        qml/ProfileRemovalPasswordSheet.qml
        qml/CertificateSigningRequestDropPane.qml
        qml/ServiceCredentialsFormRow.qml
        qml/AudioUnitConfigSection.qml
        qml/DeviceSyncOptionsPane.qml
        qml/DeviceBackupPasswordSheet.qml
        qml/DeviceManageBackupsSheet.qml
        qml/DeviceSoftwareUpdateSection.qml
        qml/KerberosCertificatePickerPopover.qml
        qml/AdvertisingPrivacyPane.qml
        qml/KerberosEmbeddedLoginForm.qml
        qml/IPodSyncOptionsPane.qml
        qml/VendorPrinterOptionsSheet.qml
        qml/ClockDomainConfigSection.qml
    RESOURCES
        art/appearance-dark.svg
        art/appearance-light.svg
        art/desktop.svg
        art/laptop.svg
        art/drive.svg
)

target_include_directories(ambrosia-settings PRIVATE src ../kit)

target_link_libraries(ambrosia-settings PRIVATE
    Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::DBus KF6::WindowSystem
    KF6::ConfigCore KF6::Service KF6::PulseAudioQt KF6::NetworkManagerQt KF6::BluezQt KF6::Screen PkgConfig::PULSE PkgConfig::CUPS crypt
)
# A window's place is kept by a private part of Qt (../kit/placing.h):
# without its headers the app builds the same and windows open anywhere.
find_package(Qt6 QUIET COMPONENTS GuiPrivate)
if(TARGET Qt6::GuiPrivate)
    target_link_libraries(ambrosia-settings PRIVATE Qt6::GuiPrivate)
endif()

include(GNUInstallDirs)
install(TARGETS ambrosia-settings RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.ambrosia.settings.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
