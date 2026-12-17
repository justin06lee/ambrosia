import QtQuick
import Ambrosia

// Preview Inspector Keywords pane (PVInspectorImageKeywords-view-320x311, 320x311).
// Pixel-matched against macOS 26 Preview.app (PVInspectorImageKeywords.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 311
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var keywords: []
    property int selectedIndex: -1

    signal addRequested()
    signal removeRequested()

    readonly property color emptyText: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color rowText: dark ? "#ffffff" : "#000000"
    readonly property color segFill: dark ? "#303030" : "#e3e3e3"
    readonly property color segDiv: dark ? "#5f5f5f" : "#b2b2b2"
    readonly property color glyphColor: dark ? "#dfdfdf" : "#232323"
    readonly property color selBg: dark ? "#0a58ca" : "#0063e1"

    ListView {
        x: 0; y: 10; width: 320; height: 257
        clip: true
        model: root.keywords
        delegate: Rectangle {
            required property string modelData
            required property int index
            width: 320; height: 22
            color: index === root.selectedIndex ? root.selBg : "transparent"
            Text {
                x: 12; width: 296; anchors.verticalCenter: parent.verticalCenter
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 13
                color: index === root.selectedIndex ? "#ffffff" : root.rowText
                elide: Text.ElideRight
            }
            MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
        }
    }

    Text {
        visible: root.keywords.length === 0
        x: 116; y: 130.5; width: 88
        horizontalAlignment: Text.AlignHCenter
        text: "No Keywords"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.emptyText
    }

    Rectangle {
        x: 10; y: 277; width: 45; height: 24; radius: 6
        color: root.segFill

        Rectangle { x: 23; y: 5; width: 1; height: 14; color: root.segDiv }

        Canvas {
            id: kwSegCv
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.glyphColor.toString();
                ctx.lineWidth = 1.4; ctx.lineCap = "round";
                // Plus icon centered around (11.75, 11.75)
                ctx.beginPath();
                ctx.moveTo(6.75, 11.75); ctx.lineTo(16.75, 11.75);
                ctx.moveTo(11.75, 6.75); ctx.lineTo(11.75, 16.75);
                ctx.stroke();
                // Minus icon centered around (34.25, 11.75)
                ctx.beginPath();
                ctx.moveTo(29.25, 11.75); ctx.lineTo(39.25, 11.75);
                ctx.stroke();
            }
        }

        MouseArea { x: 0; y: 0; width: 23; height: 24; onClicked: root.addRequested() }
        MouseArea { x: 23; y: 0; width: 22; height: 24; onClicked: root.removeRequested() }
    }
}
