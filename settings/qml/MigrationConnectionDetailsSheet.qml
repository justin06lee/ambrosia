import QtQuick
import Ambrosia

// Migration Assistant Connection Details sheet (ProgressConnectionsSheetViewController-view-535x321, 535x323pt).
// Measured against macOS 26 Migration Assistant ProgressConnectionsSheetViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 535
    implicitHeight: 323
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var connections: []
    property string statusFooter: ""

    signal done()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#e8e8e8" : "#1d1d1d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 30
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Connection Details"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        x: 30
        y: 38
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Migration Assistant automatically selects the best available connection"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    // Connections table body
    Rectangle {
        x: 0
        y: 60
        width: root.width
        height: 212
        color: root.listBg

        ListView {
            anchors.fill: parent
            clip: true
            model: root.connections
            delegate: Item {
                width: ListView.view.width
                height: 36
                Text {
                    x: 30
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.primaryText
                }
            }
        }
    }

    Text {
        x: 30
        y: 288
        height: 14
        verticalAlignment: Text.AlignVCenter
        visible: text.length > 0
        text: root.statusFooter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 459
        y: 283
        width: 56
        height: 24
        radius: 6
        color: doneMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.done()
        }
    }
}
