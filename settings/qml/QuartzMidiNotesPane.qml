import QtQuick
import Ambrosia

// Quartz Composer MIDI Notes Inspector pane (QCMidiNotesUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework ExtraPatches (QCMidiNotesUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool allSources: false
    property string selectionLabel: "Custom Selection..."
    property int channelMask: 0
    property int middleC: 5
    property int octaveMask: 0

    signal selectSourcesClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlText: dark ? "#fbfbfb" : "#050505"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color popFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color chkOnFill: dark ? "#484646" : "#d5d5d5"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color sqBorder: dark ? "#605f5f" : "#b4b4b4"
    readonly property color sqTop: dark ? "#4b4949" : "#fafafa"
    readonly property color sqBot: dark ? "#454343" : "#f5f5f5"
    readonly property color sqOnTop: dark ? "#8a8989" : "#d7d7d7"
    readonly property color sqOnBot: dark ? "#8a8989" : "#c9c9c9"

    component SmallSquareBg: Canvas {
        id: sqBg
        property bool active: false
        property bool darkMode: root.dark
        onActiveChanged: requestPaint()
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            if (active && darkMode) {
                ctx.fillStyle = "#8a8989";
                ctx.fillRect(0, 0, width, height);
                return;
            }
            var rows = darkMode ? [
                "#605f5f","#605f5f","#4b4949","#4b4949","#4b4949","#4b4949","#4a4848","#4a4848",
                "#4a4848","#4a4848","#4a4848","#4a4848","#494747","#494747","#494747","#484646",
                "#484646","#484646","#484646","#474646","#474646","#474646","#474646","#464545",
                "#464545","#464545","#464545","#454444","#454444","#454444","#454444","#454444",
                "#454343","#454343","#454343","#454343","#454343","#454343","#605f5f","#605f5f"
            ] : (active ? [
                "#b4b4b4","#b4b4b4","#d7d7d7","#d6d6d6","#d6d6d6","#d6d6d6","#d6d6d6","#d5d5d5",
                "#d5d5d5","#d5d5d5","#d4d4d4","#d4d4d4","#d3d3d3","#d3d3d3","#d3d3d3","#d2d2d2",
                "#d1d1d1","#d1d1d1","#d0d0d0","#d0d0d0","#cfcfcf","#cfcfcf","#cfcfcf","#cecece",
                "#cecece","#cdcdcd","#cccccc","#cccccc","#cbcbcb","#cbcbcb","#cbcbcb","#cacaca",
                "#cacaca","#cacaca","#c9c9c9","#c9c9c9","#c9c9c9","#c9c9c9","#b4b4b4","#b4b4b4"
            ] : [
                "#b4b4b4","#b4b4b4","#fafafa","#fafafa","#fafafa","#fafafa","#fafafa","#f9f9f9",
                "#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f8f8f8",
                "#f8f8f8","#f8f8f8","#f8f8f8","#f8f8f8","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7",
                "#f7f7f7","#f7f7f7","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6",
                "#f6f6f6","#f6f6f6","#f5f5f5","#f5f5f5","#f5f5f5","#f5f5f5","#b4b4b4","#b4b4b4"
            ]);
            for (var i = 0; i < rows.length; i++) {
                ctx.fillStyle = rows[i];
                ctx.fillRect(0, i * 0.5, width, 0.5);
            }
            ctx.fillStyle = root.sqBorder.toString();
            ctx.fillRect(0, 0, 1, height);
            ctx.fillRect(width - 1, 0, 1, height);
        }
    }

    // Midi Sources
    Text { x: 26; y: 6; text: "Midi Sources"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 18; width: 266; height: 62; radius: 10; color: root.cardFill }

    Item {
        x: 30; y: 39; width: 40; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.allSources ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: mnAllChk
                anchors.fill: parent; visible: root.allSources
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "All"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.allSources = !root.allSources }
    }

    Rectangle {
        x: 77; y: 38; width: 189; height: 20; radius: 5; color: root.popFill
        Text { x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter; text: root.selectionLabel; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText; elide: Text.ElideRight }
        Canvas {
            id: mnPullCv
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.2, 4.8); ctx.lineTo(5.0, 7.6); ctx.lineTo(7.8, 4.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.selectSourcesClicked() }
    }

    // Midi Channels (8x2 matrix)
    Text { x: 26; y: 84; text: "Midi Channels"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 96; width: 266; height: 85; radius: 10; color: root.cardFill }

    Repeater {
        model: 16
        delegate: Item {
            required property int index
            readonly property bool on: (root.channelMask & (1 << index)) !== 0
            x: 45 + (index % 8) * 26
            y: 116 + Math.floor(index / 8) * 22
            width: 24; height: 20
            SmallSquareBg { anchors.fill: parent; active: parent.on }
            Text {
                anchors.centerIn: parent
                text: String(index + 1)
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.popText
            }
            MouseArea { anchors.fill: parent; onClicked: root.channelMask ^= (1 << index) }
        }
    }

    // Observed Octaves
    Text { x: 26; y: 185; text: "Observed Octaves"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 197; width: 266; height: 79; radius: 10; color: root.cardFill }

    Text { x: 41; y: 210; text: "Middle C"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle {
        x: 166; y: 208; width: 90; height: 20; radius: 5; color: root.popFill
        Text { x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter; text: String(root.middleC); font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText }
        Canvas {
            id: mnMidChev
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.5, 4.5); ctx.lineTo(5.0, 2.0); ctx.lineTo(7.5, 4.5); ctx.stroke();
                ctx.beginPath(); ctx.moveTo(2.5, 7.5); ctx.lineTo(5.0, 10.0); ctx.lineTo(7.5, 7.5); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.middleC = (root.middleC + 1) % 6 }
    }

    // 10-octave toggle strip (0..9)
    Item {
        x: 42; y: 233; width: 211; height: 20
        SmallSquareBg { anchors.fill: parent; active: false }
        Repeater {
            model: 10
            delegate: Item {
                id: octCell
                required property int index
                readonly property bool isOn: (root.octaveMask & (1 << index)) !== 0
                x: index * 21; y: 0; width: 21; height: 20
                SmallSquareBg { visible: octCell.isOn; anchors.fill: parent; active: true }
                Rectangle { visible: index > 0; x: 0; y: 0; width: 1; height: 20; color: root.dark ? "#888787" : "#b4b4b4" }
                Text { anchors.centerIn: parent; text: String(index); font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText }
                MouseArea { anchors.fill: parent; onClicked: root.octaveMask ^= (1 << index) }
            }
        }
    }
}
