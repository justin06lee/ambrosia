import QtQuick
import Ambrosia

// Safari Default Browser Import sheet (SetDefaultBrowserSheet-view-692x431, 692x431pt).
// Measured against macOS 26 Safari SetDefaultBrowserSheet in Dark and Light modes.
Item {
    id: root
    implicitWidth: 692
    implicitHeight: 431
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal dismissed()
    signal importSettingsRequested()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#e8e8e8" : "#1d1d1d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 0
        y: 377.5
        width: root.width
        height: 1
        color: root.sepColor
    }

    Rectangle {
        x: 466
        y: 387
        width: 76.5
        height: 24
        radius: 6
        color: notNowMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Not Now"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: notNowMa
            anchors.fill: parent
            onClicked: root.dismissed()
        }
    }

    Rectangle {
        x: 554.5
        y: 387
        width: 117.5
        height: 24
        radius: 6
        color: importMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Import Settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: importMa
            anchors.fill: parent
            onClicked: root.importSettingsRequested()
        }
    }
}
