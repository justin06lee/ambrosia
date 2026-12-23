import QtQuick
import Ambrosia

// Device choose backup to restore sheet (macOS 27.3 DeviceChooseBackupViewController, 503x230).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"
    property string selectedBackup: "Item 1"
    property string lastBackupDate: "date and time of last backup"
    property string passwordText: ""

    signal cancelled()
    signal restoreRequested(string backup, string password)

    implicitWidth: 503
    implicitHeight: 230
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 444
        text: root.matchNib
              ? ("Choose a backup to restore. This will restore only the contacts,\ncalendars, notes, text messages, and settings, not the " + root.deviceName + " firmware.")
              : ("Choose a backup to restore. This will restore only the contacts, calendars, notes, text messages, and settings, not the " + root.deviceName + " firmware.")
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // Backup popup row
    Text {
        x: 20
        y: 76
        width: 126
        horizontalAlignment: Text.AlignRight
        text: "Backup:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 156
        y: 72
        width: 86
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedBackup
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 5.3)
                ctx.lineTo(5.0, 2.5)
                ctx.lineTo(8.0, 5.3)
                ctx.moveTo(2.0, 8.7)
                ctx.lineTo(5.0, 11.5)
                ctx.lineTo(8.0, 8.7)
                ctx.stroke()
            }
        }
    }

    // Last backed up info row
    Text {
        x: 156
        y: 111
        text: "Last backed up:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 260.5
        y: 111
        text: root.lastBackupDate
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Password secure field row
    Text {
        x: 20
        y: 146
        width: 126
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 155
        y: 141
        width: 312
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            onTextChanged: root.passwordText = text
        }
    }

    // Bottom buttons
    Rectangle {
        x: 330
        y: 186
        width: 70.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 412.5
        y: 186
        width: 70.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Restore"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.restoreRequested(root.selectedBackup, root.passwordText)
        }
    }
}
