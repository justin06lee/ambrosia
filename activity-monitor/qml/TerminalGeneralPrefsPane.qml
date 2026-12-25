import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> General pane
// (TTAppPreferences.nib -> General tab, 667x572).
Item {
    id: root
    implicitWidth: 667
    implicitHeight: 572

    property bool dark: Theme.dark
    property bool startupNewWindow: true
    property string startupProfile: "Built-in"
    property string startupGroup: "None"
    property bool defaultLoginShell: true
    property string customCommand: ""
    property string newWindowProfile: "Default Profile"
    property string newWindowDir: "Default Working Directory"
    property string newTabProfile: "Default Profile"
    property string newTabDir: "Default Working Directory"
    property bool commandNumberTabs: true

    signal escapeSequenceClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color textLink: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component RadioRow: Item {
        property bool checked: false
        property string label: ""
        signal clicked()
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.checked ? root.ctrlOn : root.ctrlOff
            Rectangle {
                visible: parent.parent.checked
                x: 5.5; y: 5.5; width: 5; height: 5; radius: 2.5
                color: root.ctrlMark
            }
        }
        Text {
            x: 21; y: 0; height: 16
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    component PopupPill: Rectangle {
        property string label: ""
        signal clicked()
        height: 24
        radius: 6
        color: ma.pressed ? root.btnPressed : root.btnBg

        Text {
            x: 11; y: 0; width: parent.width - 28; height: parent.height
            text: parent.label
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        Canvas {
            id: chev
            x: parent.width - 17; y: 5; width: 10; height: 14
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 5.2)
                ctx.lineTo(5, 2.2)
                ctx.lineTo(8, 5.2)
                ctx.moveTo(2, 8.8)
                ctx.lineTo(5, 11.8)
                ctx.lineTo(8, 8.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    // Section 1: On startup, open:
    Text {
        x: 122; y: 20; width: 110; height: 16
        text: "On startup, open:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    RadioRow {
        x: 238; y: 20; width: 185
        checked: root.startupNewWindow
        label: "New window with profile:"
        onClicked: root.startupNewWindow = true
    }

    PopupPill {
        x: 261; y: 46; width: 200
        label: root.startupProfile
    }

    RadioRow {
        x: 238; y: 76; width: 140
        checked: !root.startupNewWindow
        label: "Window group:"
        onClicked: root.startupNewWindow = false
    }

    PopupPill {
        x: 261; y: 109; width: 200
        label: root.startupGroup
    }

    Text {
        x: 238; y: 143; width: 376; height: 14
        text: "Startup windows are only opened when there are no windows restored."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Section 2: Shells open with:
    Text {
        x: 125; y: 179; width: 107; height: 16
        text: "Shells open with:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    RadioRow {
        x: 238; y: 179; width: 160
        checked: root.defaultLoginShell
        label: "Default login shell"
        onClicked: root.defaultLoginShell = true
    }

    RadioRow {
        x: 238; y: 201; width: 200
        checked: !root.defaultLoginShell
        label: "Command (complete path):"
        onClicked: root.defaultLoginShell = false
    }

    Rectangle {
        x: 260; y: 224; width: 388; height: 26; radius: 7
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: root.customCommand
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: root.customCommand = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Section 3: New windows open with:
    Text {
        x: 78; y: 275; width: 154; height: 16
        text: "New windows open with:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    PopupPill {
        x: 238; y: 271; width: 204.5
        label: root.newWindowProfile
    }

    PopupPill {
        x: 238; y: 299; width: 204.5
        label: root.newWindowDir
    }

    // Section 4: New tabs open with:
    Text {
        x: 104.5; y: 337; width: 127.5; height: 16
        text: "New tabs open with:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    PopupPill {
        x: 238; y: 333; width: 204.5
        label: root.newTabProfile
    }

    PopupPill {
        x: 238; y: 361; width: 204.5
        label: root.newTabDir
    }

    // Inline "Escape sequence…" disclosure link
    Text {
        x: 238; y: 393; width: 109; height: 14
        text: "Escape sequence…"
        color: root.textLink
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            onClicked: root.escapeSequenceClicked()
        }
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Checkbox: Use ⌘-1 through ⌘-9 to switch tabs
    Item {
        x: 238; y: 415; width: 250; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.commandNumberTabs ? root.ctrlOn : root.ctrlOff
            Canvas {
                anchors.fill: parent
                visible: root.commandNumberTabs
                property color ink: root.ctrlMark
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.7, 11.2)
                    ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Use ⌘-1 through ⌘-9 to switch tabs"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.commandNumberTabs = !root.commandNumberTabs
        }
    }

    // Help (?) circular button
    Rectangle {
        x: 623; y: 528; width: 24; height: 24; radius: 12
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
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
