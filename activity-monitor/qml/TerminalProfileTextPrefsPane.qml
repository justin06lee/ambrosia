import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Profiles -> Text pane
// (TTAppPreferences.nib -> Profiles -> Text, 433x469).
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 469

    property bool dark: Theme.dark
    property string backgroundImageText: "Background Image"
    property string fontSummary: "Andale Mono 11"
    property bool antialiasText: true
    property bool useBoldFonts: true
    property bool allowBlinkingText: true
    property bool displayAnsiColors: true
    property bool useBrightBold: true
    property bool dynamicForeground: true
    property int cursorStyle: 0 // 0=Block, 1=Underline, 2=Vertical Bar
    property bool blinkCursor: true
    property color swatchColor: "#1537ff"

    signal changeFontClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color pathPillBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color pathPillText: dark ? "#a6a6a6" : "#a6a6a6"
    readonly property color ctrlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOn: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlMark: dark ? "#e3e2e2" : "#212121"
    readonly property color cwRing: dark ? "#393838" : "#e6e6e6"
    readonly property color cwInnerBorder: dark ? "#455cff" : "#000be3"
    readonly property color cursorInk: dark ? "#dedddd" : "#272727"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component ColorPill: Rectangle {
        property color fill: root.swatchColor
        width: 28; height: 20; radius: 10
        color: root.cwRing
        Rectangle {
            x: 3; y: 3; width: 22; height: 14; radius: 7
            color: parent.fill
            border.width: 1
            border.color: root.cwInnerBorder
        }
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
        MouseArea { anchors.fill: parent; onClicked: parent.toggled() }
    }

    // Background section
    Text {
        x: 17; y: 6; width: 85; height: 14
        text: "Background"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    ColorPill { x: 17; y: 28 }
    Text {
        x: 53; y: 31; width: 95; height: 14
        text: "Color & Effects"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Text {
        x: 188.5; y: 31; width: 39.5; height: 14
        text: "Image:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    // Background Image NSPathControl pill (234, 27, 182x22)
    Rectangle {
        x: 234; y: 27; width: 182; height: 22; radius: 11
        color: root.pathPillBg
        Text {
            x: 9; y: 0; width: parent.width - 24; height: parent.height
            text: root.backgroundImageText
            color: root.pathPillText
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        Canvas {
            x: parent.width - 14; y: 5; width: 9; height: 12
            property color ink: root.pathPillText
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
    }

    // Font section
    Text {
        x: 17; y: 66; width: 45; height: 14
        text: "Font"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Text {
        x: 17; y: 88; width: 210; height: 14
        text: root.fontSummary
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Rectangle {
        x: 234; y: 85; width: 69.5; height: 20; radius: 5
        color: chgMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Change…"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { id: chgMa; anchors.fill: parent; onClicked: root.changeFontClicked() }
    }

    // Text section
    Text {
        x: 17; y: 125; width: 45; height: 14
        text: "Text"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    SmallCheck { x: 17; y: 147; width: 175; checked: root.antialiasText; label: "Antialias text"; onToggled: root.antialiasText = !root.antialiasText }
    SmallCheck { x: 17; y: 167; width: 175; checked: root.useBoldFonts; label: "Use bold fonts"; onToggled: root.useBoldFonts = !root.useBoldFonts }
    SmallCheck { x: 17; y: 187; width: 175; checked: root.allowBlinkingText; label: "Allow blinking text"; onToggled: root.allowBlinkingText = !root.allowBlinkingText }
    SmallCheck { x: 17; y: 207; width: 175; checked: root.displayAnsiColors; label: "Display ANSI colors"; onToggled: root.displayAnsiColors = !root.displayAnsiColors }
    SmallCheck { x: 17; y: 227; width: 190; checked: root.useBrightBold; label: "Use bright colors for bold text"; onToggled: root.useBrightBold = !root.useBrightBold }

    ColorPill { x: 234; y: 147 }
    Text { x: 270; y: 150; width: 60; height: 14; text: "Text"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    ColorPill { x: 234; y: 172 }
    Text { x: 270; y: 175; width: 70; height: 14; text: "Bold Text"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    ColorPill { x: 234; y: 197 }
    Text { x: 270; y: 200; width: 70; height: 14; text: "Selection"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    // ANSI Colors section
    Text {
        x: 17; y: 259; width: 85; height: 14
        text: "ANSI Colors"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }
    Repeater {
        model: 8
        ColorPill { x: 17 + index * 31; y: 281 }
    }
    Text { x: 269; y: 284; width: 55; height: 14; text: "Normal"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Repeater {
        model: 8
        ColorPill { x: 17 + index * 31; y: 304 }
    }
    Text { x: 269; y: 307; width: 55; height: 14; text: "Bright"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallCheck { x: 17; y: 332; width: 175; checked: root.dynamicForeground; label: "Dynamic foreground colors"; onToggled: root.dynamicForeground = !root.dynamicForeground }

    // Cursor section
    Text {
        x: 17; y: 364; width: 55; height: 14
        text: "Cursor"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Block radio
    Item {
        x: 17; y: 385; width: 105; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.cursorStyle === 0 ? root.ctrlOn : root.ctrlOff
            Rectangle { visible: root.cursorStyle === 0; x: 4.75; y: 4.75; width: 4.5; height: 4.5; radius: 2.25; color: root.ctrlMark }
        }
        Rectangle { x: 18; y: 2; width: 7.5; height: 10; color: root.cursorInk }
        Text { x: 31; y: 0; height: 14; text: "Block"; color: root.textControl; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { anchors.fill: parent; onClicked: root.cursorStyle = 0 }
    }
    // Underline radio
    Item {
        x: 17; y: 401; width: 105; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.cursorStyle === 1 ? root.ctrlOn : root.ctrlOff
            Rectangle { visible: root.cursorStyle === 1; x: 4.75; y: 4.75; width: 4.5; height: 4.5; radius: 2.25; color: root.ctrlMark }
        }
        Rectangle { x: 18; y: 11; width: 9; height: 1.5; color: root.cursorInk }
        Text { x: 31; y: 0; height: 14; text: "Underline"; color: root.textControl; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { anchors.fill: parent; onClicked: root.cursorStyle = 1 }
    }
    // Vertical Bar radio
    Item {
        x: 17; y: 417; width: 115; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.cursorStyle === 2 ? root.ctrlOn : root.ctrlOff
            Rectangle { visible: root.cursorStyle === 2; x: 4.75; y: 4.75; width: 4.5; height: 4.5; radius: 2.25; color: root.ctrlMark }
        }
        Rectangle { x: 22.5; y: 2; width: 1.2; height: 10; color: root.cursorInk }
        Text { x: 31; y: 0; height: 14; text: "Vertical Bar"; color: root.textControl; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { anchors.fill: parent; onClicked: root.cursorStyle = 2 }
    }

    ColorPill { x: 234; y: 385 }
    Text { x: 269; y: 388; width: 55; height: 14; text: "Cursor"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    SmallCheck { x: 19; y: 439; width: 95; checked: root.blinkCursor; label: "Blink cursor"; onToggled: root.blinkCursor = !root.blinkCursor }

    // Help (?) circular button
    Rectangle {
        x: 394; y: 439; width: 24; height: 24; radius: 12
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
