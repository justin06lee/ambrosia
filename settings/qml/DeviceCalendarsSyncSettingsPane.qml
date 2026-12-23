import QtQuick
import Ambrosia

// Device Calendars sync settings pane (macOS 27.3 DeviceSettingsCalendars, 700x280).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "%@"
    property bool syncCalendars: true
    property int syncScope: 0 // 0: all calendars (selected in nib), 1: selected calendars
    property bool putNewEvents: true
    property string defaultCalendar: ""
    property bool limitOldEvents: true
    property string daysLimit: ""

    implicitWidth: 700
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component CheckRow: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16

        Canvas {
            x: 0
            y: 0
            width: 16
            height: 16
            property bool cChecked: parent.checked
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
            text: parent.label
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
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

    CheckRow {
        x: 20
        y: 20
        width: 240
        checked: root.syncCalendars
        label: "Sync calendars onto " + root.deviceName
        onToggled: root.syncCalendars = !root.syncCalendars
    }

    Text {
        x: 0
        y: 56
        width: 140
        horizontalAlignment: Text.AlignRight
        text: "Sync:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    RadioRow {
        x: 150
        y: 56
        width: 160
        selected: root.syncScope === 0
        label: "All calendars"
        onClicked: root.syncScope = 0
    }

    RadioRow {
        x: 150
        y: 77
        width: 180
        selected: root.syncScope === 1
        label: "Selected calendars"
        onClicked: root.syncScope = 1
    }

    Text {
        x: 0
        y: 113
        width: 140
        horizontalAlignment: Text.AlignRight
        text: "Calendars:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Embedded calendar list slot
    Item {
        x: 130
        y: 103
        width: 300
        height: 125
    }

    CheckRow {
        x: 150
        y: 232
        width: 365
        checked: root.putNewEvents
        label: root.matchNib
               ? "Put new events created on this iPhone into the calendar:"
               : "Put new events created on this device into the calendar:"
        onToggled: root.putNewEvents = !root.putNewEvents
    }

    Rectangle {
        x: 521
        y: 228
        width: 57.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.defaultCalendar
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

    CheckRow {
        x: 150
        y: 260
        width: 205
        checked: root.limitOldEvents
        label: "Do not sync events older than"
        onToggled: root.limitOldEvents = !root.limitOldEvents
    }

    Rectangle {
        x: 360
        y: 255
        width: 42
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.daysLimit
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            onTextChanged: root.daysLimit = text
        }
    }

    Text {
        x: 409
        y: 260
        text: "days."
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
