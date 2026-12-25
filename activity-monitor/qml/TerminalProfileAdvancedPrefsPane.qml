import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Profiles -> Advanced pane
// (TTAppPreferences.nib -> Profiles -> Advanced, 433x467).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 467

    property bool dark: Theme.dark
    property string terminalType: "ansi"
    property bool deleteSendsCtrlH: true
    property bool escapeNonAscii: true
    property bool pasteNewlinesCr: true
    property bool vt100AppKeypad: true
    property bool scrollToBottomOnInput: true
    property bool audibleBell: true
    property bool visualBell: true
    property bool visualBellMutedOnly: true
    property bool badgeDockIcons: true
    property bool bounceDockIcon: true
    property bool continueBouncing: true
    property string textEncoding: "Unicode (UTF-8)"
    property bool setLocaleEnv: true
    property bool ambiguousCharsWide: true

    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"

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

    component SmallPopup: Rectangle {
        property string label: ""
        height: 20
        radius: 5
        color: pma.pressed ? root.btnPressed : root.btnBg
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            text: parent.label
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
        MouseArea { id: pma; anchors.fill: parent }
    }

    // Terminfo
    Text {
        x: 17; y: 6; width: 65; height: 14
        text: "Terminfo"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Text {
        x: 17; y: 31; width: 108; height: 14
        text: "Declare terminal as:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallPopup {
        x: 129.5; y: 28; width: 122
        label: root.terminalType
    }

    // Input
    Text {
        x: 17; y: 66; width: 50; height: 14
        text: "Input"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallCheck { x: 17; y: 88; width: 160; checked: root.deleteSendsCtrlH; label: "Delete sends Control-H"; onToggled: root.deleteSendsCtrlH = !root.deleteSendsCtrlH }
    SmallCheck { x: 17; y: 108; width: 235; checked: root.escapeNonAscii; label: "Escape non-ASCII input with Control-V"; onToggled: root.escapeNonAscii = !root.escapeNonAscii }
    SmallCheck { x: 17; y: 128; width: 215; checked: root.pasteNewlinesCr; label: "Paste newlines as carriage returns"; onToggled: root.pasteNewlinesCr = !root.pasteNewlinesCr }
    SmallCheck { x: 17; y: 148; width: 230; checked: root.vt100AppKeypad; label: "Allow VT100 application keypad mode"; onToggled: root.vt100AppKeypad = !root.vt100AppKeypad }
    Text {
        x: 34; y: 170; width: 384; height: 11
        text: "While application mode is enabled, use Num Lock to enter numeric digits."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 9 })
    }
    SmallCheck { x: 17; y: 189; width: 165; checked: root.scrollToBottomOnInput; label: "Scroll to bottom on input"; onToggled: root.scrollToBottomOnInput = !root.scrollToBottomOnInput }

    // Bell
    Text {
        x: 17; y: 221; width: 40; height: 14
        text: "Bell"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallCheck { x: 17; y: 245; width: 95; checked: root.audibleBell; label: "Audible bell"; onToggled: root.audibleBell = !root.audibleBell }
    SmallCheck { x: 17; y: 265; width: 90; checked: root.visualBell; label: "Visual bell"; onToggled: root.visualBell = !root.visualBell }
    SmallCheck { x: 34; y: 285; width: 175; checked: root.visualBellMutedOnly; label: "Only when sound is muted"; onToggled: root.visualBellMutedOnly = !root.visualBellMutedOnly }
    SmallCheck { x: 17; y: 305; width: 215; checked: root.badgeDockIcons; label: "Badge app and window Dock icons"; onToggled: root.badgeDockIcons = !root.badgeDockIcons }
    SmallCheck { x: 17; y: 325; width: 230; checked: root.bounceDockIcon; label: "Bounce app icon when in background"; onToggled: root.bounceDockIcon = !root.bounceDockIcon }
    SmallCheck { x: 34; y: 345; width: 235; checked: root.continueBouncing; label: "Continue bouncing until in foreground"; onToggled: root.continueBouncing = !root.continueBouncing }

    // International
    Text {
        x: 17; y: 377; width: 90; height: 14
        text: "International"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Text {
        x: 17; y: 402; width: 82; height: 14
        text: "Text encoding:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallPopup {
        x: 102; y: 399; width: 184
        label: root.textEncoding
    }
    SmallCheck { x: 17; y: 427; width: 260; checked: root.setLocaleEnv; label: "Set locale environment variables on startup"; onToggled: root.setLocaleEnv = !root.setLocaleEnv }
    SmallCheck { x: 17; y: 447; width: 300; checked: root.ambiguousCharsWide; label: "Unicode East Asian Ambiguous characters are wide"; onToggled: root.ambiguousCharsWide = !root.ambiguousCharsWide }

    // Help (?) circular button
    Rectangle {
        x: 394; y: 437; width: 24; height: 24; radius: 12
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
