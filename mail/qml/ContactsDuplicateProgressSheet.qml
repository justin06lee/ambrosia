import QtQuick
import QtQuick.Effects
import Ambrosia

// Contacts duplicate cards progress & merge confirmation sheet, pixel-matched to
// macOS 27.3 Contacts.app's ABDuplicateCardsProgress.nib (592×150 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 592
    implicitHeight: 150

    property string headingText: "<do not loc> 800 duplicate cards and 400 duplicated entries were found"
    property string messageText: "<do not loc> Duplicate cards that have the same name but contain different information (such as phone numbers and addresses) were found. Do you want to merge these cards?"
    property real progress: 0.0
    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color progRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color progTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color progFill: activeControls ? accentBlue : "#aaaaaa"

    function open(heading, msg, cb) {
        headingText = heading || "Duplicate cards found";
        messageText = msg || "";
        progress = 0.0;
        onChoice = cb || null;
        visible = true;
    }

    function choose(res) {
        const cb = onChoice;
        visible = false;
        onChoice = null;
        if (cb) cb(res);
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
        width: 592
        height: 150
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia 64×64 Contacts address-book emblem (20, 20)
        Canvas {
            x: 20; y: 20; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.save();
                c.beginPath();
                c.roundedRect(6, 6, 52, 52, 12, 12);
                c.clip();
                const g = c.createLinearGradient(0, 6, 0, 58);
                g.addColorStop(0, "#d8d5cc");
                g.addColorStop(1, "#beb9ae");
                c.fillStyle = g;
                c.fillRect(6, 6, 46, 52);
                // 3 colored index tabs on right edge
                c.fillStyle = "#41b4f5"; c.fillRect(52, 6, 6, 17);
                c.fillStyle = "#f58a18"; c.fillRect(52, 23, 6, 17);
                c.fillStyle = "#34c759"; c.fillRect(52, 40, 6, 18);
                // Avatar circle + silhouette
                c.fillStyle = "#9b978f";
                c.beginPath(); c.arc(29, 32, 16, 0, Math.PI * 2); c.fill();
                c.fillStyle = "#ffffff";
                c.beginPath(); c.arc(29, 27, 6.2, 0, Math.PI * 2); c.fill();
                c.beginPath(); c.arc(29, 46, 11.5, Math.PI * 1.15, Math.PI * 1.85); c.fill();
                c.restore();
            }
        }

        // Bold 13pt heading (104, 20, 470×16)
        Text {
            x: 104; y: 20; width: 470; height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // 11pt body (104, 41, 470×28)
        Text {
            x: 104; y: 41; width: 470; height: 30
            text: sheet.messageText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            lineHeight: 1.04
            renderType: Text.NativeRendering
        }

        // Progress bar (104, 80, 468×8, r=4, nested 0.5pt rim)
        Rectangle {
            x: 104; y: 80; width: 468; height: 8; radius: 4
            color: sheet.progRim
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 3.5
                color: sheet.progTrack
            }
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round(468 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8; radius: 4
                color: sheet.progFill
            }
        }

        // Cancel button (404, 106, 78×24, r=7)
        Rectangle {
            x: 404; y: 106; width: 78; height: 24; radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.choose("cancel") }
        }

        // Merge button (494, 106, 78×24, r=7)
        Rectangle {
            x: 494; y: 106; width: 78; height: 24; radius: 7
            color: mrgMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: "Merge"
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: mrgMa; anchors.fill: parent; onClicked: sheet.choose("merge") }
        }
    }

    Keys.onEscapePressed: choose("cancel")
}
