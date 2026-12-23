// macOS 27.3 AppKit Text List Format options sheet (AppKit NSTextRulerOptions).
// Pixel-matched against macOS 27.3 NSTextRulerOptions (228×161 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 228
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight

    property string prefixText: ""
    property string suffixText: ""
    property string markerStyle: "None"
    property var markerStyles: ["None", "•", "1.", "A.", "a.", "I.", "i."]
    property int startAt: 1
    property bool prependEnclosing: false

    signal cancelled()
    signal accepted(string prefixText, string markerStyle, string suffixText, int startAt, bool prependEnclosing)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color chkTextColor: dark ? "#dedddd" : "#272727"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color controlFill: dark ? "#353333" : "#ebebeb"
    readonly property color stepBotFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepMidLine: dark ? "#484646" : "#d5d5d5"
    readonly property color chkFill: dark ? "#393838" : "#e6e6e6"

    onDarkChanged: {
        popChevron.requestPaint()
        stepArrows.requestPaint()
        chkCanvas.requestPaint()
    }
    onPrependEnclosingChanged: chkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Column labels (y:16)
    Text { x: 20; y: 16; text: "Prefix"; color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 11 }
    Text { x: 77; y: 16; text: "Bullet/Number"; color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 11 }
    Text { x: 177; y: 16; text: "Suffix"; color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 11 }

    // Prefix field (x:19 y:33 w:42.5 h:24 r:6)
    Rectangle {
        x: 19
        y: 33
        width: 42.5
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.prefixText
            onTextEdited: root.prefixText = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
        }
    }

    // Bullet/Number popup (x:68.5 y:35 w:91 h:20 r:5)
    Rectangle {
        x: 68.5
        y: 35
        width: 91
        height: 20
        radius: 5
        color: popArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.markerStyle
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        Canvas {
            id: popChevron
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.textColor.toString()
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 4.5)
                ctx.lineTo(6.0, 2.0)
                ctx.lineTo(8.8, 4.5)
                ctx.moveTo(3.2, 7.5)
                ctx.lineTo(6.0, 10.0)
                ctx.lineTo(8.8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                var idx = root.markerStyles.indexOf(root.markerStyle)
                root.markerStyle = root.markerStyles[(idx + 1) % root.markerStyles.length]
            }
        }
    }

    // Suffix field (x:166.5 y:33 w:42.5 h:24 r:6)
    Rectangle {
        x: 166.5
        y: 33
        width: 42.5
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.suffixText
            onTextEdited: root.suffixText = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
        }
    }

    // Start at row
    Text { x: 20; y: 70; text: "Start at:"; color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 11 }
    Text { x: 174; y: 70; text: String(root.startAt); color: root.labelColor; font.family: Theme.uiFont; font.pixelSize: 11 }

    // Two-tone stepper (x:191 y:67 w:17 h:20 r:5)
    Item {
        x: 191
        y: 67
        width: 17
        height: 20

        Rectangle {
            anchors.fill: parent
            radius: 5
            color: root.controlFill
        }

        // Bottom half (disabled at min=1)
        Item {
            x: 0
            y: 10
            width: 17
            height: 10
            clip: true
            Rectangle {
                y: -10
                width: 17
                height: 20
                radius: 5
                color: root.startAt <= 1 ? root.stepBotFill : root.controlFill
            }
        }

        // Center divider hairline
        Rectangle {
            x: 2.5
            y: 9.5
            width: 12
            height: 1
            color: root.stepMidLine
        }

        Canvas {
            id: stepArrows
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.strokeStyle = root.dark ? "#9b9b9b" : "#707070"
                ctx.beginPath()
                ctx.moveTo(5.3, 6.5)
                ctx.lineTo(8.5, 3.5)
                ctx.lineTo(11.7, 6.5)
                ctx.stroke()

                ctx.strokeStyle = root.dark ? "#767676" : "#8d8d8d"
                ctx.beginPath()
                ctx.moveTo(5.3, 13.5)
                ctx.lineTo(8.5, 16.5)
                ctx.lineTo(11.7, 13.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 10
            onClicked: root.startAt = Math.min(999, root.startAt + 1)
        }
        MouseArea {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 10
            onClicked: root.startAt = Math.max(1, root.startAt - 1)
        }
    }

    // Prepend enclosing list marker row
    Text {
        x: 20
        y: 95
        text: "Prepend enclosing list marker"
        color: root.chkTextColor
        font.family: Theme.uiFont
        font.pixelSize: 11

        MouseArea {
            anchors.fill: parent
            onClicked: root.prependEnclosing = !root.prependEnclosing
        }
    }

    Rectangle {
        x: 194
        y: 95
        width: 14
        height: 14
        radius: 3.5
        color: root.prependEnclosing ? Theme.accent.bg : root.chkFill

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                if (!root.prependEnclosing) return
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
            onClicked: root.prependEnclosing = !root.prependEnclosing
        }
    }

    // Cancel button (x:20 y:125 w:90 h:20)
    Rectangle {
        x: 20
        y: 125
        width: 90
        height: 20
        radius: 5
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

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

    // OK button (x:118 y:125 w:90 h:20)
    Rectangle {
        x: 118
        y: 125
        width: 90
        height: 20
        radius: 5
        color: okArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted(root.prefixText, root.markerStyle, root.suffixText, root.startAt, root.prependEnclosing)
        }
    }
}
