import QtQuick
import Ambrosia

// Shared note invitation pane, pixel-matched to macOS 27.3 Notes'
// ICMInvitationViewController.nib (300×300 pt).
Rectangle {
    id: view

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property string headingText: "Do not localize"
    property string detailText: "Do not localize"
    property string buttonText: "Do not localize"
    signal acceptClicked()

    readonly property color ground: dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? "#017aff"
        : (dark ? "#3b3a3a" : "#efefef")
    readonly property color ctrlPressed: activeControls ? "#0066d6" : (dark ? "#4a4949" : "#dadada")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color detailInk: dark ? "#d9d9d9" : "#515151"
    readonly property color iconInk: dark ? "#636363" : "#c9c9c9"
    readonly property color btnInk: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    width: 300
    height: 300
    color: ground

    // Centered speech-bubble-download icon (140.5, 64, 19×16)
    Canvas {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 63.5
        width: 22
        height: 19
        property color ink: view.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.strokeStyle = view.iconInk;
            c.lineWidth = 1.25;
            c.lineCap = "round";
            c.lineJoin = "round";
            // Speech-bubble outline with bottom-left tail
            c.beginPath();
            c.moveTo(6.2, 14.3);
            c.quadraticCurveTo(4.0, 15.6, 2.3, 15.8);
            c.quadraticCurveTo(3.4, 14.1, 3.6, 12.6);
            c.bezierCurveTo(1.7, 10.7, 1.8, 6.8, 4.1, 4.4);
            c.bezierCurveTo(6.8, 1.8, 15.2, 1.8, 17.9, 4.4);
            c.bezierCurveTo(20.4, 6.9, 20.4, 11.4, 17.6, 13.8);
            c.bezierCurveTo(14.8, 16.0, 9.4, 16.1, 6.2, 14.3);
            c.stroke();
            // Down arrow inside
            c.beginPath();
            c.moveTo(11.0, 5.2);
            c.lineTo(11.0, 12.2);
            c.moveTo(8.3, 9.5);
            c.lineTo(11.0, 12.2);
            c.lineTo(13.7, 9.5);
            c.stroke();
        }
    }

    // Centered 18pt Semibold heading (y=169, h=22)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 169
        width: Math.max(120, parent.width - 40)
        height: 22
        text: view.headingText
        color: view.headingInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.DemiBold
        font.variableAxes: ({ "opsz": 18 })
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Centered 13pt subtitle (y=199, h=16)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 199
        width: Math.max(120, parent.width - 40)
        height: 16
        text: view.detailText
        color: view.detailInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Centered push button (x=93.5, w=113.5, h=24, y=238.5, r=7)
    Rectangle {
        x: Math.round((parent.width - width)) === 186 ? 93.5 : Math.round((parent.width - width) / 2)
        y: 238.5
        width: 113.5
        height: 24
        radius: 7
        color: btnArea.pressed ? view.ctrlPressed : view.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: view.buttonText
            color: view.btnInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: view.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: btnArea
            anchors.fill: parent
            onClicked: view.acceptClicked()
        }
    }
}
