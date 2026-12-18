// macOS 26 Reminders Custom Early Alert sheet — pixel-matched to
// RemindersUICore_TTRMCustomEarlyAlertViewController_TTRMCustomEarlyAlertViewController-view-240x128
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 240
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string amount: ""
    property string unit: ""
    property var units: ["minutes before", "hours before", "days before", "weeks before"]

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlPressed: dark ? "#3d3d3d" : "#d4d4d4"
    readonly property color ctrlText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Amount text field (20,12 50x24 -> outer 1pt border 19,11 52x26, r: 7)
    Rectangle {
        x: 19
        y: 11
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

    // Unit NSPopUpButton (78,12 142x24, r: 6)
    Rectangle {
        x: 78
        y: 12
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

    // Cancel button (20,84 95x24, r: 6)
    Rectangle {
        x: 20
        y: 84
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

    // OK button (125,84 95x24, r: 6)
    Rectangle {
        x: 125
        y: 84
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
