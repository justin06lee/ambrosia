import QtQuick
import Ambrosia

// Device Backup settings pane (macOS 27.3 DeviceBackUpSettingsViewController, 820x237).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int backupTarget: -1 // -1: unselected (nib default), 0: iCloud, 1: local
    property bool encryptBackup: true
    property string lastBackupText: "date time of last backup to destination"

    signal changePasswordRequested()
    signal manageBackupsRequested()
    signal backUpNowRequested()
    signal restoreBackupRequested()

    implicitWidth: 820
    implicitHeight: 237
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component ActionButton: Rectangle {
        property string label: ""
        signal clicked()
        width: 143
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    component RadioRow: Item {
        property bool selected: false
        property string label: ""
        signal clicked()
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 8
            color: parent.selected ? root.ctrlOnBg : root.ctrlOffBg

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.checkInk
            }
        }

        Text {
            x: 22
            y: 0
            text: parent.label
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 0
        y: 0
        width: 164
        horizontalAlignment: Text.AlignRight
        text: "Backups:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    RadioRow {
        x: 174
        y: 0
        width: 646
        selected: root.backupTarget === 0
        label: root.matchNib
               ? "<no loc> Back up the most important data on your iPhone to iCloud"
               : "Back up the most important data on your device to iCloud"
        onClicked: root.backupTarget = 0
    }

    RadioRow {
        x: 174
        y: 24
        width: 646
        selected: root.backupTarget === 1
        label: root.matchNib
               ? "<no loc> Back up all of the data on your iPhone to this Mac"
               : "Back up all of the data on your device to this computer"
        onClicked: root.backupTarget = 1
    }

    // Encrypt local backup checkbox
    Item {
        x: 174
        y: 58
        width: 495
        height: 16

        Canvas {
            x: 0
            y: 0
            width: 16
            height: 16
            property bool cChecked: root.encryptBackup
            property bool cDark: root.dark
            onCCheckedChanged: requestPaint()
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0, 0, 16, 16, 4, 4)
                ctx.fillStyle = cChecked ? root.ctrlOnBg : root.ctrlOffBg
                ctx.fill()
                if (cChecked) {
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(11.8, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Encrypt local backup"
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.encryptBackup = !root.encryptBackup
        }
    }

    Text {
        x: 191
        y: 80
        text: "Encrypted backups protect passwords and sensitive personal data."
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    ActionButton {
        x: 677
        y: 48
        label: "Change Password…"
        onClicked: root.changePasswordRequested()
    }

    // Last backup line
    Text {
        x: 174
        y: 117
        text: "Last backup on this Mac:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 330.5
        y: 117
        text: root.lastBackupText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    ActionButton {
        x: 174
        y: 143
        label: "Manage Backups…"
        onClicked: root.manageBackupsRequested()
    }

    ActionButton {
        x: 174
        y: 179
        label: "Back Up Now"
        onClicked: root.backUpNowRequested()
    }

    ActionButton {
        x: 174
        y: 213
        label: "Restore Backup…"
        onClicked: root.restoreBackupRequested()
    }
}
