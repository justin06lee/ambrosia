import QtQuick
import QtQuick.Effects
import Ambrosia

// Mail Dynamic Error / Connection Retry sheet, pixel-matched to macOS 27.3 Mail's
// DynamicErrorWindow.nib (487×146 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 487
    implicitHeight: 146
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string titleText: qsTr("Unable to connect to mail server")
    property string detailText: qsTr("Mail could not connect to the server. Check your network connection and try again.")
    property real progress: 0.0
    property string secondaryLabel: qsTr("Edit Settings")
    property string primaryLabel: qsTr("Try Again")
    property var onSecondary: null
    property var onPrimary: null
    property var onHelp: null
    signal helpRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#464545" : "#dfdfdf"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: (!matchNib && activeControls)
        ? "#017aff"
        : (dark ? "#8e8e93" : "#aaaaaa")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(title, detail, secText, priText, onSec, onPri) {
        titleText = title || qsTr("Unable to connect to mail server");
        detailText = detail || "";
        secondaryLabel = secText || qsTr("Cancel");
        primaryLabel = priText || qsTr("Try Again");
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
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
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
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 Ambrosia icon slot at (20, 20)
        Canvas {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            function rr(c, x, y, w, h, r) {
                c.beginPath();
                c.moveTo(x + r, y);
                c.arcTo(x + w, y, x + w, y + h, r);
                c.arcTo(x + w, y + h, x, y + h, r);
                c.arcTo(x, y + h, x, y, r);
                c.arcTo(x, y, x + w, y, r);
                c.closePath();
            }
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#3ba9ea";
                rr(c, 1, 7.5, 24, 14, 4.5);
                c.fill();
                rr(c, 1, 11.5, 62, 46.5, 6);
                c.fill();
                const g = c.createLinearGradient(0, 15, 0, 58);
                g.addColorStop(0, "#6dcbf9");
                g.addColorStop(1, "#3ba9ea");
                c.fillStyle = g;
                rr(c, 1, 15.5, 62, 42.5, 6);
                c.fill();
            }
        }

        // Bold 13pt title (NSTextField x=96 + 2pt = 98, y=20.5, w=367, h=16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 98
            y: 20.5
            width: 367
            height: 16
            text: sheet.matchNib ? "<Do Not Localize>" : sheet.titleText
            textFormat: Text.PlainText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 11pt detail (x=98, y=44, w=367, h=14)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 98
            y: 44
            width: 367
            height: 14
            text: sheet.matchNib ? "<Do Not Localize>" : sheet.detailText
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // 8pt progress bar (x=98, y=76, w=369, h=8, nested 0.5pt rim)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 98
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
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress))))
                radius: 4
                color: sheet.barFill
            }
        }

        // Help (?) button (x=20, y=102, w=24, h=24, radius=12)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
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
                font.pixelSize: 15
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: helpArea
                anchors.fill: parent
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Help")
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
            anchors.left: parent.left
            anchors.leftMargin: 183
            y: 102
            width: 136
            height: 24
            radius: 7
            color: secArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "<Do Not Localize>" : sheet.secondaryLabel
                textFormat: Text.PlainText
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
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
            anchors.left: parent.left
            anchors.leftMargin: 331
            y: 102
            width: 136
            height: 24
            radius: 7
            color: priArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: sheet.matchNib ? "<Do Not Localize>" : sheet.primaryLabel
                textFormat: Text.PlainText
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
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

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
