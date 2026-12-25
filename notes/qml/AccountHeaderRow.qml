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
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string accountFilter: "All Selected"
    property string upgradeLabel: "Upgrade"
    property bool showUpgrade: true

    signal infoClicked()
    signal filterClicked()
    signal upgradeClicked()

    readonly property color infoInk: dark ? "#7a7979" : "#b8b8b8"
    readonly property color blueInk: Theme.accentName === "blue" ? (dark ? "#0059d1" : "#0064e1") : Theme.accent.bg
    readonly property color pillFill: dark ? "#323131" : "#f5f5f5"
    readonly property color pillInk: dark ? "#adadad" : "#8d8d8d"

    // Info (i) icon circle (x=7, y=61, 10.5×10.5)
    Rectangle {
        x: 7; y: 61; width: 10.5; height: 10.5; radius: 5.25
        color: "transparent"
        border.width: 0.9; border.color: root.infoInk
        Text {
            anchors.centerIn: parent
            text: "i"
            color: root.infoInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 8; font.weight: Font.DemiBold; font.variableAxes: ({ "opsz": 8 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.infoClicked() }
    }

    // Inline blue pop-up button "All Selected" (x=25.5, y=59.5)
    Item {
        x: 25.5; y: 59.5; width: 82; height: 14
        Text {
            id: filterTxt
            x: 0; y: 0; height: 14
            text: root.accountFilter
            color: root.blueInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 12 })
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: filterTxt.implicitWidth + 3.5; y: 0.5; width: 9; height: 13
            property color ink: root.blueInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(1.8, 4.6); ctx.lineTo(4.5, 1.8); ctx.lineTo(7.2, 4.6);
                ctx.moveTo(1.8, 8.4); ctx.lineTo(4.5, 11.2); ctx.lineTo(7.2, 8.4);
                ctx.stroke();
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.filterClicked() }
    }

    // "Upgrade" pill button (x=width-55 = 725, y=57.5, w=54, h=18, r=9)
    Rectangle {
        x: root.width - 55; y: 57.5; width: 54; height: 18; radius: 9
        visible: root.showUpgrade
        color: root.pillFill
        Text {
            anchors.centerIn: parent
            text: root.upgradeLabel
            color: root.pillInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.upgradeClicked() }
    }
}
