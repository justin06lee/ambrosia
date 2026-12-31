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
    title: qsTr("Photos Settings")
    tabs: [
        { title: qsTr("General"), glyph: "gear", page: general },
        { title: "iCloud", glyph: "cloud", page: icloud },
        { title: qsTr("Shared Library"), glyph: "people", page: sharedLibrary },
    ]

    Platform.FolderDialog {
        id: chooser
        title: qsTr("Choose Library")
        acceptLabel: qsTr("Choose")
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
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: 108.5
        y: topY
        horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
        elide: Text.ElideRight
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
        opacity: enabled ? 1 : 0.45
    }

    component SubNote: Text {
        horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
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

            FieldLabel { topY: 23; text: qsTr("Library Location:") }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 129.5
                y: 23
                width: 424
                horizontalAlignment: Theme.isRtl ? Text.AlignRight : Text.AlignLeft
                elide: Text.ElideMiddle
                text: Library.root
                textFormat: Text.PlainText
                color: settings.colors.label.secondary
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }
            SubNote {
                anchors.left: parent.left
                anchors.leftMargin: 129.5
                y: 45
                width: 370.5
                text: qsTr("The pictures in this folder, and in the folders inside it.")
            }
            SettingPush {
                id: showFilesBtn
                anchors.left: parent.left
                anchors.leftMargin: 129.5
                y: 67
                width: 113.5
                text: qsTr("Show in Files")
                onClicked: App.reveal(Library.root)
            }
            SettingPush {
                anchors.left: showFilesBtn.right
                anchors.leftMargin: 8
                y: 67
                width: 198.5
                text: qsTr("Use as System Photo Library")
                onClicked: chooser.open()
            }

            FieldLabel { topY: 108; text: qsTr("Privacy:") }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 108
                text: qsTr("Use Password to Unlock")
                checked: Prefs.requirePassword
                onToggled: Prefs.requirePassword = !checked
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 127; width: 353
                text: qsTr("Hidden and Recently Deleted albums will require authentication to access their contents.")
            }

            FieldLabel { topY: 172; text: qsTr("Photos:") }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 172
                text: qsTr("Autoplay Videos and Live Photos")
                checked: Prefs.autoplay
                onToggled: Prefs.autoplay = !checked
            }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 196
                text: qsTr("Show Rating Controls")
                checked: Prefs.showRatings
                onToggled: Prefs.showRatings = !checked
            }

            FieldLabel { topY: 220; text: qsTr("HDR:"); opacity: 0.45 }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 220
                text: qsTr("View Full HDR")
                checked: false
                enabled: false // Unavailable: HDR tone-mapping is not implemented
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 239; width: 370.5; opacity: 0.6
                text: qsTr("Not available. HDR display tone-mapping is not implemented.")
            }

            FieldLabel { topY: 284; text: qsTr("Memories:"); opacity: 0.45 }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 284
                text: qsTr("Show Featured Content")
                checked: false
                enabled: false // Unavailable: featured content generation is not implemented
            }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 308
                text: qsTr("Show Holiday Events")
                checked: false
                enabled: false // Unavailable: holiday events are not implemented
            }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 332
                text: qsTr("Show Memories Notification")
                checked: false
                enabled: false // Unavailable: memories notifications are not implemented
            }
            SettingPush {
                id: resetMemBtn
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 356; width: 190.5
                text: qsTr("Reset Suggested Memories")
                enabled: false // Unavailable: Photos does not generate suggested memories
                onClicked: {}
            }
            SettingPush {
                id: resetPplBtn
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 388; width: 215
                text: qsTr("Reset Suggested People & Pets")
                enabled: false // Unavailable: Photos does not generate suggested people or pets
                onClicked: {}
            }

            FieldLabel { topY: 429; text: qsTr("Importing:") }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 429
                text: qsTr("Copy items to the Photos library")
                checked: Prefs.copyOnImport
                onToggled: Prefs.copyOnImport = !checked
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 448; width: 321
                text: qsTr("Only items copied to the library will upload to iCloud Photos.")
            }

            FieldLabel { topY: 479; text: qsTr("Sharing:") }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 479
                text: qsTr("Include location information")
                checked: Prefs.shareLocation
                onToggled: Prefs.shareLocation = !checked
            }
            Text {
                id: memOrientLbl
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 507
                text: qsTr("Memories:")
                color: settings.colors.label.primary
                opacity: 0.45
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            PrefPopup {
                id: memOrientPop
                anchors.left: memOrientLbl.right; anchors.leftMargin: 8; y: 503; width: 114
                dark: settings.dark
                color: settings.dark ? "#353333" : "#ebebeb"
                items: [
                    { text: qsTr("Landscape"), value: "landscape" },
                    { text: qsTr("Portrait"), value: "portrait" },
                ]
                current: Prefs.memoriesOrientation
                enabled: false // Unavailable: Memories generation is not implemented
            }
            PrefPopup {
                anchors.left: memOrientPop.right; anchors.leftMargin: 8; y: 503; width: 86
                dark: settings.dark
                color: settings.dark ? "#353333" : "#ebebeb"
                items: [
                    { text: "16:9", value: "16:9" },
                    { text: "4:3", value: "4:3" },
                    { text: "1:1", value: "1:1" },
                ]
                current: Prefs.memoriesAspect
                enabled: false // Unavailable: Memories generation is not implemented
            }

            FieldLabel { topY: 544; text: qsTr("Search:") }
            SettingCheck {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 544
                text: qsTr("Enhanced Visual Search")
                checked: Prefs.visualSearch
                onToggled: Prefs.visualSearch = !checked
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 129.5; y: 563; width: 370.5
                text: qsTr("Allow Photos to privately match places in your photos with a global index so you can search by almost any landmark or point of interest.")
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
                    id: radDot
                    anchors.left: parent.left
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
                    anchors.left: radDot.right; anchors.leftMargin: 6; anchors.verticalCenter: parent.verticalCenter
                    text: rad.text
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    renderType: Text.NativeRendering
                }
                MouseArea { anchors.fill: parent; onClicked: rad.picked() }
            }

            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 53; y: 20; box: 16
                dark: settings.dark; front: settings.looksActive
                text: qsTr("iCloud Photos")
                checked: false
                enabled: false // Unavailable: iCloud Photos sync is read-only via System Settings > Apple Account
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 73; y: 44; width: 430; opacity: 0.6
                text: qsTr("Not available here. Read-only iCloud Photos downloads are configured in System Settings ▸ Apple Account; uploading from Photos is not supported.")
            }
            Radio {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 80; enabled: false // Unavailable: iCloud Photos upload/optimization is not implemented
                opacity: 0.45
                text: qsTr("Download Originals to this Computer")
                chosen: true
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 95; y: 104; width: 418; opacity: 0.45
                text: qsTr("Store original photos and videos on this computer. Choose this option if you want to access full-resolution versions of your entire library, even when offline.")
            }
            Radio {
                anchors.left: parent.left; anchors.leftMargin: 75; y: 140; enabled: false // Unavailable: iCloud Photos storage optimization is not implemented
                opacity: 0.45
                text: qsTr("Optimize Storage")
                chosen: false
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 95; y: 164; width: 394.5; opacity: 0.45
                text: qsTr("If your computer is low on space, full-resolution photos and videos are automatically replaced with smaller versions.")
            }
            PrefCheck {
                anchors.left: parent.left; anchors.leftMargin: 53; y: 212; box: 16
                dark: settings.dark; front: settings.looksActive
                text: qsTr("Shared Albums")
                checked: false
                enabled: false // Unavailable: iCloud Shared Albums are not implemented
            }
            SubNote {
                anchors.left: parent.left; anchors.leftMargin: 73; y: 236; width: 456; opacity: 0.6
                text: qsTr("Not available. iCloud Shared Albums are not supported.")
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
                anchors.horizontalCenter: parent.horizontalCenter; y: 40; width: 364
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: qsTr("iCloud Shared Photo Library is only available when using the System Photo Library with iCloud Photos enabled.")
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 15
                renderType: Text.NativeRendering
            }
            PushButton {
                anchors.horizontalCenter: parent.horizontalCenter; y: 119; width: 93
                text: sharedLibPane.showInfo ? qsTr("Hide Info") : qsTr("Learn More")
                onClicked: sharedLibPane.showInfo = !sharedLibPane.showInfo
            }
            SubNote {
                visible: sharedLibPane.showInfo
                anchors.horizontalCenter: parent.horizontalCenter; y: 156; width: 412
                horizontalAlignment: Text.AlignHCenter
                color: settings.colors.label.secondary
                text: qsTr("Ambrosia Photos keeps your library locally in %1. Enable iCloud Photos in the iCloud tab to configure shared library preferences.").arg(Library.root)
            }
        }
    }
}
