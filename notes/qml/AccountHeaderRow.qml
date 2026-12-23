import QtQuick
import Ambrosia

// Notes sidebar account header row (info icon, account filter pop-up, Upgrade pill),
// pixel-matched to macOS 27.3 Notes' ICMAccountHeaderTableCellView.nib (780×133 pt).
Rectangle {
    id: root

    implicitWidth: 780
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string accountFilter: "All Selected"
    property string upgradeLabel: "Upgrade"
    property bool showUpgrade: true

    signal infoClicked()
    signal filterClicked()
    signal upgradeClicked()

    readonly property color infoInk: Theme.dark ? "#6e6e6e" : "#808080"
    readonly property color blueInk: Theme.accentName === "blue" ? (Theme.dark ? "#0059d1" : "#0064e1") : Theme.accent.bg
    readonly property color pillFill: Theme.dark ? "#323131" : "#f5f5f5"
    readonly property color pillInk: Theme.dark ? "#adadad" : "#8d8d8d"

    // Info (i) icon circle (x=6, y=59.5, 13×13)
    Rectangle {
        x: 6; y: 59.5; width: 13; height: 13; radius: 6.5
        color: "transparent"
        border.width: 1; border.color: root.infoInk
        Text { anchors.centerIn: parent; text: "i"; color: root.infoInk; font.family: Theme.uiFont; font.pixelSize: 9; font.weight: Font.DemiBold }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.infoClicked() }
    }

    // Inline blue pop-up button "All Selected" (x=21.5, y=59.5)
    Item {
        x: 21.5; y: 59.5; width: 82; height: 14
        Text {
            x: 0; y: 0; height: 14
            text: root.accountFilter
            color: root.blueInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: 70; y: 1; width: 8; height: 12
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.blueInk;
                ctx.lineWidth = 1.2;
                ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.5);
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.5);
                ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.filterClicked() }
    }

    // "Upgrade" pill button (x=width-54 = 726, y=57.5, w=53, h=18, r=9)
    Rectangle {
        x: root.width - 54; y: 57.5; width: 53; height: 18; radius: 9
        visible: root.showUpgrade
        color: root.pillFill
        Text {
            anchors.centerIn: parent
            text: root.upgradeLabel
            color: root.pillInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.upgradeClicked() }
    }
}
