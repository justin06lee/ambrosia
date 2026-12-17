import QtQuick
import Ambrosia

// Terminal.app New Command sheet (TTRunCommand, 499x104).
// Pixel-matched against macOS 26 Terminal.app (TTRunCommand.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 499
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string commandText: ""
    property bool runInsideShell: false

    signal cancelled()
    signal runClicked()
    signal historyMenuClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color comboPillFill: dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color comboChevron: dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 18
        y: 22
        width: 70
        horizontalAlignment: Text.AlignRight
        text: "Command:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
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
            color: root.labelText
            clip: true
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
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = root.comboChevron;
                    ctx.lineWidth = 1.4;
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

            Text {
                visible: root.runInsideShell
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 22
            y: 0
            text: "Run command inside a shell"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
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
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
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
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Run"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.runClicked()
        }
    }
}
