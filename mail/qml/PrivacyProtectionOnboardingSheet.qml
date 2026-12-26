import QtQuick
import Ambrosia
import Mail

// Mail Privacy Protection Onboarding sheet (540x547 pt, measured offscreen
// from macOS 27.3 Mail.app MailTrackingProtectionOnboardingViewController.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool canContinue: false

    signal learnMoreRequested()
    signal continued()

    implicitWidth: 540
    implicitHeight: 547

    readonly property color ground: dark ? "#1e1e1e" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color linkInk: dark ? "#d9d9d9" : "#454545"
    readonly property color accentBlue: "#007aff"
    readonly property color disabledBtnBg: dark ? "#2b2b2b" : "#f7f7f7"
    readonly property color disabledBtnInk: dark ? "#6a6a6a" : "#b6b6b6"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Envelope + hand privacy glyph (x=259, y=71.5, 28x19)
        Canvas {
            x: 259; y: 71.5
            width: 28; height: 19
            property color tint: root.accentBlue
            property color bg: root.ground
            onTintChanged: requestPaint()
            onBgChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = tint;
                ctx.lineWidth = 1.45;
                ctx.lineJoin = "round";
                ctx.lineCap = "round";
                // Envelope outline
                ctx.beginPath();
                ctx.roundedRect(2, 2, 19.5, 13, 2, 2);
                ctx.stroke();
                // Envelope flap
                ctx.beginPath();
                ctx.moveTo(2.8, 3.2);
                ctx.lineTo(11.75, 9.6);
                ctx.lineTo(20.7, 3.2);
                ctx.stroke();
                // Hand shield badge (bottom-right)
                ctx.fillStyle = bg;
                ctx.beginPath();
                ctx.arc(20.5, 12.5, 5.8, 0, Math.PI * 2);
                ctx.fill();
                ctx.fillStyle = tint;
                ctx.beginPath();
                ctx.roundedRect(17, 9.5, 7, 7, 3, 3);
                ctx.fill();
                // Fingers
                ctx.strokeStyle = tint;
                ctx.lineWidth = 1.25;
                for (var i = 0; i < 4; i++) {
                    var fx = 17.8 + i * 1.85;
                    ctx.beginPath();
                    ctx.moveTo(fx, 10);
                    ctx.lineTo(fx, i === 1 || i === 2 ? 5.2 : 6.4);
                    ctx.stroke();
                }
            }
        }

        // Title (y=119, 26pt Medium)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 119
            text: "Mail Privacy Protection"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 26
            font.weight: Font.Medium
            font.letterSpacing: -0.37
            font.variableAxes: ({ opsz: 26 })
            renderType: Text.NativeRendering
        }

        // Centered explanation paragraph (x=54, y=170.5, w=432, 13pt)
        Text {
            x: 54; y: 170.5
            width: 432
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: "Mail Privacy Protection works by hiding your IP address and loading remote content privately in the background, even when you don’t open the message. This makes it harder for senders to follow your Mail activity."
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        // Learn more... link (y=254, 12pt)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 254
            text: "Learn more..."
            color: root.linkInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            renderType: Text.NativeRendering
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.learnMoreRequested()
            }
        }

        // Continue pill button (203, 489, 134x28, r=14)
        Rectangle {
            x: 203; y: 489
            width: 134; height: 28
            radius: 14
            color: root.canContinue ? root.accentBlue : root.disabledBtnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Continue"
                color: root.canContinue ? "#ffffff" : root.disabledBtnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                enabled: root.canContinue
                onClicked: root.continued()
            }
        }
    }
}
