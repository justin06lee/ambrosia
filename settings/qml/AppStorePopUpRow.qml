import QtQuick
import Ambrosia

// App Store settings popup with inline connection warning badge, pixel-matched
// to macOS 27.3 App Store.app's SettingsPopUpButton.nib (351×24 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string selectedItem: "Item"
    property var items: ["Item", "Always Require", "Require After 15 Minutes"]
    property string warningText: "Cannot Connect"
    property bool showWarning: true

    implicitWidth: 351
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color warnInk: dark ? "#c8c8c8" : "#5c5c5c"

    // Regular popup (0, 0, 225×24, r=7)
    Rectangle {
        x: 0; y: 0; width: 225; height: 24; radius: 7
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 34; height: parent.height
            text: root.selectedItem
            color: root.ctrlInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 20; y: 6; width: 12; height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink; c.lineWidth = 1.35; c.lineCap = "round"; c.lineJoin = "round";
                c.beginPath();
                c.moveTo(3.2, 4.5); c.lineTo(6.0, 1.8); c.lineTo(8.8, 4.5);
                c.moveTo(3.2, 7.5); c.lineTo(6.0, 10.2); c.lineTo(8.8, 7.5);
                c.stroke();
            }
        }
        MouseArea {
            id: popMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                const i = root.items.indexOf(root.selectedItem);
                root.selectedItem = root.items[(i + 1) % root.items.length];
            }
        }
    }

    // Original Ambrosia 15×15 golden caution triangle (235, 4.5)
    Canvas {
        visible: root.showWarning
        x: 235; y: 4.5; width: 15; height: 15
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            const g = c.createLinearGradient(0, 1, 0, 14);
            g.addColorStop(0, "#ffd426");
            g.addColorStop(1, "#e5a300");
            c.fillStyle = g;
            c.strokeStyle = "#ffffff";
            c.lineWidth = 1.1;
            c.lineJoin = "round";
            c.beginPath();
            c.moveTo(7.5, 1.5);
            c.lineTo(13.8, 13.0);
            c.lineTo(1.2, 13.0);
            c.closePath();
            c.fill();
            c.stroke();
            c.fillStyle = "#ffffff";
            c.fillRect(6.9, 5.2, 1.2, 4.2);
            c.beginPath(); c.arc(7.5, 11.1, 0.75, 0, Math.PI * 2); c.fill();
        }
    }

    // Warning label (252, 4, 99×16)
    Text {
        visible: root.showWarning
        x: 252; y: 4; width: 99; height: 16
        text: root.warningText
        color: root.warnInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
