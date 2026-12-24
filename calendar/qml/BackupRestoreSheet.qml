import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar archive restore progress sheet, pixel-matched to macOS 27.3 Calendar's
// BackupRestore.nib (411×138 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    implicitWidth: 411
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight

    property string headingText: "Restoring from backup file…"
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color accentBlue: "#0078fb"
    readonly property color headingInk: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(cb) {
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
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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
        width: 411
        height: 138
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 icon slot (24, 15)
        Canvas {
            x: 24
            y: 15
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath();
                c.roundedRect(3, 8, 22, 11, 3, 3);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 12, 58, 42, 4, 4);
                c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 17, 58, 39, 4, 4);
                c.fill();
            }
        }

        // Bold 13pt heading (102, 20, 290×16)
        Text {
            x: 102
            y: 20
            width: 290
            height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (101, 64, 292×8, r=4, nested 0.5pt rim)
        Rectangle {
            x: 101
            y: 64
            width: 292
            height: 8
            radius: 4
            color: sheet.dark ? "#3d3b3b" : "#dfdfdf"

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.dark ? "#353333" : "#f0f0f0"
            }

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(292 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.activeControls ? sheet.accentBlue : "#ababab"
            }
        }

        // Cancel button (321, 95, 70×24, r=7)
        Rectangle {
            x: 321
            y: 95
            width: 70
            height: 24
            radius: 7
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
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
