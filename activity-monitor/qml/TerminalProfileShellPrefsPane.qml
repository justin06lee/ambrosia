import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Profiles -> Shell pane
// (TTAppPreferences.nib -> Profiles -> Shell, 433x444).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 444

    property bool dark: Theme.dark
    property bool runCommand: true
    property string commandText: ""
    property bool runInsideShell: true
    property string exitAction: "Close the window"
    property int askBeforeClosing: 2 // 0=Always, 1=Never, 2=Only if other processes

    signal addProcessClicked()
    signal removeProcessClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color sqBorder: dark ? "#5b5959" : "#b4b4b4"
    readonly property color sqSeam: dark ? "#848383" : "#b4b4b4"
    readonly property color sqInk: dark ? "#e3e2e2" : "#2a2a2a"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SmallCheck: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(5.9, 9.8)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    component SmallRadio: Item {
        property bool checked: false
        property string label: ""
        signal clicked()
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Rectangle {
                visible: parent.parent.checked
                x: 4.75; y: 4.75; width: 4.5; height: 4.5; radius: 2.25
                color: root.ctrlMark
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 17; y: 6; width: 60; height: 14
        text: "Startup"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    SmallCheck {
        x: 17; y: 32; width: 100
        checked: root.runCommand
        label: "Run command:"
        onToggled: root.runCommand = !root.runCommand
    }

    // Small NSTextField (nib 121.5, 28, 294.5x22 -> bezel expands 1pt)
    Rectangle {
        x: 120.5; y: 27; width: 296.5; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: root.commandText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: root.commandText = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }

    SmallCheck {
        x: 121.5; y: 58; width: 115
        checked: root.runInsideShell
        label: "Run inside shell"
        onToggled: root.runInsideShell = !root.runInsideShell
    }

    Text {
        x: 18; y: 90; width: 130; height: 14
        text: "When the shell exits:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Small NSPopUpButton (16, 108, 202x20)
    Rectangle {
        x: 16; y: 108; width: 202; height: 20; radius: 5
        color: exitMa.pressed ? root.btnPressed : root.btnBg
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            text: root.exitAction
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        Canvas {
            x: parent.width - 15; y: 4; width: 9; height: 12
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4)
                ctx.lineTo(4.5, 1.8)
                ctx.lineTo(7.2, 4.4)
                ctx.moveTo(1.8, 7.6)
                ctx.lineTo(4.5, 10.2)
                ctx.lineTo(7.2, 7.6)
                ctx.stroke()
            }
        }
        MouseArea { id: exitMa; anchors.fill: parent }
    }

    Text {
        x: 17; y: 146; width: 125; height: 14
        text: "Ask before closing:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    SmallRadio {
        x: 17; y: 165; width: 80
        checked: root.askBeforeClosing === 0
        label: "Always"
        onClicked: root.askBeforeClosing = 0
    }
    SmallRadio {
        x: 17; y: 181; width: 80
        checked: root.askBeforeClosing === 1
        label: "Never"
        onClicked: root.askBeforeClosing = 1
    }
    SmallRadio {
        x: 17; y: 197; width: 325
        checked: root.askBeforeClosing === 2
        label: "Only if there are processes other than the login shell and:"
        onClicked: root.askBeforeClosing = 2
    }

    // Zebra process table (37, 216, 379x191, rowHeight=16)
    Rectangle {
        x: 37; y: 216; width: 379; height: 191
        color: root.tableBorder
        Item {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            clip: true
            Repeater {
                model: 12
                Rectangle {
                    x: 0; y: index * 16; width: parent.width; height: 16
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    // SmallSquare + / - bar at (37, 415) 43x20
    Rectangle {
        x: 37; y: 415; width: 43; height: 20
        color: root.sqBorder
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            gradient: Gradient {
                GradientStop { position: 0.00; color: root.dark ? "#454343" : "#fafafa" }
                GradientStop { position: 0.14; color: root.dark ? "#444242" : "#fafafa" }
                GradientStop { position: 0.30; color: root.dark ? "#434141" : "#f9f9f9" }
                GradientStop { position: 0.50; color: root.dark ? "#413f3f" : "#f7f7f7" }
                GradientStop { position: 0.72; color: root.dark ? "#3f3e3e" : "#f6f6f6" }
                GradientStop { position: 1.00; color: root.dark ? "#3f3d3d" : "#f5f5f5" }
            }
        }
        Rectangle { x: 21; y: 1; width: 1; height: 18; color: root.sqSeam }
        // Plus
        Rectangle { x: 6.5; y: 9.5; width: 9; height: 1; color: root.sqInk }
        Rectangle { x: 10.5; y: 5.5; width: 1; height: 9; color: root.sqInk }
        // Minus
        Rectangle { x: 27.5; y: 9.5; width: 9; height: 1; color: root.sqInk }
        MouseArea { x: 0; y: 0; width: 21; height: 20; onClicked: root.addProcessClicked() }
        MouseArea { x: 22; y: 0; width: 21; height: 20; onClicked: root.removeProcessClicked() }
    }

    // Help (?) circular button
    Rectangle {
        x: 394; y: 414; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea { id: helpMa; anchors.fill: parent; onClicked: root.helpClicked() }
    }
}
