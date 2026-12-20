import QtQuick
import QtQuick.Effects
import Ambrosia

// Long-running action progress sheet, pixel-matched to macOS 27.3 Photos'
// IPXActionProgressController.nib (445×68 pt).
Item {
    id: sheet

    implicitWidth: 445
    implicitHeight: 68
    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string heading: "Long running action description text"
    property real progress: 0.0
    property var onCancel: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color headingInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color stopFill: Theme.dark ? "#a8a8a8" : "#919191"

    function open(title, cb) {
        heading = title || "Working…";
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
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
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
        width: 445
        height: 68
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 48×48 Photos icon placeholder (hidden in nib match mode)
        Rectangle {
            x: 20
            y: 10
            width: 48
            height: 48
            radius: 10
            color: Theme.dark ? "#2c2c2e" : "#ffffff"
            border.width: 1
            border.color: Theme.dark ? "#3c3c3e" : "#d8d8d8"
            visible: !sheet.matchNib
        }

        // Bold 13pt action heading (74+2=76, y=0, w=333, h=17)
        Text {
            x: 76
            y: 0
            width: 333
            height: 17
            text: sheet.heading
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (76, 30, 329×8, r=4, 0.5pt rim)
        Rectangle {
            x: 76
            y: 30
            width: 329
            height: 8
            radius: 4
            color: Theme.dark ? "#3b3a3a" : "#f3f3f3"
            border.width: 0.5
            border.color: Theme.dark ? "#454444" : "#e5e5e5"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(329 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.progress > 0 && sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Circular cancel (×) button (416.5, 27.5, 13×13, r=6.5)
        Rectangle {
            x: 416.5
            y: 27.5
            width: 13
            height: 13
            radius: 6.5
            color: stopArea.pressed ? Qt.darker(sheet.stopFill, 1.15) : sheet.stopFill

            Canvas {
                anchors.fill: parent
                property bool dark: Theme.dark
                onDarkChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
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

    Keys.onEscapePressed: dismiss()
}
