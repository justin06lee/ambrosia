import QtQuick
import Ambrosia

// AppKit Text List Options Sheet (AppKit.framework/NSTextRulerOptions.nib, 228x161).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 228
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string prefixText: ""
    property string markerStyle: "None"
    property string suffixText: ""
    property string startAtText: "1"
    property bool prependEnclosing: false

    signal markerPopupClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color stepBotFill: dk ? "#2c2a2a" : "#f5f5f5"
    readonly property color stepMidRule: dk ? "#444242" : "#dddddd"
    readonly property color stepGlyph: dk ? "#a2a1a1" : "#787878"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Column headings
    Text { x: 20; y: 16; height: 14; text: "Prefix"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 76.5; y: 16; height: 14; text: "Bullet/Number"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 177.5; y: 16; height: 14; text: "Suffix"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }

    // Prefix field (20, 34, 40.5x22)
    Rectangle {
        x: 19
        y: 33
        width: 42.5
        height: 24
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 4
                anchors.rightMargin: 4
                text: root.prefixText
                onTextEdited: root.prefixText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                horizontalAlignment: TextInput.AlignRight
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Bullet/Number popup (68.5, 35, 91x20)
    Rectangle {
        x: 68.5
        y: 35
        width: 91
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.markerStyle
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.8)
                ctx.lineTo(4.5, 1.5)
                ctx.lineTo(7.0, 3.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 6.2)
                ctx.lineTo(4.5, 8.5)
                ctx.lineTo(7.0, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.markerPopupClicked()
        }
    }

    // Suffix field (167.5, 34, 40.5x22)
    Rectangle {
        x: 166.5
        y: 33
        width: 42.5
        height: 24
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 4
                anchors.rightMargin: 4
                text: root.suffixText
                onTextEdited: root.suffixText = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Start at row
    Text { x: 20; y: 70; height: 14; text: "Start at:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); color: root.textPrimary; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }

    Text {
        x: 171.5
        y: 70
        width: 14
        height: 14
        text: root.startAtText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Two-tone small stepper (191, 67, 17x20)
    Rectangle {
        x: 191
        y: 67
        width: 17
        height: 20
        radius: 4.5
        color: root.stepBotFill
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: parent.width
            height: 10
            radius: 4.5
            color: root.ctrlFill

            Rectangle {
                x: 0
                y: 5
                width: parent.width
                height: 5
                color: root.ctrlFill
            }
        }

        Rectangle {
            x: 0
            y: 9.5
            width: parent.width
            height: 1
            color: root.stepMidRule
        }

        Canvas {
            property color ink: root.stepGlyph
            onInkChanged: requestPaint()
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.3, 6.2)
                ctx.lineTo(8.5, 3.2)
                ctx.lineTo(11.7, 6.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(5.3, 13.8)
                ctx.lineTo(8.5, 16.8)
                ctx.lineTo(11.7, 13.8)
                ctx.stroke()
            }
        }
    }

    // Trailing-checkbox row: Prepend enclosing list marker (20, 95, 188x14)
    Item {
        x: 20
        y: 95
        width: 188
        height: 14

        Text {
            x: 0
            y: 0
            height: 14
            text: "Prepend enclosing list marker"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#e3e3e3" : "#343434"
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 174
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.prependEnclosing ? root.cbOn : root.cbOff

            Canvas {
                visible: root.prependEnclosing
                property color ink: root.textControl
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.prependEnclosing = !root.prependEnclosing
        }
    }

    // Cancel (20, 125, 90x20)
    Rectangle {
        x: 20
        y: 125
        width: 90
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // OK (118, 125, 90x20)
    Rectangle {
        x: 118
        y: 125
        width: 90
        height: 20
        radius: 5
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
