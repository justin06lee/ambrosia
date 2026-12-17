import QtQuick
import Ambrosia

// Select Bluetooth Service sheet, pixel-matched to macOS 26
// IOBluetoothUI.framework DeviceBrowser.nib (537×333 pt).
Rectangle {
    id: root

    implicitWidth: 537
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool canFavorite: false
    property bool canRefresh: false
    property bool canSelect: false
    property string statusText: ""
    property var devices: []
    property var services: []

    signal addFavoriteClicked()
    signal refreshClicked()
    signal cancelClicked()
    signal selectClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disabledFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disabledInk: Theme.dark ? "#767676" : "#9c9c9c"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#292929" : "#f4f5f5"

    // Bluetooth squircle icon (64×64 frame at 20,20; inner glyph 52×52 at 26,26)
    Rectangle {
        x: 26; y: 26; width: 52; height: 52; radius: 12
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#159bff" }
            GradientStop { position: 1.0; color: "#0066ff" }
        }
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = "#ffffff"; ctx.lineWidth = 3.0; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(18, 17); ctx.lineTo(35, 34); ctx.lineTo(26, 42); ctx.lineTo(26, 10); ctx.lineTo(35, 18); ctx.lineTo(18, 35)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 92; y: 20; width: 200; height: 16
        text: "Select Bluetooth Service"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 92; y: 44; width: 425; height: 28
        text: "Select a Bluetooth device and service from the list of devices. If your device is not found make sure it is \"discoverable\""
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    // Left table: Devices (Address | Device Name) at (20,94 244×165)
    Rectangle {
        x: 20; y: 94; width: 244; height: 165
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Header bar (28pt tall inside border: y=1..28)
        Rectangle {
            x: 1; y: 1; width: 242; height: 27; color: root.headerBg
            Text {
                x: 10; y: 0; height: 27; text: "Address"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 114.5; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 120.5; y: 0; height: 27; text: "Device Name"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 199; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 242; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 242; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }

    // Right table: Services (Service Name | Channel) at (273,94 244×165)
    Rectangle {
        x: 273; y: 94; width: 244; height: 165
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Alternating 19pt row stripes clipped strictly inside the 1pt border
        Item {
            x: 1; y: 29; width: 242; height: 135; clip: true
            Column {
                width: 242
                Repeater {
                    model: 8
                    Rectangle {
                        width: 242; height: 19
                        color: index % 2 === 0 ? root.rowEven : root.rowOdd
                    }
                }
            }
        }

        // Header bar (28pt tall inside border: y=1..28)
        Rectangle {
            x: 1; y: 1; width: 242; height: 27; color: root.headerBg
            Text {
                x: 10; y: 0; height: 27; text: "Service Name"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 182; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 188; y: 0; height: 27; text: "Channel"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }
        Rectangle { x: 1; y: 28; width: 242; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 242; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }

    Text {
        x: 24; y: 267; width: 470; height: 14
        text: root.statusText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // Bottom buttons (y=289 h=24 r=6)
    Rectangle {
        x: 20; y: 289; width: 173; height: 24; radius: 6
        color: root.canFavorite ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Add to Favorites"; color: root.canFavorite ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canFavorite; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.addFavoriteClicked() }
    }

    Rectangle {
        x: 218; y: 289; width: 131; height: 24; radius: 6
        color: root.canRefresh ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Refresh Services"; color: root.canRefresh ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canRefresh; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.refreshClicked() }
    }

    Rectangle {
        x: 361; y: 289; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 445; y: 289; width: 72; height: 24; radius: 6
        color: root.canSelect ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Select"; color: root.canSelect ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canSelect; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.selectClicked() }
    }
}
