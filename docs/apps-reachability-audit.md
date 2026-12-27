# Photos, Notes, Calculator & Activity Monitor Unreachable QML Audit (Round TH)

Generated alongside `bun run tools/reachability.ts` after tracing `Preferences.show("<Module>", "<TypeName>")` (which accurately marks all live `SettingsWindow.qml` files reachable) and wiring `KeywordsManagerSheet.qml` (Photos) plus `RecentlyDeletedHeader.qml` and `GridTrashFolderHeader.qml` (Notes).

**Zero files deleted.** Every remaining unreachable file is classified into one of four buckets:
- **(a)** Real surface worth wiring into this app (with a real backend behind it)
- **(b)** Belongs to another Ambrosia app
- **(c)** Duplicate of an already-working surface in this app (**includes explicit diff note vs the working version**)
- **(d)** No use here (macOS-only apps, Apple services, debug tools, or legacy hardware — removal candidate awaiting review)

## Summary Counts (185 remaining unreachable files across the 4 apps)

| App | Reachable | Unreachable | (a) Real to wire | (b) Other app | (c) Duplicate | (d) No use here |
|---|---:|---:|---:|---:|---:|---:|
| `photos` | 43 | 45 | 5 | 0 | 18 | 22 |
| `notes` | 42 | 42 | 1 | 0 | 28 | 13 |
| `calculator` | 9 | 58 | 0 | 0 | 0 | 58 |
| `activity-monitor` | 30 | 39 | 0 | 0 | 4 | 35 |
| **Subtotal** | **124** | **184** | **6** | **0** | **50** | **128** |

---

## 1. Photos (`48/88` reachable, `40` unreachable)

