import QtQuick
import Ambrosia

// Add Printer Installable Options confirmation sheet (QueueCreation, 466x365).
// Pixel-matched against macOS 27.3 Golden Gate AddPrinter.app (QueueCreation.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 466
    implicitHeight: 365
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string printerName: ""
    property bool ready: false
    default property alias optionsContent: optionsHost.data

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color disBtnFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disBtnText: dark ? "#6f6e6e" : "#9a9a9a"

    Text {
        x: 90
        y: 20
        width: 358
        text: root.printerName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelText
    }

    Text {
        x: 90
        y: 56
        width: 358
        wrapMode: Text.WordWrap
        text: "Make sure your printer's options are accurately shown here so you\ncan take full advantage of them."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.labelText
    }

    Rectangle {
        x: 20
        y: 91.5
        width: 426
        height: 1
        color: root.sepColor
    }

    Item {
        id: optionsHost
        x: 20
        y: 101
        width: 426
        height: 200
        clip: true
    }

    Rectangle {
        x: 290
        y: 321
        width: 72
        height: 24
        radius: 6
        color: root.ready ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ready ? root.btnText : root.disBtnText
        }
        MouseArea { anchors.fill: parent; enabled: root.ready; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 374
        y: 321
        width: 72
        height: 24
        radius: 6
        color: root.ready ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ready ? root.btnText : root.disBtnText
        }
        MouseArea { anchors.fill: parent; enabled: root.ready; onClicked: root.accepted() }
    }
}
