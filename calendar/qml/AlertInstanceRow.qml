import QtQuick
import Ambrosia

// Calendar event alert instance row, pixel-matched to macOS 27.3 Calendar's
// AlarmInstance.nib (229×22 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string labelText: "alert:"
    property string selectedOption: "x minutes before"
    property var options: [
        "x minutes before",
        "Default (x minutes before)",
        "None",
        "At time of event",
        "5 minutes before",
        "15 minutes before",
        "30 minutes before",
        "1 hour before",
        "2 hours before",
        "1 day before",
        "2 days before",
        "On day of event (9 AM)",
        "1 day before (9AM)",
        "2 days before (9AM)",
        "1 week before",
        "Custom…"
    ]
    signal addRequested()
    signal optionChanged(string option)

    implicitWidth: 229
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color chevInk: dark ? "#a8a8a8" : "#5c5c5c"
    readonly property color addCircle: dark ? "#353333" : "#ebebeb"
    readonly property color addGlyph: dark ? "#bcbbbb" : "#4e4e4e"

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    // Left-aligned 11pt "alert:" label (x=12, y=4, w=36, h=14)
    Text {
        x: 12
        y: 4
        width: 36
        height: 14
        text: root.labelText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Borderless popup selector (x=42, y=0, w=151, h=22)
    Item {
        x: 42
        y: 0
        width: 151
        height: 22

        Text {
            x: 6
            y: 4
            width: 130
            height: 14
            text: root.selectedOption
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            x: 139
            y: 6
            width: 8
            height: 10
            property color ink: root.chevInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.2;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(1.5, 3.8);
                c.lineTo(4.0, 1.3);
                c.lineTo(6.5, 3.8);
                c.moveTo(1.5, 6.2);
                c.lineTo(4.0, 8.7);
                c.lineTo(6.5, 6.2);
                c.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                const idx = root.options.indexOf(root.selectedOption);
                const next = root.options[(idx + 1) % root.options.length];
                root.selectedOption = next;
                root.optionChanged(next);
            }
        }
    }

    // Inline circular "+" add alert button (x=202.5, y=6.5, 8.5×8.5)
    Rectangle {
        x: 202.5
        y: 6.5
        width: 8.5
        height: 8.5
        radius: 4.25
        color: addMa.pressed ? (root.dark ? "#444242" : "#dadada") : root.addCircle

        Rectangle {
            anchors.centerIn: parent
            width: 6.5
            height: 1.1
            radius: 0.5
            color: root.addGlyph
        }
        Rectangle {
            anchors.centerIn: parent
            width: 1.1
            height: 6.5
            radius: 0.5
            color: root.addGlyph
        }

        MouseArea {
            id: addMa
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addRequested()
        }
    }
}
