import QtQuick
import Ambrosia

// AirDrop unavailable empty-state pane, pixel-matched to macOS 27.3 Finder's
// AirDropNotAvailableView.nib (413×274 pt).
Rectangle {
    id: view

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string headingText: "AirDrop"
    property string detailText: ""
    property string buttonText: ""
    signal actionClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4b4b" : "#dcdcdc"
    readonly property color iconInk: dark ? "#666666" : "#c9c9c9"
    readonly property color headingInk: dark ? "#ffffff" : "#000000"
    readonly property color detailInk: dark ? "#b0b0b0" : "#555555"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    width: 413
    height: 274
    color: ground

    // Concentric AirDrop waveform icon (centered at 207, 98.5, 112×108)
    Canvas {
        x: Math.round((parent.width - 128) / 2)
        y: 36
        width: 128
        height: 128
        property color ink: view.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            const cx = 64.5;
            const cy = 57.5;
            c.fillStyle = ink;
            c.beginPath();
            c.arc(cx, cy, 8.0, 0, Math.PI * 2);
            c.fill();

            c.strokeStyle = ink;
            c.lineWidth = 6.2;
            c.lineCap = "round";
            const radii = [22.5, 37.5, 52.5];
            const gap = Math.PI * 0.21;
            for (let i = 0; i < radii.length; i++) {
                c.beginPath();
                c.arc(cx, cy, radii[i], Math.PI * 0.5 + gap, Math.PI * 2.5 - gap, false);
                c.stroke();
            }
        }
    }

    // 20pt heading "AirDrop" (y=164, h=24)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 164
        height: 24
        text: view.headingText
        color: view.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        verticalAlignment: Text.AlignVCenter
    }

    // Optional 13pt detail text (y=194, h=16)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 194
        width: Math.max(200, parent.width - 42)
        height: 16
        text: view.detailText
        color: view.detailInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Action button (centered, y=224, min 34×24, r=7)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 224
        width: view.buttonText === "" ? 34 : Math.max(34, btnLabel.implicitWidth + 24)
        height: 24
        radius: 7
        color: actArea.pressed ? view.ctrlPressed : view.ctrlFill

        Text {
            id: btnLabel
            anchors.centerIn: parent
            text: view.buttonText
            color: view.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: actArea
            anchors.fill: parent
            onClicked: view.actionClicked()
        }
    }
}
