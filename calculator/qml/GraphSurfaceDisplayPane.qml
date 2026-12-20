import QtQuick
import Ambrosia

// Grapher 3D Surface Display options box, pixel-matched to macOS 27.3
// Grapher.app RootFinder.nib (304×232 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 304
    implicitHeight: 232
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var rows: [
        { label: "Position",      checked: true,  swatch: "#ff2600" },
        { label: "Tangent Plane", checked: false, swatch: "#0433ff" },
        { label: "Tangent",       checked: false, swatch: "#008f51" },
        { label: "Tangent",       checked: false, swatch: "#ff9300" },
        { label: "Normal",        checked: false, swatch: "#fffb00" }
    ]

    signal strokeClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color chkOff: dark ? "#484747" : "#e5e5e5"
    readonly property color chkOn: dark ? "#0d7eff" : "#0078fb"
    readonly property color chkMark: "#ffffff"
    readonly property color wellRing: dark ? "#484747" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#424141" : "#e9e9e9"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"

    Text { x: 31.5; y: 8; height: 16; text: "Display"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 20; y: 22; width: 264; height: 190; radius: 10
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
                            var ctx = getContext("2d"); ctx.reset()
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
