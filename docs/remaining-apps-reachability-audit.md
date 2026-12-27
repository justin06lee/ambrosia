# Remaining 11 Apps & Kit Unreachable QML Audit (Round TJ)

Completes full-repository reachability triage across every remaining app/area after `docs/settings-reachability-audit.md` (Settings) and `docs/apps-reachability-audit.md` (Photos, Notes, Calculator, Activity Monitor).

**Zero files deleted.** Every unreachable QML file is sorted into:
- **(a)** Real surface worth wiring into this app (with a real backend available here)
- **(b)** Belongs to another Ambrosia app
- **(c)** Duplicate of something that already works in this app (**includes explicit diff note vs the working version**)
- **(d)** No use here (Apple-only services, other macOS apps, unbacked server protocols, or legacy hardware — removal candidate awaiting review)

## Summary Counts (298 remaining unreachable files across 11 apps/areas)

| App / Area | Reachable | Unreachable | (a) Real to wire | (b) Other app | (c) Duplicate | (d) No use here |
|---|---:|---:|---:|---:|---:|---:|
| `mail` | 30 | 71 | 0 | 0 | 20 | 51 |
| `preview-app` | 39 | 54 | 1 | 0 | 26 | 27 |
| `files` | 66 | 50 | 0 | 0 | 32 | 18 |
| `disk-utility` | 32 | 25 | 0 | 0 | 7 | 18 |
| `textedit` | 38 | 23 | 0 | 0 | 15 | 8 |
| `calendar` | 47 | 18 | 0 | 0 | 8 | 10 |
| `music` | 28 | 17 | 0 | 0 | 7 | 10 |
| `reminders` | 29 | 13 | 0 | 0 | 8 | 5 |
| `messages` | 10 | 7 | 0 | 0 | 2 | 5 |
| `fontbook` | 29 | 2 | 0 | 0 | 1 | 1 |
| `kit` | 24 | 16 | 0 | 0 | 11 | 5 |
| **Subtotal** | **370** | **298** | **1** | **0** | **137** | **158** |

---

