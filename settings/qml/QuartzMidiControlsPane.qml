import QtQuick
import Ambrosia

// Quartz Composer MIDI Controls Inspector pane (QCMidiControlsUI-view-300x400, 300x400).
// Pixel-matched against macOS 27.3 QuartzComposer.framework ExtraPatches (QCMidiControlsUI.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool allDestinations: false
    property string destinationsLabel: "Select Destinations..."
    property int selectedChannel: 0 // 0..15 (1..16)
    property string controllersLabel: "Select Controllers..."
    property bool learningController: false

    signal selectDestinationsClicked()
    signal selectControllersClicked()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color divColor: dark ? "#4e4d4d" : "#e4e4e4"
    readonly property color popFill: dark ? "#424141" : "#e9e9e9"
    readonly property color popText: dark ? "#e5e5e5" : "#262626"
    readonly property color chkOffFill: dark ? "#484747" : "#e5e5e5"
    readonly property color chkOnFill: dark ? "#525151" : "#dddddd"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color sqBorder: dark ? "#6d6c6c" : "#b4b4b4"
    readonly property color sqTop: dark ? "#555454" : "#f9f9f9"
    readonly property color sqBot: dark ? "#4e4d4d" : "#f5f5f5"
    readonly property color sqOnTop: dark ? "#979797" : "#d6d6d6"
    readonly property color sqOnBot: dark ? "#979797" : "#c9c9c9"

    component SmallSquareBg: Canvas {
        id: sqBg
        property bool active: false
        property bool wideLearn: false
        property bool darkMode: root.dark
        onActiveChanged: requestPaint()
        onWideLearnChanged: requestPaint()
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (active && darkMode) {
                ctx.fillStyle = "#979797";
                ctx.fillRect(0, 0, width, height);
                return;
            }
            var rows = darkMode ? (wideLearn ? [
                "#6d6c6c","#6d6c6c","#555454","#555454","#555454","#555454","#545454","#545454",
                "#545454","#545454","#545454","#545454","#525252","#525252","#525252","#525151",
                "#525151","#525151","#525151","#525151","#515050","#515050","#515050","#515050",
                "#504f4f","#504f4f","#504f4f","#4f4e4e","#4f4e4e","#4f4e4e","#4f4e4e","#4f4e4e",
                "#4e4d4d","#4e4d4d","#4e4d4d","#4e4d4d","#4e4d4d","#4e4d4d","#6d6c6c","#6d6c6c"
            ] : [
                "#6d6c6c","#6d6c6c","#555454","#555454","#555454","#555454","#545454","#545454",
                "#545454","#545454","#545454","#545454","#525252","#525252","#525252","#525151",
                "#525151","#525151","#525151","#515050","#515050","#515050","#515050","#504f4f",
                "#504f4f","#504f4f","#504f4f","#4f4e4e","#4f4e4e","#4f4e4e","#4f4e4e","#4f4e4e",
                "#4e4d4d","#4e4d4d","#4e4d4d","#4e4d4d","#4e4d4d","#4e4d4d","#6d6c6c","#6d6c6c"
            ]) : (active ? [
                "#b4b4b4","#b4b4b4","#d6d6d6","#d6d6d6","#d6d6d6","#d6d6d6","#d6d6d6","#d5d5d5",
                "#d5d5d5","#d5d5d5","#d4d4d4","#d4d4d4","#d3d3d3","#d3d3d3","#d3d3d3","#d2d2d2",
                "#d1d1d1","#d1d1d1","#d0d0d0","#d0d0d0","#d0d0d0","#d0d0d0","#cfcfcf","#cecece",
                "#cecece","#cdcdcd","#cbcbcb","#cbcbcb","#cbcbcb","#cbcbcb","#cbcbcb","#cacaca",
                "#cacaca","#cacaca","#c9c9c9","#c9c9c9","#c9c9c9","#c9c9c9","#b4b4b4","#b4b4b4"
            ] : (wideLearn ? [
                "#b4b4b4","#b4b4b4","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9",
                "#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f8f8f8","#f8f8f8",
                "#f8f8f8","#f8f8f8","#f8f8f8","#f8f8f8","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7",
                "#f7f7f7","#f7f7f7","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6",
                "#f6f6f6","#f5f5f5","#f5f5f5","#f5f5f5","#f5f5f5","#f5f5f5","#b4b4b4","#b4b4b4"
            ] : [
                "#b4b4b4","#b4b4b4","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9",
                "#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f9f9f9","#f8f8f8",
                "#f8f8f8","#f8f8f8","#f8f8f8","#f8f8f8","#f7f7f7","#f7f7f7","#f7f7f7","#f7f7f7",
                "#f7f7f7","#f7f7f7","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6","#f6f6f6",
                "#f6f6f6","#f6f6f6","#f5f5f5","#f5f5f5","#f5f5f5","#f5f5f5","#b4b4b4","#b4b4b4"
            ]));
            for (var i = 0; i < rows.length; i++) {
                ctx.fillStyle = rows[i];
                ctx.fillRect(0, i * 0.5, width, 0.5);
            }
            ctx.fillStyle = root.sqBorder.toString();
            ctx.fillRect(0, 0, 1, height);
            ctx.fillRect(width - 1, 0, 1, height);
        }
    }

    // Midi Destinations
    Text { x: 26; y: 6; text: "Midi Destinations"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 18; width: 266; height: 62; radius: 10; color: root.cardFill }

    Item {
        x: 30; y: 40; width: 40; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.allDestinations ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: mcAllChk
                anchors.fill: parent; visible: root.allDestinations
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.5, 4.2); ctx.stroke();
                }
            }
        }
        Text { x: 20; anchors.verticalCenter: parent.verticalCenter; text: "All"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.allDestinations = !root.allDestinations }
    }

    Rectangle {
        x: 77; y: 38; width: 189; height: 20; radius: 5; color: root.popFill
        Text { x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter; text: root.destinationsLabel; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText; elide: Text.ElideRight }
        Canvas {
            id: mcDestCv
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.2, 4.8); ctx.lineTo(5.0, 7.6); ctx.lineTo(7.8, 4.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.selectDestinationsClicked() }
    }

    // Midi Channel (8x2 radio matrix, #1 selected by default)
    Text { x: 26; y: 84; text: "Midi Channel"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 96; width: 266; height: 85; radius: 10; color: root.cardFill }

    Repeater {
        model: 16
        delegate: Item {
            required property int index
            readonly property bool on: index === root.selectedChannel
            x: 45 + (index % 8) * 26
            y: 116 + Math.floor(index / 8) * 22
            width: 24; height: 20
            SmallSquareBg { anchors.fill: parent; active: parent.on }
            Text { anchors.centerIn: parent; text: String(index + 1); font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText }
            MouseArea { anchors.fill: parent; onClicked: root.selectedChannel = index }
        }
    }

    // Generated Midi Controllers
    Text { x: 26; y: 185; text: "Generated Midi Controllers"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelText }
    Rectangle { x: 17; y: 197; width: 266; height: 131; radius: 10; color: root.cardFill }

    Rectangle {
        x: 34; y: 208; width: 228; height: 20; radius: 5; color: root.popFill
        Text { x: 10; width: parent.width - 26; anchors.verticalCenter: parent.verticalCenter; text: root.controllersLabel; font.family: Theme.uiFont; font.pixelSize: 11; color: root.popText; elide: Text.ElideRight }
        Canvas {
            id: mcCtrlCv
            x: parent.width - 16; y: 4; width: 10; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.popText.toString();
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath(); ctx.moveTo(2.2, 4.8); ctx.lineTo(5.0, 7.6); ctx.lineTo(7.8, 4.8); ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.selectControllersClicked() }
    }

    Rectangle { x: 29; y: 232.5; width: 238; height: 1; color: root.divColor }

    Item {
        x: 37; y: 242; width: 222; height: 20
        SmallSquareBg { anchors.fill: parent; active: root.learningController; wideLearn: true }
        Text {
            anchors.centerIn: parent
            text: "Learn Controller To Generate"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.popText
        }
        MouseArea { anchors.fill: parent; onClicked: root.learningController = !root.learningController }
    }

    Text {
        x: 36; y: 270; width: 228
        wrapMode: Text.WordWrap
        text: "Automatically add the next modified Midi\ncontroller to the list of generated\ncontrollers by activating this button."
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }
}
