import QtQuick
import QtQuick.Effects
import Ambrosia

// Long-running action progress sheet, pixel-matched to macOS 27.3 Photos'
// IPXActionProgressController.nib (445×68 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 445
    implicitHeight: 68
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string heading: matchNib ? "Long running action description text" : qsTr("Working…")
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color accentBlue: dark ? "#067eff" : "#0078f9"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color stopFill: dark ? "#9c9b9b" : "#7f7f7f"

    function open(title, cb) {
        heading = title || qsTr("Working…");
        progress = 0.0;
        onCancel = cb || null;
        visible = true;
    }

    function dismiss() {
        const cb = onCancel;
        visible = false;
        onCancel = null;
        if (cb)
            cb();
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 445
        height: 68
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 48×48 Photos icon placeholder (hidden in nib match mode)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 10
            width: 48
            height: 48
            radius: 10
            color: sheet.dark ? "#2c2c2e" : "#ffffff"
            border.width: 1
            border.color: sheet.dark ? "#3c3c3e" : "#d8d8d8"
            visible: !sheet.matchNib
        }

        // Bold 13pt action heading (76, y=0, w=333, h=17)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 76
            y: 0
            width: 333
            height: 17
            text: sheet.heading
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Progress bar (76, 30, 329×8, r=4, nested 0.5pt rim)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 76
            y: 30
            width: 329
            height: 8
            radius: 4
            color: sheet.dark ? "#454444" : "#e5e5e5"
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.dark ? "#3b3a3a" : "#f3f3f3"
            }

            Rectangle {
                anchors.left: parent.left
                y: 0
                width: sheet.progress > 0 ? Math.max(4, Math.round(329 * Math.max(0, Math.min(1, sheet.progress)))) : 3.5
                height: 8
                radius: 4
                color: sheet.progress > 0 && sheet.activeControls ? sheet.accentBlue : (sheet.dark ? "#7a7979" : "#a3a3a3")
            }
        }

        // Circular cancel (×) button (416.5, 27.5, 13×13, r=6.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 416.5
            y: 27.5
            width: 13
            height: 13
            radius: 6.5
            color: stopArea.pressed ? Qt.darker(sheet.stopFill, 1.15) : sheet.stopFill

            Canvas {
                anchors.fill: parent
                property bool dark: sheet.dark
                onDarkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = sheet.ground;
                    c.lineWidth = 1.4;
                    c.lineCap = "round";
                    c.beginPath();
                    c.moveTo(4.0, 4.0);
                    c.lineTo(9.0, 9.0);
                    c.moveTo(9.0, 4.0);
                    c.lineTo(4.0, 9.0);
                    c.stroke();
                }
            }

            MouseArea {
                id: stopArea
                anchors.fill: parent
                anchors.margins: -6
                onClicked: sheet.dismiss()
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
