import QtQuick
import Ambrosia

// Finder Device Software Updates section (DeviceSoftwareUpdatesViewController-view-700x259, 700x259pt).
// Measured against macOS 26 AMPDevices DeviceSoftwareUpdatesViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 700
    implicitHeight: 259
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: ""
    property string softwareVersion: "Software Version"
    property string softwareStatus: "Software Status"
    property string progressMessage: "Software Progress Message"
    property real progress: 0.0

    signal checkForUpdatesRequested()
    signal eraseAllRequested()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#dfdfdf" : "#1d1d1d"
    readonly property color trackFill: dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: dark ? "#383838" : "#d8d8d8"
    readonly property color capColor: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: -2
        y: 0
        width: 96.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Status:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        x: 102.5
        y: 0
        width: 374.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        elide: Text.ElideRight
    }

    Rectangle {
        x: 0
        y: 85.5
        width: 700
        height: 1
        color: root.sepColor
    }

    Text {
        x: -2
        y: 107
        width: 96.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Software:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        x: 104.5
        y: 107
        width: 368.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.softwareVersion
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 104.5
        y: 138
        width: 368.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.softwareStatus
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 104.5
        y: 169
        width: 137.5
        height: 24
        radius: 6
        color: updMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Check for Updates"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: updMa
            anchors.fill: parent
            onClicked: root.checkForUpdatesRequested()
        }
    }

    Rectangle {
        x: 254
        y: 169
        width: 219
        height: 24
        radius: 6
        color: eraseMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Erase All Content and Settings…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: eraseMa
            anchors.fill: parent
            onClicked: root.eraseAllRequested()
        }
    }

    Text {
        x: 104.5
        y: 208
        width: 368.5
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.progressMessage
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Horizontal progress track (104.5, 245, 368.5x8)
    Rectangle {
        x: 104.5
        y: 245
        width: 368.5
        height: 8
        radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, parent.width * Math.max(0, Math.min(1, root.progress)))
            height: parent.height
            radius: 4
            color: root.progress > 0 ? "#007aff" : root.capColor
        }
    }
}
