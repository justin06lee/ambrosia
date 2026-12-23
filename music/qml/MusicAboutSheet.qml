import QtQuick
import Ambrosia

// Music About window pane, pixel-matched to macOS 27.3 Music.app's
// AboutWindow.nib (607×292 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string titleText: "<<< DO NOT LOCALIZE >>>"
    property string versionText: "<<< DO NOT LOCALIZE >>>"
    property string infoLine1: "<<< DO NOT LOCALIZE >>>"
    property string infoLine2: "<<< DO NOT LOCALIZE >>>"
    signal acknowledgementsClicked()

    implicitWidth: 607
    implicitHeight: 292
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color titleInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"

    // Original Ambrosia musical leaf/note emblem (238, 44, 36×46)
    Canvas {
        x: 238; y: 44; width: 36; height: 46
        property color ink: root.dark ? "#d8d8d8" : "#2e2e2e"
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.fillStyle = ink;
            // Original Ambrosia beamed eighth-note badge
            c.beginPath(); c.ellipse(10, 35, 6.5, 4.8, -0.3, 0, Math.PI * 2); c.fill();
            c.beginPath(); c.ellipse(27, 31, 6.5, 4.8, -0.3, 0, Math.PI * 2); c.fill();
            c.fillRect(14.5, 11, 2.8, 24);
            c.fillRect(31.5, 7, 2.8, 24);
            c.beginPath();
            c.moveTo(14.5, 11); c.lineTo(34.3, 6.5); c.lineTo(34.3, 12.5); c.lineTo(14.5, 17);
            c.closePath(); c.fill();
        }
    }

    // 26pt app title (240, 104, 331×31)
    Text {
        x: 240; y: 104; width: 331; height: 31
        text: root.titleText
        color: root.titleInk
        font.family: Theme.uiFont; font.pixelSize: 26
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 11pt "Version" + value (240, 146)
    Text {
        x: 240; y: 146; width: 43.5; height: 14
        text: "Version"
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Text {
        x: 283.5; y: 146; width: 287.5; height: 14
        text: root.versionText
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 11pt Info Line 1 (240, 180)
    Text {
        x: 240; y: 180; width: 331; height: 14
        text: root.infoLine1
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 11pt Info Line 2 (240, 214)
    Text {
        x: 240; y: 214; width: 331; height: 14
        text: root.infoLine2
        color: root.ink
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Acknowledgements… button (434, 248, 153×24, r=7)
    Rectangle {
        x: 434; y: 248; width: 153; height: 24; radius: 7
        color: ackMa.pressed ? root.ctrlPressed : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Acknowledgements…"
            color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { id: ackMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.acknowledgementsClicked() }
    }
}
