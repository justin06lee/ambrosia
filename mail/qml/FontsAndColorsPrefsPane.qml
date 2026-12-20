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
    color: Theme.dark ? "#242222" : "#ffffff"

    property string listFontName: ""
    property string messageFontName: ""
    property string fixedFontName: ""
    property bool useFixedWidthForPlain: false
    property bool colorQuotedText: false
    property string level1Color: "Magenta"
    property string level2Color: "Purple"
    property string level3Color: "Magenta"

    signal selectListFont()
    signal selectMessageFont()
    signal selectFixedFont()
    signal helpClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color checkFill: Theme.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: Theme.dark ? "#0d7eff" : "#0078fb"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color quoteFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color quoteBorder: Theme.dark ? "#414040" : "#eaeaea"

    component FontRow: Item {
        property string rowLabel: ""
        property string fontDisplay: ""
        signal selectClicked()
        x: 0; width: 553; height: 26

        Text {
            x: 15; y: 0; width: 111; height: 26
            text: parent.rowLabel
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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
                color: root.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }
        }

        Rectangle {
            x: 456.5; y: 1; width: 72.5; height: 24; radius: 6
            color: root.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Select..."
                color: root.ctrlInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Medium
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
        x: 34; width: 144; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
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
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Use fixed-width font for plain text messages"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Color quoted text"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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

        Text { x: 6; y: 0; text: "Level One"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Text { x: 6; y: 27; text: "Level Two"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Text { x: 6; y: 54; text: "Level Three"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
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
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}
