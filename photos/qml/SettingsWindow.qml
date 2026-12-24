import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Photos

// Photos' Settings, from the Photos menu or ⌘,: the kit's 3-tab window
// (General | iCloud | Shared Library), calibrated to macOS 27.3 Golden Gate
// PreferencesWindow true-sRGB palette (580 wide, labels right-aligned to 187.5,
// controls from 193.5).
PreferencesWindow {
    id: settings

    dark: App.dark
    forceActive: App.active
    wide: 580
    strip: dark ? "#2b2929" : "#f7f7f7"
    ground: dark ? "#242222" : "#ffffff"
    hairline: dark ? "#3f3d3d" : "#e5e5e5"
    title: "Photos Settings"
    tabs: [
        { title: "General", glyph: "gear", page: general },
        { title: "iCloud", glyph: "cloud", page: icloud },
        { title: "Shared Library", glyph: "people", page: sharedLibrary },
    ]

    Platform.FolderDialog {
        id: chooser
        title: "Choose Library"
        acceptLabel: "Choose"
        onAccepted: {
            const stripped = String(folder).replace(/^file:\/\/(?:localhost)?/, "");
            let path = stripped;
            try { path = decodeURIComponent(stripped); } catch (e) {}
            Prefs.library = path;
            Library.setRoot(path);
        }
    }

    component FieldLabel: Text {
        property real topY
        x: 120.5 - implicitWidth
        y: topY
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
    component SettingCheck: PrefCheck {
        box: 16
        dark: settings.dark
        front: settings.looksActive
        offFill: settings.dark ? "#393838" : "#e6e6e6"
    }
    component SettingPush: PushButton {
        face: settings.dark ? "#353333" : "#ebebeb"
    }

    component SubNote: Text {
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 657

            FieldLabel { topY: 23; text: "Library Location:" }
            Text {
                x: 129.5
                y: 23
                width: 424
                elide: Text.ElideMiddle
                text: Library.root
                textFormat: Text.PlainText
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }
            SubNote {
                x: 129.5
                y: 45
                width: 370.5
                text: "The pictures in this folder, and in the folders inside it."
            }
            SettingPush {
                x: 129.5
                y: 67
                width: 113.5
                text: "Show in Files"
                onClicked: App.reveal(Library.root)
            }
            SettingPush {
                x: 251
                y: 67
                width: 198.5
                text: "Use as System Photo Library"
                onClicked: chooser.open()
            }

            FieldLabel { topY: 108; text: "Privacy:" }
            SettingCheck {
                x: 129.5; y: 108
                text: "Use Password to Unlock"
                checked: Prefs.requirePassword
                onToggled: Prefs.requirePassword = !checked
            }
            SubNote {
                x: 129.5; y: 127; width: 353
                text: "Hidden and Recently Deleted albums will require authentication to access their contents."
            }

            FieldLabel { topY: 172; text: "Photos:" }
            SettingCheck {
                x: 129.5; y: 172
                text: "Autoplay Videos and Live Photos"
                checked: Prefs.autoplay
                onToggled: Prefs.autoplay = !checked
            }
            SettingCheck {
                x: 129.5; y: 196
                text: "Show Rating Controls"
                checked: Prefs.showRatings
                onToggled: Prefs.showRatings = !checked
            }

            FieldLabel { topY: 220; text: "HDR:" }
            SettingCheck {
                x: 129.5; y: 220
                text: "View Full HDR"
                checked: Prefs.viewFullHdr
                onToggled: Prefs.viewFullHdr = !checked
            }
            SubNote {
                x: 129.5; y: 239; width: 370.5
                text: "Automatically adjust the display to show the complete dynamic range (HDR) of photos."
            }

            FieldLabel { topY: 284; text: "Memories:" }
            SettingCheck {
                x: 129.5; y: 284
                text: "Show Featured Content"
                checked: Prefs.featuredContent
                onToggled: Prefs.featuredContent = !checked
            }
            SettingCheck {
                x: 129.5; y: 308
                text: "Show Holiday Events"
                checked: Prefs.holidayEvents
                onToggled: Prefs.holidayEvents = !checked
            }
            SettingCheck {
                x: 129.5; y: 332
                text: "Show Memories Notification"
                checked: Prefs.memoriesNotify
                onToggled: Prefs.memoriesNotify = !checked
            }
            SettingPush {
                id: resetMemBtn
                x: 129.5; y: 356; width: 190.5
                property bool done: false
                text: done ? "Suggested Memories Reset" : "Reset Suggested Memories"
                onClicked: {
                    Prefs.memoriesResetAt = Date.now();
                    done = true;
                    resetMemTimer.restart();
                }
                Timer { id: resetMemTimer; interval: 2200; onTriggered: resetMemBtn.done = false }
            }
            SettingPush {
                id: resetPplBtn
                x: 129.5; y: 388; width: 215
                property bool done: false
                text: done ? "People & Pets Reset" : "Reset Suggested People & Pets"
                onClicked: {
                    Prefs.peopleResetAt = Date.now();
                    done = true;
                    resetPplTimer.restart();
                }
                Timer { id: resetPplTimer; interval: 2200; onTriggered: resetPplBtn.done = false }
            }

            FieldLabel { topY: 429; text: "Importing:" }
            SettingCheck {
                x: 129.5; y: 429
                text: "Copy items to the Photos library"
                checked: Prefs.copyOnImport
                onToggled: Prefs.copyOnImport = !checked
            }
            SubNote {
                x: 129.5; y: 448; width: 321
                text: "Only items copied to the library will upload to iCloud Photos."
            }

            FieldLabel { topY: 479; text: "Sharing:" }
            SettingCheck {
                x: 129.5; y: 479
                text: "Include location information"
                checked: Prefs.shareLocation
                onToggled: Prefs.shareLocation = !checked
            }
            Text {
                x: 129.5; y: 507
                text: "Memories:"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            PrefPopup {
                x: 201; y: 503; width: 114
                dark: settings.dark
                color: settings.dark ? "#353333" : "#ebebeb"
                items: [
                    { text: "Landscape", value: "landscape" },
                    { text: "Portrait", value: "portrait" },
                ]
                current: Prefs.memoriesOrientation
                onChosen: (v) => Prefs.memoriesOrientation = v
            }
            PrefPopup {
                x: 323; y: 503; width: 86
                dark: settings.dark
                color: settings.dark ? "#353333" : "#ebebeb"
                items: [
                    { text: "16:9", value: "16:9" },
                    { text: "4:3", value: "4:3" },
                    { text: "1:1", value: "1:1" },
                ]
                current: Prefs.memoriesAspect
                onChosen: (v) => Prefs.memoriesAspect = v
            }

            FieldLabel { topY: 544; text: "Search:" }
            SettingCheck {
                x: 129.5; y: 544
                text: "Enhanced Visual Search"
                checked: Prefs.visualSearch
                onToggled: Prefs.visualSearch = !checked
            }
            SubNote {
                x: 129.5; y: 563; width: 370.5
                text: "Allow Photos to privately match places in your photos with a global index so you can search by almost any landmark or point of interest."
            }
        }
    }

    Component {
        id: icloud
        Item {
            implicitHeight: 280

            component Radio: Item {
                id: rad
                property bool chosen
                property string text
                signal picked()
                height: 16
                width: 16 + 6 + lbl.implicitWidth
                Rectangle {
                    width: 16; height: 16; radius: 8
                    color: rad.chosen && settings.looksActive ? (Theme.accentName === "blue" ? (settings.dark ? "#0d7eff" : "#0078fb") : Theme.accent.bg)
                         : (rad.chosen ? (settings.dark ? "#434141" : "#dbdbdb") : (settings.dark ? "#393838" : "#e6e6e6"))
                    Rectangle {
                        anchors.centerIn: parent
                        visible: rad.chosen
                        width: 6; height: 6; radius: 3
                        color: "#ffffff"
                    }
                }
                Text {
                    id: lbl
                    x: 22; anchors.verticalCenter: parent.verticalCenter
                    text: rad.text
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: rad.picked() }
            }

            PrefCheck {
                x: 53; y: 20; box: 16
                dark: settings.dark; front: settings.looksActive
                text: "iCloud Photos"
                checked: Prefs.icloudPhotos
                onToggled: Prefs.icloudPhotos = !checked
            }
            SubNote {
                x: 73; y: 44; width: 430
                text: "Automatically upload and store your entire library in iCloud to access photos and videos from all your devices or on the web."
            }
            Radio {
                x: 75; y: 80; enabled: Prefs.icloudPhotos; opacity: enabled ? 1 : 0.45
                text: "Download Originals to this Computer"
                chosen: Prefs.icloudDownloadOriginals
                onPicked: Prefs.icloudDownloadOriginals = true
            }
            SubNote {
                x: 95; y: 104; width: 418; opacity: Prefs.icloudPhotos ? 1 : 0.45
                text: "Store original photos and videos on this computer. Choose this option if you want to access full-resolution versions of your entire library, even when offline."
            }
            Radio {
                x: 75; y: 140; enabled: Prefs.icloudPhotos; opacity: enabled ? 1 : 0.45
                text: "Optimize Storage"
                chosen: !Prefs.icloudDownloadOriginals
                onPicked: Prefs.icloudDownloadOriginals = false
            }
            SubNote {
                x: 95; y: 164; width: 394.5; opacity: Prefs.icloudPhotos ? 1 : 0.45
                text: "If your computer is low on space, full-resolution photos and videos are automatically replaced with smaller versions."
            }
            PrefCheck {
                x: 53; y: 212; box: 16
                dark: settings.dark; front: settings.looksActive
                text: "Shared Albums"
                checked: Prefs.sharedAlbums
                onToggled: Prefs.sharedAlbums = !checked
            }
            SubNote {
                x: 73; y: 236; width: 456
                text: "Create albums to share with others and join other people’s shared albums."
            }
        }
    }

    Component {
        id: sharedLibrary
        Item {
            id: sharedLibPane
            property bool showInfo: false
            implicitHeight: showInfo ? 228 : 183

            Text {
                x: 108; y: 40; width: 364
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "iCloud Shared Photo Library is only available when using the System Photo Library with iCloud Photos enabled."
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 15
                renderType: Text.NativeRendering
            }
            PushButton {
                x: 243.5; y: 119; width: 93
                text: sharedLibPane.showInfo ? "Hide Info" : "Learn More"
                onClicked: sharedLibPane.showInfo = !sharedLibPane.showInfo
            }
            SubNote {
                visible: sharedLibPane.showInfo
                x: 84; y: 156; width: 412
                horizontalAlignment: Text.AlignHCenter
                color: settings.colors.label.secondary
                text: "Ambrosia Photos keeps your library locally in " + Library.root + ". Enable iCloud Photos in the iCloud tab to configure shared library preferences."
            }
        }
    }
}
