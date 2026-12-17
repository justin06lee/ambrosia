import QtQuick
import Ambrosia

// Grapher 3D Surface Display options box, pixel-matched to macOS 26
// Grapher.app RootFinder.nib (304×232 pt).
Rectangle {
    id: root

    implicitWidth: 304
    implicitHeight: 232
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var rows: [
        { label: "Position",      checked: true,  swatch: "#ff2600" },
        { label: "Tangent Plane", checked: false, swatch: "#0433ff" },
        { label: "Tangent",       checked: false, swatch: "#009051" },
        { label: "Tangent",       checked: false, swatch: "#ff9300" },
        { label: "Normal",        checked: false, swatch: "#fffb00" }
    ]

    signal strokeClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color boxBg: Theme.dark ? "#252525" : "#eeeeee"
    readonly property color chkOff: Theme.dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color chkOn: Theme.dark ? "#434343" : "#cdcdcd"
    readonly property color chkMark: Theme.dark ? "#e2e2e2" : "#222222"
    readonly property color wellRing: Theme.dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color ctrlFill: Theme.dark ? "#363636" : "#dcdcdc"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text { x: 31; y: 8; height: 16; text: "Display"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 20; y: 22; width: 264; height: 190; radius: 10
        color: root.boxBg

        Repeater {
            model: root.rows
            Item {
                y: 12 + index * 28; width: 264; height: 20
                Rectangle {
                    x: 14; y: 0; width: 16; height: 16; radius: 4.5
                    color: modelData.checked ? root.chkOn : root.chkOff
                    Canvas {
                        anchors.fill: parent; visible: modelData.checked
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset()
                            ctx.strokeStyle = root.chkMark; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                            ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.6); ctx.stroke()
                        }
                    }
                }
                Text {
                    x: 36; y: 0; height: 16; text: modelData.label
                    color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                }
                Rectangle {
                    x: 197; y: -2; width: 53; height: 20; radius: 10; color: root.wellRing
                    Rectangle { x: 3; y: 3; width: 47; height: 14; radius: 7; color: modelData.swatch }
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