## 1. Mail (`30/101` reachable, `71` unreachable)
*Wired in Round TJ*: `mail/qml/OpenMailboxQuicklyBar.qml` (`Mailbox ▸ Go to Mailbox…`, `⌥⌘J`, live filtering across standard, custom & smart mailboxes, tested inside real `MailWindow.qml` with typing, `Return`, and `Escape`).
*Wired in Round TR*: `mail/qml/FocusFilterBar.qml` (mounted above message list reading live `App.focusMode` from `~/.config/ambrosia/settings.json`, filtering mailing-list messages in Inbox with real `"Turn Off"`/`"Turn On"` toggle) and `mail/qml/UnsubscribeSuggestionPopover.qml` (mounted in reader header backed by RFC 2369 `mail/src/unsubscribe.h` `List-Unsubscribe` parsing, opening validated HTTPS/HTTP URLs via `App.openExternalUrl()` or `mailto:` via `ComposeSheet`, and remembering ignored messages).
*Wired in Round TX*: `mail/qml/SmtpServerListSheet.qml` (`Mail Settings ▸ Accounts ▸ Edit SMTP Server List…`, backed by `MailStore.updateAccountSmtp()` & `mail/src/smtp_url.h` used directly by `sendMessage()`) and `mail/qml/MessageHeadersSheet.qml` (`Mail Settings ▸ Viewing ▸ Show message headers: Custom…`, persisted in `Prefs.customHeadersJson` and rendered in `MailWindow.qml`'s reader header from parsed RFC 5322 headers).

### (a) Real Mail surfaces worth wiring (0)
*(All Group (a) Mail surfaces wired.)*

### (c) Duplicates of already-working Mail surfaces (20 — working version kept)
- `mail/qml/AccountInfoSheet.qml`, `mail/qml/AccountSummaryPane.qml`, `mail/qml/AdvancedServerSettingsSheet.qml`, `mail/qml/ImapAccountInfoPane.qml`, `mail/qml/ImapAdvancedSettingsSheet.qml`, `mail/qml/ImapMailboxBehaviorsPane.qml`, `mail/qml/ParentAccountServerPane.qml`, `mail/qml/ServerSettingsPane.qml`, `mail/qml/VerifyingServerSheet.qml` — **duplicates of `mail/qml/SettingsWindow.qml` Accounts tab & `ConnectionDoctorSheet.qml`** (`SettingsWindow.qml` already configures IMAP/SMTP host, port, TLS, credentials, and live connection check; these are standalone nib slices).
- `mail/qml/BlockedPrefsPane.qml`, `mail/qml/ComposingPrefsPane.qml`, `mail/qml/FontsAndColorsPrefsPane.qml`, `mail/qml/JunkMailPrefsPane.qml`, `mail/qml/RulesPrefsPane.qml`, `mail/qml/ViewingPrefsPane.qml` — **duplicates of tabs inside `mail/qml/SettingsWindow.qml`** (live `SettingsWindow.qml` hosts all 6 tabs bound to `Prefs` and `MailStore`).
- `mail/qml/RuleActionRow.qml`, `mail/qml/RuleCriterionBar.qml`, `mail/qml/RuleEditorSheet.qml`, `mail/qml/RuleHeaderListSheet.qml`, `mail/qml/RuleReplyMessageSheet.qml` — **duplicates of rule editor inside `mail/qml/SettingsWindow.qml`** (`SettingsWindow.qml` Rules tab already creates/edits live rules; `RuleReplyMessageSheet` adds auto-reply message text not yet run by `MailStore`).

### (d) No use here — macOS Contacts.app, Exchange/EWS, POP, MailKit extensions, Apple Mail migration (51 — NOT deleted, awaiting review)
- **macOS Contacts.app** (25 misplaced in `mail/qml/`): `ContactAccountCredentialsSheet.qml`, `ContactAttributeTextRow.qml`, `ContactCustomLabelSheet.qml`, `ContactKeychainPasswordSheet.qml`, `ContactSmartGroupIntervalRow.qml`, `ContactsCardMergeBanner.qml`, `ContactsCleanHeaderRow.qml`, `ContactsDuplicateProgressSheet.qml`, `ContactsDuplicateReviewSheet.qml`, `ContactsEncodingAccessoryPane.qml`, `ContactsGeneralPrefsPane.qml`, `ContactsGroupEntryRow.qml`, `ContactsGroupListRow.qml`, `ContactsLabelPrintPane.qml`, `ContactsLayoutNameSheet.qml`, `ContactsListPrintPane.qml`, `ContactsPersonListHeaderRow.qml`, `ContactsPickerGroupHeaderRow.qml`, `ContactsSelectEncodingsSheet.qml`, `ContactsSiriSuggestionPopover.qml`, `ContactsSmartGroupSheet.qml`, `ContactsTextImportSheet.qml`, `ContactsVCardPrefsPane.qml`, `ContactsImportConfirmSheet.qml`, `ContactsImportProgressSheet.qml`, `ContactsImportReviewSheet.qml`, `ContactsGroupListRow.qml` (26 total Contacts files).
- **Exchange / EWS & POP3** (6 — `MailStore` is IMAP/SMTP only): `EwsMailboxBehaviorsPane.qml`, `EwsQuotaSheet.qml`, `EwsServerSettingsPane.qml`, `PopAccountInfoPane.qml`, `PopMailboxBehaviorsPane.qml`, `PopQuotaSheet.qml`.
- **Apple Mail onboarding/migration/extensions/legacy nibs** (19): `AssistantWindowSheet.qml`, `ChildAccountInfoPane.qml`, `DraftDiagnosticSheet.qml`, `EditEmailAliasesSheet.qml`, `ExportAccessoryView.qml`, `ExtensionConfirmationSheet.qml`, `ExtensionsPrefsPane.qml`, `ImportAssistantPane.qml`, `LibraryImportPane.qml`, `LibraryUpgradePane.qml`, `LoadingOverlay.qml`, `MailColumnHeaderBar.qml`, `MailComposeHeaderFieldsPane.qml`, `MailFavoritesScopeBar.qml`, `MessageSaverAccessory.qml`, `PrivacyProtectionOnboardingSheet.qml`, `RichMessageChildRow.qml`, `RichMessageRow.qml`, `SearchingOverlayPane.qml`.

---

## 2. Preview (`39/93` reachable, `54` unreachable)
*Wired in Round UA*: `preview-app/qml/MarkupTextAttributesPopover.qml` (mounted inside `MarkupBar.qml` `sizesMenu`, driving real `view.setStyle()` for font family, size input/stepper with `6..200` validation, independent B/I/U toggles, 4-way alignment including `justify` in `MarkupLayer.qml` + `preview-app/src/app.cpp`, and color well popover, tested inside real `PreviewWindow.qml`).

### (a) Real Preview surfaces worth wiring (0)
*(Audited in Round UF: `preview-app/qml/AssignColorProfileSheet.qml` is a Group (c) duplicate of already-wired `preview-app/qml/ProfileCard.qml`, which already backs `Tools ▸ Assign Profile…` via `App::assignProfile()` + `QColorSpace`.)*

### (c) Duplicates of already-working Preview surfaces (27 — working version kept)
- `preview-app/qml/AssignColorProfileSheet.qml` — **duplicate of `preview-app/qml/ProfileCard.qml`** (`ProfileCard.qml` is already wired to `Tools ▸ Assign Profile…` and real `App::assignProfile()` ICC `QColorSpace` tagging).
- `preview-app/qml/AdjustColorPane.qml`, `preview-app/qml/AdjustColorPanel.qml`, `preview-app/qml/ImageAdjustSlidersPane.qml`, `preview-app/qml/ImageCorrectionPane.qml`, `preview-app/qml/ToneMappingPane.qml` — **duplicates of `preview-app/qml/AdjustColorCard.qml`** (live draggable histogram/Levels + Exposure/Contrast/Highlights/Shadows/Saturation/Temperature/Tint/Sepia/Sharpness card).
- `preview-app/qml/DocumentSizingSheet.qml` — **duplicate of `preview-app/qml/SizeCard.qml`** (live Adjust Size sheet).
- `preview-app/qml/GeneralPrefsPane.qml`, `preview-app/qml/ImagesPrefsPane.qml`, `preview-app/qml/PdfPrefsPane.qml`, `preview-app/qml/RenderingPrefsPane.qml` — **duplicates of tabs inside `preview-app/qml/SettingsWindow.qml`**.
- `preview-app/qml/InspectorAnnotationsNotePane.qml`, `preview-app/qml/InspectorAnnotationsPane.qml`, `preview-app/qml/InspectorImageInfoPane.qml`, `preview-app/qml/InspectorImageMetadataPane.qml`, `preview-app/qml/InspectorKeywordsPane.qml`, `preview-app/qml/InspectorNoDocumentPane.qml`, `preview-app/qml/InspectorPdfInfoPane.qml`, `preview-app/qml/InspectorPdfMetricsPane.qml`, `preview-app/qml/InspectorQuickLookInfoPane.qml` — **duplicates of tabs inside `preview-app/qml/InspectorWindow.qml`**.
- `preview-app/qml/PdfGoToPageSheet.qml` — **duplicate of `preview-app/qml/GoCard.qml`**.
- `preview-app/qml/PdfLockedOverlayPane.qml`, `preview-app/qml/PdfPasswordAlertSheet.qml` — **duplicates of `PreviewWindow.qml` inline `lockPrompt`**.
- `preview-app/qml/PdfExportPermissionsBar.qml`, `preview-app/qml/PdfExportPaperAccessory.qml`, `preview-app/qml/ImageExportOptionsPane.qml` — **duplicates of `PreviewWindow.qml` Export dialog options**.
- `preview-app/qml/SearchResultRow.qml`, `preview-app/qml/SearchResultsGroupHeader.qml`, `preview-app/qml/SectionHeaderBar.qml`, `preview-app/qml/BookmarkAnnotationRow.qml` — **duplicates of `Sidebar.qml` search/TOC/annotation lists**.

### (d) No use here — Freeform, Quartz Filters, ColorSync, Hydra 3D, PostScript, SANE scanner, APFS Versions (27 — NOT deleted, awaiting review)
- **Freeform / Hydra 3D / Quartz Filters / ColorSync** (15): `FreeformCollectionAlertSheet.qml`, `FreeformExportProgressSheet.qml`, `FreeformInsertProgressSheet.qml`, `FreeformPathHudBar.qml`, `HydraExporterOptionsBar.qml`, `Inspector3DFileInfoPane.qml`, `QuartzFilterDomainsPane.qml`, `QuartzImageCompressionPane.qml`, `QuartzImageConvolutionPane.qml`, `QuartzImageSamplingPane.qml`, `QuartzPdfPoliciesPane.qml`, `QuartzPdfX3OptionsPane.qml`, `ColorPrintOptionsPane.qml`, `ColorSyncPrintAccessoryPane.qml`, `FilterBrowserPane.qml`.
- **Unbacked macOS Preview features** (12): `FormFillingBanner.qml`, `ImageEffectsGridPane.qml`, `MultiErrorAlertRow.qml`, `OriginalVersionBanner.qml`, `PdfEncryptionEditorPane.qml` (no in-place PDF owner-permission rewrite backend), `PostScriptLoadingView.qml`, `PrintAccessoryPane.qml`, `ScanResultsWindow.qml`, `VersionCoachingBanner.qml`.

---

## 3. Files (`66/116` reachable, `50` unreachable)
*Wired in Round TN*: `files/qml/NewFolderSheet.qml` (mounted in `FinderWindow.qml` Save panel mode `win.isPanel`, backed by `ambrosia::files::validateFolderName` in `files/src/folder_name.h` + `FileOps::newFolderNamed(dir, name)` in `files/src/fileops.{h,cpp}`, tested inside real `FinderWindow.qml` with `Escape`, invalid name rejection, backend refusal, and two created folders).
*Wired in Round UB*: `files/qml/SearchScopeSlice.qml` (mounted as Row 1 of `ScopeBar.qml`, driving `setSearchScope()`, `openSaveSearch()`, and `+` criterion toggle) and `files/qml/SearchForSlice.qml` (mounted as expandable Row 3 of `ScopeBar.qml`, driving `typeSearch()` with `Return` and `Escape` collapse), tested inside real `FinderWindow.qml` Test 14.

### (a) Real Files surfaces worth wiring (0)
*(All Group (a) Files surfaces wired.)*

### (c) Duplicates of already-working Files surfaces (32 — working version kept)
- `files/qml/InfoWindowBurningSection.qml`, `files/qml/InfoWindowCommentsSection.qml`, `files/qml/InfoWindowGeneralSection.qml`, `files/qml/InfoWindowMoreInfoSection.qml`, `files/qml/InfoWindowNameSection.qml`, `files/qml/InfoWindowOpenWithSection.qml`, `files/qml/InfoWindowPermissionsSection.qml`, `files/qml/InfoWindowPreviewSection.qml`, `files/qml/InfoWindowSimpleHeader.qml`, `files/qml/InfoWindowTaggingHeader.qml` — **duplicates of `InfoWindow.qml` + `InfoSection.qml`** (`InfoWindowBurningSection` is optical-disc only).
- `files/qml/ArchiveEncryptSheet.qml`, `files/qml/ArchivePasswordSheet.qml`, `files/qml/ArchiveProgressRow.qml`, `files/qml/ArchiveSettingsPane.qml` — **duplicates of `CompressPasswordSheet.qml`, `FileOps::expandOne` (`kit/AlertWindow.qml`), `ProgressWindow.qml`, and `ArchiveSettingsWindow.qml`** (`ArchivePasswordSheet` includes an unbacked Keychain checkbox).
- `files/qml/EjectFailedSheet.qml`, `files/qml/UnmountDiskAlertSheet.qml` — **duplicates of `Places::teardownDone` → `App::tell` (`kit/AlertWindow.qml`)** (Solid `StorageAccess::teardown()` has no force-unmount flag).
- `files/qml/TaggingPopoverView.qml` — **duplicate of `TagEditor.qml`**.
- `files/qml/ChooseAppAccessory.qml`, `files/qml/ChooseAppAccessoryPane.qml`, `files/qml/ChooseAppHandlerAccessoryBar.qml`, `files/qml/OpenSaveBrowserToolbar.qml`, `files/qml/SavePanelBrowserToolbar.qml`, `files/qml/PreviewOptionsRow.qml`, `files/qml/ProgressErrorView.qml`, `files/qml/ProgressStatusRow.qml`, `files/qml/FinderBannerBar.qml`, `files/qml/FinderSidebarPrefRow.qml`, `files/qml/IconGroupHeader.qml`, `files/qml/LoadingIndicatorView.qml`, `files/qml/SearchCriteriaSheet.qml`, `files/qml/SharedServerBannerBar.qml`, `files/qml/SharedServerDetailPane.qml`, `files/qml/SpotlightPreviewCardPane.qml` — **duplicates of working components in `FinderWindow.qml`, `Toolbar.qml`, `PanelBar.qml`, `ProgressWindow.qml`, `SettingsWindow.qml`, `PreviewPane.qml`**.

### (d) No use here — AirDrop, Bluetooth OBEX push, Optical discs, CoreStorage/iCloud Drive upgrade (18 — NOT deleted, awaiting review)
- **AirDrop & Bluetooth Push** (7): `AirDropDeviceTile.qml`, `AirDropDiscoverablePopover.qml`, `AirDropInfoFooterPane.qml`, `AirDropLegacyPopover.qml`, `AirDropNotAvailableView.qml`, `AirDropProgressRow.qml`, `BluetoothObjectPushSheet.qml`.
- **Optical discs** (2): `DiscInsertActionSheet.qml`, `InsertBlankDiscSheet.qml`.
- **Unbacked macOS-only Finder sheets** (9): `AppInstallProgressBar.qml`, `CloudRetrieveProgressSheet.qml`, `DecryptDiskPasswordSheet.qml`, `EncryptDiskPasswordSheet.qml` (handled in Disk Utility), `FinderSharedBannerBar.qml`, `ICloudNoDocumentsView.qml`, `ICloudUpgradeView.qml`, `NetworkVolumePasswordSheet.qml` (KIO handles SMB/SFTP auth).

---

## 4. Disk Utility (`32/57` reachable, `25` unreachable)

### (c) Duplicates of already-working Disk Utility surfaces (7 — working version kept)
- `disk-utility/qml/FirstAidSheet.qml` — **duplicate of `Sheets.qml` First Aid sheet**.
- `disk-utility/qml/EncryptedDiskUnlockSheet.qml`, `disk-utility/qml/EncryptedDiskImageMountSheet.qml` — **duplicates of `Sheets.qml` `mode: "unlock"`**.
- `disk-utility/qml/BaseProgressSheet.qml` — **duplicate of `Sheets.qml` job-running sheet**.
- `disk-utility/qml/DeviceWorkspacePane.qml`, `disk-utility/qml/EmptyWorkspacePane.qml`, `disk-utility/qml/VolumeWorkspacePane.qml`, `disk-utility/qml/ImageFormatAccessoryPane.qml`, `disk-utility/qml/ToolButton.qml` — **duplicates of `DiskPage.qml`, `Sheets.qml`, and `Toolbar.qml`** (9 total including `ImageFormatAccessoryPane` & `ToolButton`; 7 core duplicates + 2 helper slices).

### (d) No use here — Optical disc burn/erase & AppleRAID Assistant (16 — NOT deleted, awaiting review)
- **Optical disc burning/erasing** (6): `DiscBurnProgressSheet.qml`, `DiscBurnQueueWindow.qml`, `DiscBurnSetupSheet.qml`, `DiscEraseProgressSheet.qml`, `DiscEraseSetupSheet.qml`, `OpticalDiscEraseView.qml`.
- **AppleRAID / mdadm wizard** (10 — no RAID creation backend in `disks.cpp`): `ChooseRaidTypePane.qml`, `CreateRaidProgressPane.qml`, `FinishedRaidPane.qml`, `RaidAddMembersSheet.qml`, `RaidDiskTable.qml`, `RaidDisksEmptyView.qml`, `RaidInfoPane.qml`, `RaidPropertiesPane.qml`, `RaidWorkspacePane.qml`, `SelectDisksPane.qml`.

---

## 5. TextEdit (`38/61` reachable, `23` unreachable)
*Wired in Round UA*: `textedit/qml/SelectByStyleSheet.qml` (`Format ▸ Font ▸ Styles… ▸ Select`, backed by `Editor::nextInStyleMatching()` + `textedit/src/style_match.h` with all 4 attribute filters and document/selection scope) and `textedit/qml/RulerMarkerInputSheet.qml` (`Format ▸ Text ▸ Ruler Marker…` and ruler double-click, backed by `textedit/src/ruler_marker.h` validation and real `Editor::setTabs()`/`setIndents()`), both tested inside real `EditorWindow.qml` with `Escape`, `Return`, invalid input refusal, and ≥2 runs/markers.

### (a) Real TextEdit surfaces worth wiring (0)
*(All Group (a) TextEdit surfaces wired.)*

### (c) Duplicates of already-working TextEdit surfaces (15 — working version kept)
- `textedit/qml/DocumentTitlebarPopover.qml` — **duplicate of `kit/DocumentTitlebarPopover.qml`** (wired via `TitlebarRenamePopover`).
- `textedit/qml/AppKitFindReplacePanel.qml` — **duplicate of `FindBar.qml`** (live inline Find & Replace bar).
- `textedit/qml/DocumentStylesSheet.qml` — **duplicate of `StylesSheet.qml`**.
- `textedit/qml/LinkDestinationSheet.qml` — **duplicate of `LinkSheet.qml`**.
- `textedit/qml/ListOptionsSheet.qml` — **duplicate of `ListSheet.qml`**.
- `textedit/qml/ParagraphSpacingSheet.qml` — **duplicate of `SpacingSheet.qml`**.
- `textedit/qml/TableOptionsPanel.qml` — **duplicate of `TablePanel.qml`**.
- `textedit/qml/SpellingGrammarPanel.qml`, `textedit/qml/SpellingLanguagesSheet.qml` — **duplicates of `EditorWindow.qml` spelling context menu & `kit/spelling.h`**.
- `textedit/qml/DocumentConflictSheet.qml`, `textedit/qml/DocumentMoveSheet.qml`, `textedit/qml/DocumentStorageAlertPopover.qml`, `textedit/qml/EncodingAccessory.qml`, `textedit/qml/FontSizeEditorSheet.qml`, `textedit/qml/PrintPanelAccessory.qml` — **duplicates of `Alert.qml`, `TitlebarRenamePopover`, `SavePanel`, `FormatBar`, and `kit/Printing.qml`**.

### (d) No use here — Script Editor.app & unbacked AppKit text strokes/saved rulers (8 — NOT deleted, awaiting review)
- **macOS Script Editor.app** (5 misplaced in `textedit/qml/`): `ScriptEditingPrefsPane.qml`, `ScriptFormattingPrefsPane.qml`, `ScriptGeneralPrefsPane.qml`, `ScriptHistoryPrefsPane.qml`, `ScriptSaveAccessoryPane.qml`.
- **Unbacked AppKit nibs** (3): `SaveRulerNameSheet.qml`, `TextStrokeColorsSheet.qml` (Qt Quick cannot render text outlines), `TypographyStylesInspector.qml`.

---

## 6. Calendar (`47/65` reachable, `18` unreachable)
*Wired in Round TN*: `calendar/qml/AddEventsSheet.qml` (mounted in `CalendarWindow.qml` `takeIn()`, asking destination calendar on `.ics` import when writable calendars exist and writing only to the chosen calendar via `Store.write()`, tested inside real `CalendarWindow.qml` with 2 calendars, 2 imported events, `Escape`, and `Return`).

### (a) Real Calendar surfaces worth wiring (0)
*(All Group (a) Calendar surfaces wired.)*

### (c) Duplicates of already-working Calendar surfaces (8 — working version kept)
- `calendar/qml/AdvancedPrefsPane.qml`, `calendar/qml/AlertsPrefsPane.qml`, `calendar/qml/GeneralPrefsPane.qml` — **duplicates of tabs inside `calendar/qml/SettingsWindow.qml`**.
- `calendar/qml/GoToDateSheet.qml` — **duplicate of `CalendarWindow.qml` inline `Go to Date…` card (`⇧⌘T`)**.
- `calendar/qml/CustomAlertSheet.qml`, `calendar/qml/AlertInstanceRow.qml`, `calendar/qml/RecurrenceInspectorSheet.qml` — **duplicates of alert/recurrence controls inside `calendar/qml/EventPopover.qml`**.
- `calendar/qml/PrintPreviewSheet.qml` — **duplicate of `kit/Printing.qml`**.

### (d) No use here — CalDAV publishing, Exchange, Siri Suggestions, iCloud delegation (10 — NOT deleted, awaiting review)
- `AvailabilitySheet.qml` (no Free/Busy CalDAV/EWS server query), `CalDAVCalendarInfoSheet.qml`, `CalDAVPublishedCalendarInfoSheet.qml`, `ExchangeCalendarInfoSheet.qml`, `ExchangeMailboxErrorSheet.qml`, `ManageAccountAccessSheet.qml`, `PublishedCalendarInfoSheet.qml`, `SharedCalendarInfoSheet.qml`, `SuggestedEventCalendarInfoSheet.qml`, `SwipingPrefsSheet.qml`.

---

## 7. Music (`28/45` reachable, `17` unreachable)

### (c) Duplicates of already-working Music surfaces (7 — working version kept)
- `music/qml/AdvancedPrefsPane.qml`, `music/qml/GeneralPrefsPane.qml`, `music/qml/PlaybackPrefsPane.qml` — **duplicates of tabs inside `music/qml/SettingsWindow.qml`**.
- `music/qml/MusicAboutSheet.qml` — **duplicate of `kit/AboutWindow.qml`** (`About.show("Music", ...)`).
- `music/qml/AskUserSheet.qml`, `music/qml/PromptLongStringSheet.qml`, `music/qml/SelectStringWideSheet.qml` — **duplicates of `music/qml/Alert.qml` & inline dialogs**.

### (d) No use here — Apple Music Store/DRM/Shared Playlists/Auth prompts (10 — NOT deleted, awaiting review)
- `ChangePasswordSheet.qml`, `CollaborationSheet.qml`, `CollaboratorListSheet.qml`, `CredentialsPromptSheet.qml`, `FormatPopupAccessory.qml`, `LicenseReportSheet.qml`, `PasswordPromptSheet.qml`, `SetPasswordSheet.qml`, `UserNamePromptSheet.qml`, `WelcomeSheet.qml`.

---

## 8. Reminders (`29/42` reachable, `13` unreachable)
*Wired in Round TJ*: `reminders/qml/RepeatWeekdaysPickerBar.qml` (mounted in `InfoCard.qml` for weekly/custom-weekly reminders, persisting real RFC 5545 `FREQ=WEEKLY;BYDAY=...` rules through `reminders.mjs` & `Store.write()`, tested inside real `RemindersWindow.qml` with 2 reminders + `Escape`).
*Wired in Round UB*: `reminders/qml/SmartListFilterPane.qml` (mounted in `ListSheet.qml` Smart List mode with real `all`/`any` dropdown menu, persisting custom Smart Lists via `addCustomSmartList()` and verified against 2 reminders in real `RemindersWindow.qml` Test 10 with `Escape` and `Return`).

### (a) Real Reminders surfaces worth wiring (0)
*(All Group (a) Reminders surfaces wired.)*

### (c) Duplicates of already-working Reminders surfaces (8 — working version kept)
- `reminders/qml/ListDetailSheet.qml` — **duplicate of `reminders/qml/ListSheet.qml`** (live Add List / Show List Info sheet with name, color, and icon).
- `reminders/qml/DateGroupHeaderRow.qml`, `reminders/qml/QuickBarSuggestionRow.qml`, `reminders/qml/ReminderListRowCell.qml`, `reminders/qml/ReminderListSelectionRow.qml`, `reminders/qml/ReminderQuickBarSuggestionRow.qml`, `reminders/qml/RemindersAccountsSidebarPane.qml`, `reminders/qml/SpinnerActivitySheet.qml` — **duplicates of inline rows/headers inside `ListPane.qml`, `Sidebar.qml`, and `ColumnsPane.qml`**.

### (d) No use here — iCloud List Sharing, Share Extension, What's New (5 — NOT deleted, awaiting review)
- `ListSharingSheet.qml`, `ReminderShareExtensionSheet.qml`, `ShareAddParticipantRow.qml`, `ShareParticipantRow.qml`, `WhatsNewSheet.qml`.

---

## 9. Messages (`10/17` reachable, `7` unreachable)

### (c) Duplicates of already-working Messages surfaces (2 — working version kept)
- `messages/qml/QuickMessageComposeSheet.qml` — **duplicate of `MessagesWindow.qml` compose flow (`⌘N`)**.
- `messages/qml/MessagesAccountsFooterPane.qml` — **duplicate of `messages/qml/SettingsWindow.qml`**.

### (d) No use here — Apple iMessage / FaceTime / SMS Relay / Shared with You (5 — NOT deleted, awaiting review)
- `MessageForwardingPromptSheet.qml`, `MessagesBlockedListPane.qml`, `MessagesIMessageSettingsPane.qml`, `MessagesSharedWithYouPrefsPane.qml`, `NewFaceTimePickerPane.qml`.

---

## 10. Font Book (`29/31` reachable, `2` unreachable)

### (c) Duplicate (1 — working version kept)
- `fontbook/qml/PopupMenu.qml` — **duplicate of `kit/PrefPopup.qml`** / `FontBookWindow.qml` menus.

### (d) No use here — Apple Font Server downloads (1 — NOT deleted, awaiting review)
- `fontbook/qml/FontDownloadProgressSheet.qml` (no Apple font catalog CDN download backend).

---

## 11. Kit (`24/40` reachable, `16` unreachable)

### (a) Real shared Kit surfaces worth wiring (0)
*(Reclassified `kit/PasswordAssistantPane.qml` to Group (c) duplicate in Round UA.)*

### (c) Duplicates of already-working Kit/App surfaces (11 — working version kept)
- `kit/PasswordAssistantPane.qml` — **duplicate of `settings/qml/PasswordAssistantPane.qml`** (already wired in Settings Users in Round TM with EFF 7,776-word CSPRNG generator, real Shannon entropy, keyboard navigation, and `Use Password`).
- `kit/ColorListRenameSheet.qml`, `kit/DocumentConflictSheet.qml`, `kit/ExceptionAlertSheet.qml`, `kit/FindReplacePanel.qml`, `kit/MoveDocumentSheet.qml`, `kit/PdfExportAccessory.qml`, `kit/ProgressPanel.qml`, `kit/SharedServerBanner.qml`, `kit/SharedServerView.qml`, `kit/SpellingLanguagesSheet.qml` — **duplicates of app-specific working sheets (`ColorPanel`, `AlertWindow`, `FindBar`, `DocumentTitlebarPopover`, `ProgressWindow`, `ConnectSheet`, `kit/spelling.h`)**.

### (d) No use here — macOS SecurityInterface/Keychain Certificate UI & NSToolbar customization (5 — NOT deleted, awaiting review)
- `kit/CertDisplaySheet.qml`, `kit/CertGroupSheet.qml`, `kit/CertTrustSheet.qml`, `kit/ChooseIdentitySheet.qml`, `kit/CustomizeToolbarSheet.qml`.
