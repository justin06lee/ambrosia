// macOS 26 AppKit Text Ruler Add Style sheet (AppKit NSTextRulerOptions).
// Pixel-matched against macOS 26 NSTextRulerOptions-win-247x131 (247×138 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 247
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight

    property string styleName: ""
    property bool includeFont: false

    signal cancelled()
    signal addRequested(string styleName, bool includeFont)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color chkFill: dark ? "#343434" : "#dedede"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    onDarkChanged: chkCanvas.requestPaint()
    onIncludeFontChanged: chkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: "Type a name for the current ruler:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Name field (x:19 y:41 w:209 h:24 r:6)
    Rectangle {
        x: 19
        y: 41
        width: 209
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.styleName
            onTextEdited: root.styleName = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
        }
    }

    // Checkbox (x:22 y:72 w:14 h:14 r:3.5)
    Rectangle {
        x: 22
        y: 72
        width: 14
        height: 14
        radius: 3.5
        color: root.includeFont ? Theme.accent : root.chkFill

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (!root.includeFont) return
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(6.0, 10.2)
                ctx.lineTo(10.6, 3.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.includeFont = !root.includeFont
        }
    }

    Text {
        x: 40
        y: 72
        text: "Include the font with the ruler"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11

        MouseArea {
            anchors.fill: parent
            onClicked: root.includeFont = !root.includeFont
        }
    }

    // Cancel button (x:103 y:98 w:58 h:20)
    Rectangle {
        x: 103
        y: 98
        width: 58
        height: 20
        radius: 5
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Add button (x:169 y:98 w:58 h:20)
    Rectangle {
        x: 169
        y: 98
        width: 58
        height: 20
        radius: 5
        color: addArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: addArea
            anchors.fill: parent
            onClicked: root.addRequested(root.styleName, root.includeFont)
        }
    }
}
