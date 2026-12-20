import QtQuick
import Ambrosia

// Grapher Gradient Evaluator Display card (Evaluator-view-300x145, 300x145).
// Pixel-matched against macOS 27.3 Grapher.app (Evaluator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showGradient: true
    property color positionColor: "#ff2600"
    property color gradientColor: "#0433ff"

    signal colorClicked(string key)
    signal strokeClicked()

    readonly property color labelText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color ctrlText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color btnFill: dark ? "#424141" : "#e9e9e9"
    readonly property color btnText: dark ? "#e6e6e6" : "#2f2f2f"
    readonly property color chkOffFill: dark ? "#484747" : "#e5e5e5"
    readonly property color chkOnFill: dark ? "#525151" : "#dddddd"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color wellOuter: dark ? "#484747" : "#e5e5e5"
    readonly property color posWellRim: dark ? "#ff523a" : "#e52100"
    readonly property color gradWellRim: dark ? "#3d56ff" : "#032ce3"

    Text { x: 31; y: 10; width: 56; text: "Display"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Rectangle {
        x: 20; y: 24; width: 260; height: 101; radius: 10
        color: root.cardFill
    }

    Item {
        x: 34; y: 36; width: 110; height: 16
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
        x: 213; y: 34; width: 53; height: 20; radius: 10; color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7; color: root.positionColor
            Rectangle { anchors.fill: parent; radius: 7; color: "transparent"; border.width: 1; border.color: root.posWellRim }
        }
        MouseArea { anchors.fill: parent; onClicked: root.colorClicked("position") }
    }

    Item {
        x: 34; y: 64; width: 110; height: 16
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
        x: 213; y: 64.5; width: 53; height: 20; radius: 10; color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7; color: root.gradientColor
            Rectangle { anchors.fill: parent; radius: 7; color: "transparent"; border.width: 1; border.color: root.gradWellRim }
        }
        MouseArea { anchors.fill: parent; onClicked: root.colorClicked("gradient") }
    }

    Rectangle {
        x: 113; y: 92.5; width: 74; height: 20; radius: 5; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Stroke"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.strokeClicked() }
    }
}
