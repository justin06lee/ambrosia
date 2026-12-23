import QtQuick
import QtQuick.Effects
import Ambrosia

// Chess About & source-code credits sheet, pixel-matched to macOS 27.3
// Chess.app's About.nib (522×405 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 522
    implicitHeight: 405

    property string appName: "Chess"
    property string versionText: "Version %@"
    property string creditsText: ""
    signal downloadSourceClicked()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 522
        height: 405
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia 64×64 chessboard & bronze pawn emblem (228.5, 0)
        Canvas {
            x: 228.5; y: 0; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.save();
                c.beginPath();
                c.roundedRect(6, 6, 52, 52, 10, 10);
                c.clip();
                c.fillStyle = "#262626";
                c.fillRect(6, 6, 52, 52);
                const cell = 7.5;
                for (let r = 0; r < 6; r++) {
                    for (let col = 0; col < 6; col++) {
                        c.fillStyle = (r + col) % 2 === 0 ? "#f0f0f0" : "#1c1c1c";
                        c.fillRect(9.5 + col * cell, 9.5 + r * cell, cell, cell);
                    }
                }
                c.restore();
                // Stylized golden-bronze chess emblem in bottom-right
                const g = c.createLinearGradient(34, 24, 54, 58);
                g.addColorStop(0, "#f0c878");
                g.addColorStop(1, "#9a6c28");
                c.fillStyle = g;
                c.beginPath(); c.arc(46, 33, 6.5, 0, Math.PI * 2); c.fill();
                c.beginPath();
                c.moveTo(39, 54); c.lineTo(42, 39); c.lineTo(50, 39); c.lineTo(53, 54);
                c.closePath(); c.fill();
                c.beginPath(); c.roundedRect(36, 53, 20, 5, 2.5, 2.5); c.fill();
            }
        }

        // Bold 14pt title (117.5, 72, 286×19)
        Text {
            x: 117.5; y: 72; width: 286; height: 19
            text: sheet.appName
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // 10pt Version subtitle (178.5, 95, 165×16)
        Text {
            x: 178.5; y: 95; width: 165; height: 16
            text: sheet.versionText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 10
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Scrollable license/credits well (19, 131, 483×209)
        Rectangle {
            x: 19; y: 131; width: 483; height: 209
            color: sheet.wellFill
            border.width: 1
            border.color: sheet.wellBorder
            clip: true

            Text {
                anchors.fill: parent
                anchors.margins: 8
                text: sheet.creditsText
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 11
                wrapMode: Text.WordWrap
                renderType: Text.NativeRendering
            }
        }

        // Copyright years column (19, 348, 74×42)
        Text {
            x: 19; y: 348; width: 74; height: 42
            text: "© 2003–2024\n© 2000\n© 2002"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 10
            lineHeight: 1.05
            renderType: Text.NativeRendering
        }

        // Copyright authors column (94, 348, 154×42)
        Text {
            x: 94; y: 348; width: 154; height: 42
            text: "Apple Inc.\nGian-Carlo Pascutto\nR. Ancell & M. Duelli"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 10
            lineHeight: 1.05
            renderType: Text.NativeRendering
        }

        // Download Source Code… button (323.5, 360, 176.5×24, r=7)
        Rectangle {
            x: 323.5; y: 360; width: 176.5; height: 24; radius: 7
            color: dlMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Download Source Code…"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: dlMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.downloadSourceClicked() }
        }

        // Bottom Version caption (329.5, 389, 165×16)
        Text {
            x: 329.5; y: 389; width: 165; height: 16
            text: sheet.versionText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 10
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }
    }
}
