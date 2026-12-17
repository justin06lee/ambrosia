import QtQuick
import Ambrosia

// Shared macOS Document Titlebar Rename/Move/Lock popover, pixel-matched to macOS 26
// AppKit.framework NSDocumentTitlebarPopoverView.nib (320×150 pt).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: ""
    property string documentName: ""
    property string locationLabel: "Documents"
    property bool locked: true

    signal locationClicked()

    readonly property color titleInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color labelInk: Theme.dark ? "#8b8b8b" : "#6c6c6c"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        visible: root.message.length > 0
        x: 20; y: 10; width: 280; height: 16
        text: root.message
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text { x: 18; y: 48; width: 45.5; height: 16; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 70.5; y: 43; width: 230.5; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: 26
            text: root.documentName
            onTextChanged: root.documentName = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Text { x: 18; y: 81; width: 45.5; height: 16; text: "Tags:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Text { x: 18; y: 114; width: 45.5; height: 16; text: "Where:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 71.5; y: 110; width: 196.5; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.locationLabel
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.locationClicked() }
    }

    // Padlock toggle
    Canvas {
        x: 280; y: 114; width: 16; height: 16
        property bool isLocked: root.locked
        property color ink: root.labelInk
        onIsLockedChanged: requestPaint()
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.fillStyle = ink
            ctx.lineWidth = 1.4
            ctx.beginPath()
            if (isLocked) {
                ctx.arc(8, 5.2, 3.0, Math.PI, 0, false)
                ctx.lineTo(11, 7.5)
                ctx.moveTo(5, 5.2)
                ctx.lineTo(5, 7.5)
            } else {
                ctx.arc(10.5, 5.2, 3.0, Math.PI, 0, false)
                ctx.lineTo(13.5, 7.5)
            }
            ctx.stroke()
            ctx.beginPath()
            ctx.roundedRect(3.2, 7.2, 9.6, 7.2, 1.5, 1.5)
            ctx.fill()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.locked = !root.locked }
    }
}
