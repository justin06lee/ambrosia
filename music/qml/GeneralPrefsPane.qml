import QtQuick
import Ambrosia

// Music Settings General preference pane, pixel-matched to macOS 27.3 Music's
// MAPreferences.storyboardc General tab (882×420 pt).
Rectangle {
    id: root

    implicitWidth: 882
    implicitHeight: 420
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property bool syncCloudLibrary: false
    property bool automaticDownloads: false
    property bool alwaysCheckDownloads: true
    property bool showAppleMusic: false
    property bool showItunesStore: false
    property bool showStarRatings: false
    property bool showSongsCheckboxes: true
    property string listSize: "Small"
    property bool notifySongChanges: false
    property string privacyLinkText: "See how your data is managed (DO NOT LOCALIZE)"

    signal privacyClicked()
    signal helpClicked()
    signal cancelled()
    signal accepted()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: root.dark ? "#e3e3e3" : "#343434"
    readonly property color linkInk: "#007aff"
    readonly property color divCol: root.dark ? "#474646" : "#eaeaea"
    readonly property color ctrlFill: root.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: root.dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: root.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: root.dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkOnTick: root.dark ? "#e5e5e5" : "#262626"

    component MusicCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 180; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.cbInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    // Section 1: Library
    Text { x: 80; y: 20.5; width: 91.5; height: 16; text: "Library:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    MusicCheck { y: 20; width: 220; checked: root.syncCloudLibrary; label: "Sync Cloud Music Library"; onToggled: root.syncCloudLibrary = !root.syncCloudLibrary }
    Text {
        x: 200; y: 44.5; width: 495
        text: "Show all the music you\u2019ve added, purchased, and uploaded. The music on this computer will\nappear on your other devices after syncing with the cloud."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    MusicCheck { y: 80; width: 200; checked: root.automaticDownloads; label: "Automatic Downloads"; onToggled: root.automaticDownloads = !root.automaticDownloads }
    Text {
        x: 200; y: 104.5; width: 480
        text: "Automatically download music when added to your Library so you can play it offline."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    MusicCheck { y: 126; width: 270; checked: root.alwaysCheckDownloads; label: "Always check for available downloads"; onToggled: root.alwaysCheckDownloads = !root.alwaysCheckDownloads }

    Rectangle { x: 20; y: 149.5; width: 842; height: 1; color: root.divCol }

    // Section 2: Show & List Size
    Text { x: 80; y: 160.5; width: 91.5; height: 16; text: "Show:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    MusicCheck { y: 160; width: 140; checked: root.showAppleMusic; label: "Apple Music"; onToggled: root.showAppleMusic = !root.showAppleMusic }

    Text { x: 80; y: 186.5; width: 91.5; height: 16; text: "Show:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    MusicCheck { y: 186; width: 140; checked: root.showItunesStore; label: "iTunes Store"; onToggled: root.showItunesStore = !root.showItunesStore }

    Text { x: 80; y: 212.5; width: 91.5; height: 16; text: "Show:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    MusicCheck { y: 212; width: 140; checked: root.showStarRatings; label: "Star ratings"; onToggled: root.showStarRatings = !root.showStarRatings }

    MusicCheck { y: 238; width: 200; checked: root.showSongsCheckboxes; label: "Songs list checkboxes"; onToggled: root.showSongsCheckboxes = !root.showSongsCheckboxes }

    Text { x: 80; y: 267.5; width: 91.5; height: 16; text: "List Size:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 180; y: 261.5; width: 96; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0.5; width: 66; height: 24
            text: root.listSize
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: 77; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
    }

    Rectangle { x: 20; y: 291.5; width: 842; height: 1; color: root.divCol }

    // Section 3: Notifications
    Text { x: 70; y: 302.5; width: 101.5; height: 16; text: "Notifications:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    MusicCheck { y: 302; width: 180; checked: root.notifySongChanges; label: "When song changes"; onToggled: root.notifySongChanges = !root.notifySongChanges }

    Rectangle { x: 20; y: 326.5; width: 842; height: 1; color: root.divCol }

    // Privacy link
    Text {
        x: 200; y: 336.5
        text: root.privacyLinkText
        color: root.linkInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.privacyClicked() }
    }

    // Bottom full-width divider (y=359.5)
    Rectangle { x: 0; y: 359.5; width: root.width; height: 1; color: root.divCol }

    // Help button (x=20, y=373, 24×24, r=12)
    Rectangle {
        x: 20; y: 373; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    // Cancel button (x=718, y=373, 66×24, r=7)
    Rectangle {
        x: 718; y: 373; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    // OK button (x=796, y=373, 66×24, r=7)
    Rectangle {
        x: 796; y: 373; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted() }
    }
}
