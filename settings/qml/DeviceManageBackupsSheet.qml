import QtQuick
import Ambrosia

// Finder Manage Device Backups sheet (DeviceManageBackupsViewController.nib, 400×283 pt).
// Measured against macOS 27.3 AMPDevices DeviceManageBackupsViewController in Dark and Light modes.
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color colDiv: dark ? "#404040" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
