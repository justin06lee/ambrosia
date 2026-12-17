import QtQuick
import Ambrosia

// Finder iCloud Drive upgrade / onboarding empty view (492x350 pt, measured
// offscreen from macOS 26 Finder.app ICloudUpgradeView.nib).
Item {
    id: root

    property bool dark: false
    property string headingText: "iCloud Drive"
    property string bodyText: "Turn on iCloud\u00a0Drive to store your files in iCloud and access them anytime on all your devices."
    property string learnMoreLabel: "Learn More…"
    property string actionLabel: "Open Apple Account Settings…"

    signal learnMoreRequested()
    signal openSettingsRequested()

    implicitWidth: 492
    implicitHeight: 350

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color linkBlue: dark ? "#0091ff" : "#007aff"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Subtle icon placeholder slot (matches nib NSImageView fill)
        Canvas {
            x: 180; y: 54
            width: 132; height: 132
            property color fillCol: root.dark ? "#1d1d1d" : "transparent"
            property color dashCol: root.dark ? "#1a1a1a" : "#e3e3e3"
            onFillColChanged: requestPaint()
            onDashColChanged: requestPaint()
            onPaint: {
                var c = getContext("2d");
                c.clearRect(0, 0, width, height);
                if (root.dark) {
                    c.fillStyle = fillCol;
                    c.beginPath();
                    c.roundedRect(2, 2, width - 4, height - 4, 18, 18);
                    c.fill();
                }
                c.strokeStyle = dashCol;
                c.lineWidth = 2;
                c.setLineDash([12, 8]);
                c.beginPath();
                c.roundedRect(2, 2, width - 4, height - 4, 18, 18);
                c.stroke();
            }
        }

        // Heading "iCloud Drive" (28pt, centered)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 192
            text: root.headingText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 28
            renderType: Text.NativeRendering
        }

        // Subtitle (15pt, centered, 2 lines)
        Text {
            x: 21; y: 229
            width: 450
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.bodyText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 15
            renderType: Text.NativeRendering
        }

        // Learn More… blue link (15pt, centered)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 267
            text: root.learnMoreLabel
            color: root.linkBlue
            font.family: Theme.uiFont
            font.pixelSize: 15
            renderType: Text.NativeRendering
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.learnMoreRequested()
            }
        }

        // Open Apple Account Settings… button (141, 306, 210x24, r=6)
        Rectangle {
            x: 141; y: 306
            width: 210; height: 24
            radius: 6
            color: openMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                text: root.actionLabel
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: openMa; anchors.fill: parent; onClicked: root.openSettingsRequested() }
        }
    }
}