*Wired in Round TH*: `photos/qml/KeywordsManagerSheet.qml` (`Window ▸ Keyword Manager`, `⌘K`, backed by `Library.keywords`/`Library.setKeywords` & `Prefs.keywordCatalog`, tested inside real `PhotosWindow.qml`). `photos/qml/SettingsWindow.qml` is live via `Preferences.show("Photos", "SettingsWindow")`.
*Wired in Round TY*: `photos/qml/CollectionPickerSheet.qml` (`Image ▸ Add to ▸ Choose Album…` & context menu, backed by `Library.albums`, `Library.addToAlbum(id, paths)` & `Library.newAlbum(name, paths)` with ID-based disambiguation, real dropdown menu, and name validation, tested inside real `PhotosWindow.qml`).
*Wired in Round UF*: `photos/qml/SlideshowAuthorSidebar.qml`, `photos/qml/SlideshowDurationPane.qml`, `photos/qml/SlideshowTransitionPane.qml`, `photos/qml/SlideshowMusicSettingsPane.qml`, and `photos/qml/MusicPickerPane.qml` (`File ▸ Slideshow Settings…`, driving `Slideshow.qml`'s `fitToMusic`, `hold`, `fade`, `transitionStyle`, `transitionDirection` `U|D|L|R`, and `musicPath` via `App.scanMusicLibrary()` + `App.chooseMusicFile()`, with unidirectional parent bindings and Escape/Return handling, tested inside real `PhotosWindow.qml`).

### (a) Real Photos panes/sheets worth wiring (0)
*(All 5 slideshow authoring panes wired in Round UF.)*

### (c) Duplicates of already-working Photos surfaces (18 — working version kept)
- `photos/qml/ExportFailureSheet.qml` — **duplicate of `photos/qml/ExportResultsSheet.qml`** (both match `IPXExportFailureWindow.nib` 680×535; `ExportResultsSheet.qml` is already wired into `PhotosWindow.qml` with `window` binding, modal backdrop, Escape/Return shortcuts, and `App.reveal`, whereas `ExportFailureSheet.qml` is a standalone raw rectangle without backdrop/shortcuts).
- `photos/qml/GeneralPrefsPane.qml`, `photos/qml/ICloudPrefsPane.qml`, `photos/qml/SharedLibraryPrefsPane.qml` — **duplicates of tabs inside `photos/qml/SettingsWindow.qml`** (`SettingsWindow.qml` hosts all 3 tabs live with `Prefs`/`Library`/`App` bindings and honesty guards for unbacked Apple-only controls; these 3 are standalone nib slices with static defaults).
- `photos/qml/InfoExifSummaryCard.qml`, `photos/qml/MetadataCaptionEditor.qml`, `photos/qml/MetadataDateRow.qml`, `photos/qml/MetadataKeywordEditor.qml`, `photos/qml/MetadataTitleEditor.qml` — **duplicates of sections inside `photos/qml/InfoWindow.qml`** (`InfoWindow.qml` already binds live EXIF, title, caption, keyword chips, and date editing to `Library`; these 5 are standalone sub-card nibs without `Library` bindings).
- `photos/qml/LibraryUpgradeProgressView.qml`, `photos/qml/ResourceProgressSheet.qml` — **duplicates of `photos/qml/LibraryUpgradeSheet.qml` & `photos/qml/ActionProgressSheet.qml`** (working sheets already mounted in `PhotosWindow.qml` with cancel/progress wiring).
- `photos/qml/SmartAlbumConditionRow.qml`, `photos/qml/SmartAlbumDateCondition.qml`, `photos/qml/SmartAlbumPopupCondition.qml`, `photos/qml/SmartAlbumRangeCondition.qml`, `photos/qml/SmartAlbumTextCondition.qml` — **duplicates of rule rows inside `photos/qml/SmartAlbumSheet.qml`** (`SmartAlbumSheet.qml` already creates and evaluates live Smart Album rules against `Library.newSmartAlbum`/`updateSmartAlbum`; these 5 are standalone predicate nibs; `SmartAlbumDateCondition`/`RangeCondition` have separate date/range sub-editors not split out in `SmartAlbumSheet.qml`).
- `photos/qml/PhotoPickerBar.qml`, `photos/qml/MediaExportProgressWindow.qml` — **duplicates of `photos/qml/Toolbar.qml` & `photos/qml/ActionProgressSheet.qml`** (standalone nib chrome; no extra working backend).

### (d) No use here — macOS-only apps / Apple services / legacy hardware (22 — NOT deleted, awaiting review)
- **QuickTime Player** (9): `photos/qml/FinishingRecordingSheet.qml`, `photos/qml/GoToTimecodeSheet.qml`, `photos/qml/ImageSequenceOptionsPane.qml`, `photos/qml/LoadingClipsSheet.qml`, `photos/qml/OpenMediaLocationSheet.qml`, `photos/qml/QuickTimeAboutSheet.qml`, `photos/qml/QuickTimeJobProgressRow.qml`, `photos/qml/QuickTimeJobsWindow.qml`, `photos/qml/QuickTimePublishHeaderBar.qml`.
- **Photo Booth** (3): `photos/qml/PhotoBoothLibraryChooserSheet.qml`, `photos/qml/PhotoBoothMigrationSheet.qml`, `photos/qml/PhotoBoothProfileSheet.qml`.
- **Image Capture / Camera tether & Burst** (6 — no gphoto2/PTP tether or iOS burst stack): `photos/qml/BurstInfoSummaryCard.qml`, `photos/qml/BurstSelectionToolbar.qml`, `photos/qml/CameraImportTableHeader.qml`, `photos/qml/CameraImportWindowPane.qml`, `photos/qml/DeviceBrowserAccessoryPane.qml`, `photos/qml/DeviceBrowserSidebarRow.qml`.
- **Apple Photos Project Extensions / iCloud onboarding / What's New** (4): `photos/qml/ICloudSetupPane.qml`, `photos/qml/ProjectExtensionChooserSheet.qml`, `photos/qml/ProjectExtensionTypeRow.qml`, `photos/qml/WhatsNewSheet.qml`.

---

## 2. Notes (`43/84` reachable, `41` unreachable)

*Wired in Round TH*: `notes/qml/RecentlyDeletedHeader.qml` (mounted at the top of `NoteList.qml` when viewing Recently Deleted) and `notes/qml/GridTrashFolderHeader.qml` (mounted at the top of `NoteGallery.qml` when viewing Recently Deleted), both tested inside real `NotesWindow.qml`. `notes/qml/SettingsWindow.qml` is live via `Preferences.show("Notes", "SettingsWindow")`.
*Wired in Round UC*: `notes/qml/ImportNotesAccessory.qml` (mounted in `NotesWindow.qml` `File ▸ Import to Notes…` confirmation sheet with real `"Preserve folder structure on import"` creating parent folders via `Store.createFolder()`) and `notes/qml/NoteProgressSheet.qml` (cancellable incremental batch import progress overlay with `Stop`/`Escape` and `ImportErrorSheet` reporting on read/write/folder failures), tested inside real `NotesWindow.qml` Test 8.
*Wired in Round UF*: `notes/qml/PrintAccessoryView.qml` (mounted inside `kit/PrintPanel.qml` app options section via `notes/qml/Editing.qml` `File ▸ Print…`, driving real `Editor::exportPdf(..., options)` header/footer painting and `rewrapToFit` wrap mode, tested inside real `NotesWindow.qml` Test 8).

### (a) Real Notes panes/sheets worth wiring (0)
*(Notes PrintAccessoryView wired in Round UF.)*

### (c) Duplicates of already-working Notes surfaces (28 — working version kept)
- `notes/qml/NotesGeneralSettingsPane.qml` — **duplicate of `notes/qml/SettingsWindow.qml`** (`SettingsWindow.qml` is already live via `Preferences.show("Notes", "SettingsWindow")` with all real `Prefs` controls and honest disabled labels for unavailable iCloud/account controls).
- `notes/qml/NotePasswordEntrySheet.qml`, `notes/qml/NotePasswordChangeSheet.qml` — **duplicates of `notes/qml/LockSheet.qml` & `notes/qml/LockedNoteView.qml`** (`LockSheet.qml` already handles set/enter/remove password with real `Store.encryptNote`/`decryptNote` PBKDF2+ChaCha20-Poly1305; `NotePasswordEntrySheet` includes an unbacked `"Reset Password…"` button).
- `notes/qml/PinnedSectionHeader.qml`, `notes/qml/NoteListHeaderCell.qml`, `notes/qml/NoteGridSectionHeader.qml`, `notes/qml/GridTagsDateHeader.qml`, `notes/qml/AccountHeaderRow.qml`, `notes/qml/FolderListCellRow.qml` — **duplicates of inline headers/rows in `notes/qml/NoteList.qml`, `notes/qml/NoteGallery.qml`, and `notes/qml/Sidebar.qml`** (`NoteList.qml` already implements sticky collapsible Pinned + date headers wired to `window.pinnedShut`).
- `notes/qml/NoteListCell.qml`, `notes/qml/NoteListCellWithFolder.qml`, `notes/qml/NoteListCellWithImage.qml`, `notes/qml/NoteListCellWithImageAndFolder.qml`, `notes/qml/NoteListCellWithParticipants.qml`, `notes/qml/NoteListParticipantCell.qml`, `notes/qml/NoteListSharedFolderRow.qml`, `notes/qml/NoteListSharedImageFolderRow.qml` — **duplicates of the unified note row delegate in `notes/qml/NoteList.qml`** (single live delegate handles folder subtitle, thumbnail, pinned badge, lock icon, and drag-and-drop).
- `notes/qml/NoteEditorDateHeader.qml` — **duplicate of the live edited/created date toggle header in `notes/qml/NotePane.qml`**.
- `notes/qml/SmartFolderAttachmentsFilterRow.qml`, `notes/qml/SmartFolderChecklistsFilterRow.qml`, `notes/qml/SmartFolderDateFilterRow.qml`, `notes/qml/SmartFolderFilterRow.qml`, `notes/qml/SmartFolderFoldersFilterRow.qml`, `notes/qml/SmartFolderInclusionFilterRow.qml`, `notes/qml/SmartFolderParticipantsFilterRow.qml`, `notes/qml/SmartFolderTagFilterRow.qml` — **duplicates of rule rows inside `notes/qml/SmartFolderComposerSheet.qml`** (`SmartFolderComposerSheet.qml` already builds and saves live Smart Folders to `Store.saveSmartFolders`; `SmartFolderParticipantsFilterRow` is iCloud-collaboration-only).
- `notes/qml/AutoCompleteSuggestionRow.qml`, `notes/qml/NoteObjectSelectionSheet.qml` — **duplicates of tag/link completion popups inside `notes/qml/NotePane.qml`** (standalone nib slices without editor bindings).

### (d) No use here — other macOS apps / Apple iCloud collaboration / debug nibs (13 — NOT deleted, awaiting review)
- **Apple-internal Notes debug inspector** (1): `notes/qml/AttachmentContentInspectorPane.qml` (Apple internal `ICMAttachmentContentInspector.nib` with `"Generate PKDrawing Data"` and placeholder strings).
- **Other macOS apps misplaced in `notes/qml/`** (3): `notes/qml/DictionaryScopeBar.qml` (Dictionary.app), `notes/qml/CreateBoardNameSheet.qml` (Freeform.app), `notes/qml/StickiesMigrationSheet.qml` (macOS Stickies migration).
- **Apple iCloud Notes collaboration / CloudKit sharing & upgrade sheets** (9 — no CloudKit sharing backend): `notes/qml/ArchiveNotesPreviewPane.qml`, `notes/qml/CompatibilityBanner.qml`, `notes/qml/InvitationView.qml`, `notes/qml/NotesAllowNotificationsBanner.qml`, `notes/qml/NotesUpgradeDeviceListSheet.qml`, `notes/qml/ShareNoteSearchHeaderRow.qml`, `notes/qml/ShareNoteTitleRow.qml`, `notes/qml/WelcomeToNotesSheet.qml`, `notes/qml/WhatsNewSheet.qml`.

---

## 3. Calculator (`9/67` reachable, `58` unreachable)

**Real Calculator QML files: 9/9 (100% reachable).** Every single one of the 58 unreachable files in `calculator/qml/` is a **macOS Grapher.app** nib (`Graph*.qml`), not Calculator.

### (d) No use here — macOS Grapher.app (58 — NOT deleted, awaiting review)
All 58 files: `GraphActionProgressSheet.qml`, `GraphAdvancedPrefsPane.qml`, `GraphArrowPane.qml`, `GraphColorListSheet.qml`, `GraphConditionCountSheet.qml`, `GraphCoordinates2DPane.qml`, `GraphCoordinates3DPane.qml`, `GraphCurveDisplayPane.qml`, `GraphDefinitionInfoSheet.qml`, `GraphDefinitionTemplateSheet.qml`, `GraphEquationPaletteSheet.qml`, `GraphEquationsPrefsPane.qml`, `GraphEvaluatorInput2DPane.qml`, `GraphEvaluatorInput3DPane.qml`, `GraphEvaluatorOutputPane.qml`, `GraphEvaluatorTangentPlanePane.qml`, `GraphEvaluatorVectorDisplayPane.qml`, `GraphExportPrefsPane.qml`, `GraphFrameLimitNoEditorPane.qml`, `GraphFrameLimitRangePane.qml`, `GraphGeneralPrefsPane.qml`, `GraphGradientDisplayPane.qml`, `GraphIncrementorPane.qml`, `GraphInspectorAxisLabelPane.qml`, `GraphInspectorAxisTicksTogglePane.qml`, `GraphInspectorBoundingBoxPane.qml`, `GraphInspectorColorRangePane.qml`, `GraphInspectorContoursPane.qml`, `GraphInspectorCurveResolutionPane.qml`, `GraphInspectorMarks2DPane.qml`, `GraphInspectorMarks3DPane.qml`, `GraphInspectorNumberingPane.qml`, `GraphInspectorOdeIntegratorPane.qml`, `GraphInspectorShadowPane.qml`, `GraphInspectorShadowProjectionsPane.qml`, `GraphInspectorSurfaceOrientationPane.qml`, `GraphInspectorSurfaceResolutionPane.qml`, `GraphInspectorTicksPane.qml`, `GraphInspectorTubePane.qml`, `GraphInspectorUnitVectorPane.qml`, `GraphInspectorValueBoundsPane.qml`, `GraphInspectorVectorFieldPane.qml`, `GraphInspectorVectorMarkPane.qml`, `GraphIntegratorModeBar.qml`, `GraphIntegratorOptionsPane.qml`, `GraphInterpolatorBar.qml`, `GraphInterpolatorParamsPane.qml`, `GraphIntersectionDisplayPane.qml`, `GraphIntersectionInitialValuesPane.qml`, `GraphIntersectionOkBar.qml`, `GraphLineStylePane.qml`, `GraphNavigationPrefsPane.qml`, `GraphNumberFormatSheet.qml`, `GraphNumbersPrefsPane.qml`, `GraphParameterTablePane.qml`, `GraphRootDisplayPane.qml`, `GraphSurfaceDisplayPane.qml`, `GraphViewAnglesPanel.qml`.

---

## 4. Activity Monitor (`30/69` reachable, `39` unreachable)

**All real Activity Monitor windows and sheets are already reachable and live** (`MonitorWindow.qml`, `InspectorWindow.qml`, `CpuUsageWindow.qml`, `CpuHistoryWindow.qml`, `GpuHistoryWindow.qml`, `SampleWindow.qml`, `SampleWaitSheet.qml`), verified inside the real `Main.qml` / `MonitorWindow.qml` in `tools/gen/wired_windows.test.ts`.

### (c) Duplicates of already-working Activity Monitor surfaces (4 — working version kept)
- `activity-monitor/qml/ProcessInspectorPane.qml` — **duplicate of `activity-monitor/qml/InspectorWindow.qml`** (`InspectorWindow.qml` is a full live frameless window wired to `Sampler.inspect(pid)` / `Sampler.openFiles(pid)` / `Sampler.sampleProcess(pid)` / `Sampler.quit(pid)` across Memory, Statistics, and Open Files tabs; `ProcessInspectorPane.qml` is a standalone nib slice showing only static Memory rows plus an unbacked `"Recent hangs:"` field that Linux `/proc` does not track).
- `activity-monitor/qml/ProcessingUnitHistoryPane.qml` — **duplicate of `activity-monitor/qml/GpuHistoryWindow.qml`** (`GpuHistoryWindow.qml` is already live via `Window ▸ GPU History` `⌘4` with real per-GPU utilization time-series graphs from DRM sysfs/fdinfo; `ProcessingUnitHistoryPane.qml` is a static card container without graph drawing).
- `activity-monitor/qml/CpuUsageMeterBar.qml` — **duplicate of `activity-monitor/qml/CpuCoreMeter.qml`** (`CpuCoreMeter.qml` is already mounted in `CpuUsageWindow.qml` `⌘2` with live per-core user+system split LED segments; `CpuUsageMeterBar.qml` renders only a single-color total level).
- `activity-monitor/qml/CpuUsageDockMeter.qml` — **duplicate of `MonitorWindow.qml`'s live `publishDockIcon()` + `shell/Dock.qml` live Activity Monitor Dock telemetry** (real Dock icon draws up to 8 live user+system core columns or history sparklines via `App.updateDockIcon`, whereas `CpuUsageDockMeter.qml` is a fixed 3-column standalone nib).

### (d) No use here — macOS Terminal.app & Console.app misplaced in `activity-monitor/qml/` (35 — NOT deleted, awaiting review)
- **macOS Terminal.app** (29): `TerminalDocDirHelpPopover.qml`, `TerminalEncodingsPrefsPane.qml`, `TerminalFindPanel.qml`, `TerminalGeneralPrefsPane.qml`, `TerminalInsertBookmarkSheet.qml`, `TerminalInspectorEmptyPane.qml`, `TerminalInspectorInfoPane.qml`, `TerminalInspectorProfilePane.qml`, `TerminalKeyMappingSheet.qml`, `TerminalOpacityBlurPopover.qml`, `TerminalPickerSheet.qml`, `TerminalProfileAdvancedPrefsPane.qml`, `TerminalProfileKeyboardPrefsPane.qml`, `TerminalProfileSavePane.qml`, `TerminalProfileShellPrefsPane.qml`, `TerminalProfileTabPrefsPane.qml`, `TerminalProfileTextPrefsPane.qml`, `TerminalProfileWindowPrefsPane.qml`, `TerminalRemoteConnectionWindow.qml`, `TerminalRemoteServiceSheet.qml`, `TerminalRestoreColorBar.qml`, `TerminalRestoreProfileColorBar.qml`, `TerminalRunCommandSheet.qml`, `TerminalSaveGroupSheet.qml`, `TerminalSpacingPopover.qml`, `TerminalTitleHelpPopover.qml`, `TerminalWindowGroupsPrefsPane.qml`, `TerminalWorkingDirHelpPopover.qml`, `TerminalWorkspaceSavePane.qml`.
- **macOS Console.app** (6): `ConsoleArchiveShieldSheet.qml`, `ConsoleEmptyStreamPane.qml`, `ConsoleFiltersBar.qml`, `ConsoleMessageHeaderBar.qml`, `ConsoleReportErrorPane.qml`, `ConsoleSaveSearchSheet.qml`.
