import QtQuick
import Ambrosia

// Contacts Smart List Editor Sheet (AddressBook.framework/ABSmartGroupUI.nib, 648x203).
// Pixel-matched against macOS 27.3 Golden Gate AddressBook.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 648
    implicitHeight: 203
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string listName: ""
    property var matchModes: ["any", "all"]
    property int matchModeIndex: 0

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color wellOuterBorder: "#aaaaaa"
    readonly property color wellInnerBorder: dk ? "#3a3a3a" : "#e8e8e8"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Smart List Name: + field (129.5, 10, 499.5x26, r=6)
    Text {
        x: 20
        y: 15
        width: 108
        height: 16
        text: "Smart List Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 129.5
        y: 10
        width: 499.5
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
            text: root.listName
            onTextEdited: root.listName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Contains cards which match [any] of the following conditions:
    Text {
        x: 20
        y: 46
        width: 173
        height: 16
        text: "Contains cards which match"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 194
        y: 42
        width: 69
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 11
            y: 0
            width: parent.width - 30
            height: parent.height
            text: root.matchModes[root.matchModeIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Canvas {
            x: parent.width - 19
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
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.matchModeIndex = (root.matchModeIndex + 1) % root.matchModes.length
        }
    }

    Text {
        x: 267
        y: 46
        width: 175
        height: 16
        text: "of the following conditions:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Condition list well (20, 75, 608x77: 1pt #aaaaaa outer + 1pt #3a3a3a/#e8e8e8 inner + #1e1e1e/#ffffff fill)
    Rectangle {
        x: 20
        y: 75
        width: 608
        height: 77
        color: root.wellOuterBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.wellInnerBorder

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                color: root.wellFill
            }
        }
    }

    // Help ? circle (20, 163, 24x24)
    Rectangle {
        x: 20
        y: 163
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.variableAxes: ({ opsz: 14 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Cancel (456, 163, 80x24)
    Rectangle {
        x: 456
        y: 163
        width: 80
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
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

    // OK (548, 163, 80x24)
    Rectangle {
        x: 548
        y: 163
        width: 80
        height: 24
        radius: 6
        color: okMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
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
