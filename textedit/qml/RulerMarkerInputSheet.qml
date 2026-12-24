import QtQuick
import Ambrosia

// AppKit Ruler Accessibility Marker Input Sheet (AppKit.framework/NSRulerViewAccessibilityPanel.nib, 349x128).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 349
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string markerType: "Right Tab Stop"
    property string markerValue: ""

    signal markerTypeClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 24
        width: 151.5
        height: 16
        text: "Ruler marker type:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Marker type popup (175.5, 20, 153.5x24)
    Rectangle {
        x: 175.5
        y: 20
        width: 153.5
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: root.markerType
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.8, 4.4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.markerTypeClicked()
        }
    }

    Text {
        x: 20
        y: 56
        width: 151.5
        height: 16
        text: "Input ruler marker value:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Marker value text field (175.5, 52, 153.5x24)
    Rectangle {
        x: 174.5
        y: 51
        width: 155.5
        height: 26
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: root.markerValue
                onTextEdited: root.markerValue = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Cancel (185, 84, 66x24)
    Rectangle {
        x: 185
        y: 84
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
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

    // OK (263, 84, 66x24)
    Rectangle {
        x: 263
        y: 84
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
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
