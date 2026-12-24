import QtQuick
import Ambrosia

// AppKit Document Titlebar Rename/Location Popover (AppKit.framework/NSDocumentTitlebarPopoverView.nib, 320x150).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string messageText: "Message"
    property string documentName: ""
    property var locations: ["Item 1", "Desktop", "Documents", "iCloud Drive"]
    property int locationIndex: 0
    property bool locked: true

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dk ? "#8c8b8b" : "#767676"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color lockInk: dk ? "#7c7c7c" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header message (18, 10)
    Text {
        x: 20
        y: 10
        width: 280
        height: 16
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Name:
    Text {
        x: 18
        y: 48
        width: 45.5
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        color: root.textMuted
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 70.5
        y: 43
        width: 230.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8
            y: 5
            width: parent.width - 16
            height: 16
            text: root.documentName
            onTextEdited: root.documentName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Tags:
    Text {
        x: 18
        y: 81
        width: 45.5
        height: 16
        text: "Tags:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        color: root.textMuted
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Where:
    Text {
        x: 18
        y: 114
        width: 45.5
        height: 16
        text: "Where:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        color: root.textMuted
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 71.5
        y: 110
        width: 196.5
        height: 24
        radius: 6
        color: locMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 12
            y: 0
            width: parent.width - 34
            height: parent.height
            text: root.locations[root.locationIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 20
            y: 5
            width: 12
            height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.0, 5.2);
                ctx.lineTo(6.0, 2.2);
                ctx.lineTo(9.0, 5.2);
                ctx.moveTo(3.0, 8.8);
                ctx.lineTo(6.0, 11.8);
                ctx.lineTo(9.0, 8.8);
                ctx.stroke();
            }
        }

        MouseArea {
            id: locMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.locationIndex = (root.locationIndex + 1) % root.locations.length
        }
    }

    // Original Ambrosia 13x15 lock toggle button (281.5, 114)
    Item {
        x: 281.5
        y: 114
        width: 13
        height: 15

        Canvas {
            anchors.fill: parent
            property color ink: root.lockInk
            property bool isLocked: root.locked
            onInkChanged: requestPaint()
            onIsLockedChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.fillStyle = ink;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";

                // Shackle arch
                ctx.beginPath();
                if (isLocked) {
                    ctx.arc(6.5, 5.0, 2.8, Math.PI, 0);
                    ctx.lineTo(9.3, 7.2);
                    ctx.moveTo(3.7, 5.0);
                    ctx.lineTo(3.7, 7.2);
                } else {
                    ctx.arc(8.2, 4.4, 2.6, Math.PI, 0);
                    ctx.lineTo(10.8, 7.2);
                }
                ctx.stroke();

                // Lock body
                ctx.beginPath();
                ctx.roundedRect(2.0, 6.8, 9.0, 7.0, 1.5, 1.5);
                ctx.fill();
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.locked = !root.locked
        }
    }
}
