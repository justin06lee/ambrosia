// AudioControlConfigSection — AVB Audio Control inspector section (macOS 27.3 Golden Gate AACManagementControlInfoViewController-view-793x61).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 793
    implicitHeight: 62
    width: 793
    height: 62
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool expanded: false
    property string controlName: ""
    property string controlType: ""

    readonly property color disabledLabelInk: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color chevronInk: dark ? "#7d7d7d" : "#969696"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Canvas {
        id: disclosureArrow
        x: 0
        y: 0
        width: 13
        height: 13
        property bool darkMode: root.dark
        property bool isOpen: root.expanded
        onDarkModeChanged: requestPaint()
        onIsOpenChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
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
        text: "Control: "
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
        text: "Control Name:"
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
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.controlName
            onTextChanged: root.controlName = text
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
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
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
        text: "Control Type:"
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
        text: root.controlType
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.disabledLabelInk
        verticalAlignment: Text.AlignVCenter
    }
}
