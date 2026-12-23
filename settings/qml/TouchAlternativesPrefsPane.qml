import QtQuick
import Ambrosia

// Touch Alternatives Preferences pane (TouchPreferences, 453x330).
// Pixel-matched against macOS 27.3 UIKitMacHelper.framework (TouchPreferences.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 453
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool touchAlternativesEnabled: false
    property var showModes: ["Selected Controls", "All Controls"]
    property int showModeIndex: 0

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color ctrlText: dark ? "#dedddd" : "#272727"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 120; y: 20; width: 121
        text: "Touch Alternatives:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Item {
        x: 244.5; y: 20; width: 42; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.touchAlternativesEnabled ? root.radioOnFill : root.radioOffFill
            Rectangle { visible: root.touchAlternativesEnabled; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "On"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.touchAlternativesEnabled = true }
    }

    Item {
        x: 292; y: 20; width: 44; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: !root.touchAlternativesEnabled ? root.radioOnFill : root.radioOffFill
            Rectangle { visible: !root.touchAlternativesEnabled; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.radioDot }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Off"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.touchAlternativesEnabled = false }
    }

    Text {
        x: 199.5; y: 45; width: 41
        text: "Show:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 244.5; y: 41; width: 156; height: 24; radius: 6; color: root.btnFill
        Text {
            x: 12; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter
            text: root.showModes[root.showModeIndex] || "Selected Controls"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText; elide: Text.ElideRight
        }
        Canvas {
            id: showChev
            x: parent.width - 19; y: 5; width: 14; height: 14
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.btnText.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(4, 5.5); ctx.lineTo(7, 2.5); ctx.lineTo(10, 5.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(4, 8.5); ctx.lineTo(7, 11.5); ctx.lineTo(10, 8.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.showModeIndex = (root.showModeIndex + 1) % root.showModes.length }
    }
}
