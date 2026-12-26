import QtQuick
import Ambrosia

// Notes Smart Folder criterion row container (filter type pop-up, slot, - / + buttons,
// bottom separator), pixel-matched to macOS 27.3 Notes' SmartFolderFilterRow.nib (695×117 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 695
    implicitHeight: 117
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string selectedType: "Tags"
    property alias contentSlot: slotArea.data
    property bool canRemove: true

    signal typeClicked()
    signal removeClicked()
    signal addClicked()

    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"

    // Filter type pop-up button (x=0, y=10, w=131, h=24, r=6)
    Rectangle {
        x: 0; y: 10; width: 131; height: 24; radius: 6
        color: root.btnFill

        Text {
            x: 12; y: 0.5; width: parent.width - 30; height: parent.height
            text: root.selectedType
            color: root.btnInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20; y: 4.5; width: 12; height: 15
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.typeClicked() }
    }

    // Dynamic filter-specific editor slot (x=139, y=10, w=489, h=99)
    Item {
        id: slotArea
        x: 139; y: 10; width: root.width - 206; height: root.height - 18
    }

    // Circular "-" button (x=646, y=7, 17×17, r=8.5)
    Rectangle {
        x: root.width - 49; y: 7; width: 17; height: 17; radius: 8.5
        color: root.btnFill
        Rectangle { anchors.centerIn: parent; width: 9; height: 1.5; radius: 0.75; color: root.btnInk }
        MouseArea { anchors.fill: parent; enabled: root.canRemove; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
    }

    // Circular "+" button (x=675.5, y=7, 17×17, r=8.5)
    Rectangle {
        x: root.width - 19.5; y: 7; width: 17; height: 17; radius: 8.5
        color: root.btnFill
        Rectangle { anchors.centerIn: parent; width: 9; height: 1.5; radius: 0.75; color: root.btnInk }
        Rectangle { anchors.centerIn: parent; width: 1.5; height: 9; radius: 0.75; color: root.btnInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }

    // Bottom horizontal separator (y=115.5, 1 pt)
    Rectangle { x: 0; y: root.height - 1.5; width: root.width; height: 1; color: root.sepColor }
}
