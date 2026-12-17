import QtQuick
import Ambrosia

// Grapher Line Style inspector pane, pixel-matched to macOS 26
// Grapher.app LineStyle.nib (201×445 pt).
Rectangle {
    id: root

    implicitWidth: 201
    implicitHeight: 445
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string lineWidthText: "10.0"
    property real lineWidthSlider: 0.20
    property int capStyle: 0
    property int joinStyle: 0

    signal addPatternClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color trackEmpty: Theme.dark ? "#343434" : "#dedede"
    readonly property color trackFill: Theme.dark ? "#515151" : "#bfbfbf"
    readonly property color tickColor: Theme.dark ? "#5a5a5a" : "#c0c0c0"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color segOn: Theme.dark ? "#838383" : "#cfcfcf"
    readonly property color segOff: Theme.dark ? "#3a3a3a" : "#f0f0f0"
    readonly property color segBorder: Theme.dark ? "#838383" : "#afafaf"
    readonly property color boxBg: Theme.dark ? "#252525" : "#eeeeee"

    // Line Width row
    Text { x: 9; y: 9; height: 16; text: "Line Width:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 83.5; y: 5; width: 39; height: 24; radius: 5
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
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
        Rectangle { x: sld.thumbX; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff" }
        MouseArea {
            anchors.fill: parent
            onPressed: (m) => { root.lineWidthSlider = Math.max(0, Math.min(1, (m.x - 5) / 51.5)) }
            onPositionChanged: (m) => { if (pressed) root.lineWidthSlider = Math.max(0, Math.min(1, (m.x - 5) / 51.5)) }
        }
    }

    // Preset list box (10,36 181×76)
    Rectangle {
        x: 10; y: 36; width: 181; height: 76
        color: root.tableBg; border.width: 1; border.color: Theme.dark ? "#353535" : "#dddddd"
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
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.fillStyle = "#5b8bd9"
                    ctx.fillRect(4.5, 0, 3, 12)
                    ctx.fillRect(0, 4.5, 12, 3)
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addPatternClicked() }
            }
        }
        Rectangle { x: 1; y: 28; width: 179; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 179; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }

    // Line cap 3-segment matrix (10,217 88×25)
    Row {
        x: 10; y: 217; width: 88; height: 25
        Repeater {
            model: 3
            Rectangle {
                width: index === 0 ? 30 : 29; height: 25
                border.width: 1
                border.color: root.capStyle === index ? (Theme.dark ? "#838383" : "#afafaf") : (Theme.dark ? "#565656" : "#afafaf")
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.capStyle === index ? (Theme.dark ? "#838383" : "#c4c4c4") : (Theme.dark ? "#363636" : "#e3e3e3") }
                    GradientStop { position: 1.0; color: root.capStyle === index ? (Theme.dark ? "#838383" : "#dadada") : (Theme.dark ? "#3f3f3f" : "#f7f7f7") }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.capStyle = index }
            }
        }
    }

    // Line join 3-segment matrix (106,217 85×25)
    Row {
        x: 106; y: 217; width: 85; height: 25
        Repeater {
            model: 3
            Rectangle {
                width: index === 0 ? 29 : 28; height: 25
                border.width: 1
                border.color: root.joinStyle === index ? (Theme.dark ? "#838383" : "#afafaf") : (Theme.dark ? "#565656" : "#afafaf")
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.joinStyle === index ? (Theme.dark ? "#838383" : "#c4c4c4") : (Theme.dark ? "#363636" : "#e3e3e3") }
                    GradientStop { position: 1.0; color: root.joinStyle === index ? (Theme.dark ? "#838383" : "#dadada") : (Theme.dark ? "#3f3f3f" : "#f7f7f7") }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.joinStyle = index }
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
