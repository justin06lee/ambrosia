import QtQuick
import Ambrosia

// Add Printer Driver / PPD Picker sheet (PPDPicker, 430x337).
// Pixel-matched against macOS 27.3 Golden Gate AddPrinter.app PMBrowser.framework (PPDPicker.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 337
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string filterQuery: ""
    property var drivers: []
    property int selectedIndex: -1

    signal cancelled()
    signal accepted(int index)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderText: dark ? "#adadad" : "#898989"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color rowBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowAlt: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    // Small search capsule (210, 19, 201x22, radius 11)
    Rectangle {
        x: 210
        y: 19
        width: 201
        height: 22
        radius: 11
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: mag
            x: 6
            y: 5
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.placeholderText;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(5.0, 5.0, 3.5, 0, Math.PI * 2);
                ctx.moveTo(7.7, 7.7);
                ctx.lineTo(10.5, 10.5);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { mag.requestPaint(); }
            }
        }

        Text {
            visible: root.filterQuery.length === 0
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            text: "Filter"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            color: root.placeholderText
        }

        TextInput {
            x: 20
            y: 3
            width: 173
            height: 16
            verticalAlignment: TextInput.AlignVCenter
            text: root.filterQuery
            onTextEdited: root.filterQuery = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    // Striped driver table (20, 48, 390x225; 19pt rows inside 388x223)
    Rectangle {
        x: 20
        y: 48
        width: 390
        height: 225
        color: root.rowBase
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: 388
            height: 223
            clip: true

            Repeater {
                model: 12
                Rectangle {
                    x: 0
                    y: index * 19
                    width: 388
                    height: 19
                    color: (index % 2 === 1) ? root.rowAlt : root.rowBase
                }
            }

            ListView {
                anchors.fill: parent
                model: root.drivers
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 19
                    color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.variableAxes: ({ opsz: 12 })
                        renderType: Text.NativeRendering
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    Rectangle {
        x: 260
        y: 293
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 338
        y: 293
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.accepted(root.selectedIndex) }
    }
}
