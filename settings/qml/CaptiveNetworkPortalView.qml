import QtQuick
import Ambrosia

// Captive Network Assistant Wi-Fi portal window (CNAWindowController-win-515x270, 515x270pt).
// Measured against macOS 27.3 Captive Network Assistant CNAWindowController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 515
    implicitHeight: 270
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool secure: true
    property string statusText: ""

    signal backRequested()
    signal forwardRequested()
    signal cancelled()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#434141" : "#dbdbdb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color lockColor: dark ? "#9a9a9a" : "#7b7b7b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Back / Forward segmented control
    Rectangle {
        x: 8
        y: 238
        width: 42
        height: 24
        radius: 6
        color: root.btnFill

        Canvas {
            id: navSegCanvas
            anchors.fill: parent
            property color fg: root.btnText
            property color div: root.segDivider
            onFgChanged: requestPaint()
            onDivChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                // Center vertical divider
                ctx.fillStyle = div;
                ctx.fillRect(20.5, 5, 1, 14);
                // Left chevron (<) and Right chevron (>)
                ctx.strokeStyle = fg;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(12.2, 7.6);
                ctx.lineTo(7.8, 12.0);
                ctx.lineTo(12.2, 16.4);
                ctx.moveTo(29.8, 7.6);
                ctx.lineTo(34.2, 12.0);
                ctx.lineTo(29.8, 16.4);
                ctx.stroke();
            }
        }

        MouseArea {
            x: 0; y: 0; width: 21; height: 24
            onClicked: root.backRequested()
        }
        MouseArea {
            x: 21; y: 0; width: 21; height: 24
            onClicked: root.forwardRequested()
        }
    }

    // Centered TLS padlock icon
    Canvas {
        id: tlsLockCanvas
        visible: root.secure
        x: 242.5
        y: 243
        width: 11
        height: 13
        property color col: root.lockColor
        onColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = col;
            ctx.lineWidth = 1.1;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            // Shackle
            ctx.beginPath();
            ctx.moveTo(3.3, 5.5);
            ctx.lineTo(3.3, 3.6);
            ctx.arc(5.5, 3.6, 2.2, Math.PI, 0, false);
            ctx.lineTo(7.7, 5.5);
            ctx.stroke();
            // Body
            ctx.beginPath();
            ctx.roundedRect(2.0, 5.5, 7.0, 5.6, 1.2, 1.2);
            ctx.stroke();
        }
    }

    Rectangle {
        x: 441
        y: 238
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
