import QtQuick
import Ambrosia

// Grapher Gradient Evaluator Display card (Evaluator-view-300x145, 300x146).
// Pixel-matched against macOS 26 Grapher.app (Evaluator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showGradient: true
    property color positionColor: "#ff2600"
    property color gradientColor: "#0433ff"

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

    Text { x: 31; y: 8; width: 56; text: "Display"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Rectangle {
        x: 20; y: 22; width: 260; height: 104; radius: 10
        color: root.cardFill
    }

    Item {
        x: 34; y: 34; width: 110; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showPosition ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: posChk
                anchors.fill: parent; visible: root.showPosition
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Position"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.showPosition = !root.showPosition }
    }
    Rectangle {
        x: 213; y: 32; width: 53; height: 20; radius: 10; color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7; color: root.positionColor
            Rectangle { anchors.fill: parent; radius: 7; color: "transparent"; border.width: 1; border.color: root.wellRim }
        }
        MouseArea { anchors.fill: parent; onClicked: root.colorClicked("position") }
    }

    Item {
        x: 34; y: 62; width: 110; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showGradient ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: gradChk
                anchors.fill: parent; visible: root.showGradient
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Gradient"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.showGradient = !root.showGradient }
    }
    Rectangle {
        x: 213; y: 64; width: 53; height: 20; radius: 10; color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7; color: root.gradientColor
            Rectangle { anchors.fill: parent; radius: 7; color: "transparent"; border.width: 1; border.color: root.wellRim }
        }
        MouseArea { anchors.fill: parent; onClicked: root.colorClicked("gradient") }
    }

    Rectangle {
        x: 113; y: 92; width: 74; height: 20; radius: 5; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Stroke"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.strokeClicked() }
    }
}
