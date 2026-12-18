// AudioSensorUnitSection — AVB Audio Sensor Unit inspector section (macOS 26 AACManagementSensorUnitInfoViewController-view-793x61).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 793
    implicitHeight: 62
    width: 793
    height: 62
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool expanded: false
    property string sensorUnitName: ""
    property string clockDomain: ""

    readonly property color disabledLabelInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color chevronInk: Theme.dark ? "#7d7d7d" : "#969696"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Canvas {
        id: disclosureArrow
        x: 0
        y: 0
        width: 13
        height: 13
        property bool darkMode: Theme.dark
        property bool isOpen: root.expanded
        onDarkModeChanged: requestPaint()
        onIsOpenChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = root.chevronInk
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (isOpen) {
                ctx.moveTo(3, 4.5); ctx.lineTo(6.5, 8); ctx.lineTo(10, 4.5)
            } else {
                ctx.moveTo(5, 2.5); ctx.lineTo(8.5, 6); ctx.lineTo(5, 9.5)
            }
            ctx.stroke()
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 19
        y: 0
        width: 774
        height: 13
        text: "Sensor Unit: "
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.disabledLabelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 17
        y: 24
        width: 244
        height: 14
        text: "Sensor Unit Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.disabledLabelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 266
        y: 19
        width: 502
        height: 24
        radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.sensorUnitName
            onTextChanged: root.sensorUnitName = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: Theme.dark ? "#fafafa" : "#060606"
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Canvas {
        id: nameSpinner
        x: 775
        y: 19
        width: 16
        height: 16
        property bool darkMode: Theme.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.translate(8, 8)
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = i * Math.PI / 4
                var alpha = 0.22 + 0.50 * (i / 7.0)
                ctx.strokeStyle = darkMode
                    ? "rgba(255,255,255," + (alpha * 0.65).toFixed(2) + ")"
                    : "rgba(0,0,0," + (alpha * 0.45).toFixed(2) + ")"
                ctx.beginPath()
                ctx.moveTo(Math.sin(a) * 3.8, -Math.cos(a) * 3.8)
                ctx.lineTo(Math.sin(a) * 7.0, -Math.cos(a) * 7.0)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 17
        y: 48
        width: 244
        height: 14
        text: "Clock Domain:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.disabledLabelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 267
        y: 48
        width: 500
        height: 14
        text: root.clockDomain
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.disabledLabelInk
        verticalAlignment: Text.AlignVCenter
    }
}
