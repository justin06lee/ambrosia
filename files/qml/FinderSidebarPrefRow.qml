import QtQuick
import Ambrosia

// Finder Sidebar Settings Checkbox Row (SidebarPrefsCheckboxView.nib, 126x70).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 126
    implicitHeight: 70
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property bool checked: true
    property string labelText: "Label"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color iconInk: dk ? "#989797" : "#848484"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: matchNib ? (dk ? "#434141" : "#dbdbdb") : "#017aff"
    readonly property color chkTick: matchNib ? textControl : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Small 14x14 checkbox (2, 28)
    Rectangle {
        x: 2
        y: 28
        width: 14
        height: 14
        radius: 3.5
        color: root.checked ? root.chkOn : root.chkOff

        Canvas {
            anchors.fill: parent
            visible: root.checked
            property color ink: root.chkTick
            onInkChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.6;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.4, 7.2);
                ctx.lineTo(5.9, 9.8);
                ctx.lineTo(10.7, 4.2);
                ctx.stroke();
            }
        }
    }

    // Original Ambrosia 24x21 Home folder house outline icon (24.5, 23.5)
    Canvas {
        x: 24.5
        y: 23.5
        width: 24
        height: 21
        property color ink: root.iconInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = ink;
            ctx.fillStyle = ink;
            ctx.lineWidth = 1.3;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            // Pitched roof
            ctx.beginPath();
            ctx.moveTo(2.8, 10.2);
            ctx.lineTo(11.5, 2.8);
            ctx.lineTo(20.2, 10.2);
            ctx.stroke();

            // Chimney
            ctx.fillRect(16.8, 4.2, 1.5, 4.0);

            // House walls
            ctx.beginPath();
            ctx.moveTo(5.0, 8.6);
            ctx.lineTo(5.0, 17.5);
            ctx.quadraticCurveTo(5.0, 18.8, 6.3, 18.8);
            ctx.lineTo(16.7, 18.8);
            ctx.quadraticCurveTo(18.0, 18.8, 18.0, 17.5);
            ctx.lineTo(18.0, 8.6);
            ctx.stroke();

            // Door
            ctx.beginPath();
            ctx.roundedRect(9.5, 13.0, 4.0, 5.8, 0.8, 0.8);
            ctx.fill();
        }
    }

    Text {
        x: 56
        y: 28
        width: 66
        height: 14
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.checked = !root.checked
    }
}
