#!/usr/bin/env bun
import { readFileSync, writeFileSync } from "node:fs";
import { basename, resolve } from "node:path";
import { scanReachability } from "./reachability";

const ROOT = resolve(import.meta.dir, "..");

type Group = "a" | "b" | "c" | "d";

interface Entry {
    file: string;
    name: string;
    group: Group;
    bucket: string;
    note: string;
}

// Explicit (a) real Settings panes/sheets worth wiring into ambrosia-settings, ordered by priority
const GROUP_A: Record<string, { bucket: string; note: string }> = {
    // Wi-Fi
    "WifiErrorDiagnosticsSheet.qml": { bucket: "Wi-Fi", note: "Connection error sheet for WiFiPage/Network failure states" },
    "WifiSecurityMismatchSheet.qml": { bucket: "Wi-Fi", note: "Security mismatch warning when reconnecting to known SSID with changed security" },
    "WifiInfoNoticeSheet.qml": { bucket: "Wi-Fi", note: "Informational Wi-Fi notice dialog (captive portal / weak security)" },

    // Bluetooth (wired: BluetoothPasskeyEntrySheet, BluetoothNumericCompareSheet, BluetoothJustWorksSheet, BluetoothDeviceNameRow; overlapping pairing variants moved to Group (c))
    "BluetoothNumericCompareSheet.qml": { bucket: "Bluetooth", note: "Bluetooth 6-digit numeric comparison sheet (BlueZ RequestConfirmation)" },
    "BluetoothPasskeyEntrySheet.qml": { bucket: "Bluetooth", note: "Bluetooth PIN/passkey entry sheet (BlueZ RequestPasskey)" },
    "BluetoothJustWorksSheet.qml": { bucket: "Bluetooth", note: "Incoming Bluetooth Just-Works pairing confirmation (BlueZ RequestAuthorization)" },
    "BluetoothHardwareOffSheet.qml": { bucket: "Bluetooth", note: "Bluetooth adapter powered-off notice sheet" },
    "BluetoothNoHardwareSheet.qml": { bucket: "Bluetooth", note: "No Bluetooth adapter detected notice sheet" },
    "BluetoothDeviceNameRow.qml": { bucket: "Bluetooth", note: "Bluetooth device rename input row for BluetoothPage device details" },

    // Displays
    "DisplayConnectedModePane.qml": { bucket: "Displays", note: "Quick Extend / Mirror connected-display choice pane for DisplaysPage" },

    // Printers & Scanners
    "AddPrinterDefaultPane.qml": { bucket: "Printers", note: "Add Printer ▸ Default (mDNS/Bonjour & USB discovered CUPS printers)" },
    "AddPrinterIpPane.qml": { bucket: "Printers", note: "Add Printer ▸ IP (IPP/LPD/Socket address, queue, name, location)" },
    "PrinterInfoGeneralPane.qml": { bucket: "Printers", note: "Printer Options & Supplies → General tab (name, location, driver, URI) backed by CUPS" },
    "PrinterSupplyLevelRow.qml": { bucket: "Printers", note: "Single-color ink/toner supply bar row used by PrinterSupplyLevelsPane" },
    "PrinterSupplyStatusRow.qml": { bucket: "Printers", note: "Supply level OK/Unknown fallback row used by PrinterSupplyLevelsPane" },
    "PrinterUtilityActionsPane.qml": { bucket: "Printers", note: "Printer Utility tab (Print Test Page, Open Printer Web Page) backed by CUPS" },
    "PrinterSharingSettingsPane.qml": { bucket: "Printers", note: "Sharing ▸ Printer Sharing detail pane backed by CUPS cupsctl _share_printers" },
    "PrinterQueueProgressBar.qml": { bucket: "Printers", note: "Progress bar when adding a new CUPS printer queue" },
    "PrinterWebPageActionRow.qml": { bucket: "Printers", note: "Show Printer Web Page row linking to CUPS/IPP admin URL" },

    // Users & Passwords
    "AvatarCropEditorSheet.qml": { bucket: "Users", note: "User Picture avatar crop/zoom picker sheet for UsersPage" },
    "PasswordAssistantPane.qml": { bucket: "Users", note: "Password Assistant strength/generator sheet from Users ▸ Change Password" },
    "PasswordStrengthMeterBar.qml": { bucket: "Users", note: "Password entropy/strength meter bar for Change Password" },
    "ResetAccountPasswordSheet.qml": { bucket: "Users", note: "Admin reset password sheet for standard accounts in UsersPage" },

    // Keyboard & Input Sources
    "AddInputSourceSheet.qml": { bucket: "Keyboard", note: "Keyboard ▸ Input Sources ▸ Edit… ▸ + Add Input Source sheet backed by Keyboard backend" },
    "AddPreferredLanguageSheet.qml": { bucket: "Language & Region", note: "Language & Region ▸ Preferred Languages ▸ + Add Language sheet backed by Language backend" },

    // Accessibility (only Linux-backed surfaces stay here; macOS-only Accessibility panes/sheets moved to Group (d) with reasons)
    "AccessibilityShortcutPickerSheet.qml": { bucket: "Accessibility", note: "Accessibility ▸ Shortcut picker sheet (toggle which features appear in Option+Cmd+F5)" },
    "AccessibilityFlashAlertPreviewPane.qml": { bucket: "Accessibility", note: "Accessibility ▸ Audio ▸ Flash the screen preview control" },
    "AccessibilityVoiceSettingsSheet.qml": { bucket: "Accessibility", note: "Accessibility ▸ Spoken Content ▸ System Voice rate/pitch/volume sheet" },
    "MouseKeysOptionsSheet.qml": { bucket: "Accessibility", note: "Accessibility ▸ Pointer Control ▸ Mouse Keys Options sheet (kaccessrc MKDelay/MKMaxSpeed)" },

    // Network
    "NetworkServiceOrderSheet.qml": { bucket: "Network", note: "Network ▸ ⋯ ▸ Set Service Order sheet (route metric ordering via nmcli)" },

    // Lock Screen, Spotlight, Storage, Date & Time, Software Update
    "LockScreenMessageSheet.qml": { bucket: "Lock Screen", note: "Lock Screen ▸ Show a message when locked ▸ Set… editor sheet" },
    "SpotlightPrivacyEmptyListPane.qml": { bucket: "Spotlight", note: "Spotlight ▸ Search Privacy empty-list state inside SpotlightFilesSheet" },
    "StorageFilesTableHeader.qml": { bucket: "Storage", note: "Storage ▸ Documents/Files browser table header" },
    "StorageCategoryPopoverCard.qml": { bucket: "Storage", note: "Storage bar category hover popover card (name + size)" },
    "DateTimeManualPrefsPane.qml": { bucket: "Date & Time", note: "Date & Time manual calendar/clock setter when automatic time is off" },
    "SoftwareUpdatePromptSheet.qml": { bucket: "Software Update", note: "Software Update install confirmation prompt sheet" },
};

