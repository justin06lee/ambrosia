import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int wpsMode: 0 // 0=PIN, 1=First attempt

    signal cancelled()
    signal continued(int mode)

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color radioOnDot: dark ? "#e3e2e2" : "#212121"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"

    width: 565
    height: 205
    implicitWidth: 565
    implicitHeight: 205

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text { x: 20; y: 13; text: "Add WPS Printer"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; color: root.primaryInk }
    Rectangle { x: 20; y: 36.5; width: 525; height: 1; color: root.ruleColor }

    Text {
        x: 20; y: 46; width: 525
        text: root.matchNib ? "There are two ways you can allow a WPS printer to join your password-protected\nnetwork without entering a password. You can either enter a PIN for the printer, or\nallow access to the first printer that attempts to join your network." : "There are two ways you can allow a WPS printer to join your password-protected network without entering a password. You can either enter a PIN for the printer, or allow access to the first printer that attempts to join your network."
        font.family: Theme.uiFont; font.pixelSize: 13; lineHeightMode: Text.FixedHeight; lineHeight: 16
        wrapMode: Text.WordWrap; color: root.primaryInk
    }

    Text { x: 150; y: 102; width: 133; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Allow WPS printer by:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk }

    // Radio 0: PIN (291, 103)
    Item {
        x: 291; y: 103; width: 120; height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.wpsMode === 0 ? root.radioOnBg : root.radioOffBg
            Rectangle { visible: root.wpsMode === 0; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioOnDot }
        }
        Text { x: 22; y: 0; text: "PIN"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.wpsMode = 0 }
    }

    // Radio 1: First attempt (291, 123)
    Item {
        x: 291; y: 123; width: 140; height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.wpsMode === 1 ? root.radioOnBg : root.radioOffBg
            Rectangle { visible: root.wpsMode === 1; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioOnDot }
        }
        Text { x: 22; y: 0; text: "First attempt"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.wpsMode = 1 }
    }

    // Cancel (376, 161, 78.5x24) & Continue (466.5, 161, 78.5x24)
    Rectangle {
        x: 376; y: 161; width: 78.5; height: 24; radius: 6
        color: canMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
    Rectangle {
        x: 466.5; y: 161; width: 78.5; height: 24; radius: 6
        color: contMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Continue"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        MouseArea { id: contMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continued(root.wpsMode) }
    }
}
