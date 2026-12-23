import QtQuick
import Ambrosia

// Grapher Line Style inspector pane, pixel-matched to macOS 27.3
// Grapher.app LineStyle.nib (201×445 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 201
    implicitHeight: 445
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool activeControls: false
    property string lineWidthText: "10"
    onLineWidthTextChanged: if (lineWidthInput.text !== lineWidthText) lineWidthInput.text = lineWidthText
    property real lineWidthSlider: 0.20
    property int capStyle: 0
    property int joinStyle: 0

    signal addPatternClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: activeControls ? "#0d7eff" : (dark ? "#565454" : "#c5c5c5")
    readonly property color tickColor: dark ? "#666666" : "#c9c9c9"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color presetBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"

    // Line Width row
    Text { x: 9; y: 9; height: 16; text: "Line Width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 83.5; y: 5; width: 39; height: 24; radius: 5
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: lineWidthInput
            anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
            text: root.lineWidthText; onTextChanged: root.lineWidthText = text
            color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: TextInput.AlignRight; verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    // Small slider with 5 tick marks (129.5, 9, 61.5×18)
    Item {
        id: sld
        x: 129.5; y: 9; width: 61.5; height: 18
        readonly property real thumbX: Math.round((61.5 - 10) * Math.max(0, Math.min(1, root.lineWidthSlider)) * 2) / 2
        Rectangle {
            x: 0; y: 7; width: 61.5; height: 4; radius: 2; color: root.trackEmpty
            Rectangle { x: 0; y: 0; width: Math.min(61.5, sld.thumbX + 5); height: 4; radius: 2; color: root.trackFill }
        }
        Repeater {
            model: 5
            Rectangle {
                x: 4.5 + index * 12.75; y: 15.5; width: 1.5; height: 1.5; radius: 0.75
                color: root.tickColor
            }
        }
        Rectangle {
            x: sld.thumbX; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
            border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4"
        }
        MouseArea {
            anchors.fill: parent
            onPressed: (m) => { root.lineWidthSlider = Math.max(0, Math.min(1, (m.x - 5) / 51.5)) }
            onPositionChanged: (m) => { if (pressed) root.lineWidthSlider = Math.max(0, Math.min(1, (m.x - 5) / 51.5)) }
        }
    }

    // Preset list box (10,36 181×76)
    Rectangle {
        x: 10; y: 36; width: 181; height: 76
        color: root.tableBg; border.width: 1; border.color: root.presetBorder
    }

    // Pattern table (10,120 181×89)
    Rectangle {
        x: 10; y: 120; width: 181; height: 89
        color: root.tableBg; border.width: 1; border.color: root.tableBorder; clip: true

        Rectangle {
            x: 1; y: 1; width: 179; height: 27; color: root.tableBg
            Text { x: 10; y: 0; height: 27; text: "Pattern"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Canvas {
                x: 165; y: 8; width: 12; height: 12
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.fillStyle = "#5b8bd9"
                    ctx.fillRect(4.5, 0, 3, 12)
                    ctx.fillRect(0, 4.5, 12, 3)
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addPatternClicked() }
            }
        }
        Rectangle { x: 1; y: 28; width: 179; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 179; height: 0.5; color: root.dark ? "#323232" : "#e8e8e8" }
    }

    component MatrixCell: Rectangle {
        property bool selected: false
        signal clicked()
        height: 25
        color: selected && root.dark ? "#878686" : "transparent"
        border.width: 1
        border.color: selected ? (root.dark ? "#878686" : "#afafaf") : (root.dark ? "#5b5959" : "#afafaf")

        Canvas {
            visible: !(parent.selected && root.dark)
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            property bool dark: root.dark
            property bool sel: parent.selected
            onDarkChanged: requestPaint()
            onSelChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var g = ctx.createLinearGradient(0, 0, 0, height)
                if (sel) {
                    g.addColorStop(0.0, "#c5c5c5")
                    g.addColorStop(1.0, "#d9d9d9")
                } else {
                    g.addColorStop(0.0, dark ? "#3b3939" : "#e5e5e5")
                    g.addColorStop(1.0, dark ? "#444242" : "#f6f6f6")
                }
                ctx.fillStyle = g
                ctx.fillRect(0, 0, width, height)
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Line cap 3-segment matrix (10,217 88×25)
    Row {
        x: 10; y: 217; width: 88; height: 25
        Repeater {
            model: 3
            MatrixCell {
                width: index === 0 ? 30 : 29
                selected: root.capStyle === index
                onClicked: root.capStyle = index
            }
        }
    }

    // Line join 3-segment matrix (106,217 85×25)
    Row {
        x: 106; y: 217; width: 85; height: 25
        Repeater {
            model: 3
            MatrixCell {
                width: index === 0 ? 29 : 28
                selected: root.joinStyle === index
                onClicked: root.joinStyle = index
            }
        }
    }

    // Sample rounded box (13,263 175×108, radius 10)
    Text { x: 24; y: 249; height: 16; text: "Sample"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 13; y: 263; width: 175; height: 108; radius: 10
        color: root.boxBg
    }
}