// Explicit (c) duplicates of already-working Settings pages/sheets, with exact diff notes
const GROUP_C: Record<string, { working: string; diff: string }> = {
    "BluetoothPasskeyConfirmSheet.qml": {
        working: "settings/qml/BluetoothNumericCompareSheet.qml",
        diff: "Overlapping numeric-comparison sheet for BlueZ RequestConfirmation; BluetoothNumericCompareSheet is the wired BluetoothUIServer sheet (with Ignore checkbox)",
    },
    "BluetoothPasscodePromptSheet.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml",
        diff: "Overlapping passkey prompt sheet for BlueZ RequestPasskey; BluetoothPasskeyEntrySheet is the wired IOBluetoothUI PasskeyPanel sheet",
    },
    "BluetoothPasskeyTypeSheet.qml": {
        working: "settings/qml/BluetoothPasskeyPairSheet.qml",
        diff: "Overlapping type-passkey-on-keyboard sheet; BluetoothPasskeyPairSheet is wired for BlueZ DisplayPasskey/DisplayPinCode (with Cancel only, matching BlueZ auto-complete on Return)",
    },
    "BluetoothDevicePairingSheet.qml": {
        working: "settings/qml/BluetoothPage.qml",
        diff: "Standalone device discovery & pairing sheet duplicating BluetoothPage's live Nearby Devices list + Connect/Pair flow",
    },
    "PointerDoubleClickSpeedRow.qml": {
        working: "settings/qml/AccessibilityOptionsPage.qml",
        diff: "Standalone Double-click speed slider row duplicating AccessibilityOptionsPage's pixel-matched Pointer Control slider bound to Access.doubleClickSpeed",
    },
    "MouseKeysToggleRow.qml": {
        working: "settings/qml/AccessibilityOptionsPage.qml",
        diff: "Standalone Mouse Keys toggle row duplicating AccessibilityOptionsPage's pixel-matched Pointer Control Mouse Keys switch bound to Access.mouseKeys",
    },
    "PointerSpringLoadingDelayRow.qml": {
        working: "settings/qml/AccessibilityOptionsPage.qml",
        diff: "Standalone spring-loading delay slider row duplicating AccessibilityOptionsPage's Pointer Control Spring-loading switch and delay slider bound to Preferences.all.springLoading / springLoadingSpeed",
    },
    "PasswordAssistantPanel.qml": {
        working: "settings/qml/PasswordAssistantPane.qml",
        diff: "Secondary Password Assistant panel layout duplicating PasswordAssistantPane, which is already wired into UsersPage's Change Password & Add User sheets with CSPRNG generation and EFF wordlist entropy",
    },
    "AutoLoginPasswordSheet.qml": {
        working: "settings/qml/UsersPage.qml",
        diff: "Legacy raw-password confirmation dialog for automatic login; UsersPage already wires 'Automatically log in as' to Accounts.setAutoLogin() with polkit authentication and FileVault/LUKS guard",
    },
    "WifiAdvancedOptionsPane.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Spare adds legacy 802.1X / require-admin checkboxes; working WiFiAdvancedSheet is already wired to NetworkManager.",
    },
    "WifiBrowseJoinSheet.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Spare includes a scan/browse table beside manual SSID entry; working WiFiOtherSheet handles manual hidden SSID + security + password.",
    },
    "WifiManualJoinNetworkNameRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Single extracted NIB row; working WiFiOtherSheet already has the Network Name field.",
    },
    "WifiManualJoinSecurityRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Single extracted NIB row; working WiFiOtherSheet already has the Security popup.",
    },
    "WifiManualJoinPasswordRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Single extracted NIB row; working WiFiOtherSheet already has the Password field.",
    },
    "WifiManualJoinShowPasswordRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Single extracted NIB row; working WiFiOtherSheet already has Show password.",
    },
    "WifiManualJoinUsernameRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Enterprise EAP username row; working WiFiOtherSheet covers WPA2/WPA3-PSK (enterprise EAP not yet backed).",
    },
    "WifiManualJoinIdentityRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Enterprise EAP client-cert identity row; working WiFiOtherSheet covers PSK.",
    },
    "WifiManualJoinModeRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Enterprise EAP mode row; working WiFiOtherSheet covers PSK.",
    },
    "WifiJoinIdentityRow.qml": {
        working: "settings/qml/WiFiOtherSheet.qml",
        diff: "Enterprise EAP identity row; working WiFiOtherSheet covers PSK.",
    },
    "WifiProfileIdentityRow.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Single NIB row for Wi-Fi profile editor; working WiFiAdvancedSheet manages known networks directly.",
    },
    "WifiProfileModeRow.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Single NIB row for Wi-Fi profile editor; working WiFiAdvancedSheet manages known networks directly.",
    },
    "WifiProfilePasswordRow.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Single NIB row for Wi-Fi profile editor; working WiFiAdvancedSheet manages known networks directly.",
    },
    "WifiProfileSecurityRow.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Single NIB row for Wi-Fi profile editor; working WiFiAdvancedSheet manages known networks directly.",
    },
    "WifiProfileShowPasswordRow.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Single NIB row for Wi-Fi profile editor; working WiFiAdvancedSheet manages known networks directly.",
    },
    "WifiProfileUsernameRow.qml": {
        working: "settings/qml/WiFiAdvancedSheet.qml",
        diff: "Single NIB row for Wi-Fi profile editor; working WiFiAdvancedSheet manages known networks directly.",
    },
    "BluetoothDeviceListRow.qml": {
        working: "settings/qml/DeviceRow.qml",
        diff: "Static NIB cell; working DeviceRow is already wired into BluetoothPage with live Connect/Disconnect/Battery/Forget actions.",
    },
    "BluetoothSelectDeviceSheet.qml": {
        working: "settings/qml/BluetoothPage.qml",
        diff: "Standalone device selector modal; working BluetoothPage lists live nearby BlueZ devices inline.",
    },
    "BluetoothDeviceSelectorSheet.qml": {
        working: "settings/qml/BluetoothPage.qml",
        diff: "IOBluetoothUI selector modal (duplicate of BluetoothSelectDeviceSheet); working BluetoothPage lists live nearby devices inline.",
    },
    "BluetoothPairDeviceSheet.qml": {
        working: "settings/qml/BluetoothPage.qml",
        diff: "IOBluetoothUI pairing dialog; working BluetoothPage pairs inline (except PIN/numeric comparison, listed under group a).",
    },
    "BluetoothCustomPasskeySheet.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "Legacy custom passkey variant; BluetoothPasskeyEntrySheet covers standard passkey entry.",
    },
    "BluetoothPairPasskeyPromptSheet.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "Older IOBluetoothUI passkey prompt variant; overlaps with BluetoothPasskeyEntrySheet.",
    },
    "BluetoothPasskeyDigitsView.qml": {
        working: "settings/qml/BluetoothNumericCompareSheet.qml (group a)",
        diff: "Standalone 6-digit display strip; BluetoothNumericCompareSheet includes digits + Confirm/Cancel.",
    },
    "BluetoothSmpJustWorksSheet.qml": {
        working: "settings/qml/BluetoothJustWorksSheet.qml (group a)",
        diff: "BLE SMP variant of JustWorksSheet with identical confirm/cancel semantics.",
    },
    "BluetoothSmpNumericCompareSheet.qml": {
        working: "settings/qml/BluetoothNumericCompareSheet.qml (group a)",
        diff: "BLE SMP variant of NumericCompareSheet with identical 6-digit confirmation semantics.",
    },
    "BluetoothSmpPasskeySheet.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "BLE SMP variant of PasskeyEntrySheet.",
    },
    "BluetoothPairingPasscodeSheet.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "Alternate passkey sheet layout.",
    },
    "BluetoothPairingCodeFieldRow.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "Single extracted input row for passkey entry.",
    },
    "BluetoothPairingCodeRow.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "Single extracted input row for passkey entry.",
    },
    "BluetoothPairingPinRow.qml": {
        working: "settings/qml/BluetoothPasskeyEntrySheet.qml (group a)",
        diff: "Single extracted PIN row for passkey entry.",
    },
    "BluetoothDeviceNameFieldRow.qml": {
        working: "settings/qml/BluetoothDeviceNameRow.qml (group a)",
        diff: "Alternate single-row layout for Bluetooth device name editing.",
    },
    "DateAndTimePrefContainerPane.qml": {
        working: "settings/qml/DateTimePage.qml",
        diff: "Older NIB container wrapper; working DateTimePage already shows 24h, auto time, timezone, and clock options.",
    },
    "KeyboardDictationPrefsPane.qml": {
        working: "settings/qml/KeyboardPage.qml",
        diff: "Standalone Dictation pane with language/microphone pickers; working KeyboardPage already contains the Dictation section.",
    },
    "TrackpadGestureOptionRow.qml": {
        working: "settings/qml/TrackpadPage.qml",
        diff: "Single extracted NIB row; working TrackpadPage already renders gesture rows wired to KWin/libinput.",
    },
    "AppleAccountSignInBanner.qml": {
        working: "settings/qml/AppleAccountPage.qml",
        diff: "Static sign-in banner; working AppleAccountPage already handles real iCloud sign-in/2FA/sync status.",
    },
    "AppleIdCompactSignInPane.qml": {
        working: "settings/qml/AppleAccountPage.qml",
        diff: "Compact sign-in form; working AppleAccountPage already has full sign-in form.",
    },
    "AboutApplicationPanel.qml": {
        working: "kit/AboutWindow.qml",
        diff: "Generic About box nib; kit/AboutWindow.qml is already wired across all native apps.",
    },
    "SystemAlertSheet.qml": {
        working: "kit/AlertWindow.qml",
        diff: "Generic alert nib; kit/AlertWindow.qml is already wired across apps.",
    },
    "SystemColorPanel.qml": {
        working: "kit/ColorPanelWindow.qml",
        diff: "Standalone color panel nib; kit/ColorPanelWindow.qml is already wired.",
    },
    "PreferredLanguagePickerSheet.qml": {
        working: "settings/qml/AddPreferredLanguageSheet.qml (group a)",
        diff: "Alternate preferred-language picker layout; AddPreferredLanguageSheet has the IntlPreferences search + native-name list.",
    },
    "VoiceSettingsSheet.qml": {
        working: "settings/qml/AccessibilityVoiceSettingsSheet.qml (group a)",
        diff: "Simpler voice settings sheet; AccessibilityVoiceSettingsSheet covers rate/pitch/volume.",
    },
    "PrinterSupplyLevelsPane.qml": {
        working: "settings/qml/PrintersPage.qml",
        diff: "Standalone supply-levels container duplicating PrintersPage's live CUPS supply section (which mounts PrinterSupplyLevelRow and PrinterSupplyStatusRow directly).",
    },
    "PrinterMultiColorSupplyRow.qml": {
        working: "settings/qml/PrinterSupplyLevelRow.qml",
        diff: "Tri-color cartridge bar variant; CUPS marker-levels reports one integer per channel and PrintersPage renders each with PrinterSupplyLevelRow.",
    },
    "PrinterWebPageFooterBar.qml": {
        working: "settings/qml/PrinterWebPageActionRow.qml",
        diff: "Alternate footer button bar for Show Printer Web Page; PrintersPage already wires PrinterWebPageActionRow and PrinterUtilityActionsPane.",
    },
    "ScreenSharingSettingsSheet.qml": {
        working: "settings/qml/SharingPage.qml",
        diff: "Screen Sharing sheet with unbacked macOS VNC per-user allowlist & ARD Computer Settings; SharingPage's infoSheet already toggles KDE krdpserver with live rdp:// address.",
    },
};

