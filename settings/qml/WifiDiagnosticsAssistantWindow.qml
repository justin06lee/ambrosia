import QtQuick
import Ambrosia

// Wireless Diagnostics Assistant window shell (WDWindow, 624x412).
// Pixel-matched against macOS 27.3 Golden Gate Wireless Diagnostics.app (WDWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 624
    implicitHeight: 412
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string title: "Wireless Diagnostics"
    default property alias stepContent: container.data

    signal backClicked()
    signal continueClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: "#aaaaaa"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
