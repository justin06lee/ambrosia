import QtQuick
import Ambrosia

// Grapher Gradient Evaluator Display card (Evaluator-view-300x145, 300x145).
// Pixel-matched against macOS 27.3 Grapher.app (Evaluator.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool showPosition: true
    property bool showGradient: true
    property color positionColor: "#ff2600"
    property color gradientColor: "#0432ff"

    signal colorClicked(string key)
    signal strokeClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color btnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOnFill: dark ? "#484646" : "#d5d5d5"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color wellOuter: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color wellRim: dark ? Qt.rgba(1, 1, 1, 0.125) : Qt.rgba(0, 0, 0, 0.125)

    Text { x: 31; y: 10; width: 56; text: "Display"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Rectangle {
        x: 20; y: 24; width: 260; height: 104; radius: 10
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
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height);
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
            Rectangle { anchors.fill: parent; radius: 7; color: "transparent"; border.width: 1; border.color: root.wellRim }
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
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Gradient"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.showGradient = !root.showGradient }
    }
    Rectangle {
        x: 213; y: 66; width: 53; height: 20; radius: 10; color: root.wellOuter
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7; color: root.gradientColor
            Rectangle { anchors.fill: parent; radius: 7; color: "transparent"; border.width: 1; border.color: root.wellRim }
        }
        MouseArea { anchors.fill: parent; onClicked: root.colorClicked("gradient") }
    }

    Rectangle {
        x: 113; y: 94; width: 74; height: 20; radius: 5; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Stroke"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.strokeClicked() }
    }
}