// Explicit (d) no-use-on-Linux reclassifications with specific reasons (never bulk-deleted)
const GROUP_D: Record<string, { bucket: string; note: string }> = {
    "FullKeyboardAccessPane.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Full Keyboard Access global OS navigation subsystem; Qt/KDE tab navigation is already in KeyboardPage.qml" },
    "KeyboardAccessCommandsPane.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Full Keyboard Access custom command binding list; no Linux/KWin backend acts on it" },
    "HoverTextOptionsSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Hover Text HUD overlay magnifier; no Linux/KWin backend acts on it" },
    "PointerCameraOptionsSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Head Pointer camera tracking; no Linux/KWin backend acts on it" },
    "PointerOptionsActionSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Alternative Pointer Actions / facial expressions; no Linux/KWin backend acts on it" },
    "PointerControlOptionsPane.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Pointer Control wrapper; Linux-backed controls (Double-click speed, Spring-loading, Mouse Keys, Pointer size, Shake-to-locate) are already in AccessibilityOptionsPage.qml" },
    "TrackpadScrollOptionsSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Trackpad scrolling inertia sheet; libinput has no inertia toggle and scroll/drag/tap are already in TrackpadPage.qml & AccessibilityOptionsPage.qml" },
    "SpeakPointerOptionsSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Spoken Content 'Speak item under pointer'; no Linux accessibility daemon acts on it" },
    "SpokenContentOptionsSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Spoken Content highlight/controller HUD options; no Linux daemon acts on them" },
    "SpokenContentPrefsPane.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Spoken Content sub-pane; Linux spd-say/espeak-ng rate & volume are already wired in AccessibilityPage.qml & AccessibilityVoiceSettingsSheet.qml" },
    "SpokenContentTypingFeedbackSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS per-character/word typing speech feedback; no Linux daemon acts on it" },
    "SpeechPhraseListSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS Spoken Content custom pronunciation dictionary; spd-say/espeak-ng have no system-wide dictionary config" },
    "SpeechVoiceSelectSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS AVSpeechSynthesizer multi-voice catalog; kit/speech.h uses default spd-say/espeak-ng voice only" },
    "SpeechLanguageSelectSheet.qml": { bucket: "Accessibility (no Linux/KWin backend)", note: "macOS speech voice-language catalog; unbacked without multi-voice TTS catalog" },
    "PrinterSharingAccessCell.qml": { bucket: "Printers (no CUPS per-user ACL)", note: "Per-user printer access cell; CUPS _share_printers / printer-is-shared applies network-wide, not per local user" },
    "AddPrinterDriverPickerSheet.qml": { bucket: "Printers (driverless IPP Everywhere only)", note: "Manual PPD driver picker; Printers::add() only supports driverless AirPrint / IPP Everywhere (-m everywhere)" },
    "AddPrinterOptionsSheet.qml": { bucket: "Printers (driverless IPP Everywhere only)", note: "PPD installable hardware options sheet; unbacked without PPD driver selection" },
    "WifiWpsPinSheet.qml": { bucket: "Wi-Fi (WPS deprecated/unbacked)", note: "WPS PIN pairing sheet; deprecated/insecure and unbacked in settings/src/wifi.cpp" },
    "FileSharingFolderOptionsSheet.qml": { bucket: "Sharing (no SMB/NAT daemon backend)", note: "SMB shared folder permissions sheet; File Sharing has no Linux backend and is honestly marked Not available in SharingPage.qml" },
    "FileSharingSmbOptionsSheet.qml": { bucket: "Sharing (no SMB/NAT daemon backend)", note: "SMB protocol options sheet; no Samba management backend in Sharing" },
    "FileSharingStopTimerSheet.qml": { bucket: "Sharing (no SMB/NAT daemon backend)", note: "SMB client disconnect countdown alert; no Samba management backend in Sharing" },
    "InternetSharingServicePane.qml": { bucket: "Sharing (no SMB/NAT daemon backend)", note: "macOS Internet Sharing (NAT/hotspot) pane; no backend in Sharing and honestly marked Not available in SharingPage.qml" },
    "NetworkEditLocationsSheet.qml": { bucket: "Network (macOS Locations / delegated to KCM)", note: "macOS Network Locations switcher; NetworkManager has no equivalent locations profile concept" },
    "NetworkNewConfigSheet.qml": { bucket: "Network (macOS Locations / delegated to KCM)", note: "New interface/VPN configuration modal; NetworkPage delegates Add Service/VPN to KDE kcm_networkmanagement" },
    "NetworkVirtualInterfacesSheet.qml": { bucket: "Network (macOS Locations / delegated to KCM)", note: "Virtual interfaces (bridge/VLAN/bond) list; delegated to KDE kcm_networkmanagement" },
    "NetworkBridgeCreateSheet.qml": { bucket: "Network (macOS Locations / delegated to KCM)", note: "Bridge interface creator; delegated to KDE kcm_networkmanagement" },
    "NetworkAggregateCreateSheet.qml": { bucket: "Network (macOS Locations / delegated to KCM)", note: "Link Aggregate (bond) creator; delegated to KDE kcm_networkmanagement" },
    "AppDataAccessPrivacySheet.qml": { bucket: "Privacy & Security (macOS TCC prompt)", note: "macOS TCC app-hosted 'Open System Settings' prompt sheet; portal/Flatpak permissions live in PrivacyAppsPage.qml" },
    "PrivacyAccessGrantNotice.qml": { bucket: "Privacy & Security (macOS TCC prompt)", note: "macOS TCC app-hosted instruction notice; not a System Settings pane" },
};

