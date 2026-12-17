import QtQuick
import Ambrosia

// Grapher 3D Surface Evaluator Display card (Evaluator-view-300x223, 304x230).
// Pixel-matched against macOS 26 Grapher.app (Evaluator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 304
    implicitHeight: 230
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showTangentPlane: true
    property bool showTangentU: true
    property bool showTangentV: true
    property bool showNormal: true
    property color positionColor: "#ff2600"
    property color tangentPlaneColor: "#0433ff"
    property color tangentUColor: "#009051"
    property color tangentVColor: "#ff9300"
    property color normalColor: "#fffb00"

    signal colorClicked(string key)
    signal strokeClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color ctrlText: dark ? "#dddddd" : "#262626"
    readonly property color cardFill: dark ? "#252525" : "#eeeeee"
    readonly property color btnFill: dark ? "#363636" : "#dcdcdc"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color chkOffFill: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color chkOnFill: dark ? "#434343" : "#cdcdcd"
    readonly property color chkGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color wellOuter: dark ? "#3a3a3a" : "#d7d7d7"
    readonly property color wellRim: dark ? Qt.rgba(1, 1, 1, 0.125) : Qt.rgba(0, 0, 0, 0.125)

    component CheckWellRow: Item {
        id: cwr
        property bool checked: true
        property string label: ""
        property color swatch: "#ff2600"
        signal toggled()
        signal wellClicked()
        x: 34; width: 236; height: 20

        Item {
            x: 0; y: 2; width: 150; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 4.5
                color: cwr.checked ? root.chkOnFill : root.chkOffFill
                Canvas {
                    id: cwChk
                    anchors.fill: parent; visible: cwr.checked
                    property bool darkMode: root.dark
                    onDarkModeChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = root.chkGlyph.toString();
                        ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                    }
                }
            }
            Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: cwr.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
            MouseArea { anchors.fill: parent; onClicked: cwr.toggled() }
        }

        Rectangle {
            x: 183; y: 0; width: 53; height: 20; radius: 10
            color: root.wellOuter
            Rectangle {
                x: 3; y: 3; width: 47; height: 14; radius: 7
                color: cwr.swatch
                Rectangle {
                    anchors.fill: parent; radius: 7
                    color: "transparent"
                    border.width: 1; border.color: root.wellRim
                }
            }
            MouseArea { anchors.fill: parent; onClicked: cwr.wellClicked() }
        }
    }

    Text { x: 31; y: 8; width: 56; text: "Display"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Rectangle {
        x: 20; y: 22; width: 264; height: 188; radius: 10
        color: root.cardFill
    }

    CheckWellRow { y: 32; label: "Position"; checked: root.showPosition; swatch: root.positionColor; onToggled: root.showPosition = !root.showPosition; onWellClicked: root.colorClicked("position") }
    CheckWellRow { y: 60; label: "Tangent Plane"; checked: root.showTangentPlane; swatch: root.tangentPlaneColor; onToggled: root.showTangentPlane = !root.showTangentPlane; onWellClicked: root.colorClicked("tangentPlane") }
    CheckWellRow { y: 88; label: "Tangent"; checked: root.showTangentU; swatch: root.tangentUColor; onToggled: root.showTangentU = !root.showTangentU; onWellClicked: root.colorClicked("tangentU") }
    CheckWellRow { y: 116; label: "Tangent"; checked: root.showTangentV; swatch: root.tangentVColor; onToggled: root.showTangentV = !root.showTangentV; onWellClicked: root.colorClicked("tangentV") }
    CheckWellRow { y: 144; label: "Normal"; checked: root.showNormal; swatch: root.normalColor; onToggled: root.showNormal = !root.showNormal; onWellClicked: root.colorClicked("normal") }

    Rectangle {
        x: 115; y: 176; width: 74; height: 20; radius: 5; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Stroke"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.strokeClicked() }
    }
}
