import QtQuick
import Ambrosia

// Printer Sharing Settings pane (PrinterService-view-424x287, 424x287pt).
// Measured against macOS 27.3 PrinterService in Dark and Light modes.
Item {
    id: root
    implicitWidth: 424
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusHeading: "Screen Sharing is On"
    property var printers: []
    property var users: []

    signal openPrintersSettingsRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#ffffff" : "#000000"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#4c4b4b" : "#dedede"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 28
        y: 0
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.statusHeading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 8
        y: 24
        text: "Printer Sharing allows other people to use printers connected to\nthis computer."
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        x: 174.5
        y: 65
        width: 244.5
        height: 24
        radius: 6
        color: openMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Open Printers & Scanners Settings..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: openMa
            anchors.fill: parent
            onClicked: root.openPrintersSettingsRequested()
        }
    }

    Text {
        x: 6
        y: 95
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Printers:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 5
        y: 117
        width: 162
        height: 139
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.printers
            delegate: Item {
                width: ListView.view.width
                height: 22
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.primaryText
                }
            }
        }
    }

    Text {
        x: 177
        y: 95
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Users:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 176
        y: 117
        width: 242
        height: 139
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.users
            delegate: Item {
                width: ListView.view.width
                height: 22
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.primaryText
                }
            }
        }
    }
}
