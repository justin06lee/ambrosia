import QtQuick
import Ambrosia

// ImageKit Image Browser Memory Monitor pane (IKImageBrowserMonitor.nib, 521x188).
// Pixel-matched against macOS 27.3 ImageKit.framework (IKImageBrowserMonitor.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 521
    implicitHeight: 188
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool autoUpdate: false
    property real ramUsage: 0.0
    property real textureUsage: 0.0

    signal updateRequested()

    readonly property color labelText: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlText: dark ? "#e3e2e2" : "#212121"
    readonly property color cardFill: "#808080"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Text { x: 26; y: 18; text: "RAM"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 17; y: 30; width: 487; height: 69; color: root.cardFill
        Rectangle {
            x: 15; y: 10; width: 455; height: 41
            color: "transparent"
            border.width: 1
            border.color: "#000000"
        }
    }

    Text { x: 26; y: 97; text: "TEXT"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 17; y: 109; width: 487; height: 69; color: root.cardFill
        Rectangle {
            x: 17; y: 10; width: 453; height: 41
            color: "transparent"
            border.width: 1
            border.color: "#000000"
        }
    }

    Rectangle {
        x: 220; y: 10; width: 80; height: 20; radius: 5; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Update"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.updateRequested() }
    }

    Item {
        x: 408; y: 10; width: 95; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.autoUpdate ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: autoChk
                anchors.fill: parent; visible: root.autoUpdate
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "autoupdate"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.autoUpdate = !root.autoUpdate }
    }
}
