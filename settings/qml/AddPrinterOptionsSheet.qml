import QtQuick
import Ambrosia

// Add Printer Installable Options confirmation sheet (QueueCreation, 466x365).
// Pixel-matched against macOS 26 AddPrinter.app (QueueCreation.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 466
    implicitHeight: 365
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string printerName: ""
    property bool ready: false
    default property alias optionsContent: optionsHost.data

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color disBtnFill: dark ? "#262626" : "#ececec"
    readonly property color disBtnText: dark ? "#5c5c5c" : "#afafaf"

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
