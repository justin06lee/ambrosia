import QtQuick
import Ambrosia

// Terminal.app New Command sheet (TTRunCommand, 499x104).
// Pixel-matched against macOS 27.3 Terminal.app (TTRunCommand.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 499
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string commandText: ""
    property bool runInsideShell: false

    signal cancelled()
    signal runClicked()
    signal historyMenuClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color comboPillFill: dark ? "#313131" : "#ededed"
    readonly property color comboChevron: dark ? "#e5e5e5" : "#262626"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 16
        y: 20.5
        width: 70
        horizontalAlignment: Text.AlignRight
        text: "Command:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // NSComboBox (outer bezel 93, 17, 387x26)
    Rectangle {
        x: 93
        y: 17
        width: 387
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 1
            width: 348
            height: 24
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandText
            onTextEdited: root.commandText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.labelText
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        // Inner dropdown chevron pill (abs 451.5, 21, 23.5x17.5 -> local 358.5, 4)
        Rectangle {
            x: 358.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.comboPillFill

            Canvas {
                id: runChevCanvas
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
                    function onDarkChanged() { runChevCanvas.requestPaint(); }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.historyMenuClicked()
            }
        }
    }

    // Run command inside a shell checkbox (94, 64)
    Item {
        x: 94
        y: 64
        width: 200
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.runInsideShell ? root.checkActiveFill : root.checkFill

            Canvas {
                visible: root.runInsideShell
                anchors.fill: parent
                property color ink: root.checkGlyph
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.4);
                    ctx.lineTo(12.2, 4.6);
                    ctx.stroke();
                }
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Run command inside a shell"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.runInsideShell = !root.runInsideShell
        }
    }

    // Cancel (335, 60, 66x24)
    Rectangle {
        x: 335
        y: 60
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Run (413, 60, 66x24)
    Rectangle {
        x: 413
        y: 60
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Run"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.runClicked()
        }
    }
}
