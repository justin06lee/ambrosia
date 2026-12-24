import QtQuick
import QtQuick.Effects
import Ambrosia

// Mail Dynamic Error / Connection Retry sheet, pixel-matched to macOS 27.3 Mail's
// DynamicErrorWindow.nib (487×146 pt).
Item {
    id: sheet

    implicitWidth: 487
    implicitHeight: 146
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string titleText: "Unable to connect to mail server"
    property string detailText: "Mail could not connect to the server. Check your network connection and try again."
    property real progress: 0.0
    property string secondaryLabel: "Edit Settings"
    property string primaryLabel: "Try Again"
    property var onSecondary: null
    property var onPrimary: null
    property var onHelp: null
    signal helpRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barFill: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : "#aaaaaa"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

    function open(title, detail, secText, priText, onSec, onPri) {
        titleText = title || "Unable to connect to mail server";
        detailText = detail || "";
        secondaryLabel = secText || "Cancel";
        primaryLabel = priText || "Try Again";
        onSecondary = onSec || null;
        onPrimary = onPri || null;
        progress = 0.0;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onSecondary = null;
        onPrimary = null;
    }

    visible: false
    anchors.fill: parent
    z: 96

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 487
        height: 146
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 Ambrosia icon slot at (20, 20)
        Canvas {
            x: 20
            y: 20
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#3ba9ea";
                c.beginPath();
                c.roundedRect(3, 8, 58, 44, 6);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 4, 24, 14, 5);
                c.fill();
                const g = c.createLinearGradient(0, 14, 0, 56);
                g.addColorStop(0, "#75cffb");
                g.addColorStop(1, "#4cb7f1");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 14, 58, 42, 6);
                c.fill();
            }
        }

        // Bold 13pt title (NSTextField x=96 + 2pt = 98, y=20, w=367, h=16)
        Text {
            x: 98
            y: 20
            width: 367
            height: 16
            text: sheet.titleText
            textFormat: Text.PlainText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 11pt detail (x=98, y=44, w=367, h=14)
        Text {
            x: 98
            y: 44
            width: 367
            height: 14
            text: sheet.detailText
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 8pt progress bar (x=98, y=76, w=369, h=8, nested 0.5pt rim)
        Rectangle {
            x: 98
            y: 76
            width: 369
            height: 8
            radius: 4
            color: sheet.trackRim
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.trackFill
            }

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress))))
                height: parent.height
                radius: 4
                color: sheet.barFill
            }
        }

        // Help (?) button (x=20, y=102, w=24, h=24, radius=12)
        Rectangle {
            x: 20
            y: 102
            width: 24
            height: 24
            radius: 12
            color: helpArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "?"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 14
            }

            MouseArea {
                id: helpArea
                anchors.fill: parent
                Accessible.role: Accessible.Button
                Accessible.name: "Help"
                onClicked: {
                    if (sheet.onHelp)
                        sheet.onHelp();
                    else
                        sheet.helpRequested();
                }
            }
        }

        // Secondary button (x=183, y=102, w=136, h=24, radius=7)
        Rectangle {
            x: 183
            y: 102
            width: 136
            height: 24
            radius: 7
            color: secArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: sheet.secondaryLabel
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: secArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onSecondary;
                    sheet.dismiss();
                    if (cb) cb();
                }
            }
        }

        // Primary button (x=331, y=102, w=136, h=24, radius=7)
        Rectangle {
            x: 331
            y: 102
            width: 136
            height: 24
            radius: 7
            color: priArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: sheet.primaryLabel
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: priArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onPrimary;
                    sheet.dismiss();
                    if (cb) cb();
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
