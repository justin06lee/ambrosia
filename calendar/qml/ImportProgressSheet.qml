import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar import progress sheet, pixel-matched to macOS 26 Calendar's
// ImportProgress.nib (411×118 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string headingText: "Importing Entourage Data (-- do not loc)"
    property string detailText: ""
    property real progress: 0.0

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"

    function open(title) {
        headingText = title || "Importing Calendar Data…";
        detailText = "";
        progress = 0.0;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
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
        width: 411
        height: 118
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 icon slot (24, 15)
        Canvas {
            x: 24
            y: 15
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath();
                c.roundedRect(3, 8, 22, 11, 3);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 12, 58, 42, 4);
                c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 17, 58, 39, 4);
                c.fill();
            }
        }

        // Bold 13pt heading (103, 15, 290×16)
        Text {
            x: 103
            y: 15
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

        // Progress bar (102, 57, 288×8, r=4, 0.5pt rim)
        Rectangle {
            x: 102
            y: 57
            width: 288
            height: 8
            radius: 4
            color: Theme.dark ? "#303030" : "#dedede"
            border.width: 0.5
            border.color: Theme.dark ? "#383838" : "#cecece"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(288 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Optional detail text (104, 72, 286×28)
        Text {
            x: 104
            y: 72
            width: 286
            height: 28
            text: sheet.detailText
            color: sheet.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }
    }

    Keys.onEscapePressed: dismiss()
}
