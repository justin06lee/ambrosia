import QtQuick
import Ambrosia

// Wireless Diagnostics Assistant window shell (WDWindow, 624x412).
// Pixel-matched against macOS 26 Wireless Diagnostics.app (WDWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 624
    implicitHeight: 412
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string title: "Wireless Diagnostics"
    default property alias stepContent: container.data

    signal backClicked()
    signal continueClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: "#aaaaaa"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 156
        y: 22
        width: 351
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        color: root.labelText
    }

    Rectangle {
        x: 158
        y: 45
        width: 446
        height: 303
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Item {
            id: container
            anchors.fill: parent
            anchors.margins: 1
            clip: true
        }
    }

    Rectangle {
        x: 422
        y: 368
        width: 85
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Go Back"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.backClicked() }
    }

    Rectangle {
        x: 519
        y: 368
        width: 85
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.continueClicked() }
    }
}
