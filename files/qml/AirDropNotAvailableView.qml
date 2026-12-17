import QtQuick
import Ambrosia

// AirDrop unavailable empty-state pane, pixel-matched to macOS 26 Finder's
// AirDropNotAvailableView.nib (413×274 pt).
Rectangle {
    id: view

    property bool activeControls: true
    property bool matchNib: false
    property string headingText: "AirDrop"
    property string detailText: ""
    property string buttonText: ""
    signal actionClicked()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color iconInk: Theme.dark ? "#565656" : "#afafaf"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color detailInk: Theme.dark ? "#b0b0b0" : "#555555"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"

    width: 413
    height: 274
    color: ground

    // Concentric AirDrop waveform icon (centered at 207, 98.5, 112×108)
    Canvas {
        x: Math.round((parent.width - 128) / 2)
        y: 36
        width: 128
        height: 128
        property bool dark: Theme.dark
        onDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            const cx = 64.5;
            const cy = 62.5;
            c.fillStyle = view.iconInk;
            c.beginPath();
            c.arc(cx, cy, 8.2, 0, Math.PI * 2);
            c.fill();

            c.strokeStyle = view.iconInk;
            c.lineWidth = 6.2;
            c.lineCap = "round";
            const radii = [21.5, 36.5, 51.5];
            const gap = Math.PI * 0.21;
            for (let i = 0; i < radii.length; i++) {
                c.beginPath();
                c.arc(cx, cy, radii[i], Math.PI * 0.5 + gap, Math.PI * 2.5 - gap, false);
                c.stroke();
            }
        }
    }

    // 20pt heading "AirDrop" (y=170, h=24)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 170
        height: 24
        text: view.headingText
        color: view.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        verticalAlignment: Text.AlignVCenter
    }

    // Optional 13pt detail text (y=199, h=16)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 199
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

    // Action button (centered, y=230, min 34×24, r=6)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 230
        width: view.buttonText === "" ? 34 : Math.max(34, btnLabel.implicitWidth + 24)
        height: 24
        radius: 6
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
