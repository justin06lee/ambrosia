// macOS 27.3 Reminders Custom Early Alert sheet — pixel-matched to
// RemindersUICore_TTRMCustomEarlyAlertViewController (settled 240x136)
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 240
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string amount: ""
    property string unit: ""
    property var units: ["minutes before", "hours before", "days before", "weeks before"]

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Amount text field (outer 1pt border 19,19 52x26, r: 7)
    Rectangle {
        x: 19
        y: 19
        width: 52
        height: 26
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 5
            width: parent.width - 12
            height: 16
            text: root.amount
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.amount = text
        }
    }

    // Unit NSPopUpButton (78,20 142x24, r: 6)
    Rectangle {
        x: 78
        y: 20
        width: 142
        height: 24
        radius: 6
        color: eaUnitMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 8
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.unit
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: eaChev
            x: parent.width - 18
            y: 5
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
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
                function onDarkChanged() { eaChev.requestPaint() }
            }
        }

        MouseArea {
            id: eaUnitMa
            anchors.fill: parent
            onClicked: {
                var idx = root.units.indexOf(root.unit)
                root.unit = root.units[(idx + 1) % root.units.length]
            }
        }
    }

    // Cancel button (20,92 95x24, r: 6)
    Rectangle {
        x: 20
        y: 92
        width: 95
        height: 24
        radius: 6
        color: eaCancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: eaCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (125,92 95x24, r: 6)
    Rectangle {
        x: 125
        y: 92
        width: 95
        height: 24
        radius: 6
        color: eaOkMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            id: eaOkMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
