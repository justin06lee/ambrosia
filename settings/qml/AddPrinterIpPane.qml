import QtQuick
import Ambrosia

// Add Printer IP Address pane (IP, 486x350).
// Pixel-matched against macOS 26 AddPrinter.app IP.plugin (IP.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 486
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string address: ""
    property int protocolIndex: 0
    property string queue: ""

    readonly property var protocols: [
        "AirPrint",
        "Internet Printing Protocol - IPP",
        "Line Printer Daemon - LPD",
        "HP Jetdirect - Socket"
    ]

    readonly property color cardFill: dark ? "#252525" : "#eeeeee"
    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#393939" : "#cacaca"
    readonly property color popupFill: dark ? "#363636" : "#dcdcdc"
    readonly property color popupText: dark ? "#dfdfdf" : "#232323"

    // Rounded NSBox card (24, 24, 438x298, radius 10)
    Rectangle {
        x: 24
        y: 24
        width: 438
        height: 298
        radius: 10
        color: root.cardFill

        Text {
            x: 14
            y: 16
            width: 58.5
            horizontalAlignment: Text.AlignRight
            text: "Address:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
        }

        // NSTextField bezel 1pt outside (102.5, 36, 343.5x24 -> local 77.5, 11, 345.5x26)
        Rectangle {
            x: 77.5
            y: 11
            width: 345.5
            height: 26
            radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.address
                onTextEdited: root.address = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
                clip: true
            }
        }

        Text {
            x: 76.5
            y: 42
            width: 347.5
            text: "Enter host name or IP address."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }

        Text {
            x: 14
            y: 67
            width: 58.5
            horizontalAlignment: Text.AlignRight
            text: "Protocol:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
        }

        Rectangle {
            x: 78.5
            y: 63
            width: 343.5
            height: 24
            radius: 6
            color: root.popupFill

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.protocols[root.protocolIndex]
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.popupText
            }

            Canvas {
                id: chev
                x: 324.5
                y: 5
                width: 14
                height: 14
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = root.popupText;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                    ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { chev.requestPaint(); }
                }
            }
            MouseArea { anchors.fill: parent; onClicked: root.protocolIndex = (root.protocolIndex + 1) % root.protocols.length }
        }

        Text {
            x: 14
            y: 99
            width: 58.5
            horizontalAlignment: Text.AlignRight
            text: "Queue:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
        }

        Rectangle {
            x: 77.5
            y: 94
            width: 345.5
            height: 26
            radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.queue
                onTextEdited: root.queue = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
                clip: true
            }
        }

        Text {
            x: 76.5
            y: 125
            width: 347.5
            text: "Leave blank for default queue."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
    }
}
