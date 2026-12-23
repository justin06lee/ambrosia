import QtQuick
import Ambrosia

// Grapher 3D Surface Display options box, pixel-matched to macOS 27.3
// Grapher.app RootFinder.nib (304×234 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 304
    implicitHeight: 234
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var rows: [
        { label: "Position",      checked: true,  swatch: "#ff2600", bdrDark: "#ff4620", bdrLight: "#df0600" },
        { label: "Tangent Plane", checked: false, swatch: "#0433ff", bdrDark: "#2453ff", bdrLight: "#0013df" },
        { label: "Tangent",       checked: false, swatch: "#009051", bdrDark: "#20b071", bdrLight: "#007031" },
        { label: "Tangent",       checked: false, swatch: "#ff9300", bdrDark: "#ffb320", bdrLight: "#df7300" },
        { label: "Normal",        checked: false, swatch: "#fffb00", bdrDark: "#ffff20", bdrLight: "#dfdb00" }
    ]

    signal strokeClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color chkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color chkMark: dark ? "#e3e3e3" : "#212121"
    readonly property color wellRing: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color ctrlFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text { x: 31.5; y: 10; height: 16; text: "Display"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 20; y: 24; width: 264; height: 190; radius: 10
        color: root.boxBg

        Repeater {
            model: root.rows
            Item {
                y: 12 + index * 28; width: 264; height: 20
                Rectangle {
                    x: 14; y: 0; width: 16; height: 16; radius: 4
                    color: modelData.checked ? root.chkOn : root.chkOff
                    Canvas {
                        anchors.fill: parent; visible: modelData.checked
                        property color ink: root.chkMark
                        onInkChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                            ctx.strokeStyle = ink; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                            ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                        }
                    }
                }
                Text {
                    x: 36; y: 0; height: 16; text: modelData.label
                    color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    x: 197; y: -2; width: 53; height: 20; radius: 10; color: root.wellRing
                    Rectangle {
                        x: 3; y: 3; width: 47; height: 14; radius: 7; color: modelData.swatch
                        border.width: 1
                        border.color: root.dark ? modelData.bdrDark : modelData.bdrLight
                    }
                }
            }
        }

        Rectangle {
            x: 95; y: 156; width: 74; height: 20; radius: 5; color: root.ctrlFill
            Text { anchors.centerIn: parent; text: "Stroke"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.strokeClicked() }
        }
    }
}
