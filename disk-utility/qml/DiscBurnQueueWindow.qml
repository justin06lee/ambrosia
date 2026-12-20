import QtQuick
import Ambrosia

// Disc Burn Queue monitor window, pixel-matched to macOS 27.3
// DiscRecordingUI.framework BurnQueue.nib (540×347 pt).
Rectangle {
    id: root

    implicitWidth: 540
    implicitHeight: 347
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string burnTitle: "Burning a 72.3 minute audio CD to the SONY"
    property string sessionText: "Session  1 of 1"
    property string trackText: "Track  1 of 12"
    property string speedText: "Current Burn Speed is 40x"
    property real sessionProgress: 0.0
    property real trackProgress: 0.0

    signal stopBurnClicked()

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: dark ? "#393939" : "#e5e5e5"
    readonly property color headerSep: dark ? "#414141" : "#e5e5e5"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"

    // Top burn queue table (0,1 540×140)
    Rectangle {
        x: 0; y: 1; width: 540; height: 140
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder

        Rectangle {
            x: 1; y: 1; width: 538; height: 27; color: root.tableBg
            Text { x: 10; y: 0; height: 27; text: "Image Name"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 149; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 155; y: 0; height: 27; text: "Burn Device"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 362; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 368; y: 0; height: 27; text: "Progress"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        }
        Rectangle { x: 1; y: 28; width: 538; height: 1; color: root.headerLine }
        Rectangle { visible: root.dark; x: 1; y: 29; width: 538; height: 0.5; color: "#343434" }
    }

    // Active burn status pane (y=150..347)
    Text {
        x: 103; y: 170; width: 335; height: 14
        text: root.burnTitle; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Session progress bar (178,209 184×8)
    Rectangle {
        x: 178; y: 209; width: 184; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(184, Math.round(184 * root.sessionProgress)))
            height: 8; radius: 4; color: root.dark ? "#b2b2b2" : "#b8b8b8"
        }
    }
    Text {
        x: 218; y: 227; width: 104; height: 14
        text: root.sessionText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    // Track progress bar (178,276 184×8)
    Rectangle {
        x: 178; y: 276; width: 184; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(184, Math.round(184 * root.trackProgress)))
            height: 8; radius: 4; color: root.dark ? "#b2b2b2" : "#b8b8b8"
        }
    }
    Text {
        x: 218; y: 294; width: 104; height: 14
        text: root.trackText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 154; y: 316; width: 233; height: 14
        text: root.speedText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    // Stop Burn text button (465,311 59×16)
    Item {
        x: 465; y: 309; width: 62; height: 18
        Text { anchors.centerIn: parent; text: "Stop Burn"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 12 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stopBurnClicked() }
    }
}
