import QtQuick
import Ambrosia

// Terminal.app Generic Save sheet (TTGenericSavePanel, 436x116).
// Pixel-matched against macOS 27.3 Terminal.app (TTGenericSavePanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 436
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string saveName: ""

    signal cancelled()
    signal saveClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboPillFill: dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color comboChevron: dark ? "#e5e5e5" : "#303030"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 20
        y: 24
        text: "Save As:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    // Save As NSComboBox (outer bezel 79, 19, 338x26)
    Rectangle {
        x: 79
        y: 19
        width: 338
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 1
            width: 299
            height: 24
            verticalAlignment: TextInput.AlignVCenter
            text: root.saveName
            onTextEdited: root.saveName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }

        // Inner chevron pill (309.5, 4, 23.5x17.5)
        Rectangle {
            x: 309.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.comboPillFill

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.comboChevron;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(8.5, 7.0);
                    ctx.lineTo(11.75, 10.5);
                    ctx.lineTo(15.0, 7.0);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }
    }

    // Collapsed accessory container NSBox bar (20, 47, 396x10)
    Rectangle {
        x: 20
        y: 47
        width: 396
        height: 10
        radius: 5
        color: root.cardFill
    }

    // Cancel (272, 72, 66x24)
    Rectangle {
        x: 272
        y: 72
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    // Save (350, 72, 66x24)
    Rectangle {
        x: 350
        y: 72
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked() }
    }
}
