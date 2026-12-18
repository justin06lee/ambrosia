// macOS 26 Time Machine Select Backup Disk sheet (TimeMachine).
// Pixel-matched against macOS 26 BackupVolumeBrowserWindow-win-372x335 (656×335 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 656
    implicitHeight: 335
    width: implicitWidth
    height: implicitHeight

    signal cancelled()
    signal useSelectedDiskRequested()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: "These disks contain Time Machine backups. Select the disk you want to use with Time Machine:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    // Backup disk list well (x:20 y:57 w:616 h:224)
    Rectangle {
        x: 20
        y: 57
        width: 616
        height: 224
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Cancel button (x:423.5 y:291 w:66 h:24)
    Rectangle {
        x: 423.5
        y: 291
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text { anchors.centerIn: parent; text: "Cancel"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelArea; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // Use Selected Disk button (x:501.5 y:291 w:134.5 h:24)
    Rectangle {
        x: 501.5
        y: 291
        width: 134.5
        height: 24
        radius: 6
        color: useArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text { anchors.centerIn: parent; text: "Use Selected Disk"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: useArea; anchors.fill: parent; onClicked: root.useSelectedDiskRequested() }
    }
}
