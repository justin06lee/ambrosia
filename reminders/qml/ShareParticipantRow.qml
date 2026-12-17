import QtQuick
import Ambrosia

// List sharing "Share With…" participant row, pixel-matched to macOS 26 Reminders'
// TTRMListSharingAddParticipantCell.nib (450×32 pt).
Rectangle {
    id: row

    property bool matchNib: false
    property string participantText: ""
    signal participantSubmitted(string value)

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color plusInk: Theme.dark ? "#8b8b8b" : "#767676"
    readonly property color placeholderInk: Theme.dark ? "#cacaca" : "#404040"
    readonly property color textInk: Theme.dark ? "#ffffff" : "#000000"

    width: 450
    height: 32
    color: ground

    // Leading plus icon (15, 7.5, 18×17)
    Canvas {
        x: 15
        y: 7.5
        width: 18
        height: 17
        property bool dark: Theme.dark
        onDarkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.strokeStyle = row.plusInk;
            c.lineWidth = 1.4;
            c.lineCap = "round";
            c.beginPath();
            c.moveTo(9.0, 2.0);
            c.lineTo(9.0, 15.0);
            c.moveTo(2.5, 8.5);
            c.lineTo(15.5, 8.5);
            c.stroke();
        }
    }

    // Placeholder / text input (45+2=47, y=8, w=width-55, h=16, 13pt bold)
    Text {
        x: 47
        y: 8
        width: Math.max(0, row.width - 55)
        height: 16
        visible: row.participantText === ""
        text: "Share With…"
        color: row.placeholderInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        x: 47
        y: 8
        width: Math.max(0, row.width - 55)
        height: 16
        text: row.participantText
        onTextEdited: row.participantText = text
        color: row.textInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        Keys.onReturnPressed: {
            if (row.participantText.trim() !== "")
                row.participantSubmitted(row.participantText.trim());
        }
    }
}