function classifyFile(filePath: string): Entry {
    const name = basename(filePath);
    if (GROUP_A[name]) {
        return { file: filePath, name, group: "a", bucket: GROUP_A[name].bucket, note: GROUP_A[name].note };
    }
    if (GROUP_C[name]) {
        return {
            file: filePath,
            name,
            group: "c",
            bucket: `Duplicate of ${GROUP_C[name].working}`,
            note: GROUP_C[name].diff,
        };
    }
    if (GROUP_D[name]) {
        return {
            file: filePath,
            name,
            group: "d",
            bucket: GROUP_D[name].bucket,
            note: GROUP_D[name].note,
        };
    }

    const text = readFileSync(filePath, "utf8");
    const header = text.split("\n").slice(0, 8).join(" ");

    // (b) Belongs to another Ambrosia app
    const bRules: Array<[RegExp, string]> = [
        [/^(Mail|EmailAccount)[A-Z]/, "mail"],
        [/^(Preview|Pdf|Markup|Annotation)[A-Z]/, "preview-app"],
        [/^(Info[A-Z]|Archive[A-Z]|Finder[A-Z]|ClipboardInfo|ChooseApplication|DuplicateItem|NetAuthChangePassword|QuickLook|QuickAction|LocalSavePanel|FileSharingFolderUnavailable|ServerBrowser|ServerConnections|ConnectedClient|ConnectedGuest)/, "files"],
        [/^(StorageDeviceWorkspace|StorageVolumeWorkspace|Disk[A-Z]|Erase[A-Z])/, "disk-utility"],
        [/^(Photos|PhotoBook|PictureTaker|MediaClip|MediaEmpty|MediaLibrary|ImageBrowser|ImageCrop|ImageDescription)/, "photos"],
        [/^(Notes|Stickies)[A-Z]/, "notes"],
        [/^(Calendar|SuggestedEvent)[A-Z]/, "calendar"],
        [/^Reminders[A-Z]/, "reminders"],
        [/^Messages[A-Z]/, "messages"],
        [/^(Music|Tv|MediaProduct|MediaTrack|TracklistArtwork)[A-Z]/, "music"],
        [/^(Font[A-Z]|AppKitMiniTypeface|InspectorBarTypeface)/, "fontbook"],
        [/^(Text[A-Z]|AppKitFindSearchBar|AppKitTextRuler|InspectorBarStyle|RulerMarker)/, "textedit"],
        [/^(ActivityMonitor|ProcessInspector|LowMemoryForceQuit)/, "activity-monitor"],
        [/^(SpotlightCalculation|SpotlightSearchTable|SpotlightSubItem|SpotlightUnitConversion|Screenshot[A-Z]|LowBatteryOverlay|UserNotification|FastUserSwitch|ForceQuitApps|EmojiSkinTone|NotificationWidget|WidgetSearch|LogoutRetry|ConnectedUsersShutdown|NetworkMenuTimer|ScreenRecordingModeBar|PointerLockBannerBar)/, "shell"],
        [/^(Color[A-Z]|Print[A-Z]|PageSetupDialog|DocumentExportProgress|SignatureDescription|CustomizeToolbar|ToolbarOrdering|PrinterCharge|PrinterFeatureSets|PrinterFind|PrinterGeneric|PrinterInstallable|PrinterModules|PrinterSoftware|AutoFillContact|Lookup[A-Z])/, "kit (shared panels / print dialog)"],
        [/^Terminal[A-Z]/, "session / Terminal (Konsole)"],
        [/^Installer[A-Z]/, "shell / Installer"],
    ];

    for (const [re, target] of bRules) {
        if (re.test(name)) {
            return {
                file: filePath,
                name,
                group: "b",
                bucket: target,
                note: `Landed in settings/qml/ during NIB extraction; domain belongs to ${target}`,
            };
        }
    }

    // Also check header comments for Ambrosia apps not matched by filename prefix
    if (/Mail\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "mail", note: "Mail.app NIB landed in settings/qml/" };
    if (/Preview\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "preview-app", note: "Preview.app NIB landed in settings/qml/" };
    if (/Finder\.app|Archive Utility/i.test(header)) return { file: filePath, name, group: "b", bucket: "files", note: "Finder/Archive Utility NIB landed in settings/qml/" };
    if (/Disk Utility|StorageUI/i.test(header)) return { file: filePath, name, group: "b", bucket: "disk-utility", note: "Disk Utility NIB landed in settings/qml/" };
    if (/Photos\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "photos", note: "Photos.app NIB landed in settings/qml/" };
    if (/Notes\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "notes", note: "Notes.app NIB landed in settings/qml/" };
    if (/Calendar\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "calendar", note: "Calendar.app NIB landed in settings/qml/" };
    if (/Reminders\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "reminders", note: "Reminders.app NIB landed in settings/qml/" };
    if (/Messages\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "messages", note: "Messages.app NIB landed in settings/qml/" };
    if (/Music\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "music", note: "Music.app NIB landed in settings/qml/" };
    if (/TextEdit\.app/i.test(header)) return { file: filePath, name, group: "b", bucket: "textedit", note: "TextEdit.app NIB landed in settings/qml/" };
    if (/Activity Monitor/i.test(header)) return { file: filePath, name, group: "b", bucket: "activity-monitor", note: "Activity Monitor NIB landed in settings/qml/" };
    if (/Font Book|NSFontPanel/i.test(header)) return { file: filePath, name, group: "b", bucket: "fontbook", note: "Font Book / Font Panel NIB landed in settings/qml/" };
    if (/PrintingPrivate|PMPrinterInfo|Print Center/i.test(header)) return { file: filePath, name, group: "b", bucket: "kit (shared panels / print dialog)", note: "Print dialog / Print Center NIB landed in settings/qml/" };
    if (/ColorPanel|ColorSync/i.test(header) && !/DisplayCalibrator/i.test(name)) return { file: filePath, name, group: "b", bucket: "kit (shared panels / print dialog)", note: "Color Panel NIB landed in settings/qml/" };

    // (d) No use here — categorize cleanly by macOS-only app / Apple service / legacy hardware
    const dRules: Array<[RegExp, string]> = [
        [/^(Automator|Workflow|FolderActions)[A-Z]/, "Automator / macOS Workflows"],
        [/^(Quartz|Vfx|OpenCl|Graph[A-Z]|DateFormatterInspector|AutoLayoutInspector)/, "Quartz Composer / VFX / Dev Tools"],
        [/^(Safari|Web[A-Z]|Browser[A-Z]|CreateBrowser|AddBookmark|PrivateBrowsing)/, "Safari / WebKit"],
        [/^Grapher[A-Z]/, "Grapher.app"],
        [/^(Audio|Avb|Midi|SoundBank|ClockDomain|CreateAudioTap|NetworkAudioBrowser|NetworkInterfaceSummary)/, "Audio MIDI Setup / CoreAudio AU / AVB"],
        [/^(GameCenter|Game[A-Z]|Challenge[A-Z]|Chess[A-Z])/, "Game Center / Chess"],
        [/^(VoiceControl|VoiceOver|SwitchControl|Braille|HeadPointer|AlternatePointer|AssistiveControl|PanelEditor|AccessibilityAppAction|AccessibilityScriptAction|AccessibilityTextAction|AccessibilityOnboarding|AccessibilityTransient|AccessibilityAlert|ShortcutCapture|SpeechActions|SpeechDisambiguation|SpeechDownload|SpeechLanguageChooser|SpeechLicense|Dictation[A-Z]|Vocabulary)/, "VoiceOver Utility / Voice Control / Switch Control / DictationServices"],
        [/^(Device[A-Z]|Sync[A-Z]|MediaAuth)/, "iOS/iPadOS Device Sync & Activation"],
        [/^(AirDrop|AirPlay|Airport|AirPort|BaseStation|SingleBand|DualBand|EthernetLinkHover|CaptiveNetwork|Wireless[A-Z]|WifiDiagnostics|WifiClientInfo|WifiAssistant|WifiCreateNetwork|WifiHostSecurity|WifiLimitedNetwork|WifiLockdownMode|WifiNetworkSelector|NetworkPasswords|ExpansionSlot)/, "AirDrop / AirPlay / AirPort Utility / Wireless Diagnostics"],
        [/^(Account[A-Z]|AppleId|AppStore|Cloud[A-Z]|Icloud[A-Z]|ICloud[A-Z]|InternetAccount|Recovery[A-Z]|TrustedDevice|TwoStep|VerificationCode|Family[A-Z]|Downtime|ScreenTime|FindMy|CareSupport|PrivateRelay|HideMyEmail|Wallet|Siri[A-Z]|Genmoji|ShareAccount|ShareLocation|AdvertisingPrivacy|GoogleAccount|FederatedBrowser|StoreSignIn|SaveToBooks|HomeSharing|MediaSharing)/, "Apple Account / iCloud+ / Screen Time / Family Sharing / Find My / Siri / Wallet"],
        [/^(Feedback[A-Z]|ProblemReport|NetworkRequestsDebugger|Console[A-Z]|SystemProfile|ThermalWarning|ExceptionAlert)/, "Feedback Assistant / Console / System Information / Apple Diagnostics"],
        [/^(Keychain|Certificate|Cert[A-Z]|AddCertificate|NewCertificate|NewKeychain|Kerberos|SmartCard|PlatformSso|PasswordAutoFill|PasswordChangeLoading|PasswordPreview|LocalAuth|Authorization|Authorizing|AdminCredential|Identity[A-Z]|Login[A-Z]|SecuritySetPassword|GatekeeperVerify|FirmwareWarning|LegacyAccessKey)/, "Keychain Access / Certificates / Kerberos / Platform SSO / SmartCard"],
        [/^(Contacts|Contact[A-Z]|CardDav)/, "Contacts.app"],
        [/^(Directory|AvailableDirectory|Ldap|ActiveDirectory|OpenDirectory|Profile[A-Z]|ProfilesProgress|EnrollmentProfile|ContentCaching)/, "Directory Utility / LDAP / Active Directory / MDM Profiles / Content Caching"],
        [/^(Migration|Setup[A-Z]|TimeMachine|StartupDisk|StartupSecurity|UserConflict|FirstLoginProgress|RestartRecovery|IPodSync)/, "Migration Assistant / Setup Assistant / Time Machine / Startup Disk / iPod"],
        [/^(BluetoothAutoPair|BluetoothError|BluetoothFileBrowser|BluetoothInsecure|BluetoothObjectPush|BluetoothPasscodeOptions|BluetoothReceive|BluetoothServiceBrowser|BluetoothSharingDisabled|BluetoothStartupWindow|BluetoothTransfer|Rapport|Multipeer|PairedDevicesList)/, "Bluetooth File Exchange / OBEX / Rapport / Legacy Setup Assistant"],
        [/^(DisplayCalibrator|DisplayBrightnessButtons|DisplayPowerButton|KeyboardIdentify|OpticalDisc|MissingBurnDevice|Touch[A-Z]|AppKitTextAlignmentTouchBar|ControlStripSlider|TrackpadHandwriting|Accessory[A-Z]|EgpuForceDisconnect|HidInputDevice|JoystickKeyMapping)/, "Apple-specific Hardware (Apple Display, Touch Bar, Optical, eGPU, Display Calibrator)"],
        [/^(Character[A-Z]|Chinese[A-Z]|Traditional[A-Z]|Hangul[A-Z]|InputMethod|Cangjie|Pinyin|Sucheng|Wubi|Zhuyin|JapaneseInput|KoreanInput|VietnameseOrthography|StrokeInputHint|Dingbats|PersonalizedPronouns|TranslationLanguages)/, "macOS Input Methods (Chinese/Japanese/Korean/Vietnamese IME & Character Viewer)"],
        [/^(ScreenSaver|HelloScreenSaver|ScreenSharing|QuickTime|SceneKit|ScriptEditor|AppleScript|ShaderSource|MeshLoader|UsdViewport|ImageFilter|ImageKitFilter|Camera[A-Z]|Freeform|PhotoBooth|ImageCapture|Remote[A-Z]|ClockAlarm|FaceTime|FlightStatus|CompactFlightStatus|SocialShare|ViewHierarchyInspector|ProfilerConfiguration|GlutInitialization|CommandLineTools)/, "macOS-only Apps & Frameworks (Screen Sharing, QuickTime, SceneKit, Script Editor, Freeform, Photo Booth, etc.)"],
    ];

    for (const [re, reason] of dRules) {
        if (re.test(name)) {
            return { file: filePath, name, group: "d", bucket: reason, note: "macOS-only app, Apple service, or legacy hardware" };
        }
    }

    // Header fallback for remaining misc NIBs
    if (/Automator/i.test(header)) return { file: filePath, name, group: "d", bucket: "Automator / macOS Workflows", note: "Automator NIB" };
    if (/Quartz/i.test(header)) return { file: filePath, name, group: "d", bucket: "Quartz Composer / VFX / Dev Tools", note: "Quartz NIB" };
    if (/Safari|WebKit/i.test(header)) return { file: filePath, name, group: "d", bucket: "Safari / WebKit", note: "Safari/WebKit NIB" };
    if (/Grapher/i.test(header)) return { file: filePath, name, group: "d", bucket: "Grapher.app", note: "Grapher NIB" };
    if (/Audio|CoreAudio|AVB|MIDI/i.test(header)) return { file: filePath, name, group: "d", bucket: "Audio MIDI Setup / CoreAudio AU / AVB", note: "Audio MIDI / CoreAudio NIB" };
    if (/VoiceOver|UniversalAccess|Dictation/i.test(header)) return { file: filePath, name, group: "d", bucket: "VoiceOver Utility / Voice Control / Switch Control / DictationServices", note: "macOS Accessibility framework NIB" };
    if (/Keychain|Security|Certificate|Kerberos/i.test(header)) return { file: filePath, name, group: "d", bucket: "Keychain Access / Certificates / Kerberos / Platform SSO / SmartCard", note: "macOS Security/Keychain NIB" };
    if (/AirPort|Wireless|CoreWLAN/i.test(header)) return { file: filePath, name, group: "d", bucket: "AirDrop / AirPlay / AirPort Utility / Wireless Diagnostics", note: "AirPort / CoreWLAN NIB" };
    if (/Setup Assistant|Migration|Time Machine/i.test(header)) return { file: filePath, name, group: "d", bucket: "Migration Assistant / Setup Assistant / Time Machine / Startup Disk", note: "macOS Setup/Migration NIB" };
    if (/Apple|iCloud|GameCenter|Family|FindMy|Siri|Wallet|Feedback/i.test(header)) return { file: filePath, name, group: "d", bucket: "Apple Account / iCloud+ / Family Sharing / Find My / Siri / Wallet", note: "Apple-only service NIB" };

    return { file: filePath, name, group: "d", bucket: "Other macOS-only / Misc Framework NIBs", note: "Unmounted macOS framework/utility NIB not applicable to Ambrosia Settings" };
}

