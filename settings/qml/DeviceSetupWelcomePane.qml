import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Welcome"
    property string infoText: "Information"
    property int setupMode: matchNib ? -1 : 0 // -1=none (nib default), 0=new device, 1=restore
    property string selectedBackup: "Item 1"
    property var backupChoices: ["Item 1"]
    property string lastBackupText: "Last Backup"

    signal cancelled()
    signal continued(int mode, string backup)

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOnDot: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    width: 1222
    height: 750
    implicitWidth: 1222
    implicitHeight: 750

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Welcome heading (62, 42, 109x31, 26pt Regular)
    Text {
        x: 64
        y: 42
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: Font.Normal
        color: root.primaryInk
    }

    // Information subtitle (62, 84, 73.5x16, 13pt)
    Text {
        x: 64
        y: 84
        text: root.infoText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
    }

    // Radio 0: Set up as new device (64, 141, 150.5x16)
    Item {
        x: 64
        y: 141
        width: 151
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.setupMode === 0 ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.setupMode === 0
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioOnDot
            }
        }
        Text {
            x: 22; y: 0
            text: "Set up as new device"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.setupMode = 0
        }
    }

    // Radio 1: Restore from this backup: (64, 169, 178x16)
    Item {
        x: 64
        y: 169
        width: 178
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.setupMode === 1 ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.setupMode === 1
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioOnDot
            }
        }
        Text {
            x: 22; y: 0
            text: "Restore from this backup:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.setupMode = 1
        }
    }

    // Backup popup button (250, 166, 214x24, 11pt)
    Rectangle {
        x: 250
        y: 166
        width: 214
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedBackup
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlInk
        }
        Canvas {
            id: popChev
            x: parent.width - 19
            y: 4
            width: 14
            height: 16
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.2); ctx.lineTo(10.0, 6.2)
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.8); ctx.lineTo(10.0, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.backupChoices.length > 1) {
                    var idx = root.backupChoices.indexOf(root.selectedBackup)
                    root.selectedBackup = root.backupChoices[(idx + 1) % root.backupChoices.length]
                }
            }
        }
    }

    // Last Backup caption (82, 198, 68.5x14, 11pt)
    Text {
        x: 84
        y: 198
        text: root.lastBackupText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    // Cancel button (288, 252, 84x24)
    Rectangle {
        x: 288
        y: 252
        width: 84
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // Continue button (380, 252, 84x24)
    Rectangle {
        x: 380
        y: 252
        width: 84
        height: 24
        radius: 6
        color: contMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: contMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continued(root.setupMode, root.selectedBackup)
        }
    }
}
