import QtQuick
import Ambrosia

// Audio MIDI Setup Aggregate Device editor, pixel-matched to macOS 27.3 Golden Gate
// Audio MIDI Setup.app AggregateEditor.nib (784×304 pt).
Rectangle {
    id: root

    implicitWidth: 784
    implicitHeight: 304
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string syncSource: "None"
    property string sampleRate: "None"
    property int viewMode: 0

    signal configureSpeakersClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#303030"
    readonly property color dimInk: dark ? "#7a7a7a" : "#8e8e8e"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color segSel: dark ? "#0d7eff" : "#0078fb"
    readonly property color splitTopBg: dark ? "#282828" : "#f0f0f0"
    readonly property color tblBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrInk: dark ? "#ffffff" : "#5c5c5c"
    readonly property color hdrLine: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSub: dark ? "#343434" : "#eaeaea"
    readonly property color tickCol: dark ? "#414141" : "#e5e5e5"

    Text {
        x: 18; y: 20; width: 84; height: 16
        text: "Sync Source:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 108; y: 16; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.syncSource; color: root.dimInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            id: syncChev
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool dm: root.dark
            onDmChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text {
        x: 18; y: 50; width: 84; height: 16
        text: "Sample Rate:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 108; y: 46; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.sampleRate; color: root.dimInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            id: srChev
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool dm: root.dark
            onDmChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#303030"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // View mode segmented control (700,46 64×24)
    Rectangle {
        x: 700; y: 46; width: 64; height: 24; radius: 6; color: root.ctrlFill
        Rectangle {
            x: root.viewMode === 0 ? 0 : 32; y: 0; width: 32; height: 24; radius: 6
            color: root.segSel
        }
        // Columns icon (left)
        Item {
            x: 7; y: 6.5; width: 18; height: 11
            readonly property color ic: root.viewMode === 0 ? "#ffffff" : root.bodyInk
            Rectangle { anchors.fill: parent; color: "transparent"; border.width: 1; border.color: parent.ic }
            Rectangle { x: 6; y: 0; width: 1; height: 11; color: parent.ic }
            Rectangle { x: 12; y: 0; width: 1; height: 11; color: parent.ic }
        }
        // Rows icon (right)
        Item {
            x: 42.5; y: 4.5; width: 11; height: 15
            readonly property color ic: root.viewMode === 1 ? "#ffffff" : root.bodyInk
            Rectangle { anchors.fill: parent; color: "transparent"; border.width: 1; border.color: parent.ic }
            Rectangle { x: 0; y: 5; width: 11; height: 1; color: parent.ic }
            Rectangle { x: 0; y: 10; width: 11; height: 1; color: parent.ic }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: function(m) { root.viewMode = m.x < 32 ? 0 : 1 } }
    }

    // Channel layout strip (0,76 784×56)
    Rectangle { x: 0; y: 76; width: 784; height: 56; color: root.splitTopBg }

    // Sub-device table (0,133 784×114)
    Rectangle {
        x: 0; y: 133; width: 784; height: 114; color: root.tblBg
        Repeater {
            model: [
                { x: 19, label: "Use" },
                { x: 56, label: "Audio Device" },
                { x: 259, label: "Output Volume" },
                { x: 349, label: "In" },
                { x: 402, label: "Out" },
                { x: 455, label: "Sync" }
            ]
            Text {
                x: modelData.x; y: 6; height: 16
                text: modelData.label; color: root.hdrInk
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                verticalAlignment: Text.AlignVCenter
            }
        }
        Repeater {
            model: [50, 253, 343, 396, 449, 498]
            Rectangle { x: modelData; y: 6; width: 1; height: 16; color: root.tickCol }
        }
        Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
        Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.hdrSub }
    }

    // Configure Speakers... large pill button (608.5,259 158.5×28)
    Rectangle {
        x: 608.5; y: 259; width: 158.5; height: 28; radius: 14; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Configure Speakers..."; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 14 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.configureSpeakersClicked() }
    }
}