const report = scanReachability(ROOT);
const settingsApp = report.apps.find((a) => a.app === "settings");
if (!settingsApp) throw new Error("settings app not found in reachability report");

const entries = settingsApp.unreachable.map((f) => classifyFile(f));
const byGroup: Record<Group, Entry[]> = { a: [], b: [], c: [], d: [] };
for (const e of entries) byGroup[e.group].push(e);

const countByBucket = (list: Entry[]) => {
    const m = new Map<string, Entry[]>();
    for (const e of list) {
        const arr = m.get(e.bucket) ?? [];
        arr.push(e);
        m.set(e.bucket, arr);
    }
    return [...m.entries()].sort((a, b) => b[1].length - a[1].length || a[0].localeCompare(b[0]));
};

const lines: string[] = [
    "# Settings Unreachable QML Audit (`settings/qml/`)",
    "",
    `Generated by \`bun run tools/triage_settings.ts\` from \`tools/reachability.ts\` (${settingsApp.reachableCount} reachable, **${settingsApp.unreachableCount} unreachable**, ${settingsApp.reachableCount + settingsApp.unreachableCount} total).`,
    "",
    "No files have been deleted. Every unreachable QML file in `settings/qml/` is sorted into exactly one of four groups:",
    "",
    "| Group | Meaning | Count |",
    "|---|---|---:|",
    `| **(a)** | Real Settings pane or sheet worth wiring into \`ambrosia-settings\` | **${byGroup.a.length}** |`,
    `| **(b)** | Belongs to another Ambrosia app (landed in \`settings/qml/\` during NIB extraction) | **${byGroup.b.length}** |`,
    `| **(c)** | Duplicate of something that already works in Settings (with diff vs working version) | **${byGroup.c.length}** |`,
    `| **(d)** | No use here (Apple-only services, legacy hardware, macOS-only apps/frameworks) | **${byGroup.d.length}** |`,
    `| **Total** | | **${entries.length}** |`,
    "",
    "---",
    "",
    `## (a) Real Settings Panes & Sheets Worth Wiring (${byGroup.a.length})`,
    "",
    "Ordered by Settings pane priority (Wi-Fi, Bluetooth, Displays, Printers, Users, Keyboard, Accessibility, Language & Region, Network, Lock Screen, Sharing, Privacy & Security, Spotlight, Storage, Date & Time, Software Update).",
    "",
];

