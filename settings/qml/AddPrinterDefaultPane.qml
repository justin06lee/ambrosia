import QtQuick
import Ambrosia

// Add Printer Default Browser pane (Uber, 486x400).
// Pixel-matched against macOS 26 AddPrinter.app Uber.plugin (Uber.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 486
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string searchQuery: ""
    property var printers: []
    property int selectedIndex: -1

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color placeholderText: dark ? "#989898" : "#808080"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color rowBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowAlt: dark ? "#292929" : "#f4f5f5"

    // Search capsule (1pt outside 24, 20, 438x24 -> 23, 19, 440x26, radius 13)
    Rectangle {
        x: 23
        y: 19
        width: 440
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: mag
            x: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = root.placeholderText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2);
                ctx.moveTo(8.9, 8.9);
                ctx.lineTo(12.2, 12.2);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { mag.requestPaint(); }
            }
        }

        Text {
            visible: root.searchQuery.length === 0
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }

        TextInput {
            x: 25
            y: 4
            width: 405
            height: 18
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: root.searchQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Printer table (24, 52, 438x320)
    Rectangle {
        x: 24
        y: 52
        width: 438
        height: 320
        color: root.rowBase
        border.width: 1
        border.color: root.tableBorder

        // Table header (25, 53, 436x28)
        Rectangle {
            x: 1
            y: 1
            width: 436
            height: 28
            color: root.headerBg

            Text {
                x: 10
                y: 7
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.labelText
            }
            Rectangle { x: 300; y: 6; width: 1; height: 16; color: root.headerDiv }
            Text {
                x: 307
                y: 7
                text: "Kind"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Medium
                color: root.labelText
            }
            Rectangle { x: 407; y: 6; width: 1; height: 16; color: root.headerDiv }
            Rectangle { x: 0; y: 27; width: 436; height: 1; color: root.headerLine }
        }

        // Subtle 0.5pt dark hairline under header at y=81.0
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 436
            height: 0.5
            color: "#2e2e2e"
        }

        // Striped 16pt rows (25, 81, 436x290)
        Item {
            x: 1
            y: 29.5
            width: 436
            height: 289.5
            clip: true

            Repeater {
                model: 19
                Rectangle {
                    x: 0
                    y: index * 16 - 0.5
                    width: 436
                    height: 16
                    color: (index % 2 === 1) ? root.rowAlt : root.rowBase
                }
            }

            ListView {
                anchors.fill: parent
                model: root.printers
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 16
                    color: index === root.selectedIndex ? Theme.accent : "transparent"
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    Text {
                        x: 307
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.kind || ""
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }
}
