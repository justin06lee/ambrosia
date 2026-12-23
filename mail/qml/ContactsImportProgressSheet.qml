import QtQuick
import QtQuick.Effects
import Ambrosia

// Contacts vCard import progress sheet, pixel-matched to macOS 27.3
// Contacts.app's ABImportProgress.nib (420×142 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 420
    implicitHeight: 142

    property string headingText: "DO NOT LOCALIZE"
    property real progress: 0.0
    property var onStop: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color progRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color progTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color progFill: activeControls ? accentBlue : "#aaaaaa"

    function open(title, cb) {
        headingText = title || "Importing Contacts…";
        progress = 0.0;
        onStop = cb || null;
        visible = true;
    }

    function stop() {
        const cb = onStop;
        visible = false;
        onStop = null;
        if (cb) cb();
    }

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
        width: 420
        height: 142
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia 64×64 vCard contact card emblem (20, 18)
        Canvas {
            x: 20; y: 18; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                const g = c.createLinearGradient(0, 8, 0, 56);
                g.addColorStop(0, "#ffffff");
                g.addColorStop(1, "#e6e6e6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 8, 58, 46, 4, 4);
                c.fill();
                // Avatar square
                c.fillStyle = "#d9e3ea";
                c.fillRect(9, 17, 24, 24);
                c.fillStyle = "#525558";
                c.beginPath(); c.arc(21, 27, 5, 0, Math.PI * 2); c.fill();
                c.beginPath(); c.arc(21, 41, 9, Math.PI * 1.12, Math.PI * 1.88); c.fill();
                // "@" mark
                c.fillStyle = "#6e6e6e";
                c.font = "22px sans-serif";
                c.fillText("@", 36, 36);
            }
        }

        // Bold 13pt status title (102, 23, 298×16)
        Text {
            x: 102; y: 23; width: 298; height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // Progress bar (102, 67, 298×8, r=4, nested 0.5pt rim)
        Rectangle {
            x: 102; y: 67; width: 298; height: 8; radius: 4
            color: sheet.progRim
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 3.5
                color: sheet.progTrack
            }
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round(298 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8; radius: 4
                color: sheet.progFill
            }
        }

        // Stop button (322, 100, 78×24, r=7)
        Rectangle {
            x: 322; y: 100; width: 78; height: 24; radius: 7
            color: stopMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Stop"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: stopMa; anchors.fill: parent; onClicked: sheet.stop() }
        }
    }

    Keys.onEscapePressed: stop()
}