const aOrder = [
    "Wi-Fi", "Bluetooth", "Sound", "Displays", "Printers", "Users", "Keyboard",
    "Accessibility", "Language & Region", "Network", "Lock Screen", "Sharing",
    "Privacy & Security", "Spotlight", "Storage", "Date & Time", "Software Update",
];
const aMap = new Map<string, Entry[]>();
for (const e of byGroup.a) {
    const arr = aMap.get(e.bucket) ?? [];
    arr.push(e);
    aMap.set(e.bucket, arr);
}
for (const pane of aOrder) {
    const list = aMap.get(pane);
    if (!list || list.length === 0) continue;
    lines.push(`### ${pane} (${list.length})`);
    for (const e of list.sort((x, y) => x.name.localeCompare(y.name))) {
        lines.push(`- \`settings/qml/${e.name}\` — ${e.note}`);
    }
    lines.push("");
}
lines.push("> **Note on Sound:** All 57 `Audio*.qml` and `SoundBankSynthPane.qml` files in `settings/qml/` are from `Audio MIDI Setup.app`, `CoreAudioAUUI` Audio Units, or AVB network audio (classified in group (d)); `settings/qml/SoundPage.qml` already covers System Settings ▸ Sound.");
lines.push("");

lines.push(`---`, "", `## (b) Belongs to Another Ambrosia App (${byGroup.b.length})`, "");
lines.push("| Target Ambrosia App / Area | Count |");
lines.push("|---|---:|");
for (const [bucket, list] of countByBucket(byGroup.b)) {
    lines.push(`| \`${bucket}\` | ${list.length} |`);
}
lines.push("");
for (const [bucket, list] of countByBucket(byGroup.b)) {
    lines.push(`### \`${bucket}\` (${list.length})`);
    for (const e of list.sort((x, y) => x.name.localeCompare(y.name))) {
        lines.push(`- \`settings/qml/${e.name}\``);
    }
    lines.push("");
}

