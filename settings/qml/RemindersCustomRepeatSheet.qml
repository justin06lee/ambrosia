// macOS 27.3 Reminders Custom Repeat sheet — pixel-matched to
// RemindersUICore_TTRMCustomRepeatViewController_TTRMCustomRepeatViewController-view-202x159
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 202
    implicitHeight: 159
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string frequency: ""
    property var frequencies: ["Hourly", "Daily", "Weekly", "Monthly", "Yearly"]
    property string intervalText: ""
    property string unitLabel: "hour(s)"

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 24
        width: 70
        height: 16
        text: "Frequency:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Frequency popup (96,20 86x24, r: 6)
    Rectangle {
        x: 96
        y: 20
        width: 86
        height: 24
        radius: 6
        color: crFreqMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 8
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.frequency
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: crChev
            x: parent.width - 18
            y: 5
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2)
                ctx.lineTo(6.0, 2.4)
                ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8)
                ctx.lineTo(6.0, 11.6)
                ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { crChev.requestPaint() }
            }
        }

        MouseArea {
            id: crFreqMa
            anchors.fill: parent
            onClicked: {
                var idx = root.frequencies.indexOf(root.frequency)
                root.frequency = root.frequencies[(idx + 1) % root.frequencies.length]
            }
        }
    }

    Text {
        x: 20
        y: 56
        width: 36
        height: 16
        text: "Every"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Interval text field (62,52 30x24 -> outer 1pt border 61,51 32x26, r: 7)
    Rectangle {
        x: 61
        y: 51
        width: 32
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 5
            y: 5
            width: parent.width - 10
            height: 16
            text: root.intervalText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.intervalText = text
        }
    }

    Text {
        x: 100
        y: 56
        width: 84
        height: 16
        text: root.unitLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Cancel button (30,115 66x24, r: 6)
    Rectangle {
        x: 30
        y: 115
        width: 66
        height: 24
        radius: 6
        color: crCancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: crCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (106,115 66x24, r: 6)
    Rectangle {
        x: 106
        y: 115
        width: 66
        height: 24
        radius: 6
        color: crOkMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: crOkMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
