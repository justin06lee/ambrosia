import QtQuick
import Ambrosia

// Terminal.app Save Profile accessory pane (TTProfileSaveAccessory, 342x192).
// Pixel-matched against macOS 27.3 Terminal.app (TTProfileSaveAccessory.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 342
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool useForNewShell: false
    property bool useAtStartup: false
    property bool runCommand: false
    property string commandText: ""
    property bool runInsideShell: true

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color disText: dark ? "#686767" : "#b8b8b8"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color disCheckActiveFill: dark ? "#3a3939" : "#f0f0f0"
    readonly property color disCheckGlyph: dark ? "#767575" : "#b5b5b5"

    Text {
        x: 20
        y: 20.5
        text: "Use window settings when:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // I create a new shell (38, 44)
    Item {
        x: 38
        y: 44
        width: 150
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useForNewShell ? root.checkActiveFill : root.checkFill

            Canvas {
                visible: root.useForNewShell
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
            text: "I create a new shell"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useForNewShell = !root.useForNewShell
        }
    }

    // Terminal starts (38, 66)
    Item {
        x: 38
        y: 66
        width: 130
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.useAtStartup ? root.checkActiveFill : root.checkFill

            Canvas {
                visible: root.useAtStartup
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
            text: "Terminal starts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useAtStartup = !root.useAtStartup
        }
    }

    // Run command when using settings (20, 100)
    Item {
        x: 20
        y: 100
        width: 245
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.runCommand ? root.checkActiveFill : root.checkFill

            Canvas {
                visible: root.runCommand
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
            text: "Run command when using settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.runCommand = !root.runCommand
        }
    }

    // Command label + field (38, 125.5 / outer bezel 111, 123, 212x26)
    Text {
        x: 38
        y: 125.5
        text: "Command:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
    Rectangle {
        x: 111
        y: 123
        width: 212
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            enabled: root.runCommand
            text: root.commandText
            onTextEdited: root.commandText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.runCommand ? root.labelText : root.disText
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Run inside shell checkbox (112, 156, checked & disabled by default when runCommand=false)
    Item {
        x: 112
        y: 156
        width: 130
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.runCommand
                ? (root.runInsideShell ? root.checkActiveFill : root.checkFill)
                : (root.runInsideShell ? root.disCheckActiveFill : root.checkFill)

            Canvas {
                id: disCheckCanvas
                visible: root.runInsideShell
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.runCommand ? root.checkGlyph : root.disCheckGlyph;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.4);
                    ctx.lineTo(12.2, 4.6);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { disCheckCanvas.requestPaint(); }
                    function onRunCommandChanged() { disCheckCanvas.requestPaint(); }
                }
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Run inside shell"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: root.runCommand ? root.btnText : root.disText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.runCommand
            onClicked: root.runInsideShell = !root.runInsideShell
        }
    }
}