lines.push(`---`, "", `## (c) Duplicate of Something That Works (${byGroup.c.length})`, "");
lines.push("Each entry names the working file kept and notes anything the spare does that the working one doesn't:");
lines.push("");
for (const e of byGroup.c.sort((x, y) => x.name.localeCompare(y.name))) {
    lines.push(`- \`settings/qml/${e.name}\` (${e.bucket}) — ${e.note}`);
}
lines.push("");

lines.push(`---`, "", `## (d) No Use Here (${byGroup.d.length})`, "");
lines.push("| Category | Count |");
lines.push("|---|---:|");
for (const [bucket, list] of countByBucket(byGroup.d)) {
    lines.push(`| ${bucket} | ${list.length} |`);
}
lines.push("");
for (const [bucket, list] of countByBucket(byGroup.d)) {
    lines.push(`### ${bucket} (${list.length})`);
    for (const e of list.sort((x, y) => x.name.localeCompare(y.name))) {
        lines.push(`- \`settings/qml/${e.name}\``);
    }
    lines.push("");
}

const outPath = resolve(ROOT, "docs/settings-reachability-audit.md");
writeFileSync(outPath, lines.join("\n"));

console.log(`Wrote ${outPath}`);
console.log(`Summary: (a)=${byGroup.a.length}, (b)=${byGroup.b.length}, (c)=${byGroup.c.length}, (d)=${byGroup.d.length}, total=${entries.length}`);
console.log("\n(d) Other misc count:", (countByBucket(byGroup.d).find(([k]) => k.startsWith("Other"))?.[1].length ?? 0));
for (const e of byGroup.d.filter((x) => x.bucket.startsWith("Other")).slice(0, 40)) {
    console.log("  MISC:", e.name);
}
