import QtQuick
import Ambrosia

// iCloud Drive empty-folder view, pixel-matched to macOS 27.3 Finder's
// ICloudNoDocumentsView.nib (431×297 pt).
Rectangle {
    id: view

    property bool dark: Theme.dark
    property bool matchNib: false
    property string appTitle: "^0"
    signal learnMoreClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color cloudStroke: dark ? "#686767" : "#c8c8c8"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color linkInk: dark ? "#419cff" : "#0168da"

    width: 431
    height: 297
    color: ground

    // Original centered cloud outline + blue folder emblem (184×130 at y=19)
    Canvas {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 19
        width: 184
        height: 130
        property color strokeCol: view.cloudStroke
        property color bgCol: view.ground
        onStrokeColChanged: requestPaint()
        onBgColChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            // Full closed cloud outline
            c.strokeStyle = strokeCol;
            c.lineWidth = 4.5;
            c.lineJoin = "round";
            c.beginPath();
            c.moveTo(46, 113);
            c.bezierCurveTo(18, 113, 6, 92, 12, 70);
            c.bezierCurveTo(16, 54, 30, 45, 42, 46);
            c.bezierCurveTo(44, 28, 60, 18, 76, 26);
            c.bezierCurveTo(86, 6, 122, 2, 138, 22);
            c.bezierCurveTo(148, 34, 148, 46, 147, 50);
            c.bezierCurveTo(166, 51, 178, 66, 176, 84);
            c.bezierCurveTo(174, 102, 160, 113, 140, 113);
            c.closePath();
            c.stroke();
            // Centered mini blue folder inside lower cloud
            c.fillStyle = "#48b6ee";
            c.beginPath();
            c.roundedRect(77, 79, 12, 6, 2, 2);
            c.fill();
            c.beginPath();
            c.roundedRect(77, 81.5, 30, 22, 2.5, 2.5);
            c.fill();
            const g = c.createLinearGradient(0, 84, 0, 104);
            g.addColorStop(0, "#68caf8");
            g.addColorStop(1, "#3baae6");
            c.fillStyle = g;
            c.beginPath();
            c.roundedRect(77, 84, 30, 19.5, 2.5, 2.5);
            c.fill();
        }
    }

    // 28pt heading "iCloud for ..." (centered, y=164.5, h=33)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 164.5
        width: 389
        height: 33
        text: "iCloud for " + view.appTitle
        color: view.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 28
        font.variableAxes: ({ opsz: 28 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // 15pt body text (centered, y=202.5, w=389)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 202.5
        width: 389
        text: "You can move your existing documents to iCloud by dragging them here from the Finder or other apps."
        color: view.bodyInk
        font.family: Theme.uiFont
        font.pixelSize: 15
        font.variableAxes: ({ opsz: 15 })
        renderType: Text.NativeRendering
        lineHeight: 19
        lineHeightMode: Text.FixedHeight
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }

    // 13pt blue link "Learn More About iCloud" (centered, y=259.5, h=16)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 259.5
        width: 170
        height: 16
        text: "Learn More About iCloud"
        color: view.linkInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: view.learnMoreClicked()
        }
    }
}
