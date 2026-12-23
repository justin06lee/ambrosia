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
    readonly property color ctrlFill: (activeControls && !matchNib)
        ? "#017aff"
        : (dark ? "#343434" : "#eeeeee")
    readonly property color ctrlPressed: (activeControls && !matchNib) ? "#0066d6" : (dark ? "#444242" : "#dadada")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color detailInk: dark ? "#e0e0e0" : "#242424"
    readonly property color iconInk: dark ? "#6a6a6a" : "#8c8c8c"
    readonly property color btnInk: (activeControls && !matchNib) ? "#ffffff" : (dark ? "#e0e0e0" : "#242424")

    width: 300
    height: 300
    color: ground

    // Centered speech-bubble-download icon (140.5, 64, 19×16)
    Canvas {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 63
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
            // Bubble outline
            c.beginPath();
            c.ellipse(11.0, 9.0, 8.8, 7.0, 0, 0, Math.PI * 2);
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

    // Centered 18pt Semibold heading (y=168, h=22)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 168
        width: Math.max(120, parent.width - 40)
        height: 22
        text: view.headingText
        color: view.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.DemiBold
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
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Centered push button (w=113.5, h=24, y=238.5, r=6)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 238.5
        width: 113.5
        height: 24
        radius: 6
        color: btnArea.pressed ? view.ctrlPressed : view.ctrlFill

        Text {
            anchors.centerIn: parent
            text: view.buttonText
            color: view.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: view.activeControls ? 500 : 400
        }

        MouseArea {
            id: btnArea
            anchors.fill: parent
            onClicked: view.acceptClicked()
        }
    }
}
