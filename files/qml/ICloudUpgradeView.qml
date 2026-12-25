import QtQuick
import Ambrosia

// Finder iCloud Drive upgrade / onboarding empty view (492x350 pt, measured
// offscreen from macOS 27.3 Finder.app ICloudUpgradeView.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: "iCloud Drive"
    property string bodyText: "Turn on iCloud\u00a0Drive to store your files in iCloud and access them anytime on all your devices."
    property string learnMoreLabel: "Learn More..."
    property string actionLabel: "Open Apple Account Settings..."

    signal learnMoreRequested()
    signal openSettingsRequested()

    implicitWidth: 492
    implicitHeight: 350

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color linkBlue: dark ? "#419cff" : "#0168da"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Original Ambrosia cloud-sync emblem (centered 124×118 at y=44)
        Canvas {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 44
            width: 124; height: 118
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                var g = c.createLinearGradient(0, 16, 0, 102);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3296dc");
                c.fillStyle = g;
                c.beginPath();
                c.moveTo(32, 92);
                c.bezierCurveTo(14, 92, 6, 78, 10, 62);
                c.bezierCurveTo(13, 50, 24, 44, 34, 44);
                c.bezierCurveTo(38, 22, 62, 12, 82, 24);
                c.bezierCurveTo(94, 31, 98, 42, 98, 48);
                c.bezierCurveTo(112, 50, 120, 62, 118, 74);
                c.bezierCurveTo(116, 86, 106, 92, 92, 92);
                c.closePath();
                c.fill();
            }
        }

        // Heading "iCloud Drive" (28pt, centered, y=175)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 175
            text: root.headingText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 28
            font.variableAxes: ({ opsz: 28 })
            renderType: Text.NativeRendering
        }

        // Subtitle (15pt, centered, 2 lines, y=212.5)
        Text {
            x: 34; y: 212.5
            width: 424
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.bodyText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.variableAxes: ({ opsz: 15 })
            lineHeight: 19
            lineHeightMode: Text.FixedHeight
            renderType: Text.NativeRendering
        }

        // Learn More... blue link (15pt, centered, y=250)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 250
            text: root.learnMoreLabel
            color: root.linkBlue
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.variableAxes: ({ opsz: 15 })
            renderType: Text.NativeRendering
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.learnMoreRequested()
            }
        }

        // Open Apple Account Settings... button (139.5, 289, 213x24, r=7)
        Rectangle {
            x: 139.5; y: 289
            width: 213; height: 24
            radius: 7
            color: openMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: root.actionLabel
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: openMa; anchors.fill: parent; onClicked: root.openSettingsRequested() }
        }
    }
}
