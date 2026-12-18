import QtQuick
import Ambrosia

// Finder Manage Device Backups sheet (DeviceManageBackupsViewController-view-400x280, 400x283pt).
// Measured against macOS 26 AMPDevices DeviceManageBackupsViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var backups: []
    property int selectedIndex: -1

    signal deleteBackupRequested(int index)
    signal okRequested()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color colDiv: dark ? "#393939" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#dfdfdf" : "#1d1d1d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Device backups:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // 2-column split table well (20, 46, 360x180)
    Rectangle {
        x: 20
        y: 46
        width: 360
        height: 180
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Rectangle {
            x: 221
            y: 1
            width: 1
            height: 178
            color: root.colDiv
        }

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.backups
            delegate: Rectangle {
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex ? "#007aff" : "transparent"
                Text {
                    x: 8
                    width: 210
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: index === root.selectedIndex ? "#ffffff" : root.primaryText
                    elide: Text.ElideRight
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Rectangle {
        x: 20
        y: 239
        width: 112
        height: 24
        radius: 6
        color: delMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Delete Backup"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: delMa
            anchors.fill: parent
            onClicked: root.deleteBackupRequested(root.selectedIndex)
        }
    }

    Rectangle {
        x: 296
        y: 239
        width: 84
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okRequested()
        }
    }
}
