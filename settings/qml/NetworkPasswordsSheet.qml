import QtQuick
import Ambrosia

// AirPort Equivalent Network Passwords sheet (EquivalentNetworkPasswordViewController, 562x259).
// Pixel-matched against macOS 26 AirPort Utility.app (EquivalentNetworkPasswordViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 562
    implicitHeight: 259
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var entries: []

    signal doneClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 18
        y: 20
        width: 77.5
        text: " Passwords"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    Rectangle {
        x: 20
        y: 43.5
        width: 522
        height: 1
        color: root.sepColor
    }

    ListView {
        x: 20
        y: 53
        width: 522
        height: 142
        clip: true
        model: root.entries
        delegate: Item {
            width: ListView.view.width
            height: 24
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
            }
        }
    }

    Rectangle {
        x: 486
        y: 215
        width: 56
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.doneClicked() }
    }
}
