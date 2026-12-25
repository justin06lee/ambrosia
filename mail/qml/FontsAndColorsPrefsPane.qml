import QtQuick
import Ambrosia

// Mail Settings Fonts & Colors preference pane, pixel-matched to macOS 27.3
// Mail's FontsAndColorsPreferences.nib (553×326 pt).
Rectangle {
    id: root

    implicitWidth: 553
    implicitHeight: 326
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property string listFontName: "Helvetica"
    property string messageFontName: "Helvetica"
    property string fixedFontName: "Monaco"
    property bool useFixedWidthForPlain: false
    property bool colorQuotedText: true
    property string level1Color: "Magenta"
    property string level2Color: "Purple"
    property string level3Color: "Magenta"

    signal selectListFont()
    signal selectMessageFont()
    signal selectFixedFont()
    signal helpClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color placeholderInk: dark ? "#adadad" : "#898989"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkTick: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color quoteFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color quoteBorder: dark ? "#3e3e3e" : "#eaeaea"

    component FontRow: Item {
        property string rowLabel: ""
        property string fontDisplay: ""
        signal selectClicked()
        x: 0; width: 553; height: 26

        Text {
            x: 14.5; y: 0.5; width: 111; height: 26
            text: parent.rowLabel
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 133; y: 0; width: 316.5; height: 26; radius: 6
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            Text {
                anchors.centerIn: parent
                text: parent.parent.fontDisplay
                color: root.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: root.dark ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
        }

        Rectangle {
            x: 456.5; y: 1; width: 72.5; height: 24; radius: 7
            color: root.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                anchors.verticalCenterOffset: 0.5
                text: "Select..."
                color: root.ctrlInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: root.dark ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.parent.selectClicked()
            }
        }
    }

    component ColorPopup: Rectangle {
        property string label: ""
        signal clicked()
        x: 34; width: 144; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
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
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    FontRow { y: 43; rowLabel: "Message list font:"; fontDisplay: root.listFontName; onSelectClicked: root.selectListFont() }
    FontRow { y: 78; rowLabel: "Message font:"; fontDisplay: root.messageFontName; onSelectClicked: root.selectMessageFont() }
    FontRow { y: 113; rowLabel: "Fixed-width font:"; fontDisplay: root.fixedFontName; onSelectClicked: root.selectFixedFont() }

    // Checkboxes (x=19, y=155 and y=187)
    Item {
        x: 19; y: 155; width: 310; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.useFixedWidthForPlain ? root.checkOnFill : root.checkFill
            Canvas {
                visible: root.useFixedWidthForPlain
                anchors.fill: parent
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.85
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.3); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0.5; height: 16
            text: "Use fixed-width font for plain text messages"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.useFixedWidthForPlain = !root.useFixedWidthForPlain
        }
    }

    Item {
        x: 19; y: 187; width: 160; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.colorQuotedText ? root.checkOnFill : root.checkFill
            Canvas {
                visible: root.colorQuotedText
                anchors.fill: parent
                property color tick: root.checkTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.85
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.3); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0.5; height: 16
            text: "Color quoted text"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.colorQuotedText = !root.colorQuotedText
        }
    }

    // 3 Quote color popups (y=215, 247, 279)
    ColorPopup { y: 215; label: root.level1Color }
    ColorPopup { y: 247; label: root.level2Color }
    ColorPopup { y: 279; label: root.level3Color }

    // Quoted text preview box (x=190, y=215, w=253, h=88)
    Rectangle {
        x: 190; y: 215; width: 253; height: 88
        color: root.quoteFill
        border.width: 1
        border.color: root.quoteBorder

        Text { x: 6; y: 0.5; text: "Level One"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 14; font.variableAxes: ({ opsz: 14 }); renderType: Text.NativeRendering }
        Text { x: 6; y: 27.5; text: "Level Two"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 14; font.variableAxes: ({ opsz: 14 }); renderType: Text.NativeRendering }
        Text { x: 6; y: 54.5; text: "Level Three"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 14; font.variableAxes: ({ opsz: 14 }); renderType: Text.NativeRendering }
    }

    // Help button (x=513, y=279, 24×24, r=12)
    Rectangle {
        x: 513; y: 279; width: 24; height: 24; radius: 12
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
