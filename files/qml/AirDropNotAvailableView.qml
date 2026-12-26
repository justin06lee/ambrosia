import QtQuick
import Ambrosia

// AirDrop unavailable empty-state pane, pixel-matched to macOS 27.3 Finder's
// AirDropNotAvailableView.nib (413×278 pt).
Rectangle {
    id: view

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string headingText: "AirDrop"
    property string detailText: "AirDrop lets you send files wirelessly to people around you.\nTo use AirDrop, turn on Wi-Fi."
    property string buttonText: "Turn On Wi-Fi"
    signal actionClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color iconInk: dark ? "#5c5b5b" : "#c6c6c6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color detailInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    width: 413
    height: 274
    color: ground

    // Concentric AirDrop waveform icon (centered at 206.5, 92.5, top y=36.5..144)
    Canvas {
        x: Math.round((parent.width - 128) / 2)
        y: 34
        width: 128
        height: 128
        property color ink: view.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            const cx = 63.5;
            const cy = 58.5;
            c.fillStyle = ink;
            c.beginPath();
            c.arc(cx, cy, 8.0, 0, Math.PI * 2);
            c.fill();

            c.strokeStyle = ink;
            c.lineWidth = 6.2;
            c.lineCap = "round";
            const radii = [22.5, 37.5, 52.5];
            const gap = Math.PI * 0.16;
            for (let i = 0; i < radii.length; i++) {
                c.beginPath();
                c.arc(cx, cy, radii[i], Math.PI * 0.5 + gap, Math.PI * 2.5 - gap, false);
                c.stroke();
            }
        }
    }

    // 20pt heading "AirDrop" (y=163.5, h=24)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -1
        y: 163.5
        height: 24
        text: view.headingText
        color: view.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        font.variableAxes: ({ opsz: 20 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // 13pt centered 2-line detail text (y=191)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 191
        width: Math.max(200, parent.width - 42)
        text: view.detailText
        color: view.detailInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
    }

    // Action button (centered, y=224, 108×24 for "Turn On Wi-Fi", 34×24 empty, r=7)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -0.5
        y: 224
        width: view.buttonText === "" ? 34 : Math.max(108, btnLabel.implicitWidth + 24)
        height: 24
        radius: 7
        color: actArea.pressed ? view.ctrlPressed : view.ctrlFill

        Text {
            id: btnLabel
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: view.buttonText
            color: view.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: actArea
            anchors.fill: parent
            onClicked: view.actionClicked()
        }
    }
}
